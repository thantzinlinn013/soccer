import { Router } from 'express';
import { z } from 'zod';
import { requireAuth } from '../middleware/auth';
import {
  PUSH_PLATFORMS,
  registerPushToken,
  unregisterPushToken,
} from '../models/pushToken';
import { parse } from '../utils/validation';

const registerSchema = z
  .object({
    token: z.string().trim().min(10).max(4096),
    platform: z.enum(PUSH_PLATFORMS).default('android'),
  })
  .strict();

const unregisterSchema = z
  .object({
    token: z.string().trim().min(1).max(4096),
  })
  .strict();

/**
 * Device push-token registration for the signed-in owner. Available even for
 * expired/suspended accounts so renewal/payment notices can still be sent.
 */
export const pushRouter = Router();

pushRouter.use(requireAuth);

pushRouter.post('/register', async (request, response) => {
  const body = parse(registerSchema, request.body);
  await registerPushToken(request.auth!.sub, body.token, body.platform);
  response.json({ ok: true });
});

pushRouter.post('/unregister', async (request, response) => {
  const body = parse(unregisterSchema, request.body);
  await unregisterPushToken(request.auth!.sub, body.token);
  response.json({ ok: true });
});
