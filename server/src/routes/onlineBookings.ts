import { randomUUID } from 'node:crypto';
import { Router } from 'express';
import { z } from 'zod';
import { ApiError } from '../errors';
import { requireActiveSubscription, requireAuth } from '../middleware/auth';
import { BookingModel, type Booking } from '../models/booking';
import {
  DELETABLE_ONLINE_BOOKING_STATUSES,
  ONLINE_BOOKING_STATUSES,
  OnlineBookingModel,
  type OnlineBooking,
} from '../models/onlineBooking';
import { autoCompleteExpiredBookings, findConflictingBooking } from '../services/bookings';
import { withSlotLock } from '../services/slotLock';
import {
  autoArchiveStaleOnlineBookings,
  findConflictingOnlineHold,
  onlineBookingIsPast,
  ownerOnlineBooking,
  recentAutoDeletedOnlineBookings,
} from '../services/onlineBookings';
import { isValidDate } from '../utils/time';
import { parse } from '../utils/validation';

const listSchema = z
  .object({
    status: z.enum(ONLINE_BOOKING_STATUSES).optional(),
    date: z.string().refine(isValidDate, 'Use a valid YYYY-MM-DD date').optional(),
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(200).default(50),
  })
  .strict();

const reviewSchema = z
  .object({ reviewNote: z.string().trim().max(500).nullable().optional() })
  .strict();

function isDuplicateKey(error: unknown): boolean {
  return (
    typeof error === 'object' &&
    error !== null &&
    'code' in error &&
    (error as { code?: unknown }).code === 11000
  );
}

export const onlineBookingsRouter = Router();

onlineBookingsRouter.use(requireAuth);

/** Owner lists online booking requests/payments; read-only when expired. */
onlineBookingsRouter.get('/', async (request, response) => {
  const ownerId = request.auth!.sub;
  const query = parse(listSchema, request.query);
  await autoArchiveStaleOnlineBookings(ownerId, new Date());

  const filter: Record<string, unknown> = { ownerId, deletedAt: null };
  if (query.status) filter.status = query.status;
  if (query.date) filter.date = query.date;

  const [items, total] = await Promise.all([
    OnlineBookingModel.find(filter)
      .sort({ createdAt: -1 })
      .skip((query.page - 1) * query.limit)
      .limit(query.limit)
      .lean<OnlineBooking[]>(),
    OnlineBookingModel.countDocuments(filter),
  ]);

  response.json({
    items: items.map(ownerOnlineBooking),
    total,
    page: query.page,
    limit: query.limit,
  });
});

/** Recently auto-deleted requests for in-app notices inside the requests screen. */
onlineBookingsRouter.get('/notices', async (request, response) => {
  const ownerId = request.auth!.sub;
  const now = new Date();
  await autoArchiveStaleOnlineBookings(ownerId, now);
  const items = await recentAutoDeletedOnlineBookings(ownerId, now);
  response.json({ items: items.map(ownerOnlineBooking) });
});

/** Owner removes a finished request from the online booking list only. */
onlineBookingsRouter.delete(
  '/:id',
  requireActiveSubscription,
  async (request, response) => {
    const ownerId = request.auth!.sub;
    const now = new Date();
    await autoArchiveStaleOnlineBookings(ownerId, now);

    const online = await OnlineBookingModel.findOne({
      _id: request.params.id,
      ownerId,
      deletedAt: null,
    });
    if (!online) {
      throw new ApiError(404, 'ONLINE_BOOKING_NOT_FOUND', 'Booking request not found');
    }
    if (!DELETABLE_ONLINE_BOOKING_STATUSES.includes(online.status)) {
      throw new ApiError(
        409,
        'ONLINE_BOOKING_NOT_DELETABLE',
        'Awaiting or pending requests cannot be deleted from the list',
      );
    }

    const archived = await OnlineBookingModel.findOneAndUpdate(
      {
        _id: online._id,
        ownerId,
        deletedAt: null,
        status: { $in: DELETABLE_ONLINE_BOOKING_STATUSES },
      },
      {
        $set: {
          deletedAt: now,
          deletedBy: 'owner',
          deleteReason: 'manual',
        },
      },
      { returnDocument: 'after' },
    );
    if (!archived) {
      throw new ApiError(404, 'ONLINE_BOOKING_NOT_FOUND', 'Booking request not found');
    }

    // Only the OnlineBooking is archived. The linked Booking ledger/report
    // record (and public ticket) is deliberately left untouched.
    response.json({ onlineBooking: ownerOnlineBooking(archived.toObject()) });
  },
);

/** Owner approves a submitted payment and creates the real booking. */
onlineBookingsRouter.post(
  '/:id/approve',
  requireActiveSubscription,
  async (request, response) => {
    const ownerId = request.auth!.sub;
    const body = parse(reviewSchema, request.body ?? {});
    await autoArchiveStaleOnlineBookings(ownerId, new Date());

    const online = await OnlineBookingModel.findOne({
      _id: request.params.id,
      ownerId,
      deletedAt: null,
    });
    if (!online) {
      throw new ApiError(404, 'ONLINE_BOOKING_NOT_FOUND', 'Booking request not found');
    }
    if (online.status === 'awaiting_payment') {
      throw new ApiError(
        409,
        'PAYMENT_NOT_SUBMITTED',
        'The customer has not submitted payment details yet',
      );
    }
    if (online.status !== 'pending_review') {
      throw new ApiError(
        409,
        'ONLINE_BOOKING_NOT_PENDING',
        'Only a request awaiting review can be approved',
      );
    }

    const now = new Date();
    if (onlineBookingIsPast(online, now)) {
      throw new ApiError(409, 'SLOT_PAST', 'This match time has already passed');
    }

    const { claimed, booking } = await withSlotLock(ownerId, online.date, async () => {
      await autoCompleteExpiredBookings(now, ownerId);
      const [bookingConflict, holdConflict] = await Promise.all([
        findConflictingBooking(ownerId, {
          date: online.date,
          startTime: online.startTime,
          endTime: online.endTime,
        }),
        findConflictingOnlineHold(
          ownerId,
          {
            date: online.date,
            startTime: online.startTime,
            endTime: online.endTime,
          },
          online._id,
        ),
      ]);
      if (bookingConflict || holdConflict) {
        throw new ApiError(409, 'SLOT_TAKEN', 'This time slot is already booked or held', {
          startTime: online.startTime,
          endTime: online.endTime,
        });
      }

      const bookingId = randomUUID();
      // Claim the request first so two concurrent approvals cannot both create a booking.
      const claimed = await OnlineBookingModel.findOneAndUpdate(
        { _id: online._id, ownerId, status: 'pending_review' },
        {
          $set: {
            status: 'confirmed',
            bookingId,
            reviewedAt: now,
            reviewNote: body.reviewNote?.trim() || null,
          },
        },
        { returnDocument: 'after' },
      );
      if (!claimed) {
        throw new ApiError(
          409,
          'ONLINE_BOOKING_NOT_PENDING',
          'Only a request awaiting review can be approved',
        );
      }

      let booking: Booking;
      try {
        booking = await BookingModel.create({
          _id: bookingId,
          ownerId,
          teamName: online.teamName,
          phone: online.phone,
          date: online.date,
          startTime: online.startTime,
          durationMinutes: online.durationMinutes,
          endTime: online.endTime,
          price: online.price,
          deposit: null,
          depositRefunded: null,
          status: 'booked',
          completedAt: null,
          cancelledAt: null,
          note: 'Online booking',
          source: 'online',
          paymentStatus: 'paid',
          paidAmount: online.price,
          cancelledBy: null,
          onlineBookingId: online._id,
        });
      } catch (error) {
        await OnlineBookingModel.updateOne(
          { _id: online._id, ownerId, status: 'confirmed' },
          {
            $set: {
              status: 'pending_review',
              bookingId: null,
              reviewedAt: null,
            },
          },
        );
        if (isDuplicateKey(error)) {
          throw new ApiError(409, 'SLOT_TAKEN', 'This time slot is already booked or held');
        }
        throw error;
      }

      return { claimed, booking };
    });

    response.json({
      onlineBooking: ownerOnlineBooking(claimed.toObject()),
      booking,
    });
  },
);

/** Owner rejects an unpaid/unverified request and releases the slot. */
onlineBookingsRouter.post(
  '/:id/reject',
  requireActiveSubscription,
  async (request, response) => {
    const ownerId = request.auth!.sub;
    const body = parse(reviewSchema, request.body ?? {});
    await autoArchiveStaleOnlineBookings(ownerId, new Date());

    const online = await OnlineBookingModel.findOne({
      _id: request.params.id,
      ownerId,
      deletedAt: null,
    });
    if (!online) {
      throw new ApiError(404, 'ONLINE_BOOKING_NOT_FOUND', 'Booking request not found');
    }
    if (online.status !== 'pending_review' && online.status !== 'awaiting_payment') {
      throw new ApiError(
        409,
        'ONLINE_BOOKING_NOT_PENDING',
        'Only an active request can be rejected',
      );
    }

    online.status = 'rejected';
    online.reviewNote = body.reviewNote?.trim() || null;
    online.reviewedAt = new Date();
    await online.save();
    response.json({ onlineBooking: ownerOnlineBooking(online.toObject()) });
  },
);
