import { Router } from 'express';
import { z } from 'zod';
import { ApiError } from '../errors';
import { requireActiveSubscription, requireAuth } from '../middleware/auth';
import {
  BOOKING_STATUSES,
  BookingModel,
  type Booking,
  type BookingStatus,
} from '../models/booking';
import {
  ExpenseModel,
  isValidExpenseCategory,
  type Expense,
} from '../models/expense';
import {
  ExpenseCategoryModel,
  type ExpenseCategory,
} from '../models/expenseCategory';
import { autoCompleteExpiredBookings, findConflictingBooking } from '../services/bookings';
import { withSlotLock } from '../services/slotLock';
import {
  autoArchiveStaleOnlineBookings,
  findConflictingOnlineHold,
  ownerOnlineBooking,
} from '../services/onlineBookings';
import {
  OnlineBookingModel,
  type OnlineBooking,
} from '../models/onlineBooking';
import { addMinutes, isValidDate, isValidTime } from '../utils/time';
import { parse } from '../utils/validation';
import { isValidMyanmarPhone } from '../utils/phone';

const dateSchema = z.string().refine(isValidDate, 'Use a valid YYYY-MM-DD date');
const timeSchema = z.string().refine(isValidTime, 'Use a valid HH:mm time');
const phoneSchema = z
  .string()
  .trim()
  .max(30)
  .refine(
    (value) => value === '' || isValidMyanmarPhone(value),
    'Use a valid Myanmar phone number (e.g. 09xxxxxxxxx)',
  )
  .nullable()
  .optional();
const noteSchema = z.string().trim().max(500).nullable().optional();
const isoDateSchema = z.string().datetime();

const bookingDataSchema = z
  .object({
    _id: z.string().uuid().optional(),
    teamName: z.string().trim().min(1).max(100),
    phone: phoneSchema,
    date: dateSchema,
    startTime: timeSchema,
    durationMinutes: z
      .number()
      .int()
      .positive()
      .max(24 * 60),
    price: z.number().int().min(0),
    deposit: z.number().int().min(0).nullable().optional(),
    depositRefunded: z.boolean().nullable().optional(),
    status: z.enum(BOOKING_STATUSES),
    completedAt: isoDateSchema.nullable().optional(),
    cancelledAt: isoDateSchema.nullable().optional(),
    note: noteSchema,
    createdAt: isoDateSchema.optional(),
  })
  .strict()
  .superRefine((body, context) => {
    if (body.deposit !== null && body.deposit !== undefined && body.deposit > body.price) {
      context.addIssue({
        code: z.ZodIssueCode.custom,
        path: ['deposit'],
        message: 'Deposit cannot exceed the price',
      });
    }
  });

const expenseDataSchema = z
  .object({
    _id: z.string().uuid().optional(),
    date: dateSchema,
    category: z
      .string()
      .refine(isValidExpenseCategory, 'Use a valid expense category'),
    amount: z.number().int().positive(),
    note: noteSchema,
    deletedAt: isoDateSchema.nullable().optional(),
    createdAt: isoDateSchema.optional(),
  })
  .strict();

const expenseCategoryDataSchema = z
  .object({
    _id: z.string().uuid().optional(),
    name: z.string().trim().min(1).max(60),
    deletedAt: isoDateSchema.nullable().optional(),
    createdAt: isoDateSchema.optional(),
  })
  .strict();

type SyncCollection = 'bookings' | 'expenses' | 'expenseCategories';

const changeSchema = z
  .object({
    collection: z.enum(['bookings', 'expenses', 'expenseCategories']),
    op: z.enum(['create', 'update', 'delete']),
    id: z.string().uuid(),
    data: z.record(z.string(), z.unknown()).default({}),
    updatedAt: isoDateSchema,
  })
  .strict();

const pushSchema = z
  .object({
    deviceId: z.string().trim().min(1).max(200),
    changes: z.array(changeSchema).min(1).max(200),
  })
  .strict();

const pullSchema = z
  .object({
    since: isoDateSchema.optional(),
    deviceId: z.string().trim().min(1).max(200),
    limit: z.coerce.number().int().min(1).max(1000).default(500),
  })
  .strict();

interface ChangeResult {
  collection: SyncCollection;
  id: string;
  ok: boolean;
  status?: 'applied';
  code?: string;
  message?: string;
  details?: unknown;
  serverUpdatedAt?: string;
  data?: Record<string, unknown>;
}

function nullIfBlank(value: string | null | undefined): string | null {
  if (value === undefined || value === null) return null;
  const trimmed = value.trim();
  return trimmed.length === 0 ? null : trimmed;
}

function endTimeFor(startTime: string, durationMinutes: number): string {
  const endTime = addMinutes(startTime, durationMinutes);
  if (!endTime) {
    throw new ApiError(400, 'VALIDATION_ERROR', 'Invalid booking time', [
      { field: 'durationMinutes', message: 'Booking must end on the same day' },
    ]);
  }
  return endTime;
}

function jsonDate(value: Date | null | undefined): string | null {
  return value ? value.toISOString() : null;
}

function bookingToData(booking: Booking): Record<string, unknown> {
  return {
    _id: booking._id,
    teamName: booking.teamName,
    phone: booking.phone,
    date: booking.date,
    startTime: booking.startTime,
    durationMinutes: booking.durationMinutes,
    endTime: booking.endTime,
    price: booking.price,
    deposit: booking.deposit,
    depositRefunded: booking.depositRefunded,
    status: booking.status,
    completedAt: jsonDate(booking.completedAt),
    cancelledAt: jsonDate(booking.cancelledAt),
    note: booking.note,
    source: booking.source ?? 'manual',
    paymentStatus: booking.paymentStatus ?? 'unpaid',
    paidAmount: booking.paidAmount ?? 0,
    cancelledBy: booking.cancelledBy ?? null,
    onlineBookingId: booking.onlineBookingId ?? null,
    createdAt: booking.createdAt.toISOString(),
    updatedAt: booking.updatedAt.toISOString(),
  };
}

function expenseToData(expense: Expense): Record<string, unknown> {
  return {
    _id: expense._id,
    date: expense.date,
    category: expense.category,
    amount: expense.amount,
    note: expense.note,
    deletedAt: jsonDate(expense.deletedAt),
    createdAt: expense.createdAt.toISOString(),
    updatedAt: expense.updatedAt.toISOString(),
  };
}

function expenseCategoryToData(category: ExpenseCategory): Record<string, unknown> {
  return {
    _id: category._id,
    name: category.name,
    deletedAt: jsonDate(category.deletedAt),
    createdAt: category.createdAt.toISOString(),
    updatedAt: category.updatedAt.toISOString(),
  };
}

function existingToData(
  collection: SyncCollection,
  existing: Booking | Expense | ExpenseCategory,
): Record<string, unknown> {
  if (collection === 'bookings') return bookingToData(existing as Booking);
  if (collection === 'expenses') return expenseToData(existing as Expense);
  return expenseCategoryToData(existing as ExpenseCategory);
}

function conflictResult(
  collection: SyncCollection,
  id: string,
  existing: Booking | Expense | ExpenseCategory,
): ChangeResult {
  return {
    collection,
    id,
    ok: false,
    code: 'CONFLICT',
    message: 'The server copy is newer',
    serverUpdatedAt: existing.updatedAt.toISOString(),
    data: existingToData(collection, existing),
  };
}

function validationResult(
  collection: SyncCollection,
  id: string,
  error: z.ZodError,
): ChangeResult {
  return {
    collection,
    id,
    ok: false,
    code: 'VALIDATION_ERROR',
    message: 'Invalid sync payload',
    details: error.issues,
  };
}

function foreignIdResult(collection: SyncCollection, id: string): ChangeResult {
  return {
    collection,
    id,
    ok: false,
    code: 'FORBIDDEN',
    message: 'This record belongs to another account',
  };
}

async function applyBookingChange(
  ownerId: string,
  change: z.infer<typeof changeSchema>,
): Promise<ChangeResult> {
  const parsed = bookingDataSchema.safeParse(change.data);
  if (!parsed.success) return validationResult('bookings', change.id, parsed.error);

  const data = parsed.data;
  const incomingUpdatedAt = new Date(change.updatedAt);
  const existing = await BookingModel.findById(change.id);

  if (existing && existing.ownerId !== ownerId) {
    return foreignIdResult('bookings', change.id);
  }
  if (existing) {
    if (existing.updatedAt.getTime() > incomingUpdatedAt.getTime()) {
      return conflictResult('bookings', change.id, existing);
    }
    if (existing.updatedAt.getTime() === incomingUpdatedAt.getTime()) {
      return { collection: 'bookings', id: change.id, ok: true, status: 'applied' };
    }
  }

  const status: BookingStatus = data.status;
  const endTime = endTimeFor(data.startTime, data.durationMinutes);
  const cancelledNow = status === 'cancelled' && existing?.status !== 'cancelled';
  const fields = {
    teamName: data.teamName,
    phone: nullIfBlank(data.phone),
    date: data.date,
    startTime: data.startTime,
    durationMinutes: data.durationMinutes,
    endTime,
    price: data.price,
    deposit: data.deposit ?? null,
    depositRefunded: data.depositRefunded ?? null,
    status,
    completedAt: data.completedAt ? new Date(data.completedAt) : null,
    cancelledAt: data.cancelledAt ? new Date(data.cancelledAt) : null,
    note: nullIfBlank(data.note),
    updatedAt: incomingUpdatedAt,
  };

  const persist = async (): Promise<ChangeResult> => {
    if (status !== 'cancelled') {
      await autoArchiveStaleOnlineBookings(ownerId, new Date());
      const [conflict, holdConflict] = await Promise.all([
        findConflictingBooking(
          ownerId,
          { date: data.date, startTime: data.startTime, endTime },
          change.id,
        ),
        findConflictingOnlineHold(
          ownerId,
          { date: data.date, startTime: data.startTime, endTime },
          existing?.onlineBookingId ?? undefined,
        ),
      ]);
      if (conflict) {
        return {
          collection: 'bookings',
          id: change.id,
          ok: false,
          code: 'SLOT_TAKEN',
          message: 'This time slot is already booked',
          details: {
            id: conflict._id,
            startTime: conflict.startTime,
            endTime: conflict.endTime,
          },
        };
      }
      if (holdConflict) {
        return {
          collection: 'bookings',
          id: change.id,
          ok: false,
          code: 'SLOT_TAKEN',
          message: 'This time slot is already booked or held',
          details: {
            startTime: holdConflict.startTime,
            endTime: holdConflict.endTime,
          },
        };
      }
    }

    try {
      if (existing) {
        existing.set(fields);
        if (cancelledNow) existing.cancelledBy = 'owner';
        await existing.save({ timestamps: false });
      } else {
        const created = new BookingModel({
          _id: change.id,
          ownerId,
          ...fields,
          source: 'manual',
          paymentStatus: 'unpaid',
          paidAmount: 0,
          cancelledBy: status === 'cancelled' ? 'owner' : null,
          onlineBookingId: null,
          createdAt: data.createdAt ? new Date(data.createdAt) : incomingUpdatedAt,
        });
        await created.save({ timestamps: false });
      }
    } catch (error) {
      if (isDuplicateSlot(error)) {
        return {
          collection: 'bookings',
          id: change.id,
          ok: false,
          code: 'SLOT_TAKEN',
          message: 'This time slot is already booked',
        };
      }
      throw error;
    }

    return { collection: 'bookings', id: change.id, ok: true, status: 'applied' };
  };

  const outcome =
    status === 'cancelled'
      ? await persist()
      : await withSlotLock(ownerId, data.date, persist);
  if (!outcome.ok) return outcome;

  // Keep the customer-facing online request/ticket in sync with owner edits
  // and cancellations made from the app (which arrive through sync push).
  if (existing?.onlineBookingId) {
    const onlineUpdate: Record<string, unknown> = {
      teamName: data.teamName,
      phone: nullIfBlank(data.phone),
      date: data.date,
      startTime: data.startTime,
      durationMinutes: data.durationMinutes,
      endTime,
      price: data.price,
    };
    if (cancelledNow) {
      onlineUpdate.status = 'cancelled';
      onlineUpdate.cancelledAt = fields.cancelledAt ?? new Date();
      onlineUpdate.cancelledBy = 'owner';
    }
    await OnlineBookingModel.updateOne(
      { _id: existing.onlineBookingId, ownerId },
      { $set: onlineUpdate },
    );
  }

  return outcome;
}

async function applyExpenseChange(
  ownerId: string,
  change: z.infer<typeof changeSchema>,
): Promise<ChangeResult> {
  const parsed = expenseDataSchema.safeParse(change.data);
  if (!parsed.success) return validationResult('expenses', change.id, parsed.error);

  const data = parsed.data;
  const incomingUpdatedAt = new Date(change.updatedAt);
  const existing = await ExpenseModel.findById(change.id);

  if (existing && existing.ownerId !== ownerId) {
    return foreignIdResult('expenses', change.id);
  }
  if (existing) {
    if (existing.updatedAt.getTime() > incomingUpdatedAt.getTime()) {
      return conflictResult('expenses', change.id, existing);
    }
    if (existing.updatedAt.getTime() === incomingUpdatedAt.getTime()) {
      return { collection: 'expenses', id: change.id, ok: true, status: 'applied' };
    }
  }

  const deletedAt =
    change.op === 'delete'
      ? new Date(data.deletedAt ?? change.updatedAt)
      : data.deletedAt
        ? new Date(data.deletedAt)
        : null;

  const fields = {
    date: data.date,
    category: data.category,
    amount: data.amount,
    note: nullIfBlank(data.note),
    deletedAt,
    updatedAt: incomingUpdatedAt,
  };

  if (existing) {
    existing.set(fields);
    await existing.save({ timestamps: false });
  } else {
    const created = new ExpenseModel({
      _id: change.id,
      ownerId,
      ...fields,
      createdAt: data.createdAt ? new Date(data.createdAt) : incomingUpdatedAt,
    });
    await created.save({ timestamps: false });
  }

  return { collection: 'expenses', id: change.id, ok: true, status: 'applied' };
}

async function applyExpenseCategoryChange(
  ownerId: string,
  change: z.infer<typeof changeSchema>,
): Promise<ChangeResult> {
  const parsed = expenseCategoryDataSchema.safeParse(change.data);
  if (!parsed.success) {
    return validationResult('expenseCategories', change.id, parsed.error);
  }

  const data = parsed.data;
  const incomingUpdatedAt = new Date(change.updatedAt);
  const existing = await ExpenseCategoryModel.findById(change.id);

  if (existing && existing.ownerId !== ownerId) {
    return foreignIdResult('expenseCategories', change.id);
  }
  if (existing) {
    if (existing.updatedAt.getTime() > incomingUpdatedAt.getTime()) {
      return conflictResult('expenseCategories', change.id, existing);
    }
    if (existing.updatedAt.getTime() === incomingUpdatedAt.getTime()) {
      return { collection: 'expenseCategories', id: change.id, ok: true, status: 'applied' };
    }
  }

  const deletedAt =
    change.op === 'delete'
      ? new Date(data.deletedAt ?? change.updatedAt)
      : data.deletedAt
        ? new Date(data.deletedAt)
        : null;

  const fields = {
    name: data.name,
    deletedAt,
    updatedAt: incomingUpdatedAt,
  };

  if (existing) {
    existing.set(fields);
    await existing.save({ timestamps: false });
  } else {
    const created = new ExpenseCategoryModel({
      _id: change.id,
      ownerId,
      ...fields,
      createdAt: data.createdAt ? new Date(data.createdAt) : incomingUpdatedAt,
    });
    await created.save({ timestamps: false });
  }

  return { collection: 'expenseCategories', id: change.id, ok: true, status: 'applied' };
}

function isDuplicateSlot(error: unknown): boolean {
  return (
    typeof error === 'object' &&
    error !== null &&
    'code' in error &&
    (error as { code?: unknown }).code === 11000
  );
}

export const syncRouter = Router();

syncRouter.use(requireAuth);

/**
 * Applies queued local changes. Last-write-wins on `updatedAt`; a retry with
 * the same timestamp is idempotent. Conflict responses carry the server copy
 * so the client can overwrite its local row in the same pass.
 *
 * Blocked while the subscription is expired or the account is suspended.
 */
syncRouter.post('/push', requireActiveSubscription, async (request, response) => {
  const ownerId = request.auth!.sub;
  const body = parse(pushSchema, request.body);
  const results: ChangeResult[] = [];

  for (const change of body.changes) {
    if (change.collection === 'bookings' && change.op === 'delete') {
      results.push({
        collection: change.collection,
        id: change.id,
        ok: false,
        code: 'VALIDATION_ERROR',
        message: 'Bookings are cancelled, never deleted',
      });
      continue;
    }

    if (change.collection === 'bookings') {
      results.push(await applyBookingChange(ownerId, change));
    } else if (change.collection === 'expenses') {
      results.push(await applyExpenseChange(ownerId, change));
    } else {
      results.push(await applyExpenseCategoryChange(ownerId, change));
    }
  }

  response.json({
    results,
    serverTime: new Date().toISOString(),
    deviceId: body.deviceId,
  });
});

/**
 * Returns every booking/expense of the logged-in owner changed after `since`.
 * Read-only download stays available for expired/suspended accounts so the
 * owner can still view their existing records.
 */
syncRouter.get('/pull', async (request, response) => {
  const ownerId = request.auth!.sub;
  const query = parse(pullSchema, request.query);
  await autoCompleteExpiredBookings(new Date(), ownerId);
  await autoArchiveStaleOnlineBookings(ownerId);

  const since = query.since ? new Date(query.since) : new Date(0);
  const [bookings, expenses, categories, onlineBookings] = await Promise.all([
    BookingModel.find({ ownerId, updatedAt: { $gt: since } })
      .sort({ updatedAt: 1 })
      .limit(query.limit)
      .lean<Booking[]>(),
    ExpenseModel.find({ ownerId, updatedAt: { $gt: since } })
      .sort({ updatedAt: 1 })
      .limit(query.limit)
      .lean<Expense[]>(),
    ExpenseCategoryModel.find({ ownerId, updatedAt: { $gt: since } })
      .sort({ updatedAt: 1 })
      .limit(query.limit)
      .lean<ExpenseCategory[]>(),
    OnlineBookingModel.find({ ownerId, updatedAt: { $gt: since } })
      .sort({ updatedAt: 1 })
      .limit(query.limit)
      .lean<OnlineBooking[]>(),
  ]);

  const changes = [
    ...bookings.map((booking) => ({
      collection: 'bookings' as const,
      op: booking.createdAt > since ? ('create' as const) : ('update' as const),
      id: booking._id,
      data: bookingToData(booking),
      updatedAt: booking.updatedAt.toISOString(),
    })),
    ...expenses.map((expense) => ({
      collection: 'expenses' as const,
      op: expense.deletedAt
        ? ('delete' as const)
        : expense.createdAt > since
          ? ('create' as const)
          : ('update' as const),
      id: expense._id,
      data: expenseToData(expense),
      updatedAt: expense.updatedAt.toISOString(),
    })),
    ...categories.map((category) => ({
      collection: 'expenseCategories' as const,
      op: category.deletedAt
        ? ('delete' as const)
        : category.createdAt > since
          ? ('create' as const)
          : ('update' as const),
      id: category._id,
      data: expenseCategoryToData(category),
      updatedAt: category.updatedAt.toISOString(),
    })),
    ...onlineBookings.map((online) => ({
      collection: 'onlineBookings' as const,
      op: online.deletedAt
        ? ('delete' as const)
        : online.createdAt > since
          ? ('create' as const)
          : ('update' as const),
      id: online._id,
      data: ownerOnlineBooking(online),
      updatedAt: online.updatedAt.toISOString(),
    })),
  ].sort((left, right) => left.updatedAt.localeCompare(right.updatedAt));

  let take = Math.min(changes.length, query.limit);
  while (take < changes.length && changes[take].updatedAt === changes[take - 1].updatedAt) {
    take += 1;
  }

  const page = changes.slice(0, take);
  const hasMore = take < changes.length;

  response.json({
    changes: page,
    hasMore,
    nextSince: page.length > 0 ? page[page.length - 1].updatedAt : (query.since ?? null),
    serverTime: new Date().toISOString(),
    deviceId: query.deviceId,
  });
});
