import mongoose from 'mongoose';
import { env } from '../src/config/env';
import { getR2Config, storeImage } from '../src/services/imageStorage';

type MongoDb = NonNullable<typeof mongoose.connection.db>;

export interface ImageMigrationResult {
  qrFound: number;
  slipFound: number;
  migrated: number;
  failed: number;
}

export interface ImageMigrationOptions {
  apply: boolean;
  log?: (message: string) => void;
  logError?: (message: string, error: unknown) => void;
}

/**
 * Moves legacy inline base64 images (settings.paymentQrImage and
 * onlineBookings.payment.slipImage) to Cloudflare R2 and replaces them with
 * the resulting https URLs. Already-migrated https URLs are skipped, so a
 * failed run can simply be repeated.
 */
export async function migrateInlineImagesToR2(
  db: MongoDb,
  options: ImageMigrationOptions,
): Promise<ImageMigrationResult> {
  const log = options.log ?? ((message: string) => console.log(message));
  const logError =
    options.logError ??
    ((message: string, error: unknown) => console.error(message, error));

  if (options.apply && !getR2Config()) {
    throw new Error(
      'Cloudflare R2 is not configured. Set R2_ACCOUNT_ID, R2_ACCESS_KEY_ID, ' +
        'R2_SECRET_ACCESS_KEY, R2_BUCKET_NAME and R2_PUBLIC_BASE_URL first.',
    );
  }

  const settingsCollection = db.collection('settings');
  // Mongoose pluralizes the OnlineBooking model to this lowercase collection name.
  const onlineCollection = db.collection('onlinebookings');

  const qrDocs = await settingsCollection
    .find({ paymentQrImage: { $regex: '^data:image/' } })
    .project({ _id: 1 })
    .toArray();
  const slipDocs = await onlineCollection
    .find({ 'payment.slipImage': { $regex: '^data:image/' } })
    .project({ _id: 1, ownerId: 1 })
    .toArray();

  const result: ImageMigrationResult = {
    qrFound: qrDocs.length,
    slipFound: slipDocs.length,
    migrated: 0,
    failed: 0,
  };

  log(`[migrate-images] found ${qrDocs.length} QR image(s) and ${slipDocs.length} slip image(s)`);
  if (!options.apply) {
    log('[migrate-images] dry-run only — nothing was uploaded or changed.');
    return result;
  }

  for (const doc of qrDocs) {
    try {
      const fresh = await settingsCollection.findOne(
        { _id: doc._id },
        { projection: { paymentQrImage: 1 } },
      );
      const value = fresh?.paymentQrImage;
      if (typeof value !== 'string' || !value.startsWith('data:image/')) continue;

      const url = await storeImage(value, { kind: 'qr', ownerId: String(doc._id) });
      if (!url) continue;
      await settingsCollection.updateOne(
        { _id: doc._id, paymentQrImage: value },
        { $set: { paymentQrImage: url } },
      );
      result.migrated += 1;
      log(`[migrate-images] QR ${String(doc._id)} -> ${url}`);
    } catch (error) {
      result.failed += 1;
      logError(`[migrate-images] QR ${String(doc._id)} failed:`, error);
    }
  }

  for (const doc of slipDocs) {
    try {
      const fresh = await onlineCollection.findOne(
        { _id: doc._id },
        { projection: { 'payment.slipImage': 1 } },
      );
      const value = fresh?.payment?.slipImage;
      if (typeof value !== 'string' || !value.startsWith('data:image/')) continue;

      const url = await storeImage(value, {
        kind: 'slip',
        ownerId: String(doc.ownerId ?? 'unknown'),
      });
      if (!url) continue;
      await onlineCollection.updateOne(
        { _id: doc._id, 'payment.slipImage': value },
        { $set: { 'payment.slipImage': url } },
      );
      result.migrated += 1;
      log(`[migrate-images] slip ${String(doc._id)} -> ${url}`);
    } catch (error) {
      result.failed += 1;
      logError(`[migrate-images] slip ${String(doc._id)} failed:`, error);
    }
  }

  log(
    `[migrate-images] done: migrated ${result.migrated}, failed ${result.failed}`,
  );
  return result;
}

/**
 * CLI: safe by default — without `--apply` it only counts images. Run
 * `npm run db:backup` first and pass `--apply` only after the backup is verified.
 */
async function main(): Promise<void> {
  const apply = process.argv.includes('--apply');
  const config = getR2Config();
  if (!config) {
    throw new Error(
      'Cloudflare R2 is not configured. Set R2_ACCOUNT_ID, R2_ACCESS_KEY_ID, ' +
        'R2_SECRET_ACCESS_KEY, R2_BUCKET_NAME and R2_PUBLIC_BASE_URL first.',
    );
  }
  if (!env.MONGODB_URI) {
    throw new Error('MONGODB_URI is missing in server/.env');
  }

  console.log(`[migrate-images] mode: ${apply ? 'APPLY' : 'DRY-RUN (add --apply to upload)'}`);
  console.log(`[migrate-images] bucket: ${config.bucketName}, public base: ${config.publicBaseUrl}`);

  await mongoose.connect(env.MONGODB_URI, { serverSelectionTimeoutMS: 15000 });
  try {
    const db = mongoose.connection.db;
    if (!db) throw new Error('No database connection');
    const result = await migrateInlineImagesToR2(db, { apply });
    if (result.failed > 0) process.exitCode = 1;
  } finally {
    await mongoose.disconnect();
  }
}

if (require.main === module) {
  main().catch((error: unknown) => {
    console.error('[migrate-images] fatal', error);
    process.exit(1);
  });
}
