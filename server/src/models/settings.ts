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
  /** Whether the public page accepts prepaid online bookings. */
  onlineBookingEnabled: boolean;
  /** Online booking price; null falls back to defaultPrice / 15000. */
  onlineBookingPrice: number | null;
  paymentAccountName: string | null;
  paymentAccountPhone: string | null;
  /** Owner's MMQR image (data URL or https URL), shown to customers. */
  paymentQrImage: string | null;
  paymentInstructions: string | null;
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
    onlineBookingEnabled: { type: Boolean, default: false },
    onlineBookingPrice: { type: Number, default: null, min: 0 },
    paymentAccountName: { type: String, default: null, maxlength: 100 },
    paymentAccountPhone: { type: String, default: null, maxlength: 30 },
    // Compressed image data URL (or https URL); keep bounded so settings stay light.
    paymentQrImage: { type: String, default: null, maxlength: 600_000 },
    paymentInstructions: { type: String, default: null, maxlength: 500 },
    schemaVersion: { type: Number, default: 3 },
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
  onlineBookingEnabled: boolean;
  onlineBookingPrice: number | null;
  effectiveOnlineBookingPrice: number;
  paymentAccountName: string | null;
  paymentAccountPhone: string | null;
  paymentQrImage: string | null;
  paymentInstructions: string | null;
  schemaVersion: number;
}

export const DEFAULT_ONLINE_BOOKING_PRICE = 15000;

export function effectiveOnlineBookingPrice(
  settings: Pick<Settings, 'onlineBookingPrice' | 'defaultPrice'>,
): number {
  if (settings.onlineBookingPrice !== null && settings.onlineBookingPrice !== undefined) {
    return settings.onlineBookingPrice;
  }
  if (settings.defaultPrice !== null && settings.defaultPrice !== undefined) {
    return settings.defaultPrice;
  }
  return DEFAULT_ONLINE_BOOKING_PRICE;
}

export function publicSettings(settings: Settings): PublicSettings {
  return {
    currency: settings.currency,
    slotMinutes: settings.slotMinutes,
    defaultPrice: settings.defaultPrice,
    language: settings.language,
    ownerPhone: settings.ownerPhone?.trim() || null,
    onlineBookingEnabled: settings.onlineBookingEnabled ?? false,
    onlineBookingPrice: settings.onlineBookingPrice ?? null,
    effectiveOnlineBookingPrice: effectiveOnlineBookingPrice(settings),
    paymentAccountName: settings.paymentAccountName?.trim() || null,
    paymentAccountPhone: settings.paymentAccountPhone?.trim() || null,
    paymentQrImage: settings.paymentQrImage ?? null,
    paymentInstructions: settings.paymentInstructions?.trim() || null,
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
