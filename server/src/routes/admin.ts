import { timingSafeEqual } from 'node:crypto';
import { Router } from 'express';
import { z } from 'zod';
import { adminPassword, env } from '../config/env';
import { ApiError, notFound } from '../errors';
import { requireAdmin } from '../middleware/auth';
import { authRateLimit } from '../middleware/rateLimit';
import { BookingModel } from '../models/booking';
import { ExpenseModel } from '../models/expense';
import { ExpenseCategoryModel } from '../models/expenseCategory';
import { OnlineBookingModel } from '../models/onlineBooking';
import {
  OWNER_STATUSES,
  OwnerModel,
  ownerAccess,
  publicOwner,
} from '../models/owner';
import {
  PAYMENT_STATUSES,
  PaymentModel,
  paymentDurationMonths,
  publicPayment,
  type Payment,
} from '../models/payment';
import {
  PLATFORM_SETTINGS_ID,
  PlatformSettingsModel,
  effectivePlans,
  getPlatformSettings,
  publicPlatformInfo,
  type PlatformPlan,
} from '../models/platformSettings';
import { SettingsModel } from '../models/settings';
import { issueToken, revokeToken } from '../security/tokens';
import { extendOwnerPlanMonths, setOwnerPlanMonths } from '../services/subscriptions';
import { randomUUID } from 'node:crypto';
import { parse } from '../utils/validation';

const loginSchema = z
  .object({
    username: z.string().trim().min(1).max(100),
    password: z.string().min(1).max(200),
  })
  .strict();

const ownerListSchema = z
  .object({
    query: z.string().trim().max(100).optional(),
    status: z.enum(OWNER_STATUSES).optional(),
    access: z.enum(['active', 'expired', 'suspended']).optional(),
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(200).default(50),
  })
  .strict();

const ownerPatchSchema = z
  .object({
    ownerName: z.string().trim().min(1).max(100).optional(),
    fieldName: z.string().trim().min(1).max(120).optional(),
    status: z.enum(OWNER_STATUSES).optional(),
  })
  .strict()
  .refine((body) => Object.keys(body).length > 0, {
    message: 'At least one field is required',
  });

const extendSchema = z
  .object({
    plan: z.string().trim().min(1).max(64).optional(),
    durationMonths: z.number().int().min(1).max(120).optional(),
  })
  .strict()
  .refine((body) => body.plan !== undefined || body.durationMonths !== undefined, {
    message: 'plan or durationMonths is required',
  });

const planMonthsSchema = z
  .object({
    months: z.number().int().min(1).max(120),
    planExpiresAt: z.string().datetime({ offset: true }).optional(),
  })
  .strict();

const planSchema = z
  .object({
    id: z.string().trim().min(1).max(64).optional(),
    durationMonths: z.number().int().min(1).max(120),
    price: z.number().int().min(0).max(100_000_000),
  })
  .strict();

const paymentListSchema = z
  .object({
    status: z.enum(PAYMENT_STATUSES).optional(),
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(200).default(50),
  })
  .strict();

const reviewSchema = z
  .object({ reviewNote: z.string().trim().max(500).nullable().optional() })
  .strict();

const platformPatchSchema = z
  .object({
    monthlyPrice: z.number().int().min(0).max(100_000_000).optional(),
    yearlyPrice: z.number().int().min(0).max(100_000_000).optional(),
    plans: z.array(planSchema).max(20).optional(),
    kbzpayName: z.string().trim().max(100).optional(),
    kbzpayPhone: z.string().trim().max(30).optional(),
    wavepayName: z.string().trim().max(100).optional(),
    wavepayPhone: z.string().trim().max(30).optional(),
    bankName: z.string().trim().max(100).optional(),
    bankAccountName: z.string().trim().max(100).optional(),
    bankAccountNumber: z.string().trim().max(100).optional(),
    instructions: z.string().trim().max(1000).optional(),
  })
  .strict();

function safeEqual(left: string, right: string): boolean {
  const leftBuffer = Buffer.from(left);
  const rightBuffer = Buffer.from(right);
  if (leftBuffer.length !== rightBuffer.length) return false;
  return timingSafeEqual(leftBuffer, rightBuffer);
}

function escapeRegex(value: string): string {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function nullIfBlank(value: string | null | undefined): string | null {
  if (value === undefined || value === null) return null;
  const trimmed = value.trim();
  return trimmed.length === 0 ? null : trimmed;
}

export interface OwnerDataCounts {
  bookings: number;
  expenses: number;
  onlineBookings: number;
}

async function countsByOwner(
  ownerIds: string[],
): Promise<Map<string, OwnerDataCounts>> {
  const uniqueIds = [...new Set(ownerIds)];
  if (uniqueIds.length === 0) return new Map();
  const match = { $match: { ownerId: { $in: uniqueIds } } };
  const group = { $group: { _id: '$ownerId', count: { $sum: 1 } } };
  const [bookingRows, expenseRows, onlineRows] = await Promise.all([
    BookingModel.aggregate<{ _id: string; count: number }>([match, group]),
    ExpenseModel.aggregate<{ _id: string; count: number }>([match, group]),
    OnlineBookingModel.aggregate<{ _id: string; count: number }>([match, group]),
  ]);
  const bookings = new Map(bookingRows.map((row) => [row._id, row.count]));
  const expenses = new Map(expenseRows.map((row) => [row._id, row.count]));
  const onlineBookings = new Map(onlineRows.map((row) => [row._id, row.count]));
  const result = new Map<string, OwnerDataCounts>();
  for (const ownerId of uniqueIds) {
    result.set(ownerId, {
      bookings: bookings.get(ownerId) ?? 0,
      expenses: expenses.get(ownerId) ?? 0,
      onlineBookings: onlineBookings.get(ownerId) ?? 0,
    });
  }
  return result;
}

function ownerWithCounts(
  owner: Parameters<typeof publicOwner>[0],
  counts: OwnerDataCounts | undefined,
  now = new Date(),
) {
  return {
    ...publicOwner(owner, now),
    counts: counts ?? { bookings: 0, expenses: 0, onlineBookings: 0 },
  };
}

export const adminRouter = Router();

/** Platform admin login. Credentials come from ADMIN_USERNAME/ADMIN_PASSWORD. */
adminRouter.post('/login', authRateLimit, async (request, response) => {
  const body = parse(loginSchema, request.body);
  const usernameOk = safeEqual(body.username, env.ADMIN_USERNAME);
  const passwordOk = safeEqual(body.password, adminPassword());

  if (!usernameOk || !passwordOk) {
    throw new ApiError(401, 'INVALID_CREDENTIALS', 'Username or password is incorrect');
  }

  response.json(issueToken('admin', 'admin'));
});

adminRouter.use(requireAdmin);

adminRouter.post('/logout', async (request, response) => {
  await revokeToken(request.auth!);
  response.json({ ok: true });
});

adminRouter.get('/stats', async (_request, response) => {
  const now = new Date();
  const sevenDaysAgo = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000);
  const [
    total,
    active,
    expired,
    suspended,
    trial,
    newLast7Days,
    bookings,
    expenses,
    onlineBookings,
    pendingPayments,
  ] = await Promise.all([
    OwnerModel.countDocuments({}),
    OwnerModel.countDocuments({ status: 'active', planExpiresAt: { $gt: now } }),
    OwnerModel.countDocuments({ status: 'active', planExpiresAt: { $lte: now } }),
    OwnerModel.countDocuments({ status: 'suspended' }),
    OwnerModel.countDocuments({ plan: 'trial' }),
    OwnerModel.countDocuments({ createdAt: { $gte: sevenDaysAgo } }),
    BookingModel.countDocuments({}),
    ExpenseModel.countDocuments({}),
    OnlineBookingModel.countDocuments({}),
    PaymentModel.countDocuments({ status: 'pending' }),
  ]);

  response.json({
    owners: {
      total,
      active,
      expired,
      suspended,
      trial,
      paid: total - trial,
      newLast7Days,
    },
    data: {
      bookings,
      expenses,
      onlineBookings,
      pendingPayments,
    },
    generatedAt: now.toISOString(),
  });
});

adminRouter.get('/owners', async (request, response) => {
  const query = parse(ownerListSchema, request.query);
  const now = new Date();
  const filter: Record<string, unknown> = {};
  const and: Record<string, unknown>[] = [];

  if (query.status) filter.status = query.status;
  if (query.access === 'active') {
    and.push({ status: 'active' }, { planExpiresAt: { $gt: now } });
  } else if (query.access === 'expired') {
    and.push({ status: 'active' }, { planExpiresAt: { $lte: now } });
  } else if (query.access === 'suspended') {
    and.push({ status: 'suspended' });
  }
  if (query.query) {
    const pattern = new RegExp(escapeRegex(query.query), 'i');
    filter.$or = [
      { phone: pattern },
      { ownerName: pattern },
      { fieldName: pattern },
      { publicId: pattern },
    ];
  }
  if (and.length > 0) filter.$and = and;

  const [owners, total] = await Promise.all([
    OwnerModel.find(filter)
      .sort({ createdAt: -1 })
      .skip((query.page - 1) * query.limit)
      .limit(query.limit),
    OwnerModel.countDocuments(filter),
  ]);

  const counts = await countsByOwner(owners.map((owner) => owner._id));
  const items = owners.map((owner) =>
    ownerWithCounts(owner.toObject(), counts.get(owner._id), now),
  );

  response.json({ items, total, page: query.page, limit: query.limit });
});

adminRouter.get('/owners/:id', async (request, response) => {
  const owner = await OwnerModel.findById(request.params.id);
  if (!owner) throw notFound('Owner not found');
  const counts = await countsByOwner([owner._id]);
  response.json({
    owner: ownerWithCounts(owner.toObject(), counts.get(owner._id)),
  });
});

adminRouter.patch('/owners/:id', async (request, response) => {
  const body = parse(ownerPatchSchema, request.body);
  const owner = await OwnerModel.findByIdAndUpdate(
    request.params.id,
    { $set: body },
    { returnDocument: 'after', runValidators: true },
  );
  if (!owner) throw notFound('Owner not found');
  const counts = await countsByOwner([owner._id]);
  response.json({
    owner: ownerWithCounts(owner.toObject(), counts.get(owner._id)),
  });
});

adminRouter.delete('/owners/:id', async (request, response) => {
  const owner = await OwnerModel.findById(request.params.id);
  if (!owner) throw notFound('Owner not found');
  const ownerId = owner._id;

  await Promise.all([
    BookingModel.deleteMany({ ownerId }),
    ExpenseModel.deleteMany({ ownerId }),
    ExpenseCategoryModel.deleteMany({ ownerId }),
    OnlineBookingModel.deleteMany({ ownerId }),
    SettingsModel.deleteOne({ _id: ownerId }),
  ]);
  await owner.deleteOne();
  // Payment records are kept for the admin audit trail; they show without an
  // owner profile after the account is removed.
  response.json({ ok: true, deletedOwnerId: ownerId });
});

adminRouter.post('/owners/:id/extend', async (request, response) => {
  const body = parse(extendSchema, request.body);
  const owner = await OwnerModel.findById(request.params.id);
  if (!owner) throw notFound('Owner not found');

  let months: number;
  let planKey: string;
  if (body.durationMonths !== undefined) {
    months = body.durationMonths;
    planKey = body.plan ?? `custom-${months}m`;
  } else {
    const plan = body.plan!;
    if (plan === 'monthly' || plan === 'yearly') {
      months = plan === 'yearly' ? 12 : 1;
      planKey = plan;
    } else {
      const configured = effectivePlans(await getPlatformSettings()).find(
        (item) => item.id === plan,
      );
      if (!configured) {
        throw new ApiError(400, 'VALIDATION_ERROR', 'Selected plan is not available', [
          { field: 'plan', message: 'Selected plan is not available' },
        ]);
      }
      months = configured.durationMonths;
      planKey = plan;
    }
  }

  extendOwnerPlanMonths(owner, months, planKey);
  await owner.save();
  const counts = await countsByOwner([owner._id]);
  response.json({
    owner: ownerWithCounts(owner.toObject(), counts.get(owner._id)),
  });
});

adminRouter.post('/owners/:id/plan-months', async (request, response) => {
  const body = parse(planMonthsSchema, request.body);
  const owner = await OwnerModel.findById(request.params.id);
  if (!owner) throw notFound('Owner not found');

  setOwnerPlanMonths(
    owner,
    body.months,
    new Date(),
    body.planExpiresAt ? new Date(body.planExpiresAt) : undefined,
  );
  await owner.save();
  const counts = await countsByOwner([owner._id]);
  response.json({
    owner: ownerWithCounts(owner.toObject(), counts.get(owner._id)),
  });
});

adminRouter.get('/payments', async (request, response) => {
  const query = parse(paymentListSchema, request.query);
  const filter: Record<string, unknown> = {};
  if (query.status) filter.status = query.status;

  const [payments, total] = await Promise.all([
    PaymentModel.find(filter)
      .sort({ createdAt: -1 })
      .skip((query.page - 1) * query.limit)
      .limit(query.limit)
      .lean<Payment[]>(),
    PaymentModel.countDocuments(filter),
  ]);

  const ownerIds = [...new Set(payments.map((payment) => payment.ownerId))];
  const owners = await OwnerModel.find({ _id: { $in: ownerIds } });
  const ownerById = new Map(
    owners.map((owner) => [owner._id, publicOwner(owner.toObject())]),
  );

  response.json({
    items: payments.map((payment) => ({
      ...publicPayment(payment),
      owner: ownerById.get(payment.ownerId) ?? null,
    })),
    total,
    page: query.page,
    limit: query.limit,
  });
});

adminRouter.post('/payments/:id/approve', async (request, response) => {
  const body = parse(reviewSchema, request.body ?? {});
  const payment = await PaymentModel.findById(request.params.id);
  if (!payment) throw notFound('Payment not found');
  if (payment.status !== 'pending') {
    throw new ApiError(409, 'PAYMENT_ALREADY_REVIEWED', 'Payment has already been reviewed');
  }

  const owner = await OwnerModel.findById(payment.ownerId);
  if (!owner) throw notFound('Owner not found');

  const now = new Date();
  extendOwnerPlanMonths(owner, paymentDurationMonths(payment), payment.plan, now);
  await owner.save();

  payment.status = 'approved';
  payment.reviewNote = nullIfBlank(body.reviewNote);
  payment.reviewedAt = now;
  await payment.save();

  response.json({
    payment: publicPayment(payment.toObject()),
    owner: publicOwner(owner.toObject(), now),
  });
});

adminRouter.post('/payments/:id/reject', async (request, response) => {
  const body = parse(reviewSchema, request.body ?? {});
  const payment = await PaymentModel.findById(request.params.id);
  if (!payment) throw notFound('Payment not found');
  if (payment.status !== 'pending') {
    throw new ApiError(409, 'PAYMENT_ALREADY_REVIEWED', 'Payment has already been reviewed');
  }

  payment.status = 'rejected';
  payment.reviewNote = nullIfBlank(body.reviewNote);
  payment.reviewedAt = new Date();
  await payment.save();

  response.json({ payment: publicPayment(payment.toObject()) });
});

adminRouter.get('/platform-settings', async (_request, response) => {
  const settings = await getPlatformSettings();
  response.json(publicPlatformInfo(settings));
});

adminRouter.put('/platform-settings', async (request, response) => {
  const body = parse(platformPatchSchema, request.body);
  const existingSettings = await getPlatformSettings();

  const { plans: rawPlans, ...rest } = body;
  let plans: PlatformPlan[] = existingSettings.plans ?? [];
  let monthlyPrice = rest.monthlyPrice;
  let yearlyPrice = rest.yearlyPrice;

  if (rawPlans !== undefined) {
    const seen = new Set<string>();
    const seenMonths = new Set<number>();
    plans = rawPlans.map((plan) => {
      const id = plan.id && plan.id.trim().length > 0 ? plan.id.trim() : randomUUID();
      if (seen.has(id)) {
        throw new ApiError(400, 'VALIDATION_ERROR', `Duplicate plan id: ${id}`, [
          { field: 'plans', message: 'Plan ids must be unique' },
        ]);
      }
      if (seenMonths.has(plan.durationMonths)) {
        throw new ApiError(
          400,
          'VALIDATION_ERROR',
          `Duplicate plan duration: ${plan.durationMonths} months`,
          [{ field: 'plans', message: 'Plan durations must be unique' }],
        );
      }
      seen.add(id);
      seenMonths.add(plan.durationMonths);
      return { id, durationMonths: plan.durationMonths, price: plan.price };
    });
    // Keep legacy fields aligned for older app builds.
    monthlyPrice = plans.find((plan) => plan.durationMonths === 1 && plan.price > 0)?.price ?? 0;
    yearlyPrice = plans.find((plan) => plan.durationMonths === 12 && plan.price > 0)?.price ?? 0;
  } else if (rest.monthlyPrice !== undefined || rest.yearlyPrice !== undefined) {
    // Legacy pricing payload clears configured plan durations.
    plans = [];
  }

  const updated = await PlatformSettingsModel.findByIdAndUpdate(
    PLATFORM_SETTINGS_ID,
    {
      $set: {
        ...rest,
        ...(monthlyPrice !== undefined ? { monthlyPrice } : {}),
        ...(yearlyPrice !== undefined ? { yearlyPrice } : {}),
        plans,
      },
    },
    { returnDocument: 'after', runValidators: true },
  );

  response.json(publicPlatformInfo(updated!.toObject()));
});

export { ownerAccess };
