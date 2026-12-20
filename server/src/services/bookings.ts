import { BookingModel, type Booking, type BookingStatus } from '../models/booking';
import { myanmarNow } from '../utils/time';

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
