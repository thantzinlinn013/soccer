import { Schema, model, models, type HydratedDocument } from 'mongoose';

export const PAYMENT_PLANS = ['monthly', 'yearly'] as const;
export type PaymentPlan = (typeof PAYMENT_PLANS)[number];

export const PAYMENT_METHODS = ['kbzpay', 'wavepay', 'bank'] as const;
export type PaymentMethod = (typeof PAYMENT_METHODS)[number];

export const PAYMENT_STATUSES = ['pending', 'approved', 'rejected'] as const;
export type PaymentStatus = (typeof PAYMENT_STATUSES)[number];

export interface Payment {
  _id: string;
  ownerId: string;
  plan: PaymentPlan;
  amount: number;
  method: PaymentMethod;
  senderPhone: string;
  reference: string | null;
  note: string | null;
  status: PaymentStatus;
  reviewNote: string | null;
  reviewedAt: Date | null;
  createdAt: Date;
  updatedAt: Date;
}

export type PaymentDocument = HydratedDocument<Payment>;

const paymentSchema = new Schema<Payment>(
  {
    _id: { type: String, required: true },
    ownerId: { type: String, required: true, index: true },
    plan: { type: String, enum: PAYMENT_PLANS, required: true },
    amount: { type: Number, required: true },
    method: { type: String, enum: PAYMENT_METHODS, required: true },
    senderPhone: { type: String, required: true },
    reference: { type: String, default: null },
    note: { type: String, default: null },
    status: { type: String, enum: PAYMENT_STATUSES, default: 'pending' },
    reviewNote: { type: String, default: null },
    reviewedAt: { type: Date, default: null },
  },
  { timestamps: true, versionKey: false },
);

paymentSchema.index({ status: 1, createdAt: -1 });
paymentSchema.index({ ownerId: 1, createdAt: -1 });

export const PaymentModel =
  (models.Payment as typeof import('mongoose').Model<Payment>) ??
  model<Payment>('Payment', paymentSchema);

export interface PublicPayment {
  id: string;
  ownerId: string;
  plan: PaymentPlan;
  amount: number;
  method: PaymentMethod;
  senderPhone: string;
  reference: string | null;
  note: string | null;
  status: PaymentStatus;
  reviewNote: string | null;
  reviewedAt: string | null;
  createdAt: string;
}

export function publicPayment(payment: Payment): PublicPayment {
  return {
    id: payment._id,
    ownerId: payment.ownerId,
    plan: payment.plan,
    amount: payment.amount,
    method: payment.method,
    senderPhone: payment.senderPhone,
    reference: payment.reference,
    note: payment.note,
    status: payment.status,
    reviewNote: payment.reviewNote,
    reviewedAt: payment.reviewedAt ? payment.reviewedAt.toISOString() : null,
    createdAt: payment.createdAt.toISOString(),
  };
}
