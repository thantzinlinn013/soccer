import { randomUUID } from 'node:crypto';
import { Router } from 'express';
import { z } from 'zod';
import { ApiError } from '../errors';
import { requireAuth } from '../middleware/auth';
import { OwnerModel, publicOwner } from '../models/owner';
import {
  PAYMENT_METHODS,
  PAYMENT_PLANS,
  PaymentModel,
  publicPayment,
} from '../models/payment';
import { getPlatformSettings } from '../models/platformSettings';
import { parse } from '../utils/validation';

const phonePattern = /^[0-9+\-\s()]{6,30}$/;

const paymentSchema = z
  .object({
    plan: z.enum(PAYMENT_PLANS),
    method: z.enum(PAYMENT_METHODS),
    senderPhone: z
      .string()
      .trim()
      .max(30)
      .refine((value) => phonePattern.test(value), 'Use a valid phone number'),
    reference: z.string().trim().max(100).nullable().optional(),
    note: z.string().trim().max(500).nullable().optional(),
  })
  .strict();

function nullIfBlank(value: string | null | undefined): string | null {
  if (value === undefined || value === null) return null;
  const trimmed = value.trim();
  return trimmed.length === 0 ? null : trimmed;
}

export const accountRouter = Router();

accountRouter.use(requireAuth);

accountRouter.get('/me', async (request, response) => {
  const owner = await OwnerModel.findById(request.auth!.sub);
  if (!owner) {
    throw new ApiError(401, 'UNAUTHORIZED', 'Account no longer exists');
  }
  response.json({ owner: publicOwner(owner.toObject()) });
});

accountRouter.get('/payments', async (request, response) => {
  const items = await PaymentModel.find({ ownerId: request.auth!.sub })
    .sort({ createdAt: -1 })
    .limit(50)
    .lean()
    .then((rows) => rows.map((row) => publicPayment(row as never)));
  response.json({ items });
});

/**
 * Owner notifies the platform about a manual transfer (KBZPay/WavePay/bank).
 * The amount is derived from current platform pricing, never trusted from the
 * client, and an admin must approve it before access is extended.
 */
accountRouter.post('/payments', async (request, response) => {
  const body = parse(paymentSchema, request.body);
  const platform = await getPlatformSettings();
  const amount = body.plan === 'monthly' ? platform.monthlyPrice : platform.yearlyPrice;

  if (amount <= 0) {
    throw new ApiError(409, 'PRICING_NOT_SET', 'Subscription pricing is not configured yet');
  }

  const payment = await PaymentModel.create({
    _id: randomUUID(),
    ownerId: request.auth!.sub,
    plan: body.plan,
    amount,
    method: body.method,
    senderPhone: body.senderPhone,
    reference: nullIfBlank(body.reference),
    note: nullIfBlank(body.note),
    status: 'pending',
    reviewNote: null,
    reviewedAt: null,
  });

  response.status(201).json({ payment: publicPayment(payment.toObject()) });
});
