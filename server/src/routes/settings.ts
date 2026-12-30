import { Router } from 'express';
import { z } from 'zod';
import { requireActiveSubscription, requireAuth } from '../middleware/auth';
import {
  SUPPORTED_LANGUAGES,
  SettingsModel,
  getOrCreateSettings,
  publicSettings,
} from '../models/settings';
import { storeImage } from '../services/imageStorage';
import { parse } from '../utils/validation';
import { isValidMyanmarPhone } from '../utils/phone';

const dataImagePattern =
  /^data:image\/(?:png|jpe?g|webp);base64,[A-Za-z0-9+/=\s]+$/;

function isValidPaymentImage(value: string): boolean {
  if (value.length > 600_000) return false;
  if (/^https?:\/\//i.test(value)) return value.length <= 500;
  return dataImagePattern.test(value);
}

const patchSchema = z
  .object({
    currency: z.string().trim().length(3).optional(),
    slotMinutes: z
      .number()
      .int()
      .positive()
      .max(24 * 60)
      .optional(),
    defaultPrice: z.number().int().min(0).nullable().optional(),
    language: z.enum(SUPPORTED_LANGUAGES).optional(),
    ownerPhone: z
      .string()
      .trim()
      .max(30)
      .refine(
        (value) => value === '' || isValidMyanmarPhone(value),
        { message: 'Use a valid Myanmar phone number (e.g. 09xxxxxxxxx)' },
      )
      .nullable()
      .optional(),
    onlineBookingEnabled: z.boolean().optional(),
    onlineBookingPrice: z.number().int().min(0).max(100_000_000).nullable().optional(),
    paymentAccountName: z.string().trim().max(100).nullable().optional(),
    paymentAccountPhone: z
      .string()
      .trim()
      .max(30)
      .refine(
        (value) =>
          value === '' || value === null || isValidMyanmarPhone(value),
        { message: 'Use a valid Myanmar phone number (e.g. 09xxxxxxxxx)' },
      )
      .nullable()
      .optional(),
    paymentQrImage: z
      .string()
      .trim()
      .max(600_000)
      .refine((value) => value === '' || isValidPaymentImage(value), {
        message: 'Use a PNG/JPEG/WebP image up to 450 KB or an https URL',
      })
      .nullable()
      .optional(),
    paymentInstructions: z.string().trim().max(500).nullable().optional(),
  })
  .strict()
  .refine((body) => Object.keys(body).length > 0, {
    message: 'At least one setting is required',
  });

export const settingsRouter = Router();

settingsRouter.use(requireAuth);

settingsRouter.get('/', async (request, response) => {
  const settings = await getOrCreateSettings(request.auth!.sub);
  response.json(publicSettings(settings));
});

settingsRouter.patch('/', requireActiveSubscription, async (request, response) => {
  const body = parse(patchSchema, request.body);
  const ownerId = request.auth!.sub;
  await getOrCreateSettings(ownerId);

  const updates: Record<string, unknown> = { ...body };
  if (typeof body.paymentQrImage === 'string') {
    // Photo data URLs are compressed locally; move them to R2 so MongoDB only
    // stores a short https URL. Empty string clears the QR image.
    updates.paymentQrImage = await storeImage(body.paymentQrImage, {
      kind: 'qr',
      ownerId,
    });
  }
  for (const key of [
    'paymentAccountName',
    'paymentAccountPhone',
    'paymentInstructions',
  ] as const) {
    if (typeof body[key] === 'string' && body[key].trim().length === 0) {
      updates[key] = null;
    }
  }

  const updated = await SettingsModel.findByIdAndUpdate(
    ownerId,
    { $set: updates },
    { returnDocument: 'after', runValidators: true },
  );
  response.json(publicSettings(updated!.toObject()));
});
