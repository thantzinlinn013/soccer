import { randomUUID } from 'node:crypto';
import type { Express } from 'express';
import request from 'supertest';
import { createApp } from '../src/app';
import { OwnerModel } from '../src/models/owner';
import {
  TEST_DEVICE_ID,
  closeTestDb,
  connectTestDb,
  loginAdmin,
  provisionOwner,
  resetTestDb,
} from './helpers/db';

const T1 = '2026-12-14T01:00:00.000Z';
const T2 = '2026-12-14T02:00:00.000Z';

describe('multi-tenant isolation and subscription guards', () => {
  let app: Express;

  beforeAll(async () => {
    await connectTestDb();
    app = createApp();
  });

  beforeEach(() => resetTestDb());

  afterAll(() => closeTestDb());

  it('isolates bookings, expenses, reports and sync between owners', async () => {
    const a = await provisionOwner(app);
    const b = await provisionOwner(app, { phone: '09987654321', fieldName: 'Field B' });

    const bookingA = await request(app)
      .post('/api/v1/bookings')
      .set('Authorization', `Bearer ${a.token}`)
      .send({
        teamName: 'Team A',
        date: '2030-06-15',
        startTime: '19:00',
        durationMinutes: 60,
        price: 30000,
      });
    expect(bookingA.status).toBe(201);

    // Same slot is allowed for another owner.
    const bookingB = await request(app)
      .post('/api/v1/bookings')
      .set('Authorization', `Bearer ${b.token}`)
      .send({
        teamName: 'Team B',
        date: '2030-06-15',
        startTime: '19:00',
        durationMinutes: 60,
        price: 45000,
      });
    expect(bookingB.status).toBe(201);

    const expenseA = await request(app)
      .post('/api/v1/expenses')
      .set('Authorization', `Bearer ${a.token}`)
      .send({ date: '2030-06-15', category: 'electricity', amount: 5000 });
    expect(expenseA.status).toBe(201);

    const listB = await request(app)
      .get('/api/v1/bookings?date=2030-06-15')
      .set('Authorization', `Bearer ${b.token}`);
    expect(listB.body.total).toBe(1);
    expect(listB.body.items[0].ownerId).toBe(b.owner.id);
    expect(listB.body.items[0].teamName).toBe('Team B');

    const expensesB = await request(app)
      .get('/api/v1/expenses')
      .set('Authorization', `Bearer ${b.token}`);
    expect(expensesB.body.total).toBe(0);

    // Cross-tenant ID access must look like not found.
    const readOther = await request(app)
      .get(`/api/v1/bookings/${bookingA.body._id}`)
      .set('Authorization', `Bearer ${b.token}`);
    expect(readOther.status).toBe(404);

    const patchOther = await request(app)
      .patch(`/api/v1/bookings/${bookingA.body._id}`)
      .set('Authorization', `Bearer ${b.token}`)
      .send({ price: 1 });
    expect(patchOther.status).toBe(404);

    const cancelOther = await request(app)
      .post(`/api/v1/bookings/${bookingA.body._id}/cancel`)
      .set('Authorization', `Bearer ${b.token}`)
      .send({});
    expect(cancelOther.status).toBe(404);

    const deleteOtherExpense = await request(app)
      .delete(`/api/v1/expenses/${expenseA.body._id}`)
      .set('Authorization', `Bearer ${b.token}`);
    expect(deleteOtherExpense.status).toBe(404);

    const dailyB = await request(app)
      .get('/api/v1/reports/daily?date=2030-06-15')
      .set('Authorization', `Bearer ${b.token}`);
    expect(dailyB.body).toMatchObject({ completedCount: 0, bookedCount: 1, income: 0, expense: 0 });

    // Sync pull only returns the caller's rows.
    const pullB = await request(app)
      .get('/api/v1/sync/pull')
      .query({ deviceId: TEST_DEVICE_ID })
      .set('Authorization', `Bearer ${b.token}`);
    expect(pullB.body.changes.map((change: { id: string }) => change.id)).toEqual([
      bookingB.body._id,
    ]);

    // Sync push cannot overwrite another owner's record.
    const foreignPush = await request(app)
      .post('/api/v1/sync/push')
      .set('Authorization', `Bearer ${b.token}`)
      .send({
        deviceId: TEST_DEVICE_ID,
        changes: [
          {
            collection: 'bookings',
            op: 'update',
            id: bookingA.body._id,
            data: {
              _id: bookingA.body._id,
              teamName: 'Hijacked',
              date: '2030-06-15',
              startTime: '19:00',
              durationMinutes: 60,
              price: 1,
              status: 'booked',
            },
            updatedAt: T2,
          },
        ],
      });
    expect(foreignPush.body.results[0]).toMatchObject({ ok: false, code: 'FORBIDDEN' });

    const pullPublicA = await request(app).get(
      `/api/v1/public/schedule/${a.owner.publicId}?date=2030-06-15`,
    );
    const busySlotA = pullPublicA.body.slots.find(
      (slot: { startTime: string }) => slot.startTime === '19:00',
    );
    expect(busySlotA.available).toBe(false);

    const pullPublicB = await request(app).get(
      `/api/v1/public/schedule/${b.owner.publicId}?date=2030-06-15`,
    );
    expect(pullPublicB.body.fieldName).toBe('Field B');
  });

  it('blocks writes but keeps reads when the trial has expired', async () => {
    const owner = await provisionOwner(app);
    const booking = await request(app)
      .post('/api/v1/bookings')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        teamName: 'Existing Team',
        date: '2030-06-15',
        startTime: '19:00',
        durationMinutes: 60,
        price: 30000,
      });
    expect(booking.status).toBe(201);

    await OwnerModel.updateOne(
      { _id: owner.owner.id },
      { $set: { planExpiresAt: new Date(Date.now() - 1000) } },
    );

    // Reads stay available (view-only).
    const list = await request(app)
      .get('/api/v1/bookings')
      .set('Authorization', `Bearer ${owner.token}`);
    expect(list.status).toBe(200);
    expect(list.body.total).toBe(1);

    const report = await request(app)
      .get('/api/v1/reports/daily?date=2030-06-15')
      .set('Authorization', `Bearer ${owner.token}`);
    expect(report.status).toBe(200);

    const pull = await request(app)
      .get('/api/v1/sync/pull')
      .query({ deviceId: TEST_DEVICE_ID })
      .set('Authorization', `Bearer ${owner.token}`);
    expect(pull.status).toBe(200);

    // Every write endpoint is blocked.
    const createBooking = await request(app)
      .post('/api/v1/bookings')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        teamName: 'New Team',
        date: '2030-06-16',
        startTime: '19:00',
        durationMinutes: 60,
        price: 30000,
      });
    expect(createBooking.status).toBe(403);
    expect(createBooking.body.error.code).toBe('SUBSCRIPTION_EXPIRED');

    const updateBooking = await request(app)
      .patch(`/api/v1/bookings/${booking.body._id}`)
      .set('Authorization', `Bearer ${owner.token}`)
      .send({ price: 1000 });
    expect(updateBooking.status).toBe(403);

    const cancelBooking = await request(app)
      .post(`/api/v1/bookings/${booking.body._id}/cancel`)
      .set('Authorization', `Bearer ${owner.token}`)
      .send({});
    expect(cancelBooking.status).toBe(403);

    const createExpense = await request(app)
      .post('/api/v1/expenses')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({ date: '2030-06-15', category: 'water', amount: 1000 });
    expect(createExpense.status).toBe(403);

    const patchSettings = await request(app)
      .patch('/api/v1/settings')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({ ownerPhone: '09123456789' });
    expect(patchSettings.status).toBe(403);

    const push = await request(app)
      .post('/api/v1/sync/push')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        deviceId: TEST_DEVICE_ID,
        changes: [
          {
            collection: 'expenses',
            op: 'create',
            id: randomUUID(),
            data: {
              date: '2030-06-15',
              category: 'water',
              amount: 1000,
              note: null,
              deletedAt: null,
              createdAt: T1,
            },
            updatedAt: T1,
          },
        ],
      });
    expect(push.status).toBe(403);
    expect(push.body.error.code).toBe('SUBSCRIPTION_EXPIRED');

    // Payment submission stays open so an expired owner can renew.
    const admin = await loginAdmin(app);
    await request(app)
      .put('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${admin}`)
      .send({
        locations: [
          { id: 'loc-yangon', region: 'Yangon Region', township: 'Hlaing', monthlyPrice: 60000 },
        ],
      });
    await request(app)
      .patch(`/api/v1/admin/owners/${owner.owner.id}`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ locationId: 'loc-yangon' });
    const payment = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'monthly',
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'U Kyaw',
      });
    expect(payment.status).toBe(201);
    expect(payment.body.payment.amount).toBe(60000);
  });

  it('blocks writes while suspended and restores access after activation', async () => {
    const owner = await provisionOwner(app);
    const admin = await loginAdmin(app);

    await request(app)
      .patch(`/api/v1/admin/owners/${owner.owner.id}`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ status: 'suspended' });

    const me = await request(app)
      .get('/api/v1/account/me')
      .set('Authorization', `Bearer ${owner.token}`);
    expect(me.body.owner.access).toBe('suspended');

    const create = await request(app)
      .post('/api/v1/expenses')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({ date: '2030-06-15', category: 'water', amount: 1000 });
    expect(create.status).toBe(403);
    expect(create.body.error.code).toBe('ACCOUNT_SUSPENDED');

    await request(app)
      .patch(`/api/v1/admin/owners/${owner.owner.id}`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ status: 'active' });

    const after = await request(app)
      .post('/api/v1/expenses')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({ date: '2030-06-15', category: 'water', amount: 1000 });
    expect(after.status).toBe(201);
  });
});
