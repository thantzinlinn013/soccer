import 'dotenv/config';
import { z } from 'zod';

const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().positive().default(3000),
  MONGODB_URI: z.string().min(1).optional(),
  JWT_SECRET: z.string().min(32).optional(),
  ADMIN_USERNAME: z.string().min(1).default('admin'),
  ADMIN_PASSWORD: z.string().min(8).optional(),
  TOKEN_TTL_DAYS: z.coerce.number().int().positive().default(180),
  BCRYPT_ROUNDS: z.coerce.number().int().min(4).max(15).default(10),
  AUTH_RATE_LIMIT: z.coerce.number().int().positive().default(30),
  /** Firebase Admin SDK credentials for FCM push (base64 JSON, raw JSON or file path). */
  FIREBASE_SERVICE_ACCOUNT_BASE64: z.string().optional(),
  FIREBASE_SERVICE_ACCOUNT_JSON: z.string().optional(),
  FIREBASE_SERVICE_ACCOUNT_PATH: z.string().optional(),
});

export const env = envSchema.parse(process.env);

/**
 * A short secret is never acceptable in production. Development and test get
 * a deterministic fallback so the API can boot without a .env file.
 */
export function jwtSecret(): string {
  if (env.JWT_SECRET) return env.JWT_SECRET;
  if (env.NODE_ENV === 'production') {
    throw new Error('JWT_SECRET (min 32 chars) is required in production');
  }
  return 'dev-only-soccer-secret-change-before-deploy';
}

export function adminPassword(): string {
  if (env.ADMIN_PASSWORD) return env.ADMIN_PASSWORD;
  if (env.NODE_ENV === 'production') {
    throw new Error('ADMIN_PASSWORD (min 8 chars) is required in production');
  }
  return 'admin-dev-password';
}
