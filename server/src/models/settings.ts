import { Schema, model, models, type HydratedDocument } from 'mongoose';

export const SUPPORTED_LANGUAGES = ['my', 'en'] as const;
export type Language = (typeof SUPPORTED_LANGUAGES)[number];

/**
 * Per-owner settings. `_id` is the owner's id, so each owner has exactly one
 * settings document and tenant queries are a primary-key lookup.
 */
export interface Settings {
  _id: string;
  currency: string;
  slotMinutes: number;
  defaultPrice: number | null;
  language: Language;
  ownerPhone: string | null;
  schemaVersion: number;
  createdAt: Date;
  updatedAt: Date;
}

export type SettingsDocument = HydratedDocument<Settings>;

const settingsSchema = new Schema<Settings>(
  {
    _id: { type: String, required: true },
    currency: { type: String, default: 'MMK' },
    slotMinutes: { type: Number, default: 60 },
    defaultPrice: { type: Number, default: null },
    language: { type: String, enum: SUPPORTED_LANGUAGES, default: 'my' },
    ownerPhone: { type: String, default: null, maxlength: 30 },
    schemaVersion: { type: Number, default: 2 },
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
  schemaVersion: number;
}

export function publicSettings(settings: Settings): PublicSettings {
  return {
    currency: settings.currency,
    slotMinutes: settings.slotMinutes,
    defaultPrice: settings.defaultPrice,
    language: settings.language,
    ownerPhone: settings.ownerPhone?.trim() || null,
    schemaVersion: settings.schemaVersion,
  };
}

export async function getOrCreateSettings(ownerId: string): Promise<Settings> {
  const existing = await SettingsModel.findById(ownerId);
  if (existing) return existing.toObject();

  const created = await SettingsModel.findOneAndUpdate(
    { _id: ownerId },
    { $setOnInsert: { _id: ownerId } },
    { upsert: true, returnDocument: 'after', setDefaultsOnInsert: true },
  );
  return created!.toObject();
}
