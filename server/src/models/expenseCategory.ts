import { Schema, model, models, type HydratedDocument } from 'mongoose';

/** Owner-defined expense category (defaults are built into the app). */
export interface ExpenseCategory {
  _id: string;
  ownerId: string;
  name: string;
  deletedAt: Date | null;
  createdAt: Date;
  updatedAt: Date;
}

export type ExpenseCategoryDocument = HydratedDocument<ExpenseCategory>;

const expenseCategorySchema = new Schema<ExpenseCategory>(
  {
    _id: { type: String, required: true },
    ownerId: { type: String, required: true, index: true },
    name: { type: String, required: true, trim: true, maxlength: 60 },
    deletedAt: { type: Date, default: null },
  },
  { timestamps: true, versionKey: false },
);

expenseCategorySchema.index({ ownerId: 1, deletedAt: 1 });
expenseCategorySchema.index({ ownerId: 1, updatedAt: 1 });

export const ExpenseCategoryModel =
  (models.ExpenseCategory as typeof import('mongoose').Model<ExpenseCategory>) ??
  model<ExpenseCategory>('ExpenseCategory', expenseCategorySchema);
