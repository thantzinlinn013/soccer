import { randomUUID } from 'node:crypto';
import { Router } from 'express';
import { z } from 'zod';
import { ApiError, notFound } from '../errors';
import { requireActiveSubscription, requireAuth } from '../middleware/auth';
import { BOOKING_STATUSES, BookingModel, type Booking } from '../models/booking';
import { OnlineBookingModel } from '../models/onlineBooking';
import { autoCompleteExpiredBookings, findConflictingBooking } from '../services/bookings';
import { withSlotLock } from '../services/slotLock';
import {
  NO_REFUND_NOTICE,
  expireStaleOnlineHolds,
  findConflictingOnlineHold,
} from '../services/onlineBookings';
import { addMinutes, isValidDate, isValidTime } from '../utils/time';
import { parse } from '../utils/validation';
import { isValidMyanmarPhone } from '../utils/phone';

const dateSchema = z.string().refine(isValidDate, 'Use a valid YYYY-MM-DD date');
const timeSchema = z.string().refine(isValidTime, 'Use a valid HH:mm time');

const phoneSchema = z
  .string()
  .trim()
  .max(30)
  .refine(
    (value) => value === '' || isValidMyanmarPhone(value),
    'Use a valid Myanmar phone number (e.g. 09xxxxxxxxx)',
  )
  .nullable()
  .optional();

const createSchema = z
  .object({
    _id: z.string().uuid().optional(),
    teamName: z.string().trim().min(1).max(100),
    phone: phoneSchema,
    date: dateSchema,
    startTime: timeSchema,
    durationMinutes: z
      .number()
      .int()
      .positive()
      .max(24 * 60)
      .optional(),
    price: z.number().int().min(0),
    deposit: z.number().int().min(0).nullable().optional(),
    note: z.string().trim().max(500).nullable().optional(),
  })
  .strict()
  .superRefine((body, context) => {
    if (body.deposit !== null && body.deposit !== undefined && body.deposit > body.price) {
      context.addIssue({
        code: z.ZodIssueCode.custom,
        path: ['deposit'],
        message: 'Deposit cannot exceed the price',
      });
    }
  });

const patchSchema = z
  .object({
    teamName: z.string().trim().min(1).max(100).optional(),
    phone: phoneSchema,
    date: dateSchema.optional(),
    startTime: timeSchema.optional(),
    durationMinutes: z
      .number()
      .int()
      .positive()
      .max(24 * 60)
      .optional(),
    price: z.number().int().min(0).optional(),
    deposit: z.number().int().min(0).nullable().optional(),
    note: z.string().trim().max(500).nullable().optional(),
  })
  .strict()
  .refine((body) => Object.keys(body).length > 0, {
    message: 'At least one field is required',
  });

const listSchema = z
  .object({
    date: dateSchema.optional(),
    from: dateSchema.optional(),
    to: dateSchema.optional(),
    status: z.enum(BOOKING_STATUSES).optional(),
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(200).default(50),
  })
  .strict();

const completeSchema = z.object({ completedAt: z.string().datetime().optional() }).strict();

const cancelSchema = z.object({ depositRefunded: z.boolean().optional() }).strict();

function nullIfBlank(value: string | null | undefined): string | null {
  if (value === undefined || value === null) return null;
  const trimmed = value.trim();
  return trimmed.length === 0 ? null : trimmed;
}

function endTimeFor(startTime: string, durationMinutes: number): string {
  const endTime = addMinutes(startTime, durationMinutes);
  if (!endTime) {
    throw new ApiError(400, 'VALIDATION_ERROR', 'Invalid booking time', [
      {
        field: 'durationMinutes',
        message: 'Booking must end on the same day',
      },
    ]);
  }
  return endTime;
}

async function assertSlotFree(
  ownerId: string,
  slot: { date: string; startTime: string; endTime: string },
  excludeId?: string,
  excludeOnlineBookingId?: string | null,
): Promise<void> {
  await expireStaleOnlineHolds(ownerId, new Date());
  const [conflict, holdConflict] = await Promise.all([
    findConflictingBooking(ownerId, slot, excludeId),
    findConflictingOnlineHold(ownerId, slot, excludeOnlineBookingId ?? undefined),
  ]);
  if (conflict) {
    throw new ApiError(409, 'SLOT_TAKEN', 'This time slot is already booked', {
      id: conflict._id,
      startTime: conflict.startTime,
      endTime: conflict.endTime,
    });
  }
  if (holdConflict) {
    throw new ApiError(409, 'SLOT_TAKEN', 'This time slot is already booked or held', {
      startTime: holdConflict.startTime,
      endTime: holdConflict.endTime,
    });
  }
}

export const bookingsRouter = Router();

bookingsRouter.use(requireAuth);

bookingsRouter.get('/', async (request, response) => {
  const ownerId = request.auth!.sub;
  const query = parse(listSchema, request.query);
  await autoCompleteExpiredBookings(new Date(), ownerId);

  const filter: Record<string, unknown> = { ownerId };
  if (query.date) {
    filter.date = query.date;
  } else if (query.from || query.to) {
    filter.date = {
      ...(query.from ? { $gte: query.from } : {}),
      ...(query.to ? { $lte: query.to } : {}),
    };
  }
  if (query.status) filter.status = query.status;

  const [items, total] = await Promise.all([
    BookingModel.find(filter)
      .sort({ date: 1, startTime: 1 })
      .skip((query.page - 1) * query.limit)
      .limit(query.limit)
      .lean<Booking[]>(),
    BookingModel.countDocuments(filter),
  ]);

  response.json({ items, total, page: query.page, limit: query.limit });
});

bookingsRouter.post('/', requireActiveSubscription, async (request, response) => {
  const ownerId = request.auth!.sub;
  const body = parse(createSchema, request.body);
  const durationMinutes = body.durationMinutes ?? 60;
  const endTime = endTimeFor(body.startTime, durationMinutes);
  const deposit = body.deposit ?? null;

  const booking = await withSlotLock(ownerId, body.date, async () => {
    await assertSlotFree(ownerId, {
      date: body.date,
      startTime: body.startTime,
      endTime,
    });

    return BookingModel.create({
      _id: body._id ?? randomUUID(),
      ownerId,
      teamName: body.teamName,
      phone: nullIfBlank(body.phone),
      date: body.date,
      startTime: body.startTime,
      durationMinutes,
      endTime,
      price: body.price,
      deposit,
      depositRefunded: null,
      status: 'booked',
      completedAt: null,
      cancelledAt: null,
      note: nullIfBlank(body.note),
    });
  });

  response.status(201).json(booking);
});

bookingsRouter.get('/:id', async (request, response) => {
  const ownerId = request.auth!.sub;
  await autoCompleteExpiredBookings(new Date(), ownerId);
  const booking = await BookingModel.findOne({ _id: request.params.id, ownerId });
  if (!booking) throw notFound('Booking not found');
  response.json(booking);
});

bookingsRouter.patch('/:id', requireActiveSubscription, async (request, response) => {
  const ownerId = request.auth!.sub;
  const body = parse(patchSchema, request.body);
  const booking = await BookingModel.findOne({ _id: request.params.id, ownerId });
  if (!booking) throw notFound('Booking not found');

  if (body.teamName !== undefined) booking.teamName = body.teamName;
  if (body.phone !== undefined) booking.phone = nullIfBlank(body.phone);
  if (body.date !== undefined) booking.date = body.date;
  if (body.startTime !== undefined) booking.startTime = body.startTime;
  if (body.durationMinutes !== undefined) {
    booking.durationMinutes = body.durationMinutes;
  }
  if (body.price !== undefined) booking.price = body.price;
  if (body.deposit !== undefined) {
    booking.deposit = body.deposit;
    if (booking.deposit === null) booking.depositRefunded = null;
  }
  if (body.note !== undefined) booking.note = nullIfBlank(body.note);

  if (booking.deposit !== null && booking.deposit > booking.price) {
    throw new ApiError(400, 'VALIDATION_ERROR', 'Invalid booking', [
      {
        field: 'deposit',
        message: 'Deposit cannot exceed the price',
      },
    ]);
  }

  booking.endTime = endTimeFor(booking.startTime, booking.durationMinutes);

  const persist = async (): Promise<void> => {
    if (booking.status !== 'cancelled') {
      await assertSlotFree(
        ownerId,
        {
          date: booking.date,
          startTime: booking.startTime,
          endTime: booking.endTime,
        },
        booking._id,
        booking.onlineBookingId,
      );
    }

    await booking.save();
  };

  if (booking.status !== 'cancelled') {
    await withSlotLock(ownerId, booking.date, persist);
  } else {
    await persist();
  }

  if (booking.onlineBookingId) {
    await OnlineBookingModel.updateOne(
      { _id: booking.onlineBookingId, ownerId },
      {
        $set: {
          date: booking.date,
          startTime: booking.startTime,
          durationMinutes: booking.durationMinutes,
          endTime: booking.endTime,
        },
      },
    );
  }

  response.json(booking);
});

bookingsRouter.post('/:id/complete', requireActiveSubscription, async (request, response) => {
  const ownerId = request.auth!.sub;
  const body = parse(completeSchema, request.body ?? {});
  const booking = await BookingModel.findOne({ _id: request.params.id, ownerId });
  if (!booking) throw notFound('Booking not found');

  if (booking.status === 'cancelled') {
    throw new ApiError(409, 'CANCELLED_CANNOT_COMPLETE', 'A cancelled booking cannot be completed');
  }

  if (booking.status !== 'completed') {
    booking.status = 'completed';
    booking.completedAt = body.completedAt ? new Date(body.completedAt) : new Date();
    booking.cancelledAt = null;
    booking.depositRefunded = null;
    await booking.save();
  }

  response.json(booking);
});

bookingsRouter.post('/:id/cancel', requireActiveSubscription, async (request, response) => {
  const ownerId = request.auth!.sub;
  const body = parse(cancelSchema, request.body ?? {});
  const booking = await BookingModel.findOne({ _id: request.params.id, ownerId });
  if (!booking) throw notFound('Booking not found');

  if (booking.status !== 'cancelled') {
    booking.status = 'cancelled';
    booking.cancelledAt = new Date();
    booking.completedAt = null;
    booking.cancelledBy = 'owner';
    booking.depositRefunded = booking.deposit === null ? null : (body.depositRefunded ?? false);
    await booking.save();

    if (booking.onlineBookingId) {
      await OnlineBookingModel.updateOne(
        { _id: booking.onlineBookingId, ownerId },
        {
          $set: {
            status: 'cancelled',
            cancelledAt: booking.cancelledAt,
            cancelledBy: 'owner',
          },
        },
      );
    }
  }

  const payload = booking.toJSON() as Record<string, unknown>;
  if (booking.paymentStatus === 'paid' && booking.paidAmount > 0) {
    payload.noRefund = true;
    payload.noRefundNotice = NO_REFUND_NOTICE;
  }
  response.json(payload);
});
