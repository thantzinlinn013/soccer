import { Schema, model, models, type HydratedDocument } from 'mongoose';

export const PLATFORM_SETTINGS_ID = 'platform-settings';

/** Default platform admin contact channels shown to owners in the app. */
export const DEFAULT_ADMIN_CONTACT_PHONE = '09-450516036';
export const DEFAULT_ADMIN_TELEGRAM_URL = 'https://t.me/thant013';

/**
 * A subscription pricing location set by the admin: a Myanmar region/state and
 * township pair (e.g. Yangon Region · Hlaing). `monthlyPrice` 0 means the fee
 * has not been configured yet, so owners assigned to it cannot submit payments.
 */
export interface PlatformLocation {
  id: string;
  region: string;
  township: string;
  monthlyPrice: number;
}

export interface PlatformSettings {
  _id: string;
  locations: PlatformLocation[];
  /** One-time seed flag so admin can intentionally keep an empty location list. */
  locationsInitialized: boolean;
  adminContactPhone: string;
  adminTelegramUrl: string;
  adminContactNote: string;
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

/**
 * Starter Myanmar locations (region/state + major townships) seeded once.
 * Prices start unset (0); the admin sets each monthly fee in the web panel.
 */
export const DEFAULT_LOCATIONS: PlatformLocation[] = [
  { id: 'yangon-hlaing', region: 'Yangon Region', township: 'Hlaing', monthlyPrice: 0 },
  { id: 'yangon-mayangone', region: 'Yangon Region', township: 'Mayangone', monthlyPrice: 0 },
  { id: 'yangon-insein', region: 'Yangon Region', township: 'Insein', monthlyPrice: 0 },
  { id: 'yangon-north-dagon', region: 'Yangon Region', township: 'North Dagon', monthlyPrice: 0 },
  { id: 'yangon-south-dagon', region: 'Yangon Region', township: 'South Dagon', monthlyPrice: 0 },
  { id: 'mandalay-chanayethazan', region: 'Mandalay Region', township: 'Chanayethazan', monthlyPrice: 0 },
  { id: 'mandalay-chanmyathazi', region: 'Mandalay Region', township: 'Chanmyathazi', monthlyPrice: 0 },
  { id: 'mandalay-pyigyidagun', region: 'Mandalay Region', township: 'Pyigyidagun', monthlyPrice: 0 },
  { id: 'mandalay-amarapura', region: 'Mandalay Region', township: 'Amarapura', monthlyPrice: 0 },
  { id: 'naypyitaw-zabuthiri', region: 'Naypyitaw Union Territory', township: 'Zabuthiri', monthlyPrice: 0 },
  { id: 'naypyitaw-ottarathiri', region: 'Naypyitaw Union Territory', township: 'Ottarathiri', monthlyPrice: 0 },
  { id: 'naypyitaw-pobbathiri', region: 'Naypyitaw Union Territory', township: 'Pobbathiri', monthlyPrice: 0 },
  { id: 'naypyitaw-tatkon', region: 'Naypyitaw Union Territory', township: 'Tatkon', monthlyPrice: 0 },
  { id: 'shan-taunggyi', region: 'Shan State', township: 'Taunggyi', monthlyPrice: 0 },
  { id: 'shan-lashio', region: 'Shan State', township: 'Lashio', monthlyPrice: 0 },
  { id: 'shan-kengtung', region: 'Shan State', township: 'Kengtung', monthlyPrice: 0 },
  { id: 'shan-nyaungshwe', region: 'Shan State', township: 'Nyaungshwe', monthlyPrice: 0 },
  { id: 'bago-bago', region: 'Bago Region', township: 'Bago', monthlyPrice: 0 },
  { id: 'bago-taungoo', region: 'Bago Region', township: 'Taungoo', monthlyPrice: 0 },
  { id: 'bago-tharyarwady', region: 'Bago Region', township: 'Tharyarwady', monthlyPrice: 0 },
  { id: 'ayeyarwady-pathein', region: 'Ayeyarwady Region', township: 'Pathein', monthlyPrice: 0 },
  { id: 'ayeyarwady-hinthada', region: 'Ayeyarwady Region', township: 'Hinthada', monthlyPrice: 0 },
  { id: 'ayeyarwady-maubin', region: 'Ayeyarwady Region', township: 'Maubin', monthlyPrice: 0 },
  { id: 'ayeyarwady-pyapon', region: 'Ayeyarwady Region', township: 'Pyapon', monthlyPrice: 0 },
  { id: 'magway-magway', region: 'Magway Region', township: 'Magway', monthlyPrice: 0 },
  { id: 'magway-pakokku', region: 'Magway Region', township: 'Pakokku', monthlyPrice: 0 },
  { id: 'magway-thayet', region: 'Magway Region', township: 'Thayet', monthlyPrice: 0 },
  { id: 'magway-minbu', region: 'Magway Region', township: 'Minbu', monthlyPrice: 0 },
  { id: 'sagaing-sagaing', region: 'Sagaing Region', township: 'Sagaing', monthlyPrice: 0 },
  { id: 'sagaing-monywa', region: 'Sagaing Region', township: 'Monywa', monthlyPrice: 0 },
  { id: 'sagaing-shwebo', region: 'Sagaing Region', township: 'Shwebo', monthlyPrice: 0 },
  { id: 'sagaing-katha', region: 'Sagaing Region', township: 'Katha', monthlyPrice: 0 },
  { id: 'tanintharyi-dawei', region: 'Tanintharyi Region', township: 'Dawei', monthlyPrice: 0 },
  { id: 'tanintharyi-myeik', region: 'Tanintharyi Region', township: 'Myeik', monthlyPrice: 0 },
  { id: 'tanintharyi-kawthaung', region: 'Tanintharyi Region', township: 'Kawthaung', monthlyPrice: 0 },
  { id: 'kachin-myitkyina', region: 'Kachin State', township: 'Myitkyina', monthlyPrice: 0 },
  { id: 'kachin-bhamo', region: 'Kachin State', township: 'Bhamo', monthlyPrice: 0 },
  { id: 'kachin-hpakant', region: 'Kachin State', township: 'Hpakant', monthlyPrice: 0 },
  { id: 'kayah-loikaw', region: 'Kayah State', township: 'Loikaw', monthlyPrice: 0 },
  { id: 'kayah-demoso', region: 'Kayah State', township: 'Demoso', monthlyPrice: 0 },
  { id: 'kayin-hpa-an', region: 'Kayin State', township: 'Hpa-An', monthlyPrice: 0 },
  { id: 'kayin-myawaddy', region: 'Kayin State', township: 'Myawaddy', monthlyPrice: 0 },
  { id: 'kayin-kawkareik', region: 'Kayin State', township: 'Kawkareik', monthlyPrice: 0 },
  { id: 'chin-hakha', region: 'Chin State', township: 'Hakha', monthlyPrice: 0 },
  { id: 'chin-falam', region: 'Chin State', township: 'Falam', monthlyPrice: 0 },
  { id: 'chin-mindat', region: 'Chin State', township: 'Mindat', monthlyPrice: 0 },
  { id: 'mon-mawlamyine', region: 'Mon State', township: 'Mawlamyine', monthlyPrice: 0 },
  { id: 'mon-thaton', region: 'Mon State', township: 'Thaton', monthlyPrice: 0 },
  { id: 'mon-mudon', region: 'Mon State', township: 'Mudon', monthlyPrice: 0 },
  { id: 'rakhine-sittwe', region: 'Rakhine State', township: 'Sittwe', monthlyPrice: 0 },
  { id: 'rakhine-mrauk-u', region: 'Rakhine State', township: 'Mrauk-U', monthlyPrice: 0 },
  { id: 'rakhine-thandwe', region: 'Rakhine State', township: 'Thandwe', monthlyPrice: 0 },
];

function copyDefaultLocations(): PlatformLocation[] {
  return DEFAULT_LOCATIONS.map((location) => ({ ...location }));
}

const locationSchema = new Schema<PlatformLocation>(
  {
    id: { type: String, required: true, trim: true, maxlength: 64 },
    region: { type: String, required: true, trim: true, maxlength: 100 },
    township: { type: String, required: true, trim: true, maxlength: 100 },
    monthlyPrice: { type: Number, required: true, min: 0 },
  },
  { _id: false },
);

const platformSettingsSchema = new Schema<PlatformSettings>(
  {
    _id: { type: String, required: true },
    locations: { type: [locationSchema], default: [] },
    locationsInitialized: { type: Boolean, default: false },
    adminContactPhone: { type: String, default: DEFAULT_ADMIN_CONTACT_PHONE, trim: true, maxlength: 30 },
    adminTelegramUrl: { type: String, default: DEFAULT_ADMIN_TELEGRAM_URL, trim: true, maxlength: 200 },
    adminContactNote: { type: String, default: '', trim: true, maxlength: 500 },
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

/** All configured locations (including unset prices), sorted by region/township. */
export function effectiveLocations(settings: PlatformSettings): PlatformLocation[] {
  return (settings.locations ?? [])
    .filter(
      (location) =>
        location.monthlyPrice >= 0 &&
        location.id.trim().length > 0 &&
        location.region.trim().length > 0 &&
        location.township.trim().length > 0,
    )
    .map((location) => ({
      id: location.id,
      region: location.region,
      township: location.township,
      monthlyPrice: location.monthlyPrice,
    }))
    .sort(
      (left, right) =>
        left.region.localeCompare(right.region) ||
        left.township.localeCompare(right.township),
    );
}

/** Resolve an owner's assigned location from current platform settings. */
export function findLocation(
  settings: PlatformSettings,
  locationId: string | null | undefined,
): PlatformLocation | null {
  if (!locationId) return null;
  const location = (settings.locations ?? []).find((item) => item.id === locationId);
  if (!location) return null;
  return {
    id: location.id,
    region: location.region,
    township: location.township,
    monthlyPrice: location.monthlyPrice,
  };
}

export interface PublicPlatformInfo {
  locations: PlatformLocation[];
  adminContactPhone: string;
  adminTelegramUrl: string;
  adminContactNote: string;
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
    locations: effectiveLocations(settings),
    adminContactPhone: settings.adminContactPhone ?? DEFAULT_ADMIN_CONTACT_PHONE,
    adminTelegramUrl: settings.adminTelegramUrl ?? DEFAULT_ADMIN_TELEGRAM_URL,
    adminContactNote: settings.adminContactNote ?? '',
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
    locations: copyDefaultLocations(),
    locationsInitialized: true,
    adminContactPhone: DEFAULT_ADMIN_CONTACT_PHONE,
    adminTelegramUrl: DEFAULT_ADMIN_TELEGRAM_URL,
    adminContactNote: '',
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
  if (existing) {
    let changed = false;
    if (!existing.locationsInitialized) {
      // One-time migration for settings created before location pricing:
      // seed the starter Myanmar locations unless locations already exist.
      if (!existing.locations || existing.locations.length === 0) {
        existing.locations = copyDefaultLocations();
      }
      existing.locationsInitialized = true;
      changed = true;
    }
    // Seed admin contact defaults for settings created before owner support.
    if (existing.adminContactPhone == null) {
      existing.adminContactPhone = DEFAULT_ADMIN_CONTACT_PHONE;
      changed = true;
    }
    if (existing.adminTelegramUrl == null) {
      existing.adminTelegramUrl = DEFAULT_ADMIN_TELEGRAM_URL;
      changed = true;
    }
    if (existing.adminContactNote == null) {
      existing.adminContactNote = '';
      changed = true;
    }
    if (changed) await existing.save();
    return existing.toObject();
  }

  const created = await PlatformSettingsModel.findOneAndUpdate(
    { _id: PLATFORM_SETTINGS_ID },
    {
      $setOnInsert: {
        _id: PLATFORM_SETTINGS_ID,
        locations: copyDefaultLocations(),
        locationsInitialized: true,
        adminContactPhone: DEFAULT_ADMIN_CONTACT_PHONE,
        adminTelegramUrl: DEFAULT_ADMIN_TELEGRAM_URL,
        adminContactNote: '',
      },
    },
    { upsert: true, returnDocument: 'after', setDefaultsOnInsert: true },
  );
  return created!.toObject();
}
