import { Router } from 'express';
import rateLimit from 'express-rate-limit';
import { ApiError } from '../errors';
import { BookingModel } from '../models/booking';
import { SETTINGS_ID, SettingsModel } from '../models/settings';
import { autoCompleteExpiredBookings } from '../services/bookings';
import { addDays, addMinutes, isValidDate, myanmarNow } from '../utils/time';

/** Opening window for the public schedule (Myanmar wall clock). */
const OPEN_TIME = '06:00';
const CLOSE_TIME = '23:00';
const PUBLIC_DAYS = 8;

export interface PublicSlot {
  startTime: string;
  endTime: string;
  available: boolean;
  past: boolean;
}

/**
 * Read-only endpoints for customers. No PIN/token is required and only
 * free/busy information plus the owner's contact number is exposed.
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

publicRouter.get('/schedule', publicRateLimit, async (request, response) => {
  const rawDate = request.query.date;
  if (
    rawDate !== undefined &&
    (typeof rawDate !== 'string' || !isValidDate(rawDate))
  ) {
    throw new ApiError(400, 'VALIDATION_ERROR', 'Use a valid YYYY-MM-DD date', [
      { field: 'date', message: 'Use a valid YYYY-MM-DD date' },
    ]);
  }

  const settings = await SettingsModel.findById(SETTINGS_ID);
  if (!settings) {
    throw new ApiError(409, 'SETUP_REQUIRED', 'Server has not been set up yet');
  }

  await autoCompleteExpiredBookings();

  const now = myanmarNow();
  const date = rawDate ?? now.date;
  const slotMinutes = settings.slotMinutes > 0 ? settings.slotMinutes : 60;

  const bookings = await BookingModel.find({
    date,
    status: { $in: ['booked', 'completed'] },
  })
    .select('startTime endTime')
    .lean<Array<{ startTime: string; endTime: string }>>();

  const slots: PublicSlot[] = [];
  let start = OPEN_TIME;

  while (start < CLOSE_TIME) {
    const candidate = addMinutes(start, slotMinutes) ?? CLOSE_TIME;
    const end = candidate > CLOSE_TIME ? CLOSE_TIME : candidate;
    const busy = bookings.some(
      (booking) => booking.startTime < end && booking.endTime > start,
    );
    const past = date < now.date || (date === now.date && end <= now.time);

    slots.push({
      startTime: start,
      endTime: end,
      available: !busy && !past,
      past,
    });

    if (end >= CLOSE_TIME) break;
    start = end;
  }

  response.json({
    date,
    today: now.date,
    days: Array.from({ length: PUBLIC_DAYS }, (_, index) =>
      addDays(now.date, index),
    ),
    timezone: 'Asia/Yangon',
    slotMinutes,
    openTime: OPEN_TIME,
    closeTime: CLOSE_TIME,
    ownerPhone: settings.ownerPhone?.trim() || null,
    slots,
  });
});
