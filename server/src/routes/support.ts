import { randomUUID } from 'node:crypto';
import { Router } from 'express';
import rateLimit from 'express-rate-limit';
import { z } from 'zod';
import { requireAuth } from '../middleware/auth';
import {
  SupportMessageModel,
  publicSupportMessage,
  type PublicSupportMessage,
  type SupportMessage,
} from '../models/supportMessage';
import { parse } from '../utils/validation';

const ALLOWED_MESSAGE_MAX = 1000;

const sendMessageSchema = z
  .object({
    body: z.string().trim().min(1).max(ALLOWED_MESSAGE_MAX),
  })
  .strict();

export const supportSendRateLimit = rateLimit({
  windowMs: 60 * 1000,
  limit: 30,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: {
    error: {
      code: 'RATE_LIMITED',
      message: 'Too many support messages, try again later',
    },
  },
});

/**
 * Owner <-> platform admin support chat. Intentionally available even when
 * the subscription is expired/suspended: contacting admin is how an owner
 * resolves pricing or account problems.
 */
export const supportRouter = Router();

supportRouter.use(requireAuth);

supportRouter.get('/messages', async (request, response) => {
  const rows = await SupportMessageModel.find({ ownerId: request.auth!.sub })
    .sort({ createdAt: -1 })
    .limit(200)
    .lean<SupportMessage[]>();
  const items = rows
    .reverse()
    .map((row) => publicSupportMessage(row as never));

  // Opening the thread marks admin replies as read for the owner.
  await SupportMessageModel.updateMany(
    { ownerId: request.auth!.sub, sender: 'admin', readByOwnerAt: null },
    { $set: { readByOwnerAt: new Date() } },
  );

  response.json({ items, unread: 0 });
});

supportRouter.get('/unread', async (request, response) => {
  const unread = await SupportMessageModel.countDocuments({
    ownerId: request.auth!.sub,
    sender: 'admin',
    readByOwnerAt: null,
  });
  response.json({ unread });
});

supportRouter.post('/messages', supportSendRateLimit, async (request, response) => {
  const body = parse(sendMessageSchema, request.body);
  const now = new Date();
  const message = await SupportMessageModel.create({
    _id: randomUUID(),
    ownerId: request.auth!.sub,
    sender: 'owner',
    body: body.body,
    readByOwnerAt: now,
    readByAdminAt: null,
  });
  const result: PublicSupportMessage = publicSupportMessage(message.toObject());
  response.status(201).json({ message: result });
});
