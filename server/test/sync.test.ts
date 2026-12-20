import { randomUUID } from 'node:crypto';
import type { Express } from 'express';
import request from 'supertest';
import { createApp } from '../src/app';
import { hashSecret } from '../src/security/secrets';
import {
  TEST_DEVICE_ID,
  TEST_PIN,
  TEST_RECOVERY_CODE,
  closeTestDb,
  connectTestDb,
  login,
  provision,
  resetTestDb,
} from './helpers/db';

const T1 = '2026-12-14T01:00:00.000Z';
const T2 = '2026-12-14T02:00:00.000Z';

function bookingData(overrides: Record<string, unknown> = {}) {
  return {
    teamName: 'Yangon United',
    phone: '09 123 456 789',
    date: '2026-12-20',
    startTime: '19:00',
    durationMinutes: 60,
    price: 30000,
    deposit: 10000,
    depositRefunded: null,
    status: 'booked',
    completedAt: null,
    cancelledAt: null,
    note: null,
    createdAt: T1,
    ...overrides,
  };
}

function expenseData(overrides: Record<string, unknown> = {}) {
  return {
    date: '2026-12-20',
    category: 'electricity',
    amount: 50000,
    note: 'မီးဖိုး',
    deletedAt: null,
    createdAt: T1,
    ...overrides,
  };
}

function change(
  collection: 'bookings' | 'expenses',
  op: 'create' | 'update' | 'delete',
  id: string,
  data: Record<string, unknown>,
  updatedAt = T1,
) {
  return { collection, op, id, data, updatedAt };
}

async function push(app: Express, token: string, changes: Array<Record<string, unknown>>) {
  return request(app)
    .post('/api/v1/sync/push')
    .set('Authorization', `Bearer ${token}`)
    .send({ deviceId: TEST_DEVICE_ID, changes });
}

describe('sync', () => {
  let app: Express;
  let token: string;

  beforeAll(async () => {
    await connectTestDb();
    app = createApp();
  });

  beforeEach(async () => {
    await resetTestDb();
    token = await provision(app);
  });

  afterAll(() => closeTestDb());

  it('requires a bearer token', async () => {
    const response = await request(app)
      .post('/api/v1/sync/push')
      .send({ deviceId: TEST_DEVICE_ID, changes: [] });
    expect(response.status).toBe(401);
    expect(response.body.error.code).toBe('UNAUTHORIZED');
  });

  it('applies a create once and treats a retry as idempotent', async () => {
    const id = randomUUID();
    const changes = [change('bookings', 'create', id, bookingData())];

    const first = await push(app, token, changes);
    expect(first.status).toBe(200);
    expect(first.body.results[0]).toMatchObject({
      id,
      collection: 'bookings',
      ok: true,
      status: 'applied',
    });

    const retry = await push(app, token, changes);
    expect(retry.body.results[0].ok).toBe(true);

    const list = await request(app)
      .get('/api/v1/bookings?date=2026-12-20')
      .set('Authorization', `Bearer ${token}`);
    expect(list.body.total).toBe(1);
    expect(new Date(list.body.items[0].updatedAt).toISOString()).toBe(T1);
  });

  it('keeps the newer server row and returns it on conflict', async () => {
    const id = randomUUID();
    await push(app, token, [change('bookings', 'create', id, bookingData(), T2)]);

    const older = await push(app, token, [
      change('bookings', 'update', id, bookingData({ teamName: 'Offline FC' }), T1),
    ]);

    expect(older.body.results[0]).toMatchObject({
      id,
      ok: false,
      code: 'CONFLICT',
      serverUpdatedAt: T2,
    });
    expect(older.body.results[0].data.teamName).toBe('Yangon United');

    const newer = await push(app, token, [
      change(
        'bookings',
        'update',
        id,
        bookingData({ teamName: 'Online FC' }),
        '2026-12-14T03:00:00.000Z',
      ),
    ]);
    expect(newer.body.results[0].ok).toBe(true);

    const get = await request(app)
      .get(`/api/v1/bookings/${id}`)
      .set('Authorization', `Bearer ${token}`);
    expect(get.body.teamName).toBe('Online FC');
  });

  it('rejects a booking delete and reports slot overlap per item', async () => {
    const first = randomUUID();
    const second = randomUUID();
    await push(app, token, [change('bookings', 'create', first, bookingData())]);

    const response = await push(app, token, [
      change('bookings', 'delete', first, bookingData(), T2),
      change('bookings', 'create', second, bookingData({ teamName: 'Clash FC' }), T2),
    ]);

    expect(response.body.results[0]).toMatchObject({
      ok: false,
      code: 'VALIDATION_ERROR',
    });
    expect(response.body.results[1]).toMatchObject({
      ok: false,
      code: 'SLOT_TAKEN',
    });
  });

  it('soft-deletes an expense and pulls the tombstone', async () => {
    const id = randomUUID();
    await push(app, token, [change('expenses', 'create', id, expenseData())]);

    const deleted = await push(app, token, [
      change('expenses', 'delete', id, expenseData({ deletedAt: T2 }), T2),
    ]);
    expect(deleted.body.results[0].ok).toBe(true);

    const pull = await request(app)
      .get('/api/v1/sync/pull')
      .query({ deviceId: TEST_DEVICE_ID, since: T1 })
      .set('Authorization', `Bearer ${token}`);
    expect(pull.status).toBe(200);

    const item = pull.body.changes.find((entry: { id: string }) => entry.id === id);
    expect(item).toMatchObject({
      collection: 'expenses',
      op: 'delete',
      id,
    });
    expect(item.data.deletedAt).toBe(T2);

    const reports = await request(app)
      .get('/api/v1/reports/monthly?month=2026-12')
      .set('Authorization', `Bearer ${token}`);
    expect(reports.body.expenseByCategory.electricity).toBe(0);

    const list = await request(app)
      .get('/api/v1/expenses?from=2026-12-20&to=2026-12-20')
      .set('Authorization', `Bearer ${token}`);
    expect(list.body.total).toBe(0);
  });

  it('pulls changes after the cursor', async () => {
    const first = randomUUID();
    const second = randomUUID();
    await push(app, token, [
      change('bookings', 'create', first, bookingData(), T1),
      change('expenses', 'create', second, expenseData(), T2),
    ]);

    const pull = await request(app)
      .get('/api/v1/sync/pull')
      .query({ deviceId: TEST_DEVICE_ID, since: T1 })
      .set('Authorization', `Bearer ${token}`);

    expect(pull.body.changes.map((entry: { id: string }) => entry.id)).toEqual([second]);
    expect(pull.body.hasMore).toBe(false);
    expect(pull.body.nextSince).toBe(T2);
  });

  it('auto-completes an expired booking before pulling', async () => {
    const oldId = randomUUID();
    await push(app, token, [
      change(
        'bookings',
        'create',
        oldId,
        bookingData({
          date: '2020-01-01',
          startTime: '09:00',
          createdAt: '2020-01-01T01:00:00.000Z',
        }),
        '2020-01-01T01:00:00.000Z',
      ),
    ]);

    const pull = await request(app)
      .get('/api/v1/sync/pull')
      .query({ deviceId: TEST_DEVICE_ID })
      .set('Authorization', `Bearer ${token}`);
    const autoCompleted = pull.body.changes.find((entry: { id: string }) => entry.id === oldId);
    expect(autoCompleted.data.status).toBe('completed');
  });

  it('applies client-side credential hashes with last-write-wins', async () => {
    const newPin = '654321';
    const pin = await hashSecret(newPin);
    const recovery = await hashSecret('ZZZZZZZZZZZZ');
    const timestamp = new Date(Date.now() + 60_000).toISOString();

    const applied = await request(app)
      .post('/api/v1/auth/credentials')
      .set('Authorization', `Bearer ${token}`)
      .send({
        pinHash: pin.hash,
        pinSalt: pin.salt,
        recoveryCodeHash: recovery.hash,
        recoveryCodeSalt: recovery.salt,
        pinUpdatedAt: timestamp,
        recoveryCodeCreatedAt: timestamp,
      });

    expect(applied.status).toBe(200);
    expect(applied.body.applied).toBe(true);

    // The session token deliberately survives a credential mirror update.
    const settings = await request(app)
      .get('/api/v1/settings')
      .set('Authorization', `Bearer ${token}`);
    expect(settings.status).toBe(200);

    await login(app, newPin);

    const stale = await request(app)
      .post('/api/v1/auth/credentials')
      .set('Authorization', `Bearer ${token}`)
      .send({
        pinHash: pin.hash,
        pinSalt: pin.salt,
        recoveryCodeHash: recovery.hash,
        recoveryCodeSalt: recovery.salt,
        pinUpdatedAt: new Date(Date.now() - 60_000).toISOString(),
      });
    expect(stale.body.applied).toBe(false);
  });

  it('rejects malformed sync envelopes', async () => {
    const response = await request(app)
      .post('/api/v1/sync/push')
      .set('Authorization', `Bearer ${token}`)
      .send({
        deviceId: TEST_DEVICE_ID,
        changes: [
          {
            collection: 'settings',
            op: 'update',
            id: 'not-a-uuid',
            updatedAt: 'yesterday',
          },
        ],
      });
    expect(response.status).toBe(400);
    expect(response.body.error.code).toBe('VALIDATION_ERROR');
  });

  it('ignores a provisioned server setup on sync auth', async () => {
    const setup = await request(app).post('/api/v1/auth/setup').send({
      pin: TEST_PIN,
      recoveryCode: TEST_RECOVERY_CODE,
      deviceId: TEST_DEVICE_ID,
    });
    expect(setup.status).toBe(409);
    expect(setup.body.error.code).toBe('ALREADY_INITIALIZED');
  });
});
