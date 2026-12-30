import { randomUUID } from 'node:crypto';
import { Router } from 'express';
import rateLimit from 'express-rate-limit';
import { z } from 'zod';
import { ApiError } from '../errors';
import { BookingModel } from '../models/booking';
import {
  ACTIVE_ONLINE_BOOKING_STATUSES,
  OnlineBookingModel,
} from '../models/onlineBooking';
import { OwnerModel, ownerAccess } from '../models/owner';
import { getPlatformSettings, publicPlatformInfo } from '../models/platformSettings';
import {
  SettingsModel,
  effectiveOnlineBookingPrice,
  getOrCreateSettings,
} from '../models/settings';
import { autoCompleteExpiredBookings, findConflictingBooking } from '../services/bookings';
import { storeImage } from '../services/imageStorage';
import { withSlotLock } from '../services/slotLock';
import {
  onlineBookingCancelledPush,
  onlineBookingPendingPush,
  sendPushToOwner,
} from '../services/push';
import {
  PUBLIC_CLOSE_TIME,
  PUBLIC_DAYS,
  PUBLIC_OPEN_TIME,
  NO_REFUND_NOTICE,
  autoArchiveStaleOnlineBookings,
  findConflictingOnlineHold,
  publicOnlineBooking,
  publicOnlineBookingConfig,
  publicPaymentDetails,
} from '../services/onlineBookings';
import { parse } from '../utils/validation';
import { isValidMyanmarPhone } from '../utils/phone';
import { isValidTransactionRef } from '../utils/paymentRef';
import {
  addDays,
  addMinutes,
  isValidDate,
  isValidTime,
  minutesOfDay,
  myanmarNow,
} from '../utils/time';

/** Payment must be submitted within this many minutes of holding a slot. */
const PAYMENT_HOLD_MINUTES = 10;

export interface PublicSlot {
  startTime: string;
  endTime: string;
  available: boolean;
  past: boolean;
  /** True while another customer holds this slot for online payment/review. */
  pending: boolean;
}

const dateSchema = z.string().refine(isValidDate, 'Use a valid YYYY-MM-DD date');
const timeSchema = z.string().refine(isValidTime, 'Use a valid HH:mm time');
const invalidMyanmarPhoneMessage =
  'Use a valid Myanmar phone number (e.g. 09xxxxxxxxx)';
const dataImagePattern = /^data:image\/(?:png|jpe?g|webp);base64,[A-Za-z0-9+/=\s]+$/;

function isValidPaymentImage(value: string): boolean {
  if (value.length > 600_000) return false;
  if (/^https?:\/\//i.test(value)) return value.length <= 500;
  return dataImagePattern.test(value);
}

const optionalImageSchema = z
  .string()
  .trim()
  .max(600_000)
  .refine((value) => value === '' || isValidPaymentImage(value), {
    message: 'Use a PNG/JPEG/WebP image up to 450 KB or an https URL',
  })
  .nullable()
  .optional();

const createOnlineBookingSchema = z
  .object({
    teamName: z.string().trim().min(1).max(100),
    phone: z
      .string()
      .trim()
      .max(30)
      .refine(isValidMyanmarPhone, invalidMyanmarPhoneMessage),
    date: dateSchema,
    startTime: timeSchema,
  })
  .strict();

const paymentSchema = z
  .object({
    senderName: z.string().trim().min(1).max(100),
    senderPhone: z
      .string()
      .trim()
      .max(30)
      .refine(isValidMyanmarPhone, invalidMyanmarPhoneMessage),
    transactionRef: z
      .string()
      .trim()
      .max(25)
      .refine(
        isValidTransactionRef,
        'Use a 15-25 digit transaction reference (numbers only)',
      ),
    slipImage: optionalImageSchema,
  })
  .strict();

/**
 * Read-only endpoints for customers plus prepaid online booking requests.
 * No PIN/token is required; only free/busy slots, the owner's contact number
 * and the owner-configured payment details are exposed.
 */
export const publicRouter = Router();

export const publicRateLimit = rateLimit({
  windowMs: 60 * 1000,
  limit: 120,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: {
    error: {
      code: 'RATE_LIMITED',
      message: 'Too many requests, try again later',
    },
  },
});

/** Subscription pricing + manual payment instructions (no secrets). */
publicRouter.get('/platform', publicRateLimit, async (_request, response) => {
  const settings = await getPlatformSettings();
  response.json(publicPlatformInfo(settings));
});

/** Returns the canonical end time when `startTime` is an on-grid public slot. */
function resolvePublicSlot(
  startTime: string,
  slotMinutes: number,
): { startTime: string; endTime: string } | null {
  const startMinutes = minutesOfDay(startTime);
  const openMinutes = minutesOfDay(PUBLIC_OPEN_TIME);
  const closeMinutes = minutesOfDay(PUBLIC_CLOSE_TIME);
  if (startMinutes === null || openMinutes === null || closeMinutes === null) {
    return null;
  }
  if (startMinutes < openMinutes || startMinutes >= closeMinutes) return null;
  if ((startMinutes - openMinutes) % slotMinutes !== 0) return null;
  const candidate = addMinutes(startTime, slotMinutes) ?? PUBLIC_CLOSE_TIME;
  const endTime = candidate > PUBLIC_CLOSE_TIME ? PUBLIC_CLOSE_TIME : candidate;
  if (endTime > PUBLIC_CLOSE_TIME) return null;
  return { startTime, endTime };
}

function isDuplicateKey(error: unknown): boolean {
  return (
    typeof error === 'object' &&
    error !== null &&
    'code' in error &&
    (error as { code?: unknown }).code === 11000
  );
}

async function expireIfStale(bookingId: string): Promise<void> {
  await OnlineBookingModel.updateOne(
    {
      _id: bookingId,
      status: 'awaiting_payment',
      holdExpiresAt: { $lte: new Date() },
    },
    { $set: { status: 'expired' } },
  );
}

publicRouter.get('/schedule/:publicId', publicRateLimit, async (request, response) => {
  const rawDate = request.query.date;
  if (
    rawDate !== undefined &&
    (typeof rawDate !== 'string' || !isValidDate(rawDate))
  ) {
    throw new ApiError(400, 'VALIDATION_ERROR', 'Use a valid YYYY-MM-DD date', [
      { field: 'date', message: 'Use a valid YYYY-MM-DD date' },
    ]);
  }

  const owner = await OwnerModel.findOne({ publicId: request.params.publicId });
  if (!owner) {
    throw new ApiError(404, 'OWNER_NOT_FOUND', 'Schedule link is not valid');
  }

  const settings = await SettingsModel.findById(owner._id);
  const now = myanmarNow();
  const date = rawDate ?? now.date;
  const slotMinutes = settings && settings.slotMinutes > 0 ? settings.slotMinutes : 60;

  await autoCompleteExpiredBookings(new Date(), owner._id);
  await autoArchiveStaleOnlineBookings(owner._id);

  const bookings = await BookingModel.find({
    ownerId: owner._id,
    date,
    status: { $in: ['booked', 'completed'] },
  })
    .select('startTime endTime')
    .lean<Array<{ startTime: string; endTime: string }>>();

  // Unpaid (unexpired) and payment-submitted requests hold their slot.
  const holds = await OnlineBookingModel.find({
    ownerId: owner._id,
    date,
    status: { $in: ACTIVE_ONLINE_BOOKING_STATUSES },
  })
    .select('startTime endTime')
    .lean<Array<{ startTime: string; endTime: string }>>();

  const overlaps = (
    window: { startTime: string; endTime: string },
    startTime: string,
    endTime: string,
  ) => window.startTime < endTime && window.endTime > startTime;
  const slots: PublicSlot[] = [];
  let start = PUBLIC_OPEN_TIME;

  while (start < PUBLIC_CLOSE_TIME) {
    const candidate = addMinutes(start, slotMinutes) ?? PUBLIC_CLOSE_TIME;
    const end = candidate > PUBLIC_CLOSE_TIME ? PUBLIC_CLOSE_TIME : candidate;
    const booked = bookings.some((booking) => overlaps(booking, start, end));
    const held = !booked && holds.some((hold) => overlaps(hold, start, end));
    const busy = booked || held;
    const past = date < now.date || (date === now.date && end <= now.time);

    slots.push({
      startTime: start,
      endTime: end,
      available: !busy && !past,
      past,
      // Only reveal that the slot is awaiting payment/review; never who holds
      // it or any QR/payment details.
      pending: held && !past,
    });

    if (end >= PUBLIC_CLOSE_TIME) break;
    start = end;
  }

  response.json({
    fieldName: owner.fieldName,
    date,
    today: now.date,
    nowTime: now.time,
    days: Array.from({ length: PUBLIC_DAYS }, (_, index) =>
      addDays(now.date, index),
    ),
    timezone: 'Asia/Yangon',
    slotMinutes,
    openTime: PUBLIC_OPEN_TIME,
    closeTime: PUBLIC_CLOSE_TIME,
    ownerPhone: settings?.ownerPhone?.trim() || null,
    onlineBooking: publicOnlineBookingConfig(settings, ownerAccess(owner) === 'active'),
    slots,
  });
});

/** Customer creates a 10-minute hold for a public slot. */
publicRouter.post(
  '/schedule/:publicId/online-bookings',
  publicRateLimit,
  async (request, response) => {
    const body = parse(createOnlineBookingSchema, request.body);
    const owner = await OwnerModel.findOne({ publicId: request.params.publicId });
    if (!owner) {
      throw new ApiError(404, 'OWNER_NOT_FOUND', 'Schedule link is not valid');
    }
    if (ownerAccess(owner) !== 'active') {
      throw new ApiError(
        403,
        'ONLINE_BOOKING_DISABLED',
        'Online booking is not enabled for this field',
      );
    }
    const settings = await getOrCreateSettings(owner._id);
    if (!settings.onlineBookingEnabled) {
      throw new ApiError(
        403,
        'ONLINE_BOOKING_DISABLED',
        'Online booking is not enabled for this field',
      );
    }

    const slotMinutes = settings.slotMinutes > 0 ? settings.slotMinutes : 60;
    const slot = resolvePublicSlot(body.startTime, slotMinutes);
    if (!slot) {
      throw new ApiError(400, 'VALIDATION_ERROR', 'Invalid booking time', [
        { field: 'startTime', message: 'Choose an available schedule slot' },
      ]);
    }

    const nowInstant = new Date();
    const now = myanmarNow(nowInstant);
    const lastDate = addDays(now.date, PUBLIC_DAYS - 1);
    if (body.date < now.date || body.date > lastDate) {
      throw new ApiError(
        409,
        'DATE_NOT_BOOKABLE',
        'Only the next 8 days can be booked online',
      );
    }
    if (body.date === now.date && body.startTime <= now.time) {
      throw new ApiError(409, 'SLOT_PAST', 'This time slot has already passed');
    }

    const price = effectiveOnlineBookingPrice(settings);
    const holdExpiresAt = new Date(
      nowInstant.getTime() + PAYMENT_HOLD_MINUTES * 60 * 1000,
    );

    const created = await withSlotLock(owner._id, body.date, async () => {
      await autoCompleteExpiredBookings(nowInstant, owner._id);
      await autoArchiveStaleOnlineBookings(owner._id, nowInstant);

      const [bookingConflict, holdConflict] = await Promise.all([
        findConflictingBooking(owner._id, {
          date: body.date,
          startTime: slot.startTime,
          endTime: slot.endTime,
        }),
        findConflictingOnlineHold(owner._id, {
          date: body.date,
          startTime: slot.startTime,
          endTime: slot.endTime,
        }),
      ]);
      if (bookingConflict || holdConflict) {
        throw new ApiError(409, 'SLOT_TAKEN', 'This time slot is already booked or held', {
          startTime: slot.startTime,
          endTime: slot.endTime,
        });
      }

      try {
        return await OnlineBookingModel.create({
          _id: randomUUID(),
          ownerId: owner._id,
          teamName: body.teamName,
          phone: body.phone,
          date: body.date,
          startTime: slot.startTime,
          durationMinutes: slotMinutes,
          endTime: slot.endTime,
          price,
          status: 'awaiting_payment',
          holdExpiresAt,
          payment: null,
          reviewNote: null,
          reviewedAt: null,
          bookingId: null,
          cancelledAt: null,
          cancelledBy: null,
        });
      } catch (error) {
        if (isDuplicateKey(error)) {
          throw new ApiError(409, 'SLOT_TAKEN', 'This time slot is already booked or held');
        }
        throw error;
      }
    });

    response.status(201).json({
      onlineBooking: publicOnlineBooking(created.toObject()),
      holdMinutes: PAYMENT_HOLD_MINUTES,
      payment: publicPaymentDetails(settings),
      noRefundNotice: NO_REFUND_NOTICE,
    });
  },
);

/** Customer submits transfer details; the request enters owner review. */
publicRouter.post(
  '/online-bookings/:id/payment',
  publicRateLimit,
  async (request, response) => {
    const body = parse(paymentSchema, request.body);
    const booking = await OnlineBookingModel.findById(request.params.id);
    if (!booking) {
      throw new ApiError(404, 'ONLINE_BOOKING_NOT_FOUND', 'Booking request not found');
    }

    await expireIfStale(booking._id);
    const fresh = await OnlineBookingModel.findById(booking._id);
    if (!fresh) {
      throw new ApiError(404, 'ONLINE_BOOKING_NOT_FOUND', 'Booking request not found');
    }

    const owner = await OwnerModel.findById(fresh.ownerId);
    if (!owner || ownerAccess(owner) !== 'active') {
      throw new ApiError(
        403,
        'ONLINE_BOOKING_DISABLED',
        'Online booking is not enabled for this field',
      );
    }

    if (fresh.status === 'awaiting_payment' && fresh.holdExpiresAt.getTime() <= Date.now()) {
      fresh.status = 'expired';
      await fresh.save();
      throw new ApiError(
        409,
        'HOLD_EXPIRED',
        'The payment hold has expired. Please choose a slot again.',
      );
    }
    if (fresh.status === 'pending_review' || fresh.status === 'confirmed') {
      throw new ApiError(
        409,
        'PAYMENT_ALREADY_SUBMITTED',
        'Payment details were already submitted for this request',
      );
    }
    if (fresh.status !== 'awaiting_payment') {
      throw new ApiError(
        409,
        'ONLINE_BOOKING_NOT_PAYABLE',
        'This booking request can no longer be paid',
      );
    }

    const slipImage = await storeImage(body.slipImage, {
      kind: 'slip',
      ownerId: fresh.ownerId,
    });
    fresh.payment = {
      senderName: body.senderName,
      senderPhone: body.senderPhone,
      transactionRef: body.transactionRef,
      slipImage,
      submittedAt: new Date(),
    };
    fresh.status = 'pending_review';
    await fresh.save();

    void sendPushToOwner(
      fresh.ownerId,
      onlineBookingPendingPush({
        id: fresh._id,
        teamName: fresh.teamName,
        date: fresh.date,
        startTime: fresh.startTime,
        endTime: fresh.endTime,
        price: fresh.price,
      }),
    );

    response.json({ onlineBooking: publicOnlineBooking(fresh.toObject()) });
  },
);

/** Customer polls the request status / ticket after payment. */
publicRouter.get('/online-bookings/:id', publicRateLimit, async (request, response) => {
  await expireIfStale(request.params.id);
  const booking = await OnlineBookingModel.findById(request.params.id).lean();
  if (!booking) {
    throw new ApiError(404, 'ONLINE_BOOKING_NOT_FOUND', 'Booking request not found');
  }

  // Only the holder of an unpaid request gets the QR/payment details back so
  // the page can restore after a reload. Other visitors never receive them.
  let payment: ReturnType<typeof publicPaymentDetails> | undefined;
  if (booking.status === 'awaiting_payment') {
    const owner = await OwnerModel.findById(booking.ownerId);
    const settings = owner ? await SettingsModel.findById(owner._id) : null;
    if (
      owner &&
      ownerAccess(owner) === 'active' &&
      settings?.onlineBookingEnabled
    ) {
      payment = publicPaymentDetails(settings);
    }
  }

  response.json({
    onlineBooking: publicOnlineBooking(booking),
    ...(payment ? { payment } : {}),
  });
});

/** Customer cancels their request/booking; paid cancellations are not refunded. */
publicRouter.post(
  '/online-bookings/:id/cancel',
  publicRateLimit,
  async (request, response) => {
    const booking = await OnlineBookingModel.findById(request.params.id);
    if (!booking) {
      throw new ApiError(404, 'ONLINE_BOOKING_NOT_FOUND', 'Booking request not found');
    }

    if (booking.status === 'cancelled') {
      response.json({ onlineBooking: publicOnlineBooking(booking.toObject()) });
      return;
    }
    if (booking.status === 'rejected' || booking.status === 'expired') {
      throw new ApiError(
        409,
        'ONLINE_BOOKING_NOT_CANCELLABLE',
        'This booking request can no longer be cancelled',
      );
    }

    const now = new Date();
    const previousStatus = booking.status;

    // Claim the request atomically so two concurrent cancels cannot create
    // duplicate retained-payment booking records.
    const claimed = await OnlineBookingModel.findOneAndUpdate(
      { _id: booking._id, status: previousStatus },
      {
        $set: {
          status: 'cancelled',
          cancelledAt: now,
          cancelledBy: 'client',
        },
      },
      { returnDocument: 'after' },
    );
    if (!claimed) {
      const latest = await OnlineBookingModel.findById(booking._id);
      if (!latest) {
        throw new ApiError(404, 'ONLINE_BOOKING_NOT_FOUND', 'Booking request not found');
      }
      response.json({ onlineBooking: publicOnlineBooking(latest.toObject()) });
      return;
    }

    if (previousStatus === 'confirmed' && claimed.bookingId) {
      const linked = await BookingModel.findOne({
        _id: claimed.bookingId,
        ownerId: claimed.ownerId,
      });
      if (linked && linked.status !== 'cancelled') {
        linked.status = 'cancelled';
        linked.cancelledAt = now;
        linked.completedAt = null;
        linked.cancelledBy = 'client';
        await linked.save();
      }
    } else if (claimed.payment && !claimed.bookingId) {
      // Paid, but cancelled before the owner approved it. Keep a cancelled
      // booking record so the retained prepayment still counts as income.
      const retainedId = randomUUID();
      await BookingModel.create({
        _id: retainedId,
        ownerId: claimed.ownerId,
        teamName: claimed.teamName,
        phone: claimed.phone,
        date: claimed.date,
        startTime: claimed.startTime,
        durationMinutes: claimed.durationMinutes,
        endTime: claimed.endTime,
        price: claimed.price,
        deposit: null,
        depositRefunded: null,
        status: 'cancelled',
        completedAt: null,
        cancelledAt: now,
        note: 'Online booking cancelled before owner approval',
        source: 'online',
        paymentStatus: 'paid',
        paidAmount: claimed.price,
        cancelledBy: 'client',
        onlineBookingId: claimed._id,
      });
      claimed.bookingId = retainedId;
      await claimed.save();
    }

    void sendPushToOwner(
      claimed.ownerId,
      onlineBookingCancelledPush({
        id: claimed._id,
        teamName: claimed.teamName,
        date: claimed.date,
        startTime: claimed.startTime,
        endTime: claimed.endTime,
      }),
    );

    response.json({ onlineBooking: publicOnlineBooking(claimed.toObject()) });
  },
);
