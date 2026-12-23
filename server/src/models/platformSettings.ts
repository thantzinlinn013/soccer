import { Schema, model, models, type HydratedDocument } from 'mongoose';

export const PLATFORM_SETTINGS_ID = 'platform-settings';

export interface PlatformPlan {
  id: string;
  durationMonths: number;
  price: number;
}

export interface PlatformSettings {
  _id: string;
  monthlyPrice: number;
  yearlyPrice: number;
  plans: PlatformPlan[];
  kbzpayName: string;
  kbzpayPhone: string;
  wavepayName: string;
  wavepayPhone: string;
  bankName: string;
  bankAccountName: string;
  bankAccountNumber: string;
  instructions: string;
  createdAt: Date;
  updatedAt: Date;
}

export type PlatformSettingsDocument = HydratedDocument<PlatformSettings>;

const planSchema = new Schema<PlatformPlan>(
  {
    id: { type: String, required: true, trim: true, maxlength: 64 },
    durationMonths: { type: Number, required: true, min: 1, max: 120 },
    price: { type: Number, required: true, min: 0 },
  },
  { _id: false },
);

const platformSettingsSchema = new Schema<PlatformSettings>(
  {
    _id: { type: String, required: true },
    monthlyPrice: { type: Number, default: 0 },
    yearlyPrice: { type: Number, default: 0 },
    plans: { type: [planSchema], default: [] },
    kbzpayName: { type: String, default: '' },
    kbzpayPhone: { type: String, default: '' },
    wavepayName: { type: String, default: '' },
    wavepayPhone: { type: String, default: '' },
    bankName: { type: String, default: '' },
    bankAccountName: { type: String, default: '' },
    bankAccountNumber: { type: String, default: '' },
    instructions: { type: String, default: '' },
  },
  { timestamps: true, versionKey: false },
);

export const PlatformSettingsModel =
  (models.PlatformSettings as typeof import('mongoose').Model<PlatformSettings>) ??
  model<PlatformSettings>('PlatformSettings', platformSettingsSchema);

/** Configured plans, falling back to the legacy monthly/yearly prices. */
export function effectivePlans(settings: PlatformSettings): PlatformPlan[] {
  const configured = (settings.plans ?? [])
    .filter((plan) => plan.price > 0 && plan.durationMonths > 0)
    .map((plan) => ({
      id: plan.id,
      durationMonths: plan.durationMonths,
      price: plan.price,
    }))
    .sort((left, right) => left.durationMonths - right.durationMonths);

  if (configured.length > 0) return configured;

  const legacy: PlatformPlan[] = [];
  if (settings.monthlyPrice > 0) {
    legacy.push({ id: 'monthly', durationMonths: 1, price: settings.monthlyPrice });
  }
  if (settings.yearlyPrice > 0) {
    legacy.push({ id: 'yearly', durationMonths: 12, price: settings.yearlyPrice });
  }
  return legacy;
}

/** Per-month rate used for owner-entered custom months (1-month plan price). */
export function monthlyUnitPrice(settings: PlatformSettings): number {
  const oneMonth = effectivePlans(settings).find(
    (plan) => plan.durationMonths === 1 && plan.price > 0,
  );
  if (oneMonth) return oneMonth.price;
  return settings.monthlyPrice > 0 ? settings.monthlyPrice : 0;
}

export interface PublicPlatformInfo {
  monthlyPrice: number;
  yearlyPrice: number;
  plans: PlatformPlan[];
  kbzpayName: string;
  kbzpayPhone: string;
  wavepayName: string;
  wavepayPhone: string;
  bankName: string;
  bankAccountName: string;
  bankAccountNumber: string;
  instructions: string;
}

export function publicPlatformInfo(settings: PlatformSettings): PublicPlatformInfo {
  return {
    monthlyPrice: settings.monthlyPrice,
    yearlyPrice: settings.yearlyPrice,
    plans: effectivePlans(settings),
    kbzpayName: settings.kbzpayName,
    kbzpayPhone: settings.kbzpayPhone,
    wavepayName: settings.wavepayName,
    wavepayPhone: settings.wavepayPhone,
    bankName: settings.bankName,
    bankAccountName: settings.bankAccountName,
    bankAccountNumber: settings.bankAccountNumber,
    instructions: settings.instructions,
  };
}

export function defaultPlatformSettings(): PlatformSettings {
  const now = new Date();
  return {
    _id: PLATFORM_SETTINGS_ID,
    monthlyPrice: 0,
    yearlyPrice: 0,
    plans: [],
    kbzpayName: '',
    kbzpayPhone: '',
    wavepayName: '',
    wavepayPhone: '',
    bankName: '',
    bankAccountName: '',
    bankAccountNumber: '',
    instructions: '',
    createdAt: now,
    updatedAt: now,
  };
}

export async function getPlatformSettings(): Promise<PlatformSettings> {
  const existing = await PlatformSettingsModel.findById(PLATFORM_SETTINGS_ID);
  if (existing) return existing.toObject();

  const created = await PlatformSettingsModel.findOneAndUpdate(
    { _id: PLATFORM_SETTINGS_ID },
    { $setOnInsert: { _id: PLATFORM_SETTINGS_ID } },
    { upsert: true, returnDocument: 'after', setDefaultsOnInsert: true },
  );
  return created!.toObject();
}
