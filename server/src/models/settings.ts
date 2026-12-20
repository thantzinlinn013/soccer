import { Schema, model, models, type HydratedDocument } from 'mongoose';

export const SETTINGS_ID = 'app-settings';
export const SUPPORTED_LANGUAGES = ['my', 'en'] as const;
export type Language = (typeof SUPPORTED_LANGUAGES)[number];

export interface Settings {
  _id: string;
  pinHash: string;
  pinSalt: string;
  pinUpdatedAt: Date;
  recoveryCodeHash: string;
  recoveryCodeSalt: string;
  recoveryCodeCreatedAt: Date;
  biometricEnabled: boolean;
  currency: string;
  slotMinutes: number;
  defaultPrice: number | null;
  language: Language;
  ownerPhone: string | null;
  schemaVersion: number;
  failedAttempts: number;
  lockUntil: Date | null;
  createdAt: Date;
  updatedAt: Date;
}

export type SettingsDocument = HydratedDocument<Settings>;

const settingsSchema = new Schema<Settings>(
  {
    _id: { type: String, required: true },
    pinHash: { type: String, required: true },
    pinSalt: { type: String, default: '' },
    pinUpdatedAt: { type: Date, required: true },
    recoveryCodeHash: { type: String, required: true },
    recoveryCodeSalt: { type: String, default: '' },
    recoveryCodeCreatedAt: { type: Date, required: true },
    biometricEnabled: { type: Boolean, default: false },
    currency: { type: String, default: 'MMK' },
    slotMinutes: { type: Number, default: 60 },
    defaultPrice: { type: Number, default: null },
    language: { type: String, enum: SUPPORTED_LANGUAGES, default: 'my' },
    ownerPhone: { type: String, default: null, maxlength: 30 },
    schemaVersion: { type: Number, default: 1 },
    failedAttempts: { type: Number, default: 0 },
    lockUntil: { type: Date, default: null },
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

export const SettingsModel =
  (models.Settings as typeof import('mongoose').Model<Settings>) ??
  model<Settings>('Settings', settingsSchema);

export interface PublicSettings {
  currency: string;
  slotMinutes: number;
  defaultPrice: number | null;
  language: Language;
  ownerPhone: string | null;
  biometricEnabled: boolean;
  schemaVersion: number;
}

export function publicSettings(settings: Settings): PublicSettings {
  return {
    currency: settings.currency,
    slotMinutes: settings.slotMinutes,
    defaultPrice: settings.defaultPrice,
    language: settings.language,
    ownerPhone: settings.ownerPhone?.trim() || null,
    biometricEnabled: settings.biometricEnabled,
    schemaVersion: settings.schemaVersion,
  };
}
