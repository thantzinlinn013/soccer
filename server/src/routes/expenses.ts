import { randomUUID } from 'node:crypto';
import { Router } from 'express';
import { z } from 'zod';
import { ApiError, notFound } from '../errors';
import { requireActiveSubscription, requireAuth } from '../middleware/auth';
import { ExpenseModel, isValidExpenseCategory, type Expense } from '../models/expense';
import { isValidDate } from '../utils/time';
import { parse } from '../utils/validation';

const dateSchema = z.string().refine(isValidDate, 'Use a valid YYYY-MM-DD date');
const noteSchema = z.string().trim().max(500).nullable().optional();
const categorySchema = z
  .string()
  .refine(isValidExpenseCategory, 'Use a valid expense category');

const createSchema = z
  .object({
    _id: z.string().uuid().optional(),
    date: dateSchema,
    category: categorySchema,
    amount: z.number().int().positive(),
    note: noteSchema,
  })
  .strict();

const patchSchema = z
  .object({
    date: dateSchema.optional(),
    category: categorySchema.optional(),
    amount: z.number().int().positive().optional(),
    note: noteSchema,
  })
  .strict()
  .refine((body) => Object.keys(body).length > 0, {
    message: 'At least one field is required',
  });

const listSchema = z
  .object({
    from: dateSchema.optional(),
    to: dateSchema.optional(),
    category: categorySchema.optional(),
    page: z.coerce.number().int().min(1).default(1),
    limit: z.coerce.number().int().min(1).max(200).default(50),
  })
  .strict();

function nullIfBlank(value: string | null | undefined): string | null {
  if (value === undefined || value === null) return null;
  const trimmed = value.trim();
  return trimmed.length === 0 ? null : trimmed;
}

export const expensesRouter = Router();

expensesRouter.use(requireAuth);

expensesRouter.get('/', async (request, response) => {
  const ownerId = request.auth!.sub;
  const query = parse(listSchema, request.query);

  const filter: Record<string, unknown> = { ownerId, deletedAt: null };
  if (query.from || query.to) {
    filter.date = {
      ...(query.from ? { $gte: query.from } : {}),
      ...(query.to ? { $lte: query.to } : {}),
    };
  }
  if (query.category) filter.category = query.category;

  const [items, total] = await Promise.all([
    ExpenseModel.find(filter)
      .sort({ date: -1, createdAt: -1 })
      .skip((query.page - 1) * query.limit)
      .limit(query.limit)
      .lean<Expense[]>(),
    ExpenseModel.countDocuments(filter),
  ]);

  response.json({ items, total, page: query.page, limit: query.limit });
});

expensesRouter.post('/', requireActiveSubscription, async (request, response) => {
  const ownerId = request.auth!.sub;
  const body = parse(createSchema, request.body);

  const expense = await ExpenseModel.create({
    _id: body._id ?? randomUUID(),
    ownerId,
    date: body.date,
    category: body.category,
    amount: body.amount,
    note: nullIfBlank(body.note),
    deletedAt: null,
  });

  response.status(201).json(expense);
});

expensesRouter.patch('/:id', requireActiveSubscription, async (request, response) => {
  const ownerId = request.auth!.sub;
  const body = parse(patchSchema, request.body);
  const expense = await ExpenseModel.findOne({ _id: request.params.id, ownerId });
  if (!expense) throw notFound('Expense not found');

  if (expense.deletedAt !== null) {
    throw new ApiError(409, 'DELETED_CANNOT_EDIT', 'A deleted expense cannot be edited');
  }

  if (body.date !== undefined) expense.date = body.date;
  if (body.category !== undefined) expense.category = body.category;
  if (body.amount !== undefined) expense.amount = body.amount;
  if (body.note !== undefined) expense.note = nullIfBlank(body.note);

  await expense.save();
  response.json(expense);
});

/** Soft delete: the tombstone is kept so sync can propagate it. */
expensesRouter.delete('/:id', requireActiveSubscription, async (request, response) => {
  const ownerId = request.auth!.sub;
  const expense = await ExpenseModel.findOne({ _id: request.params.id, ownerId });
  if (!expense) throw notFound('Expense not found');

  if (expense.deletedAt === null) {
    expense.deletedAt = new Date();
    await expense.save();
  }

  response.json({ ok: true, deletedAt: expense.deletedAt?.toISOString() });
});
