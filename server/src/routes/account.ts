import { randomUUID } from 'node:crypto';
import { Router } from 'express';
import { z } from 'zod';
import { ApiError, notFound } from '../errors';
import { requireAuth } from '../middleware/auth';
import { OwnerModel, normalizePhone, publicOwner } from '../models/owner';
import {
  PAYMENT_METHODS,
  PaymentModel,
  publicPayment,
} from '../models/payment';
import {
  findLocation,
  getPlatformSettings,
} from '../models/platformSettings';
import { parse } from '../utils/validation';
import { isValidMyanmarPhone } from '../utils/phone';

const updateAccountSchema = z
  .object({
    ownerName: z.string().trim().min(1).max(100).optional(),
    phone: z
      .string()
      .trim()
      .min(1)
      .max(30)
      .refine(
        isValidMyanmarPhone,
        'Use a valid Myanmar phone number (e.g. 09xxxxxxxxx)',
      )
      .optional(),
  })
  .strict()
  .refine((body) => body.ownerName !== undefined || body.phone !== undefined, {
    message: 'Provide ownerName or phone',
  });

const paymentSchema = z
  .object({
    plan: z.string().trim().min(1).max(64),
    durationMonths: z.number().int().min(1).max(120).optional(),
    method: z.enum(PAYMENT_METHODS),
    senderPhone: z
      .string()
      .trim()
      .max(30)
      .refine(
        isValidMyanmarPhone,
        'Use a valid Myanmar phone number (e.g. 09xxxxxxxxx)',
      ),
    senderName: z.string().trim().min(1).max(100),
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
  const platform = await getPlatformSettings();
  response.json({
    owner: publicOwner(
      owner.toObject(),
      new Date(),
      findLocation(platform, owner.locationId),
    ),
  });
});

/** Owner edits their account display name and login phone after signing in. */
accountRouter.patch('/me', async (request, response) => {
  const body = parse(updateAccountSchema, request.body);
  const owner = await OwnerModel.findById(request.auth!.sub);
  if (!owner) {
    throw new ApiError(401, 'UNAUTHORIZED', 'Account no longer exists');
  }

  if (body.ownerName !== undefined) {
    owner.ownerName = body.ownerName;
  }
  if (body.phone !== undefined) {
    const phone = normalizePhone(body.phone);
    if (phone !== owner.phone) {
      const taken = await OwnerModel.exists({
        phone,
        _id: { $ne: owner._id },
      });
      if (taken) {
        throw new ApiError(409, 'PHONE_TAKEN', 'This phone number is already registered');
      }
      owner.phone = phone;
    }
  }

  try {
    await owner.save();
  } catch (error) {
    if (
      typeof error === 'object' &&
      error !== null &&
      (error as { code?: number }).code === 11000
    ) {
      throw new ApiError(409, 'PHONE_TAKEN', 'This phone number is already registered');
    }
    throw error;
  }

  const platform = await getPlatformSettings();
  response.json({
    owner: publicOwner(
      owner.toObject(),
      new Date(),
      findLocation(platform, owner.locationId),
    ),
  });
});

accountRouter.get('/payments', async (request, response) => {
  const items = await PaymentModel.find({
    ownerId: request.auth!.sub,
    deletedByOwnerAt: null,
  })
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
  const owner = await OwnerModel.findById(request.auth!.sub);
  if (!owner) {
    throw new ApiError(401, 'UNAUTHORIZED', 'Account no longer exists');
  }
  const platform = await getPlatformSettings();
  const location = findLocation(platform, owner.locationId);

  if (!location || location.monthlyPrice <= 0) {
    throw new ApiError(
      409,
      'PRICING_NOT_SET',
      'Subscription pricing is not configured for your location. Please contact admin.',
    );
  }

  let planKey: string;
  let durationMonths: number;

  if (body.plan === 'custom') {
    if (body.durationMonths === undefined) {
      throw new ApiError(400, 'VALIDATION_ERROR', 'durationMonths is required for custom months', [
        { field: 'durationMonths', message: 'durationMonths is required' },
      ]);
    }
    durationMonths = body.durationMonths;
    planKey = `custom-${durationMonths}m`;
  } else if (body.plan === 'monthly') {
    durationMonths = 1;
    planKey = 'monthly';
  } else if (body.plan === 'yearly') {
    durationMonths = 12;
    planKey = 'yearly';
  } else {
    throw new ApiError(400, 'VALIDATION_ERROR', 'Selected plan is not available', [
      { field: 'plan', message: 'Selected plan is not available' },
    ]);
  }

  // Location monthly fee is always read live from platform settings, so a
  // price update applies immediately to every owner assigned to that location.
  const amount = location.monthlyPrice * durationMonths;

  const pending = await PaymentModel.exists({
    ownerId: request.auth!.sub,
    status: 'pending',
  });
  if (pending) {
    throw new ApiError(
      409,
      'PAYMENT_PENDING_EXISTS',
      'A payment notice is already waiting for review',
    );
  }

  let payment;
  try {
    payment = await PaymentModel.create({
      _id: randomUUID(),
      ownerId: request.auth!.sub,
      plan: planKey,
      durationMonths,
      amount,
      method: body.method,
      senderPhone: body.senderPhone,
      senderName: body.senderName,
      reference: nullIfBlank(body.reference),
      note: nullIfBlank(body.note),
      status: 'pending',
      reviewNote: null,
      reviewedAt: null,
      deletedByOwnerAt: null,
    });
  } catch (error) {
    if (
      typeof error === 'object' &&
      error !== null &&
      (error as { code?: number }).code === 11000
    ) {
      throw new ApiError(
        409,
        'PAYMENT_PENDING_EXISTS',
        'A payment notice is already waiting for review',
      );
    }
    throw error;
  }

  response.status(201).json({ payment: publicPayment(payment.toObject()) });
});

/** Owner removes a reviewed notice from their own history (soft delete). */
accountRouter.delete('/payments/:id', async (request, response) => {
  const payment = await PaymentModel.findOne({
    _id: request.params.id,
    ownerId: request.auth!.sub,
  });
  if (!payment || payment.deletedByOwnerAt) throw notFound('Payment not found');

  if (payment.status === 'pending') {
    throw new ApiError(
      409,
      'PAYMENT_REVIEW_PENDING',
      'A payment notice cannot be deleted until it is reviewed',
    );
  }

  payment.deletedByOwnerAt = new Date();
  await payment.save();
  response.json({ ok: true });
});
