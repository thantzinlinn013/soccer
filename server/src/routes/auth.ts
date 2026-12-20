import { timingSafeEqual } from 'node:crypto';
import { Router } from 'express';
import { z } from 'zod';
import { env } from '../config/env';
import { ApiError } from '../errors';
import { requireAuth } from '../middleware/auth';
import { authRateLimit } from '../middleware/rateLimit';
import { SETTINGS_ID, SettingsModel, publicSettings } from '../models/settings';
import {
  generateRecoveryCode,
  hashSecret,
  isWellFormedRecoveryCode,
  normalizeRecoveryCode,
  saltFromHash,
  verifySecret,
} from '../security/secrets';
import { issueToken, revokeToken } from '../security/tokens';
import { assertNotLocked, recordFailure, resetFailures } from '../services/lockout';
import { parse } from '../utils/validation';

const pinSchema = z.string().regex(/^\d{6}$/, 'PIN must be exactly 6 digits');
const recoveryCodeSchema = z
  .string()
  .trim()
  .refine(isWellFormedRecoveryCode, 'Recovery code must be 12 characters');
const deviceIdSchema = z.string().trim().min(1).max(200);
const bcryptHashSchema = z
  .string()
  .regex(/^\$2[aby]\$\d{2}\$[./A-Za-z0-9]{53}$/, 'Use a bcrypt hash');

const credentialsSchema = z
  .object({
    pinHash: bcryptHashSchema,
    pinSalt: z.string().max(100).optional(),
    recoveryCodeHash: bcryptHashSchema,
    recoveryCodeSalt: z.string().max(100).optional(),
    pinUpdatedAt: z.string().datetime(),
    recoveryCodeCreatedAt: z.string().datetime().optional(),
  })
  .strict();

const setupSchema = z.union([
  z
    .object({
      pin: pinSchema,
      recoveryCode: recoveryCodeSchema,
      deviceId: deviceIdSchema,
    })
    .strict(),
  z
    .object({
      pinHash: bcryptHashSchema,
      pinSalt: z.string().max(100).optional(),
      recoveryCodeHash: bcryptHashSchema,
      recoveryCodeSalt: z.string().max(100).optional(),
      pinUpdatedAt: z.string().datetime().optional(),
      recoveryCodeCreatedAt: z.string().datetime().optional(),
      deviceId: deviceIdSchema,
    })
    .strict(),
]);

const loginSchema = z
  .object({
    pin: pinSchema,
    deviceId: deviceIdSchema,
  })
  .strict();

const recoverySchema = z
  .object({
    recoveryCode: recoveryCodeSchema,
    newPin: pinSchema,
    deviceId: deviceIdSchema,
  })
  .strict();

const changePinSchema = z
  .object({
    currentPin: pinSchema,
    newPin: pinSchema,
  })
  .strict();

async function settingsOrFail() {
  const settings = await SettingsModel.findById(SETTINGS_ID);
  if (!settings) {
    throw new ApiError(409, 'SETUP_REQUIRED', 'Server has not been set up yet');
  }
  return settings;
}

function lockError(lockUntil: Date): ApiError {
  return new ApiError(429, 'LOCKED', 'Too many wrong attempts', {
    retryAfterSeconds: Math.max(1, Math.ceil((lockUntil.getTime() - Date.now()) / 1000)),
    lockUntil: lockUntil.toISOString(),
  });
}

function setupTokenValid(provided: string | undefined): boolean {
  if (!env.SETUP_TOKEN) return true;
  if (!provided || provided.length !== env.SETUP_TOKEN.length) return false;
  return timingSafeEqual(Buffer.from(provided), Buffer.from(env.SETUP_TOKEN));
}

export const authRouter = Router();

authRouter.use(authRateLimit);

/**
 * First-run provisioning. The app may create a PIN offline, then call this
 * once it is online for the first time.
 */
authRouter.post('/setup', async (request, response) => {
  const body = parse(setupSchema, request.body);

  if (!setupTokenValid(request.header('x-setup-token'))) {
    throw new ApiError(401, 'SETUP_TOKEN_REQUIRED', 'Invalid setup token');
  }

  if (await SettingsModel.exists({ _id: SETTINGS_ID })) {
    throw new ApiError(409, 'ALREADY_INITIALIZED', 'Server is already set up');
  }

  const now = new Date();

  let pinHash: string;
  let pinSalt: string;
  let pinUpdatedAt: Date;
  let recoveryHash: string;
  let recoverySalt: string;
  let recoveryCodeCreatedAt: Date;

  if ('pinHash' in body) {
    // Offline-first provisioning: the app sends the hashes it already keeps in
    // Keychain/Keystore (mirrored in SQLite). Raw secrets never leave the device.
    pinHash = body.pinHash;
    pinSalt = body.pinSalt ?? saltFromHash(body.pinHash);
    pinUpdatedAt = body.pinUpdatedAt ? new Date(body.pinUpdatedAt) : now;
    recoveryHash = body.recoveryCodeHash;
    recoverySalt = body.recoveryCodeSalt ?? saltFromHash(body.recoveryCodeHash);
    recoveryCodeCreatedAt = body.recoveryCodeCreatedAt ? new Date(body.recoveryCodeCreatedAt) : now;
  } else {
    // Online-first provisioning: the server hashes the raw values.
    const pin = await hashSecret(body.pin);
    const recovery = await hashSecret(normalizeRecoveryCode(body.recoveryCode));
    pinHash = pin.hash;
    pinSalt = pin.salt;
    pinUpdatedAt = now;
    recoveryHash = recovery.hash;
    recoverySalt = recovery.salt;
    recoveryCodeCreatedAt = now;
  }

  try {
    await SettingsModel.create({
      _id: SETTINGS_ID,
      pinHash,
      pinSalt,
      pinUpdatedAt,
      recoveryCodeHash: recoveryHash,
      recoveryCodeSalt: recoverySalt,
      recoveryCodeCreatedAt,
      failedAttempts: 0,
      lockUntil: null,
    });
  } catch (error) {
    if (
      typeof error === 'object' &&
      error !== null &&
      (error as { code?: number }).code === 11000
    ) {
      throw new ApiError(409, 'ALREADY_INITIALIZED', 'Server is already set up');
    }
    throw error;
  }

  response.status(201).json(issueToken());
});

authRouter.post('/login', async (request, response) => {
  const body = parse(loginSchema, request.body);
  const settings = await settingsOrFail();
  const now = new Date();

  assertNotLocked(settings, now);

  const valid = await verifySecret(body.pin, settings.pinHash);
  if (!valid) {
    const result = await recordFailure(settings, now);
    if (result.lockedUntil) throw lockError(result.lockedUntil);
    throw new ApiError(401, 'INVALID_PIN', 'PIN is incorrect', {
      remainingAttempts: result.remainingAttempts,
    });
  }

  await resetFailures(settings);

  response.json({
    ...issueToken(),
    settings: publicSettings(settings),
  });
});

authRouter.post('/refresh', requireAuth, async (request, response) => {
  await revokeToken(request.auth!);
  response.json(issueToken());
});

/** Recovery code rotates on every use. */
authRouter.post('/recovery', async (request, response) => {
  const body = parse(recoverySchema, request.body);
  const settings = await settingsOrFail();

  const valid = await verifySecret(
    normalizeRecoveryCode(body.recoveryCode),
    settings.recoveryCodeHash,
  );
  if (!valid) {
    throw new ApiError(401, 'INVALID_RECOVERY_CODE', 'Recovery code is incorrect');
  }

  const now = new Date();
  const pin = await hashSecret(body.newPin);
  const recoveryCode = generateRecoveryCode();
  const recovery = await hashSecret(recoveryCode);

  settings.pinHash = pin.hash;
  settings.pinSalt = pin.salt;
  settings.pinUpdatedAt = now;
  settings.recoveryCodeHash = recovery.hash;
  settings.recoveryCodeSalt = recovery.salt;
  settings.recoveryCodeCreatedAt = now;
  settings.failedAttempts = 0;
  settings.lockUntil = null;
  await settings.save();

  response.json({
    ...issueToken(),
    newRecoveryCode: recoveryCode,
  });
});

authRouter.post('/change-pin', requireAuth, async (request, response) => {
  const body = parse(changePinSchema, request.body);
  const settings = await settingsOrFail();

  const valid = await verifySecret(body.currentPin, settings.pinHash);
  if (!valid) {
    throw new ApiError(401, 'INVALID_CURRENT_PIN', 'Current PIN is incorrect');
  }

  const now = new Date();
  const pin = await hashSecret(body.newPin);
  const recoveryCode = generateRecoveryCode();
  const recovery = await hashSecret(recoveryCode);

  settings.pinHash = pin.hash;
  settings.pinSalt = pin.salt;
  settings.pinUpdatedAt = now;
  settings.recoveryCodeHash = recovery.hash;
  settings.recoveryCodeSalt = recovery.salt;
  settings.recoveryCodeCreatedAt = now;
  settings.failedAttempts = 0;
  settings.lockUntil = null;
  await settings.save();

  const previous = request.auth!;
  await revokeToken(previous);
  const issued = issueToken();

  response.json({
    ok: true,
    newRecoveryCode: recoveryCode,
    ...issued,
  });
});

/**
 * Offline-first PIN/recovery mirror. The client already hashed the new
 * secrets, so this endpoint only accepts hashes and applies them when the
 * client timestamp is newer (last-write-wins). It deliberately keeps the
 * current session token: a retry after a lost response must still work.
 */
authRouter.post('/credentials', requireAuth, async (request, response) => {
  const body = parse(credentialsSchema, request.body);
  const settings = await settingsOrFail();
  const incoming = new Date(body.pinUpdatedAt);
  const current = settings.pinUpdatedAt ?? new Date(0);

  if (incoming.getTime() <= current.getTime()) {
    return response.json({
      ok: true,
      applied: false,
      pinUpdatedAt: current.toISOString(),
    });
  }

  settings.pinHash = body.pinHash;
  settings.pinSalt = body.pinSalt ?? saltFromHash(body.pinHash);
  settings.pinUpdatedAt = incoming;
  settings.recoveryCodeHash = body.recoveryCodeHash;
  settings.recoveryCodeSalt = body.recoveryCodeSalt ?? saltFromHash(body.recoveryCodeHash);
  settings.recoveryCodeCreatedAt = body.recoveryCodeCreatedAt
    ? new Date(body.recoveryCodeCreatedAt)
    : incoming;
  settings.failedAttempts = 0;
  settings.lockUntil = null;
  await settings.save();

  response.json({
    ok: true,
    applied: true,
    pinUpdatedAt: settings.pinUpdatedAt.toISOString(),
  });
});

authRouter.post('/logout', requireAuth, async (request, response) => {
  await revokeToken(request.auth!);
  response.json({ ok: true });
});
