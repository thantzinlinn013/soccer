import { Router } from 'express';
import rateLimit from 'express-rate-limit';
import { ApiError } from '../errors';
import { BookingModel } from '../models/booking';
import { OwnerModel } from '../models/owner';
import { getPlatformSettings, publicPlatformInfo } from '../models/platformSettings';
import { SettingsModel } from '../models/settings';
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

/** Subscription pricing + manual payment instructions (no secrets). */
publicRouter.get('/platform', publicRateLimit, async (_request, response) => {
  const settings = await getPlatformSettings();
  response.json(publicPlatformInfo(settings));
});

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

  const bookings = await BookingModel.find({
    ownerId: owner._id,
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
    fieldName: owner.fieldName,
    date,
    today: now.date,
    nowTime: now.time,
    days: Array.from({ length: PUBLIC_DAYS }, (_, index) =>
      addDays(now.date, index),
    ),
    timezone: 'Asia/Yangon',
    slotMinutes,
    openTime: OPEN_TIME,
    closeTime: CLOSE_TIME,
    ownerPhone: settings?.ownerPhone?.trim() || null,
    slots,
  });
});
