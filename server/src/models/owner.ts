import { Schema, model, models, type HydratedDocument } from 'mongoose';

export const OWNER_STATUSES = ['active', 'suspended'] as const;
export type OwnerStatus = (typeof OWNER_STATUSES)[number];

export const OWNER_PLANS = ['trial', 'monthly', 'yearly'] as const;
export type OwnerPlan = (typeof OWNER_PLANS)[number];

export type OwnerAccess = 'active' | 'expired' | 'suspended';

export const TRIAL_DAYS = 7;
export const MONTHLY_DAYS = 30;
export const YEARLY_DAYS = 365;

export interface Owner {
  _id: string;
  phone: string;
  passwordHash: string;
  ownerName: string;
  fieldName: string;
  publicId: string;
  status: OwnerStatus;
  plan: OwnerPlan;
  planExpiresAt: Date;
  createdAt: Date;
  updatedAt: Date;
}

export type OwnerDocument = HydratedDocument<Owner>;

const ownerSchema = new Schema<Owner>(
  {
    _id: { type: String, required: true },
    phone: { type: String, required: true, unique: true },
    passwordHash: { type: String, required: true },
    ownerName: { type: String, required: true, trim: true },
    fieldName: { type: String, required: true, trim: true },
    publicId: { type: String, required: true, unique: true },
    status: { type: String, enum: OWNER_STATUSES, default: 'active' },
    plan: { type: String, enum: OWNER_PLANS, default: 'trial' },
    planExpiresAt: { type: Date, required: true },
  },
  {
    timestamps: true,
    versionKey: false,
  },
);

ownerSchema.index({ createdAt: -1 });

export const OwnerModel =
  (models.Owner as typeof import('mongoose').Model<Owner>) ??
  model<Owner>('Owner', ownerSchema);

/** Storage form: spaces, dashes and parentheses are cosmetic. */
export function normalizePhone(value: string): string {
  return value.replace(/[\s\-()]/g, '');
}

export function ownerAccess(owner: Owner, now = new Date()): OwnerAccess {
  if (owner.status === 'suspended') return 'suspended';
  return owner.planExpiresAt.getTime() > now.getTime() ? 'active' : 'expired';
}

export interface PublicOwner {
  id: string;
  phone: string;
  ownerName: string;
  fieldName: string;
  publicId: string;
  status: OwnerStatus;
  plan: OwnerPlan;
  planExpiresAt: string;
  access: OwnerAccess;
  trial: boolean;
}

export function publicOwner(owner: Owner, now = new Date()): PublicOwner {
  return {
    id: owner._id,
    phone: owner.phone,
    ownerName: owner.ownerName,
    fieldName: owner.fieldName,
    publicId: owner.publicId,
    status: owner.status,
    plan: owner.plan,
    planExpiresAt: owner.planExpiresAt.toISOString(),
    access: ownerAccess(owner, now),
    trial: owner.plan === 'trial',
  };
}

export function planDays(plan: Exclude<OwnerPlan, 'trial'>): number {
  return plan === 'yearly' ? YEARLY_DAYS : MONTHLY_DAYS;
}
