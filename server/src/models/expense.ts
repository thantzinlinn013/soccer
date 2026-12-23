import { Schema, model, models, type HydratedDocument } from 'mongoose';

export const EXPENSE_CATEGORIES = [
  'electricity',
  'water',
  'maintenance',
  'staff',
  'football',
] as const;
const UUID_PATTERN = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

/** Default key or a custom category id (UUID) created on a device. */
export function isValidExpenseCategory(value: string): boolean {
  return (
    (EXPENSE_CATEGORIES as readonly string[]).includes(value) ||
    UUID_PATTERN.test(value)
  );
}

export type ExpenseTotals = Record<string, number>;

export interface Expense {
  _id: string;
  ownerId: string;
  date: string;
  category: string;
  amount: number;
  note: string | null;
  deletedAt: Date | null;
  createdAt: Date;
  updatedAt: Date;
}

export type ExpenseDocument = HydratedDocument<Expense>;

const expenseSchema = new Schema<Expense>(
  {
    _id: { type: String, required: true },
    ownerId: { type: String, required: true },
    date: { type: String, required: true },
    category: {
      type: String,
      required: true,
      validate: {
        validator: isValidExpenseCategory,
        message: 'Invalid expense category',
      },
    },
    amount: { type: Number, required: true },
    note: { type: String, default: null },
    deletedAt: { type: Date, default: null },
  },
  {
    timestamps: true,
    versionKey: false,
    toJSON: {
      transform: (_document, returned) => {
        delete (returned as Record<string, unknown>).__v;
        return returned;
      },
    },
  },
);

expenseSchema.index({ ownerId: 1, date: 1 });
expenseSchema.index({ ownerId: 1, date: 1, category: 1 });
expenseSchema.index({ ownerId: 1, deletedAt: 1 });
expenseSchema.index({ ownerId: 1, updatedAt: 1 });

export const ExpenseModel =
  (models.Expense as typeof import('mongoose').Model<Expense>) ??
  model<Expense>('Expense', expenseSchema);

export function emptyExpenseTotals(): ExpenseTotals {
  return {
    electricity: 0,
    water: 0,
    maintenance: 0,
    staff: 0,
    football: 0,
  };
}
