import { createServer, type IncomingHttpHeaders, type Server } from 'node:http';
import type { AddressInfo } from 'node:net';
import type { Express } from 'express';
import mongoose from 'mongoose';
import request from 'supertest';
import { migrateInlineImagesToR2 } from '../scripts/migrate-images-to-r2';
import { createApp } from '../src/app';
import { OnlineBookingModel } from '../src/models/onlineBooking';
import { SettingsModel } from '../src/models/settings';
import { getR2Config, imageStorageMode } from '../src/services/imageStorage';
import { addDays, myanmarNow } from '../src/utils/time';
import { closeTestDb, connectTestDb, provisionOwner, resetTestDb, type TestOwner } from './helpers/db';

const QR_DATA_URL =
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

const R2_ENV_KEYS = [
  'R2_ACCOUNT_ID',
  'R2_ACCESS_KEY_ID',
  'R2_SECRET_ACCESS_KEY',
  'R2_BUCKET_NAME',
  'R2_PUBLIC_BASE_URL',
  'R2_ENDPOINT',
  'R2_KEY_PREFIX',
] as const;

interface ReceivedRequest {
  method: string | undefined;
  url: string | undefined;
  headers: IncomingHttpHeaders;
  body: Buffer;
}

function clearR2Env(): void {
  for (const key of R2_ENV_KEYS) delete process.env[key];
}

function futureDate(days = 2): string {
  return addDays(myanmarNow().date, days);
}

function auth(token: string, builder: request.Test): request.Test {
  return builder.set('Authorization', `Bearer ${token}`);
}

describe('Cloudflare R2 image storage', () => {
  let app: Express;
  let owner: TestOwner;
  let server: Server;
  let received: ReceivedRequest[];
  let failUploads: boolean;

  beforeAll(async () => {
    await connectTestDb();
    app = createApp();

    received = [];
    failUploads = false;
    server = createServer((req, res) => {
      const chunks: Buffer[] = [];
      req.on('data', (chunk: Buffer) => chunks.push(chunk));
      req.on('end', () => {
        received.push({
          method: req.method,
          url: req.url,
          headers: req.headers,
          body: Buffer.concat(chunks),
        });
        if (failUploads) {
          res.writeHead(403, { 'Content-Type': 'application/xml' });
          res.end(
            '<Error><Code>AccessDenied</Code><Message>Denied</Message></Error>',
          );
          return;
        }
        res.writeHead(200, { ETag: '"test-etag"' });
        res.end();
      });
    });
    await new Promise<void>((resolve) => server.listen(0, '127.0.0.1', resolve));
  });

  beforeEach(async () => {
    clearR2Env();
    received = [];
    failUploads = false;
    await resetTestDb();
    owner = await provisionOwner(app);
  });

  afterEach(() => {
    clearR2Env();
  });

  afterAll(async () => {
    await new Promise<void>((resolve, reject) =>
      server.close((error) => (error ? reject(error) : resolve())),
    );
    await closeTestDb();
  });

  function configureR2(): void {
    const port = (server.address() as AddressInfo).port;
    process.env.R2_ACCOUNT_ID = 'test-account';
    process.env.R2_ACCESS_KEY_ID = 'test-access-key';
    process.env.R2_SECRET_ACCESS_KEY = 'test-secret-key';
    process.env.R2_BUCKET_NAME = 'test-bucket';
    // Trailing slash must be normalized, and custom endpoint lets tests use a local server.
    process.env.R2_PUBLIC_BASE_URL = 'https://cdn.example.test/';
    process.env.R2_ENDPOINT = `http://127.0.0.1:${port}`;
  }

  it('uploads a QR data URL to R2 and stores only the public URL', async () => {
    configureR2();

    const patch = await auth(owner.token, request(app).patch('/api/v1/settings')).send({
      paymentQrImage: QR_DATA_URL,
    });

    expect(patch.status).toBe(200);
    expect(patch.body.paymentQrImage).toMatch(
      /^https:\/\/cdn\.example\.test\/soccer\/qr\/[^/]+\/[0-9a-f-]+\.png$/,
    );
    const stored = await SettingsModel.findById(owner.owner.id).lean();
    expect(stored?.paymentQrImage).toBe(patch.body.paymentQrImage);
    expect(stored?.paymentQrImage).not.toContain('data:image');

    expect(received).toHaveLength(1);
    const upload = received[0];
    expect(upload.method).toBe('PUT');
    expect(new URL(upload.url ?? '', 'http://localhost').pathname).toBe(
      `/test-bucket${new URL(patch.body.paymentQrImage).pathname}`,
    );
    expect(upload.headers['content-type']).toBe('image/png');
    expect(upload.body.equals(Buffer.from(QR_DATA_URL.split(',')[1], 'base64'))).toBe(true);

    const health = await request(app).get('/api/v1/health');
    expect(health.body.imageStorage).toBe('r2');
  });

  it('uploads a customer slip to R2 and owner responses contain the URL', async () => {
    configureR2();
    const enabled = await auth(owner.token, request(app).patch('/api/v1/settings')).send({
      onlineBookingEnabled: true,
      onlineBookingPrice: 15000,
      paymentQrImage: 'https://cdn.example.test/existing-qr.png',
    });
    expect(enabled.status).toBe(200);
    expect(enabled.body.paymentQrImage).toBe('https://cdn.example.test/existing-qr.png');
    expect(received).toHaveLength(0);

    const hold = await request(app)
      .post(`/api/v1/public/schedule/${owner.owner.publicId}/online-bookings`)
      .send({
        teamName: 'R2 FC',
        phone: '09987654321',
        date: futureDate(),
        startTime: '10:00',
      });
    expect(hold.status).toBe(201);

    const paid = await request(app)
      .post(`/api/v1/public/online-bookings/${hold.body.onlineBooking.id}/payment`)
      .send({
        senderName: 'R2 Payer',
        senderPhone: '09987654321',
        transactionRef: '123456789012345',
        slipImage: QR_DATA_URL,
      });
    expect(paid.status).toBe(200);

    expect(received).toHaveLength(1);
    const upload = received[0];
    expect(upload.method).toBe('PUT');
    expect(new URL(upload.url ?? '', 'http://localhost').pathname).toMatch(
      new RegExp(`^/test-bucket/soccer/slips/${owner.owner.id}/[0-9a-f-]+\\.png$`),
    );
    expect(upload.headers['content-type']).toBe('image/png');

    const stored = await OnlineBookingModel.findById(hold.body.onlineBooking.id).lean();
    expect(stored?.payment?.slipImage).toMatch(
      new RegExp(
        `^https://cdn\\.example\\.test/soccer/slips/${owner.owner.id}/[0-9a-f-]+\\.png$`,
      ),
    );

    const list = await auth(owner.token, request(app).get('/api/v1/online-bookings'));
    expect(list.status).toBe(200);
    expect(list.body.items[0].payment.slipImage).toBe(stored?.payment?.slipImage);
  });

  it('returns 502 and leaves settings untouched when the upload fails', async () => {
    configureR2();
    failUploads = true;
    const errorSpy = jest.spyOn(console, 'error').mockImplementation(() => undefined);
    try {
      const patch = await auth(owner.token, request(app).patch('/api/v1/settings')).send({
        paymentQrImage: QR_DATA_URL,
      });
      expect(patch.status).toBe(502);
      expect(patch.body.error.code).toBe('IMAGE_UPLOAD_FAILED');

      const stored = await SettingsModel.findById(owner.owner.id).lean();
      expect(stored?.paymentQrImage ?? null).toBeNull();
    } finally {
      errorSpy.mockRestore();
    }
  });

  it('falls back to inline data URLs when R2 is not configured', async () => {
    const patch = await auth(owner.token, request(app).patch('/api/v1/settings')).send({
      paymentQrImage: QR_DATA_URL,
    });
    expect(patch.status).toBe(200);
    expect(patch.body.paymentQrImage).toBe(QR_DATA_URL);
    expect(received).toHaveLength(0);

    const health = await request(app).get('/api/v1/health');
    expect(health.body.imageStorage).toBe('inline');
  });

  it('reports partial R2 configuration instead of silently using base64', () => {
    clearR2Env();
    process.env.R2_ACCOUNT_ID = 'test-account';
    expect(() => getR2Config()).toThrow(/Incomplete Cloudflare R2 configuration/);
    expect(imageStorageMode()).toBe('misconfigured');
  });

  it('migrates legacy inline QR/slip images only with --apply', async () => {
    // Seed legacy data while R2 is not configured, so the old base64 values are stored.
    const patch = await auth(owner.token, request(app).patch('/api/v1/settings')).send({
      onlineBookingEnabled: true,
      onlineBookingPrice: 15000,
      paymentQrImage: QR_DATA_URL,
    });
    expect(patch.status).toBe(200);
    expect(patch.body.paymentQrImage).toBe(QR_DATA_URL);

    const hold = await request(app)
      .post(`/api/v1/public/schedule/${owner.owner.publicId}/online-bookings`)
      .send({
        teamName: 'Legacy FC',
        phone: '09987654321',
        date: futureDate(),
        startTime: '11:00',
      });
    expect(hold.status).toBe(201);
    const paid = await request(app)
      .post(`/api/v1/public/online-bookings/${hold.body.onlineBooking.id}/payment`)
      .send({
        senderName: 'Legacy Payer',
        senderPhone: '09987654321',
        transactionRef: '123456789012345',
        slipImage: QR_DATA_URL,
      });
    expect(paid.status).toBe(200);

    configureR2();
    const db = mongoose.connection.db!;

    const dryRun = await migrateInlineImagesToR2(db, { apply: false, log: () => undefined });
    expect(dryRun).toEqual({ qrFound: 1, slipFound: 1, migrated: 0, failed: 0 });
    expect(received).toHaveLength(0);
    expect((await SettingsModel.findById(owner.owner.id).lean())?.paymentQrImage).toBe(
      QR_DATA_URL,
    );

    const applied = await migrateInlineImagesToR2(db, { apply: true, log: () => undefined });
    expect(applied).toEqual({ qrFound: 1, slipFound: 1, migrated: 2, failed: 0 });
    expect(received).toHaveLength(2);

    const settings = await SettingsModel.findById(owner.owner.id).lean();
    expect(settings?.paymentQrImage).toMatch(
      /^https:\/\/cdn\.example\.test\/soccer\/qr\/[^/]+\/[0-9a-f-]+\.png$/,
    );
    const booking = await OnlineBookingModel.findById(hold.body.onlineBooking.id).lean();
    expect(booking?.payment?.slipImage).toMatch(
      new RegExp(
        `^https://cdn\\.example\\.test/soccer/slips/${owner.owner.id}/[0-9a-f-]+\\.png$`,
      ),
    );

    // Re-running is a no-op: URLs are skipped and nothing new is uploaded.
    const rerun = await migrateInlineImagesToR2(db, { apply: true, log: () => undefined });
    expect(rerun).toEqual({ qrFound: 0, slipFound: 0, migrated: 0, failed: 0 });
    expect(received).toHaveLength(2);
  });
});
