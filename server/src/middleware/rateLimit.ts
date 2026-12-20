import rateLimit from 'express-rate-limit';
import { env } from '../config/env';

/** Brute-force brake for PIN endpoints (per IP). */
export const authRateLimit = rateLimit({
  windowMs: 60 * 1000,
  limit: env.AUTH_RATE_LIMIT,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: {
    error: {
      code: 'RATE_LIMITED',
      message: 'Too many auth requests, try again later',
    },
  },
});
