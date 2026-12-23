import { BookingModel, type Booking, type BookingStatus } from '../models/booking';
import { MYANMAR_OFFSET_MS, myanmarNow } from '../utils/time';

/** Marks past `booked` matches as completed (Myanmar wall clock). */
export async function autoCompleteExpiredBookings(
  now = new Date(),
  ownerId?: string,
): Promise<number> {
  const { date, time } = myanmarNow(now);

  const filter: Record<string, unknown> = {
    status: 'booked',
    date: { $lte: date },
  };
  if (ownerId) filter.ownerId = ownerId;

  const candidates = await BookingModel.find(filter).select('_id date endTime');

  const expiredIds = candidates
    .filter((booking) => booking.date < date || (booking.date === date && booking.endTime <= time))
    .map((booking) => booking._id);

  if (expiredIds.length === 0) return 0;

  const result = await BookingModel.updateMany(
    { _id: { $in: expiredIds }, status: 'booked' },
    {
      $set: {
        status: 'completed',
        completedAt: now,
        cancelledAt: null,
        depositRefunded: null,
      },
    },
  );

  return result.modifiedCount;
}

/**
 * A match cancelled before its scheduled start time was only a slot release.
 * It is excluded from the day's cancelled count/list (and the slot remains
 * free to rebook), but the cancelled record itself is never deleted. A late
 * cancellation (at/after the start time) stays in the cancelled list/count.
 */
export function isReleasedCancellation(
  booking: Pick<Booking, 'status' | 'date' | 'startTime' | 'cancelledAt'>,
  now = new Date(),
): boolean {
  if (booking.status !== 'cancelled') return false;
  let cancelledAt = booking.cancelledAt ?? now;
  // Local app timestamps may be queued offline as Myanmar wall-clock fields
  // marked UTC (up to +6:30 ahead of the real instant); normalize those.
  if (cancelledAt.getTime() > now.getTime() + 5 * 60 * 1000) {
    cancelledAt = new Date(cancelledAt.getTime() - MYANMAR_OFFSET_MS);
  }
  const cancelled = myanmarNow(cancelledAt);
  return (
    cancelled.date < booking.date ||
    (cancelled.date === booking.date && cancelled.time < booking.startTime)
  );
}

export interface Slot {
  date: string;
  startTime: string;
  endTime: string;
}

/**
 * Finds a live booking that shares any minute with the requested slot.
 * `HH:mm` strings compare correctly because they are zero-padded.
 */
export async function findConflictingBooking(
  ownerId: string,
  slot: Slot,
  excludeId?: string,
): Promise<Booking | null> {
  const live: BookingStatus[] = ['booked', 'completed'];
  const filter: Record<string, unknown> = {
    ownerId,
    date: slot.date,
    status: { $in: live },
  };
  if (excludeId) filter._id = { $ne: excludeId };

  const candidates = await BookingModel.find(filter).lean<Booking[]>();
  return (
    candidates.find(
      (booking) => booking.startTime < slot.endTime && booking.endTime > slot.startTime,
    ) ?? null
  );
}
