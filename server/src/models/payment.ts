import { Schema, model, models, type HydratedDocument } from 'mongoose';

export const PAYMENT_PLANS = ['monthly', 'yearly'] as const;
export type PaymentPlan = string;

export const PAYMENT_METHODS = ['kbzpay', 'wavepay', 'bank'] as const;
export type PaymentMethod = (typeof PAYMENT_METHODS)[number];

export const PAYMENT_STATUSES = ['pending', 'approved', 'rejected'] as const;
export type PaymentStatus = (typeof PAYMENT_STATUSES)[number];

export interface Payment {
  _id: string;
  ownerId: string;
  plan: PaymentPlan;
  durationMonths: number;
  amount: number;
  method: PaymentMethod;
  senderPhone: string;
  senderName: string;
  reference: string | null;
  note: string | null;
  status: PaymentStatus;
  reviewNote: string | null;
  reviewedAt: Date | null;
  deletedByOwnerAt: Date | null;
  createdAt: Date;
  updatedAt: Date;
}

export type PaymentDocument = HydratedDocument<Payment>;

const paymentSchema = new Schema<Payment>(
  {
    _id: { type: String, required: true },
    ownerId: { type: String, required: true, index: true },
    plan: { type: String, required: true, trim: true, maxlength: 64 },
    durationMonths: { type: Number, default: 0 },
    amount: { type: Number, required: true },
    method: { type: String, enum: PAYMENT_METHODS, required: true },
    senderPhone: { type: String, required: true },
    senderName: { type: String, default: '', trim: true, maxlength: 100 },
    reference: { type: String, default: null },
    note: { type: String, default: null },
    status: { type: String, enum: PAYMENT_STATUSES, default: 'pending' },
    reviewNote: { type: String, default: null },
    reviewedAt: { type: Date, default: null },
    deletedByOwnerAt: { type: Date, default: null },
  },
  { timestamps: true, versionKey: false },
);

paymentSchema.index({ status: 1, createdAt: -1 });
paymentSchema.index({ ownerId: 1, createdAt: -1 });
paymentSchema.index({ ownerId: 1, status: 1 });
// One pending notice per owner at a time (race-safe guard).
paymentSchema.index(
  { ownerId: 1 },
  {
    name: 'owner_pending_payment_unique',
    unique: true,
    partialFilterExpression: { status: 'pending' },
  },
);

export const PaymentModel =
  (models.Payment as typeof import('mongoose').Model<Payment>) ??
  model<Payment>('Payment', paymentSchema);

export interface PublicPayment {
  id: string;
  ownerId: string;
  plan: PaymentPlan;
  durationMonths: number;
  amount: number;
  method: PaymentMethod;
  senderPhone: string;
  senderName: string;
  reference: string | null;
  note: string | null;
  status: PaymentStatus;
  reviewNote: string | null;
  reviewedAt: string | null;
  deletedByOwnerAt: string | null;
  createdAt: string;
}

export function paymentDurationMonths(payment: Pick<Payment, 'plan' | 'durationMonths'>): number {
  if (payment.durationMonths && payment.durationMonths > 0) return payment.durationMonths;
  return payment.plan === 'yearly' ? 12 : 1;
}

export function publicPayment(payment: Payment): PublicPayment {
  return {
    id: payment._id,
    ownerId: payment.ownerId,
    plan: payment.plan,
    durationMonths: paymentDurationMonths(payment),
    amount: payment.amount,
    method: payment.method,
    senderPhone: payment.senderPhone,
    senderName: payment.senderName ?? '',
    reference: payment.reference,
    note: payment.note,
    status: payment.status,
    reviewNote: payment.reviewNote,
    reviewedAt: payment.reviewedAt ? payment.reviewedAt.toISOString() : null,
    deletedByOwnerAt: payment.deletedByOwnerAt
      ? payment.deletedByOwnerAt.toISOString()
      : null,
    createdAt: payment.createdAt.toISOString(),
  };
}
