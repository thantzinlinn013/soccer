import { randomUUID } from 'node:crypto';
import { PutObjectCommand, S3Client } from '@aws-sdk/client-s3';
import { ApiError } from '../errors';

/** Image data URL accepted by settings/public routes (≤600k chars). */
const DATA_IMAGE_PATTERN =
  /^data:image\/(png|jpe?g|webp);base64,([A-Za-z0-9+/=\s]+)$/;

const IMAGE_EXTENSIONS: Record<string, string> = {
  png: 'png',
  jpeg: 'jpg',
  jpg: 'jpg',
  webp: 'webp',
};

const NORMALIZED_MIME: Record<string, string> = {
  png: 'image/png',
  jpeg: 'image/jpeg',
  jpg: 'image/jpeg',
  webp: 'image/webp',
};

export type ImageKind = 'slip' | 'qr';

export interface R2Config {
  accountId: string;
  accessKeyId: string;
  secretAccessKey: string;
  bucketName: string;
  publicBaseUrl: string;
  endpoint: string;
  keyPrefix: string;
}

const R2_REQUIRED_VARS = [
  'R2_ACCOUNT_ID',
  'R2_ACCESS_KEY_ID',
  'R2_SECRET_ACCESS_KEY',
  'R2_BUCKET_NAME',
  'R2_PUBLIC_BASE_URL',
] as const;

function trimmedEnv(name: string): string {
  return (process.env[name] ?? '').trim();
}

/**
 * Reads Cloudflare R2 (S3-compatible) settings from the environment.
 * Returns null when none are configured (local dev/tests keep inline data URLs).
 * Throws when the configuration is partial so a typo cannot silently fall
 * back to storing base64 images in MongoDB.
 */
export function getR2Config(): R2Config | null {
  const values = R2_REQUIRED_VARS.map(trimmedEnv);
  const present = values.filter((value) => value.length > 0).length;
  if (present === 0) return null;
  if (present !== R2_REQUIRED_VARS.length) {
    const missing = R2_REQUIRED_VARS.filter((name) => trimmedEnv(name).length === 0);
    throw new Error(
      `Incomplete Cloudflare R2 configuration — missing: ${missing.join(', ')}`,
    );
  }

  const [accountId, accessKeyId, secretAccessKey, bucketName, publicBaseUrl] = values;
  if (!/^https?:\/\//i.test(publicBaseUrl)) {
    throw new Error('R2_PUBLIC_BASE_URL must start with http:// or https://');
  }

  const endpoint = trimmedEnv('R2_ENDPOINT') || `https://${accountId}.r2.cloudflarestorage.com`;
  const keyPrefix = (trimmedEnv('R2_KEY_PREFIX') || 'soccer')
    .replace(/^\/+/, '')
    .replace(/\/+$/, '');

  return {
    accountId,
    accessKeyId,
    secretAccessKey,
    bucketName,
    publicBaseUrl: publicBaseUrl.replace(/\/+$/, ''),
    endpoint: endpoint.replace(/\/+$/, ''),
    keyPrefix,
  };
}

/** Safe status for health checks / startup logging. */
export function imageStorageMode(): 'r2' | 'inline' | 'misconfigured' {
  try {
    return getR2Config() ? 'r2' : 'inline';
  } catch {
    return 'misconfigured';
  }
}

/** Called on server boot so partial R2 env fails fast in production. */
export function assertImageStorageConfig(): void {
  getR2Config();
}

interface CachedClient {
  signature: string;
  client: S3Client;
}

let cachedClient: CachedClient | null = null;

function clientFor(config: R2Config): S3Client {
  const signature = `${config.endpoint}|${config.accessKeyId}|${config.bucketName}`;
  if (cachedClient?.signature === signature) return cachedClient.client;

  const client = new S3Client({
    region: 'auto',
    endpoint: config.endpoint,
    forcePathStyle: true,
    credentials: {
      accessKeyId: config.accessKeyId,
      secretAccessKey: config.secretAccessKey,
    },
    // R2 supports only standard checksums; avoid extra SDK-added checksum headers.
    requestChecksumCalculation: 'WHEN_REQUIRED',
    responseChecksumValidation: 'WHEN_REQUIRED',
  });
  cachedClient = { signature, client };
  return client;
}

function sanitizeSegment(value: string): string {
  return value.replace(/[^A-Za-z0-9_-]/g, '_') || 'unknown';
}

export interface StoreImageOptions {
  kind: ImageKind;
  ownerId: string;
}

/**
 * Stores an image value and returns the value to persist on the document.
 *
 * - `null`/empty → `null`
 * - `http(s)://...` → returned unchanged (already external)
 * - `data:image/...;base64,...` → uploaded to R2 when configured, otherwise
 *   returned unchanged so local development/tests keep working inline.
 */
export async function storeImage(
  value: string | null | undefined,
  options: StoreImageOptions,
): Promise<string | null> {
  const trimmed = value?.trim();
  if (!trimmed) return null;
  if (/^https?:\/\//i.test(trimmed)) return trimmed;

  const config = getR2Config();
  if (!config) return trimmed;

  const match = DATA_IMAGE_PATTERN.exec(trimmed);
  if (!match) {
    throw new ApiError(
      400,
      'VALIDATION_ERROR',
      'Use a PNG/JPEG/WebP image up to 450 KB or an https URL',
    );
  }

  const [, subtype, base64Body] = match;
  const bytes = Buffer.from(base64Body.replace(/\s+/g, ''), 'base64');
  if (bytes.length === 0 || bytes.length > 450_000) {
    throw new ApiError(
      400,
      'VALIDATION_ERROR',
      'Use a PNG/JPEG/WebP image up to 450 KB or an https URL',
    );
  }

  const folder = options.kind === 'slip' ? 'slips' : 'qr';
  const key = [
    config.keyPrefix,
    folder,
    sanitizeSegment(options.ownerId),
    `${randomUUID()}.${IMAGE_EXTENSIONS[subtype] ?? 'jpg'}`,
  ]
    .filter((part) => part.length > 0)
    .join('/');

  try {
    await clientFor(config).send(
      new PutObjectCommand({
        Bucket: config.bucketName,
        Key: key,
        Body: bytes,
        ContentType: NORMALIZED_MIME[subtype] ?? 'application/octet-stream',
        CacheControl: 'public, max-age=31536000, immutable',
      }),
    );
  } catch (error) {
    console.error('[storage] image upload to R2 failed', error);
    throw new ApiError(
      502,
      'IMAGE_UPLOAD_FAILED',
      'Could not upload image. Please try again.',
    );
  }

  return `${config.publicBaseUrl}/${key}`;
}
