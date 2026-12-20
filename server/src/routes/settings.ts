import { Router } from 'express';
import { z } from 'zod';
import { ApiError } from '../errors';
import { requireAuth } from '../middleware/auth';
import {
  SETTINGS_ID,
  SUPPORTED_LANGUAGES,
  SettingsModel,
  publicSettings,
} from '../models/settings';
import { parse } from '../utils/validation';

const phonePattern = /^[0-9+\-\s()]{6,30}$/;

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
      .refine((value) => value === '' || phonePattern.test(value), {
        message: 'Use a valid phone number',
      })
      .nullable()
      .optional(),
  })
  .strict()
  .refine((body) => Object.keys(body).length > 0, {
    message: 'At least one setting is required',
  });

export const settingsRouter = Router();

settingsRouter.use(requireAuth);

settingsRouter.get('/', async (_request, response) => {
  const settings = await SettingsModel.findById(SETTINGS_ID);
  if (!settings) {
    throw new ApiError(409, 'SETUP_REQUIRED', 'Server has not been set up yet');
  }
  response.json(publicSettings(settings));
});

settingsRouter.patch('/', async (request, response) => {
  const body = parse(patchSchema, request.body);

  const settings = await SettingsModel.findByIdAndUpdate(
    SETTINGS_ID,
    { $set: body },
    { returnDocument: 'after', runValidators: true },
  );
  if (!settings) {
    throw new ApiError(409, 'SETUP_REQUIRED', 'Server has not been set up yet');
  }

  response.json(publicSettings(settings));
});
