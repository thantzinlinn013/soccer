import { randomBytes, randomUUID } from 'node:crypto';
import { Router } from 'express';
import { z } from 'zod';
import { ApiError } from '../errors';
import { requireAuth } from '../middleware/auth';
import { authRateLimit } from '../middleware/rateLimit';
import {
  OwnerModel,
  TRIAL_DAYS,
  normalizePhone,
  publicOwner,
} from '../models/owner';
import {
  findLocation,
  getPlatformSettings,
} from '../models/platformSettings';
import { SettingsModel } from '../models/settings';
import { hashSecret, verifySecret } from '../security/secrets';
import { issueToken, revokeToken } from '../security/tokens';
import { parse } from '../utils/validation';
import { isValidMyanmarPhone } from '../utils/phone';

const phoneSchema = z
  .string()
  .trim()
  .min(1)
  .max(30)
  .refine(
    isValidMyanmarPhone,
    'Use a valid Myanmar phone number (e.g. 09xxxxxxxxx)',
  );
const passwordSchema = z.string().min(6).max(100);
const nameSchema = z.string().trim().min(1).max(100);
const fieldNameSchema = z.string().trim().min(1).max(120);

const registerSchema = z
  .object({
    ownerName: nameSchema,
    fieldName: fieldNameSchema,
    phone: phoneSchema,
    password: passwordSchema,
  })
  .strict();

const loginSchema = z
  .object({
    phone: phoneSchema,
    password: z.string().min(1).max(100),
  })
  .strict();

export const authRouter = Router();

authRouter.use(authRateLimit);

/**
 * Creates an owner account with a 7-day free trial. Each owner gets an
 * isolated settings row (`_id = ownerId`) and a unique public schedule id.
 */
authRouter.post('/register', async (request, response) => {
  const body = parse(registerSchema, request.body);
  const phone = normalizePhone(body.phone);

  if (await OwnerModel.exists({ phone })) {
    throw new ApiError(409, 'PHONE_TAKEN', 'This phone number is already registered');
  }

  const now = new Date();
  const password = await hashSecret(body.password);
  const ownerId = randomUUID();
  const publicId = randomBytes(5).toString('hex');

  let owner;
  try {
    owner = await OwnerModel.create({
      _id: ownerId,
      phone,
      passwordHash: password.hash,
      ownerName: body.ownerName,
      fieldName: body.fieldName,
      publicId,
      status: 'active',
      plan: 'trial',
      planExpiresAt: new Date(now.getTime() + TRIAL_DAYS * 24 * 60 * 60 * 1000),
    });
  } catch (error) {
    if (isDuplicateKey(error)) {
      throw new ApiError(409, 'PHONE_TAKEN', 'This phone number is already registered');
    }
    throw error;
  }

  await SettingsModel.create({ _id: ownerId });
  const token = issueToken(owner._id, 'owner');

  response.status(201).json({
    ...token,
    owner: publicOwner(owner.toObject(), now),
  });
});

authRouter.post('/login', async (request, response) => {
  const body = parse(loginSchema, request.body);
  const phone = normalizePhone(body.phone);
  const owner = await OwnerModel.findOne({ phone });

  if (!owner || !(await verifySecret(body.password, owner.passwordHash))) {
    throw new ApiError(401, 'INVALID_CREDENTIALS', 'Phone or password is incorrect');
  }

  const platform = await getPlatformSettings();
  response.json({
    ...issueToken(owner._id, 'owner'),
    owner: publicOwner(
      owner.toObject(),
      new Date(),
      findLocation(platform, owner.locationId),
    ),
  });
});

authRouter.post('/refresh', requireAuth, async (request, response) => {
  const owner = await OwnerModel.findById(request.auth!.sub);
  if (!owner) {
    throw new ApiError(401, 'UNAUTHORIZED', 'Account no longer exists');
  }
  await revokeToken(request.auth!);
  const platform = await getPlatformSettings();
  response.json({
    ...issueToken(owner._id, 'owner'),
    owner: publicOwner(
      owner.toObject(),
      new Date(),
      findLocation(platform, owner.locationId),
    ),
  });
});

authRouter.post('/logout', requireAuth, async (request, response) => {
  await revokeToken(request.auth!);
  response.json({ ok: true });
});

function isDuplicateKey(error: unknown): boolean {
  return (
    typeof error === 'object' &&
    error !== null &&
    'code' in error &&
    (error as { code?: unknown }).code === 11000
  );
}
