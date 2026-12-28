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
  findLocation,
  getPlatformSettings,
  publicPlatformInfo,
  type PlatformLocation,
} from '../models/platformSettings';
import { SettingsModel } from '../models/settings';
import {
  SupportMessageModel,
  publicSupportMessage,
  type SupportMessage,
} from '../models/supportMessage';
import { issueToken, revokeToken } from '../security/tokens';
import {
  paymentApprovedPush,
  paymentRejectedPush,
  sendPushToOwner,
} from '../services/push';
import {
  extendOwnerPlanMonthsAtomic,
  setOwnerPlanMonths,
} from '../services/subscriptions';
import { randomUUID } from 'node:crypto';
import { parse } from '../utils/validation';
import { isValidMyanmarPhone } from '../utils/phone';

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
    planType: z.enum(['trial', 'paid']).optional(),
    locationId: z.string().trim().min(1).max(64).optional(),
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(200).default(50),
  })
  .strict();

const ownerPatchSchema = z
  .object({
    ownerName: z.string().trim().min(1).max(100).optional(),
    fieldName: z.string().trim().min(1).max(120).optional(),
    status: z.enum(OWNER_STATUSES).optional(),
    locationId: z.string().trim().min(1).max(64).nullable().optional(),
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

const locationSchema = z
  .object({
    id: z.string().trim().min(1).max(64).optional(),
    region: z.string().trim().min(1).max(100),
    township: z.string().trim().min(1).max(100),
    monthlyPrice: z.number().int().min(0).max(100_000_000),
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

const supportSendSchema = z
  .object({ body: z.string().trim().min(1).max(1000) })
  .strict();

const supportListSchema = z
  .object({
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(100).default(50),
  })
  .strict();

const optionalMyanmarPhoneSchema = z
  .string()
  .trim()
  .max(30)
  .refine(
    (value) => value === '' || isValidMyanmarPhone(value),
    'Use a valid Myanmar phone number (e.g. 09xxxxxxxxx)',
  )
  .optional();

const platformPatchSchema = z
  .object({
    locations: z.array(locationSchema).max(100).optional(),
    adminContactPhone: optionalMyanmarPhoneSchema,
    adminTelegramUrl: z.string().trim().max(200).optional(),
    adminContactNote: z.string().trim().max(500).optional(),
    kbzpayName: z.string().trim().max(100).optional(),
    kbzpayPhone: optionalMyanmarPhoneSchema,
    wavepayName: z.string().trim().max(100).optional(),
    wavepayPhone: optionalMyanmarPhoneSchema,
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
  const [total, active, expired, suspended, trial, newLast7Days] =
    await Promise.all([
      OwnerModel.countDocuments({}),
      OwnerModel.countDocuments({ status: 'active', planExpiresAt: { $gt: now } }),
      OwnerModel.countDocuments({ status: 'active', planExpiresAt: { $lte: now } }),
      OwnerModel.countDocuments({ status: 'suspended' }),
      OwnerModel.countDocuments({ plan: 'trial' }),
      OwnerModel.countDocuments({ createdAt: { $gte: sevenDaysAgo } }),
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
  if (query.planType === 'trial') {
    and.push({ plan: 'trial' });
  } else if (query.planType === 'paid') {
    and.push({ plan: { $ne: 'trial' } });
  }
  if (query.locationId) {
    filter.locationId = query.locationId;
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

  const [owners, total, platform] = await Promise.all([
    OwnerModel.find(filter)
      .sort({ createdAt: -1 })
      .skip((query.page - 1) * query.limit)
      .limit(query.limit),
    OwnerModel.countDocuments(filter),
    getPlatformSettings(),
  ]);

  const items = owners.map((owner) =>
    publicOwner(
      owner.toObject(),
      now,
      findLocation(platform, owner.locationId),
    ),
  );

  response.json({ items, total, page: query.page, limit: query.limit });
});

adminRouter.get('/owners/:id', async (request, response) => {
  const owner = await OwnerModel.findById(request.params.id);
  if (!owner) throw notFound('Owner not found');
  const platform = await getPlatformSettings();
  response.json({
    owner: publicOwner(
      owner.toObject(),
      new Date(),
      findLocation(platform, owner.locationId),
    ),
  });
});

adminRouter.patch('/owners/:id', async (request, response) => {
  const body = parse(ownerPatchSchema, request.body);
  const platform = await getPlatformSettings();
  if (body.locationId !== undefined && body.locationId !== null) {
    if (!findLocation(platform, body.locationId)) {
      throw new ApiError(400, 'VALIDATION_ERROR', 'Selected location is not available', [
        { field: 'locationId', message: 'Selected location is not available' },
      ]);
    }
  }
  const owner = await OwnerModel.findByIdAndUpdate(
    request.params.id,
    { $set: body },
    { returnDocument: 'after', runValidators: true },
  );
  if (!owner) throw notFound('Owner not found');
  response.json({
    owner: publicOwner(
      owner.toObject(),
      new Date(),
      findLocation(platform, owner.locationId),
    ),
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
    planKey =
      body.plan ?? (months === 1 ? 'monthly' : `custom-${months}m`);
  } else {
    const plan = body.plan!;
    if (plan === 'monthly' || plan === 'yearly') {
      months = plan === 'yearly' ? 12 : 1;
      planKey = plan;
    } else {
      const match = /^custom-(\d+)m$/.exec(plan);
      const parsed = match ? Number(match[1]) : 0;
      if (parsed < 1 || parsed > 120) {
        throw new ApiError(400, 'VALIDATION_ERROR', 'Selected plan is not available', [
          { field: 'plan', message: 'Selected plan is not available' },
        ]);
      }
      months = parsed;
      planKey = plan;
    }
  }

  const updated = await extendOwnerPlanMonthsAtomic(owner._id, months, planKey);
  if (!updated) throw notFound('Owner not found');
  const platform = await getPlatformSettings();
  response.json({
    owner: publicOwner(
      updated.toObject(),
      new Date(),
      findLocation(platform, updated.locationId),
    ),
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
  const platform = await getPlatformSettings();
  response.json({
    owner: publicOwner(
      owner.toObject(),
      new Date(),
      findLocation(platform, owner.locationId),
    ),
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
  const [owners, platform] = await Promise.all([
    OwnerModel.find({ _id: { $in: ownerIds } }),
    getPlatformSettings(),
  ]);
  const ownerById = new Map(
    owners.map((owner) => [
      owner._id,
      publicOwner(
        owner.toObject(),
        new Date(),
        findLocation(platform, owner.locationId),
      ),
    ]),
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
  const now = new Date();
  // Atomically claim the payment first: two concurrent approvals can never
  // both extend the owner's plan.
  const payment = await PaymentModel.findOneAndUpdate(
    { _id: request.params.id, status: 'pending' },
    {
      $set: {
        status: 'approved',
        reviewNote: nullIfBlank(body.reviewNote),
        reviewedAt: now,
      },
    },
    { returnDocument: 'after' },
  );
  if (!payment) {
    const exists = await PaymentModel.exists({ _id: request.params.id });
    if (!exists) throw notFound('Payment not found');
    throw new ApiError(
      409,
      'PAYMENT_ALREADY_REVIEWED',
      'Payment has already been reviewed',
    );
  }

  let owner;
  try {
    owner = await extendOwnerPlanMonthsAtomic(
      payment.ownerId,
      paymentDurationMonths(payment),
      payment.plan,
      now,
    );
  } catch (error) {
    await PaymentModel.updateOne(
      { _id: payment._id, status: 'approved' },
      { $set: { status: 'pending', reviewNote: null, reviewedAt: null } },
    );
    throw error;
  }
  if (!owner) {
    await PaymentModel.updateOne(
      { _id: payment._id, status: 'approved' },
      { $set: { status: 'pending', reviewNote: null, reviewedAt: null } },
    );
    throw notFound('Owner not found');
  }

  void sendPushToOwner(
    owner._id,
    paymentApprovedPush(paymentDurationMonths(payment), owner.planExpiresAt),
  );

  const platform = await getPlatformSettings();
  response.json({
    payment: publicPayment(payment.toObject()),
    owner: publicOwner(
      owner.toObject(),
      now,
      findLocation(platform, owner.locationId),
    ),
  });
});

adminRouter.post('/payments/:id/reject', async (request, response) => {
  const body = parse(reviewSchema, request.body ?? {});
  const payment = await PaymentModel.findOneAndUpdate(
    { _id: request.params.id, status: 'pending' },
    {
      $set: {
        status: 'rejected',
        reviewNote: nullIfBlank(body.reviewNote),
        reviewedAt: new Date(),
      },
    },
    { returnDocument: 'after' },
  );
  if (!payment) {
    const exists = await PaymentModel.exists({ _id: request.params.id });
    if (!exists) throw notFound('Payment not found');
    throw new ApiError(
      409,
      'PAYMENT_ALREADY_REVIEWED',
      'Payment has already been reviewed',
    );
  }

  void sendPushToOwner(
    payment.ownerId,
    paymentRejectedPush(payment.reviewNote),
  );

  response.json({ payment: publicPayment(payment.toObject()) });
});

adminRouter.get('/support/unread', async (_request, response) => {
  const unread = await SupportMessageModel.countDocuments({
    sender: 'owner',
    readByAdminAt: null,
  });
  response.json({ unread });
});

adminRouter.get('/support/threads', async (request, response) => {
  const query = parse(supportListSchema, request.query);
  const summaries = await SupportMessageModel.aggregate<{
    _id: string;
    lastMessage: string;
    lastSender: 'owner' | 'admin';
    lastAt: Date;
    unread: number;
  }>([
    { $sort: { createdAt: 1 } },
    {
      $group: {
        _id: '$ownerId',
        lastMessage: { $last: '$body' },
        lastSender: { $last: '$sender' },
        lastAt: { $last: '$createdAt' },
        unread: {
          $sum: {
            $cond: [
              {
                $and: [
                  { $eq: ['$sender', 'owner'] },
                  { $eq: ['$readByAdminAt', null] },
                ],
              },
              1,
              0,
            ],
          },
        },
      },
    },
    { $sort: { lastAt: -1 } },
    { $skip: (query.page - 1) * query.limit },
    { $limit: query.limit },
  ]);

  const ownerIds = summaries.map((summary) => summary._id);
  const [owners, platform, unreadTotal] = await Promise.all([
    OwnerModel.find({ _id: { $in: ownerIds } }),
    getPlatformSettings(),
    SupportMessageModel.countDocuments({ sender: 'owner', readByAdminAt: null }),
  ]);
  const ownerById = new Map(
    owners.map((owner) => [
      owner._id,
      publicOwner(
        owner.toObject(),
        new Date(),
        findLocation(platform, owner.locationId),
      ),
    ]),
  );

  const ownersWithThreads = await OwnerModel.countDocuments({
    _id: { $in: await SupportMessageModel.distinct('ownerId') },
  });

  response.json({
    items: summaries.map((summary) => ({
      owner: ownerById.get(summary._id) ?? null,
      ownerId: summary._id,
      lastMessage: summary.lastMessage,
      lastSender: summary.lastSender,
      lastAt: new Date(summary.lastAt).toISOString(),
      unread: summary.unread,
    })),
    total: ownersWithThreads,
    page: query.page,
    limit: query.limit,
    unreadTotal,
  });
});

adminRouter.get('/support/threads/:ownerId/messages', async (request, response) => {
  const owner = await OwnerModel.findById(request.params.ownerId);
  if (!owner) throw notFound('Owner not found');

  const rows = await SupportMessageModel.find({ ownerId: owner._id })
    .sort({ createdAt: -1 })
    .limit(200)
    .lean<SupportMessage[]>();
  const items = rows
    .reverse()
    .map((row) => publicSupportMessage(row as never));

  await SupportMessageModel.updateMany(
    { ownerId: owner._id, sender: 'owner', readByAdminAt: null },
    { $set: { readByAdminAt: new Date() } },
  );

  const platform = await getPlatformSettings();
  response.json({
    owner: publicOwner(
      owner.toObject(),
      new Date(),
      findLocation(platform, owner.locationId),
    ),
    items,
  });
});

adminRouter.post('/support/threads/:ownerId/messages', async (request, response) => {
  const body = parse(supportSendSchema, request.body);
  const owner = await OwnerModel.findById(request.params.ownerId);
  if (!owner) throw notFound('Owner not found');

  const now = new Date();
  const message = await SupportMessageModel.create({
    _id: randomUUID(),
    ownerId: owner._id,
    sender: 'admin',
    body: body.body,
    readByAdminAt: now,
    readByOwnerAt: null,
  });
  response.status(201).json({
    message: publicSupportMessage(message.toObject()),
  });
});

adminRouter.get('/platform-settings', async (_request, response) => {
  const settings = await getPlatformSettings();
  response.json(publicPlatformInfo(settings));
});

adminRouter.put('/platform-settings', async (request, response) => {
  const body = parse(platformPatchSchema, request.body);
  const existingSettings = await getPlatformSettings();
  const { locations: rawLocations, ...rest } = body;

  let locations: PlatformLocation[] = existingSettings.locations ?? [];
  if (rawLocations !== undefined) {
    const seenIds = new Set<string>();
    const seenPlaces = new Set<string>();
    locations = rawLocations.map((location) => {
      const id =
        location.id && location.id.trim().length > 0
          ? location.id.trim()
          : randomUUID();
      const region = location.region.trim();
      const township = location.township.trim();
      const placeKey = `${region.toLowerCase()}::${township.toLowerCase()}`;
      if (seenIds.has(id)) {
        throw new ApiError(400, 'VALIDATION_ERROR', `Duplicate location id: ${id}`, [
          { field: 'locations', message: 'Location ids must be unique' },
        ]);
      }
      if (seenPlaces.has(placeKey)) {
        throw new ApiError(
          400,
          'VALIDATION_ERROR',
          `Duplicate location: ${region} · ${township}`,
          [{ field: 'locations', message: 'Region and township pairs must be unique' }],
        );
      }
      seenIds.add(id);
      seenPlaces.add(placeKey);
      return { id, region, township, monthlyPrice: location.monthlyPrice };
    });
  }

  const updated = await PlatformSettingsModel.findByIdAndUpdate(
    PLATFORM_SETTINGS_ID,
    {
      $set: {
        ...rest,
        ...(rawLocations !== undefined
          ? { locations, locationsInitialized: true }
          : {}),
      },
    },
    { returnDocument: 'after', runValidators: true },
  );

  // Removing a location leaves its owners unassigned until the admin assigns
  // them another location (payment is blocked until then).
  if (rawLocations !== undefined) {
    const keptIds = new Set(locations.map((location) => location.id));
    const removedIds = (existingSettings.locations ?? [])
      .map((location) => location.id)
      .filter((id) => !keptIds.has(id));
    if (removedIds.length > 0) {
      await OwnerModel.updateMany(
        { locationId: { $in: removedIds } },
        { $set: { locationId: null } },
      );
    }
  }

  response.json(publicPlatformInfo(updated!.toObject()));
});

export { ownerAccess };
