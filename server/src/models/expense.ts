import { Schema, model, models, type HydratedDocument } from 'mongoose';

export const EXPENSE_CATEGORIES = [
  'electricity',
  'water',
  'maintenance',
  'staff',
  'football',
] as const;
export type ExpenseCategory = (typeof EXPENSE_CATEGORIES)[number];

export type ExpenseTotals = Record<ExpenseCategory, number>;

export interface Expense {
  _id: string;
  ownerId: string;
  date: string;
  category: ExpenseCategory;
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
    category: { type: String, enum: EXPENSE_CATEGORIES, required: true },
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
