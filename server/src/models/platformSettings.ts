import { Schema, model, models, type HydratedDocument } from 'mongoose';

export const PLATFORM_SETTINGS_ID = 'platform-settings';

export interface PlatformSettings {
  _id: string;
  monthlyPrice: number;
  yearlyPrice: number;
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

const platformSettingsSchema = new Schema<PlatformSettings>(
  {
    _id: { type: String, required: true },
    monthlyPrice: { type: Number, default: 0 },
    yearlyPrice: { type: Number, default: 0 },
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

export interface PublicPlatformInfo {
  monthlyPrice: number;
  yearlyPrice: number;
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
