import type { Express } from 'express';
import request from 'supertest';
import { createApp } from '../src/app';
import { BookingModel } from '../src/models/booking';
import { ExpenseModel } from '../src/models/expense';
import { ExpenseCategoryModel } from '../src/models/expenseCategory';
import { OnlineBookingModel } from '../src/models/onlineBooking';
import { OwnerModel, remainingPlanDuration } from '../src/models/owner';
import { PaymentModel } from '../src/models/payment';
import { SettingsModel } from '../src/models/settings';
import {
  closeTestDb,
  connectTestDb,
  loginAdmin,
  provisionOwner,
  resetTestDb,
  type TestOwner,
} from './helpers/db';

describe('platform admin', () => {
  let app: Express;

  beforeAll(async () => {
    await connectTestDb();
    app = createApp();
  });

  beforeEach(() => resetTestDb());

  afterAll(() => closeTestDb());

  async function adminToken(): Promise<string> {
    return loginAdmin(app);
  }

  it('logs in with admin credentials and rejects wrong ones', async () => {
    const ok = await request(app)
      .post('/api/v1/admin/login')
      .send({ username: 'admin', password: 'admin-dev-password' });
    expect(ok.status).toBe(200);
    expect(ok.body.token).toEqual(expect.any(String));

    const wrong = await request(app)
      .post('/api/v1/admin/login')
      .send({ username: 'admin', password: 'wrong-password' });
    expect(wrong.status).toBe(401);
    expect(wrong.body.error.code).toBe('INVALID_CREDENTIALS');

    const owner = await provisionOwner(app);
    const forbidden = await request(app)
      .get('/api/v1/admin/owners')
      .set('Authorization', `Bearer ${owner.token}`);
    expect(forbidden.status).toBe(401);

    const adminOnOwnerApi = await request(app)
      .get('/api/v1/bookings')
      .set('Authorization', `Bearer ${ok.body.token}`);
    expect(adminOnOwnerApi.status).toBe(401);
  });

  it('lists, searches and edits owners', async () => {
    const first = await provisionOwner(app);
    const second = await provisionOwner(app, {
      phone: '09987654321',
      ownerName: 'Second Owner',
      fieldName: 'North Field',
    });
    const token = await adminToken();

    const list = await request(app)
      .get('/api/v1/admin/owners')
      .set('Authorization', `Bearer ${token}`);
    expect(list.status).toBe(200);
    expect(list.body.total).toBe(2);
    expect(list.body.items.map((item: { fieldName: string }) => item.fieldName)).toEqual(
      expect.arrayContaining(['Test Field', 'North Field']),
    );

    const search = await request(app)
      .get('/api/v1/admin/owners')
      .query({ query: 'north' })
      .set('Authorization', `Bearer ${token}`);
    expect(search.body.items).toHaveLength(1);
    expect(search.body.items[0].id).toBe(second.owner.id);

    const patched = await request(app)
      .patch(`/api/v1/admin/owners/${first.owner.id}`)
      .set('Authorization', `Bearer ${token}`)
      .send({ fieldName: 'Renamed Field', status: 'suspended' });
    expect(patched.status).toBe(200);
    expect(patched.body.owner).toMatchObject({
      fieldName: 'Renamed Field',
      status: 'suspended',
      access: 'suspended',
    });

    const details = await request(app)
      .get(`/api/v1/admin/owners/${first.owner.id}`)
      .set('Authorization', `Bearer ${token}`);
    expect(details.body.owner.fieldName).toBe('Renamed Field');
  });

  it('reports account stats, filters by access/plan type, and hides owner business data', async () => {
    const active = await provisionOwner(app);
    const expired = await provisionOwner(app, {
      phone: '09987654322',
      ownerName: 'Expired Owner',
      fieldName: 'Expired Field',
    });
    const suspended = await provisionOwner(app, {
      phone: '09987654323',
      ownerName: 'Suspended Owner',
      fieldName: 'Suspended Field',
    });
    await OwnerModel.updateOne(
      { _id: expired.owner.id },
      { $set: { planExpiresAt: new Date(Date.now() - 60_000) } },
    );
    const token = await adminToken();
    await request(app)
      .patch(`/api/v1/admin/owners/${suspended.owner.id}`)
      .set('Authorization', `Bearer ${token}`)
      .send({ status: 'suspended' });

    await BookingModel.create({
      _id: 'count-booking-1',
      ownerId: active.owner.id,
      teamName: 'Count FC',
      date: '2026-12-25',
      startTime: '10:00',
      durationMinutes: 60,
      endTime: '11:00',
      price: 15000,
    });
    await ExpenseModel.create({
      _id: 'count-expense-1',
      ownerId: active.owner.id,
      date: '2026-12-24',
      category: 'water',
      amount: 5000,
    });
    await OnlineBookingModel.create({
      _id: 'count-online-1',
      ownerId: active.owner.id,
      teamName: 'Online Client',
      phone: '09111111111',
      date: '2026-12-26',
      startTime: '12:00',
      durationMinutes: 60,
      endTime: '13:00',
      price: 15000,
      status: 'pending_review',
      holdExpiresAt: new Date(Date.now() + 10 * 60_000),
    });
    await PaymentModel.create({
      _id: 'count-payment-1',
      ownerId: active.owner.id,
      plan: 'monthly',
      durationMonths: 1,
      amount: 30000,
      method: 'kbzpay',
      senderName: 'Payer',
      senderPhone: '09222222222',
      reference: null,
      note: null,
      status: 'pending',
    });

    const stats = await request(app)
      .get('/api/v1/admin/stats')
      .set('Authorization', `Bearer ${token}`);
    expect(stats.status).toBe(200);
    expect(stats.body.owners).toMatchObject({
      total: 3,
      active: 1,
      expired: 1,
      suspended: 1,
      trial: 3,
      paid: 0,
      newLast7Days: 3,
    });
    expect(stats.body.data).toBeUndefined();
    expect(stats.body.generatedAt).toEqual(expect.any(String));

    const activeList = await request(app)
      .get('/api/v1/admin/owners')
      .query({ access: 'active' })
      .set('Authorization', `Bearer ${token}`);
    expect(activeList.status).toBe(200);
    expect(activeList.body.total).toBe(1);
    expect(activeList.body.items).toHaveLength(1);
    expect(activeList.body.items[0]).toMatchObject({
      id: active.owner.id,
      access: 'active',
    });
    expect(activeList.body.items[0].counts).toBeUndefined();

    const expiredList = await request(app)
      .get('/api/v1/admin/owners')
      .query({ access: 'expired' })
      .set('Authorization', `Bearer ${token}`);
    expect(expiredList.body.total).toBe(1);
    expect(expiredList.body.items[0].id).toBe(expired.owner.id);

    const suspendedList = await request(app)
      .get('/api/v1/admin/owners')
      .query({ access: 'suspended' })
      .set('Authorization', `Bearer ${token}`);
    expect(suspendedList.body.total).toBe(1);
    expect(suspendedList.body.items[0].id).toBe(suspended.owner.id);

    const paidList = await request(app)
      .get('/api/v1/admin/owners')
      .query({ planType: 'paid' })
      .set('Authorization', `Bearer ${token}`);
    expect(paidList.body.total).toBe(0);

    const trialList = await request(app)
      .get('/api/v1/admin/owners')
      .query({ planType: 'trial' })
      .set('Authorization', `Bearer ${token}`);
    expect(trialList.body.total).toBe(3);

    const detail = await request(app)
      .get(`/api/v1/admin/owners/${active.owner.id}`)
      .set('Authorization', `Bearer ${token}`);
    expect(detail.body.owner.counts).toBeUndefined();

    const removed = await request(app)
      .delete(`/api/v1/admin/owners/${active.owner.id}`)
      .set('Authorization', `Bearer ${token}`);
    expect(removed.status).toBe(200);
    expect(
      await OnlineBookingModel.countDocuments({ ownerId: active.owner.id }),
    ).toBe(0);
  });

  it('extends an owner subscription by monthly and yearly plans', async () => {
    const owner = await provisionOwner(app);
    const token = await adminToken();
    const before = new Date(owner.owner.planExpiresAt);

    const monthly = await request(app)
      .post(`/api/v1/admin/owners/${owner.owner.id}/extend`)
      .set('Authorization', `Bearer ${token}`)
      .send({ plan: 'monthly' });
    expect(monthly.status).toBe(200);
    expect(monthly.body.owner.plan).toBe('monthly');
    expect(monthly.body.owner.planMonths).toBe(1);
    const monthlyExpiry = new Date(monthly.body.owner.planExpiresAt);
    expect(monthlyExpiry.getTime() - before.getTime()).toBe(30 * 24 * 60 * 60 * 1000);

    const secondMonthly = await request(app)
      .post(`/api/v1/admin/owners/${owner.owner.id}/extend`)
      .set('Authorization', `Bearer ${token}`)
      .send({ plan: 'monthly' });
    expect(secondMonthly.status).toBe(200);
    expect(secondMonthly.body.owner.planMonths).toBe(2);
    const secondMonthlyExpiry = new Date(secondMonthly.body.owner.planExpiresAt);
    expect(secondMonthlyExpiry.getTime() - monthlyExpiry.getTime()).toBe(
      30 * 24 * 60 * 60 * 1000,
    );

    const yearly = await request(app)
      .post(`/api/v1/admin/owners/${owner.owner.id}/extend`)
      .set('Authorization', `Bearer ${token}`)
      .send({ plan: 'yearly' });
    expect(yearly.status).toBe(200);
    expect(yearly.body.owner.plan).toBe('yearly');
    expect(yearly.body.owner.planMonths).toBe(14);
    const yearlyExpiry = new Date(yearly.body.owner.planExpiresAt);
    expect(yearlyExpiry.getTime() - secondMonthlyExpiry.getTime()).toBe(
      365 * 24 * 60 * 60 * 1000,
    );

    const listed = await request(app)
      .get(`/api/v1/admin/owners/${owner.owner.id}`)
      .set('Authorization', `Bearer ${token}`);
    expect(listed.body.owner.planMonths).toBe(14);
  });

  it('lets the admin edit total plan months and adjusts expiry', async () => {
    const exampleNow = new Date('2026-12-23T04:00:00.000Z');
    expect(
      remainingPlanDuration(
        new Date('2027-05-22T08:22:24.535Z'),
        exampleNow,
      ),
    ).toEqual({ months: 5, days: 0, totalDays: 150 });
    expect(
      remainingPlanDuration(
        new Date('2027-02-03T04:05:06.000Z'),
        exampleNow,
      ),
    ).toEqual({ months: 1, days: 12, totalDays: 42 });
    expect(
      remainingPlanDuration(new Date('2026-12-20T00:00:00.000Z'), exampleNow),
    ).toEqual({ months: 0, days: 0, totalDays: 0 });

    const owner = await provisionOwner(app);
    const token = await adminToken();

    const first = await request(app)
      .post(`/api/v1/admin/owners/${owner.owner.id}/extend`)
      .set('Authorization', `Bearer ${token}`)
      .send({ plan: 'monthly' });
    const afterFirst = new Date(first.body.owner.planExpiresAt).getTime();
    const second = await request(app)
      .post(`/api/v1/admin/owners/${owner.owner.id}/extend`)
      .set('Authorization', `Bearer ${token}`)
      .send({ plan: 'monthly' });
    expect(second.body.owner.planMonths).toBe(2);
    const afterSecond = new Date(second.body.owner.planExpiresAt).getTime();

    const raised = await request(app)
      .post(`/api/v1/admin/owners/${owner.owner.id}/plan-months`)
      .set('Authorization', `Bearer ${token}`)
      .send({ months: 4 });
    expect(raised.status).toBe(200);
    expect(raised.body.owner.planMonths).toBe(4);
    const afterRaised = new Date(raised.body.owner.planExpiresAt).getTime();
    expect(afterRaised - afterSecond).toBe(60 * 24 * 60 * 60 * 1000);

    const lowered = await request(app)
      .post(`/api/v1/admin/owners/${owner.owner.id}/plan-months`)
      .set('Authorization', `Bearer ${token}`)
      .send({ months: 1 });
    expect(lowered.status).toBe(200);
    expect(lowered.body.owner.planMonths).toBe(1);
    const afterLowered = new Date(lowered.body.owner.planExpiresAt).getTime();
    expect(afterRaised - afterLowered).toBe(90 * 24 * 60 * 60 * 1000);

    const persisted = await OwnerModel.findById(owner.owner.id);
    expect(persisted?.planMonths).toBe(1);
    expect(persisted?.planExpiresAt.getTime()).toBe(afterLowered);
    expect(afterFirst).toBeLessThan(afterSecond);

    const exactExpiry = '2027-02-03T04:05:06.000Z';
    const exact = await request(app)
      .post(`/api/v1/admin/owners/${owner.owner.id}/plan-months`)
      .set('Authorization', `Bearer ${token}`)
      .send({ months: 3, planExpiresAt: exactExpiry });
    expect(exact.status).toBe(200);
    expect(exact.body.owner.planMonths).toBe(3);
    expect(exact.body.owner.plan).toBe('monthly');
    expect(exact.body.owner.planExpiresAt).toBe(exactExpiry);
    expect(typeof exact.body.owner.remainingMonths).toBe('number');
    expect(typeof exact.body.owner.remainingDays).toBe('number');
    expect(typeof exact.body.owner.remainingDaysTotal).toBe('number');
    const persistedExact = await OwnerModel.findById(owner.owner.id);
    expect(persistedExact?.planExpiresAt.toISOString()).toBe(exactExpiry);
    expect(persistedExact?.planMonths).toBe(3);

    const badExpiry = await request(app)
      .post(`/api/v1/admin/owners/${owner.owner.id}/plan-months`)
      .set('Authorization', `Bearer ${token}`)
      .send({ months: 3, planExpiresAt: 'not-a-date' });
    expect(badExpiry.status).toBe(400);

    const invalidLow = await request(app)
      .post(`/api/v1/admin/owners/${owner.owner.id}/plan-months`)
      .set('Authorization', `Bearer ${token}`)
      .send({ months: 0 });
    expect(invalidLow.status).toBe(400);
    const invalidHigh = await request(app)
      .post(`/api/v1/admin/owners/${owner.owner.id}/plan-months`)
      .set('Authorization', `Bearer ${token}`)
      .send({ months: 121 });
    expect(invalidHigh.status).toBe(400);
    const noAuth = await request(app)
      .post(`/api/v1/admin/owners/${owner.owner.id}/plan-months`)
      .send({ months: 3 });
    expect(noAuth.status).toBe(401);
  });

  it('updates location pricing and payment instructions', async () => {
    const token = await adminToken();

    const update = await request(app)
      .put('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${token}`)
      .send({
        locations: [
          { id: 'loc-yangon', region: 'Yangon Region', township: 'Hlaing', monthlyPrice: 60000 },
          { id: 'loc-naypyitaw', region: 'Naypyitaw Union Territory', township: 'Zabuthiri', monthlyPrice: 40000 },
          { id: 'loc-taunggyi', region: 'Shan State', township: 'Taunggyi', monthlyPrice: 60000 },
          { id: 'loc-mandalay', region: 'Mandalay Region', township: 'Chanayethazan', monthlyPrice: 50000 },
        ],
        kbzpayName: 'Field Owner',
        kbzpayPhone: '09123456789',
        wavepayName: 'Field Owner',
        wavepayPhone: '09123456789',
        bankName: 'KBZ Bank',
        bankAccountName: 'Field Owner',
        bankAccountNumber: '1234567890',
        instructions: 'Send transfer and submit this form.',
      });
    expect(update.status).toBe(200);
    expect(update.body.locations).toHaveLength(4);
    expect(update.body.locations).toEqual(
      expect.arrayContaining([
        { id: 'loc-yangon', region: 'Yangon Region', township: 'Hlaing', monthlyPrice: 60000 },
        { id: 'loc-naypyitaw', region: 'Naypyitaw Union Territory', township: 'Zabuthiri', monthlyPrice: 40000 },
        { id: 'loc-taunggyi', region: 'Shan State', township: 'Taunggyi', monthlyPrice: 60000 },
        { id: 'loc-mandalay', region: 'Mandalay Region', township: 'Chanayethazan', monthlyPrice: 50000 },
      ]),
    );
    expect(update.body).toMatchObject({
      kbzpayName: 'Field Owner',
      bankAccountNumber: '1234567890',
    });

    const publicInfo = await request(app).get('/api/v1/public/platform');
    expect(publicInfo.status).toBe(200);
    expect(publicInfo.body.locations).toHaveLength(4);
    expect(publicInfo.body.bankAccountNumber).toBe('1234567890');

    const settings = await request(app)
      .get('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${token}`);
    expect(settings.status).toBe(200);
    expect(settings.body.locations).toHaveLength(4);

    const badPhone = await request(app)
      .put('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${token}`)
      .send({ kbzpayPhone: '123456' });
    expect(badPhone.status).toBe(400);

    const invalidPrice = await request(app)
      .put('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${token}`)
      .send({ locations: [{ region: 'Yangon Region', township: 'Hlaing', monthlyPrice: -1 }] });
    expect(invalidPrice.status).toBe(400);

    const duplicateName = await request(app)
      .put('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${token}`)
      .send({
        locations: [
          { id: 'a', region: 'Yangon Region', township: 'Hlaing', monthlyPrice: 60000 },
          { id: 'b', region: 'yangon region', township: 'hlaing', monthlyPrice: 65000 },
        ],
      });
    expect(duplicateName.status).toBe(400);
    expect(duplicateName.body.error.code).toBe('VALIDATION_ERROR');

    const duplicateId = await request(app)
      .put('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${token}`)
      .send({
        locations: [
          { id: 'same', region: 'Yangon Region', township: 'Hlaing', monthlyPrice: 60000 },
          { id: 'same', region: 'Mandalay Region', township: 'Chanayethazan', monthlyPrice: 50000 },
        ],
      });
    expect(duplicateId.status).toBe(400);
    expect(duplicateId.body.error.code).toBe('VALIDATION_ERROR');
  });

  it('assigns an owner location and uses live location pricing for payment notices', async () => {
    const owner: TestOwner = await provisionOwner(app);
    const admin = await adminToken();

    await request(app)
      .put('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${admin}`)
      .send({
        locations: [
          { id: 'loc-yangon', region: 'Yangon Region', township: 'Hlaing', monthlyPrice: 60000 },
          { id: 'loc-naypyitaw', region: 'Naypyitaw Union Territory', township: 'Zabuthiri', monthlyPrice: 40000 },
          { id: 'loc-taunggyi', region: 'Shan State', township: 'Taunggyi', monthlyPrice: 0 },
        ],
      });

    // Unassigned owner cannot submit a payment notice.
    const unassigned = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'monthly',
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'U Kyaw',
      });
    expect(unassigned.status).toBe(409);
    expect(unassigned.body.error.code).toBe('PRICING_NOT_SET');

    // A location whose monthly fee is not set yet (0) still blocks payments.
    const assignedUnpriced = await request(app)
      .patch(`/api/v1/admin/owners/${owner.owner.id}`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ locationId: 'loc-taunggyi' });
    expect(assignedUnpriced.status).toBe(200);
    expect(assignedUnpriced.body.owner.location).toMatchObject({
      id: 'loc-taunggyi',
      region: 'Shan State',
      township: 'Taunggyi',
      monthlyPrice: 0,
    });
    const unpriced = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'monthly',
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'U Kyaw',
      });
    expect(unpriced.status).toBe(409);
    expect(unpriced.body.error.code).toBe('PRICING_NOT_SET');

    const unknownLocation = await request(app)
      .patch(`/api/v1/admin/owners/${owner.owner.id}`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ locationId: 'loc-missing' });
    expect(unknownLocation.status).toBe(400);
    expect(unknownLocation.body.error.code).toBe('VALIDATION_ERROR');

    const assigned = await request(app)
      .patch(`/api/v1/admin/owners/${owner.owner.id}`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ locationId: 'loc-yangon' });
    expect(assigned.status).toBe(200);
    expect(assigned.body.owner).toMatchObject({
      locationId: 'loc-yangon',
      location: { id: 'loc-yangon', region: 'Yangon Region', township: 'Hlaing', monthlyPrice: 60000 },
    });

    const me = await request(app)
      .get('/api/v1/account/me')
      .set('Authorization', `Bearer ${owner.token}`);
    expect(me.body.owner.location).toEqual({
      id: 'loc-yangon',
      region: 'Yangon Region',
      township: 'Hlaing',
      monthlyPrice: 60000,
    });

    const missingName = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'monthly',
        method: 'kbzpay',
        senderPhone: '09123456789',
      });
    expect(missingName.status).toBe(400);

    const badSenderPhone = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'monthly',
        method: 'kbzpay',
        senderPhone: '123456',
        senderName: 'U Kyaw',
      });
    expect(badSenderPhone.status).toBe(400);
    expect(badSenderPhone.body.error.details).toEqual(
      expect.arrayContaining([expect.objectContaining({ field: 'senderPhone' })]),
    );

    const submitted = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'monthly',
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'U Kyaw',
        reference: 'TXN-001',
        note: 'Paid this morning',
      });
    expect(submitted.status).toBe(201);
    expect(submitted.body.payment).toMatchObject({
      ownerId: owner.owner.id,
      plan: 'monthly',
      amount: 60000,
      method: 'kbzpay',
      senderName: 'U Kyaw',
      durationMonths: 1,
      status: 'pending',
    });

    const duplicatePending = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'monthly',
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'U Kyaw',
      });
    expect(duplicatePending.status).toBe(409);
    expect(duplicatePending.body.error.code).toBe('PAYMENT_PENDING_EXISTS');

    const mine = await request(app)
      .get('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`);
    expect(mine.body.items).toHaveLength(1);

    const pending = await request(app)
      .get('/api/v1/admin/payments')
      .query({ status: 'pending' })
      .set('Authorization', `Bearer ${admin}`);
    expect(pending.status).toBe(200);
    expect(pending.body.items).toHaveLength(1);
    expect(pending.body.items[0].owner).toMatchObject({
      phone: '09123456789',
      location: { id: 'loc-yangon', region: 'Yangon Region', township: 'Hlaing', monthlyPrice: 60000 },
    });

    // Updating the location fee applies live to assigned owners; already
    // submitted notices keep their original amount.
    const repriced = await request(app)
      .put('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${admin}`)
      .send({
        locations: [
          { id: 'loc-yangon', region: 'Yangon Region', township: 'Hlaing', monthlyPrice: 65000 },
          { id: 'loc-naypyitaw', region: 'Naypyitaw Union Territory', township: 'Zabuthiri', monthlyPrice: 40000 },
        ],
      });
    expect(repriced.status).toBe(200);

    const meAfter = await request(app)
      .get('/api/v1/account/me')
      .set('Authorization', `Bearer ${owner.token}`);
    expect(meAfter.body.owner.location.monthlyPrice).toBe(65000);

    const detailAfter = await request(app)
      .get(`/api/v1/admin/owners/${owner.owner.id}`)
      .set('Authorization', `Bearer ${admin}`);
    expect(detailAfter.body.owner.location.monthlyPrice).toBe(65000);

    // Simulate an expired trial before approving.
    await OwnerModel.updateOne(
      { _id: owner.owner.id },
      { $set: { planExpiresAt: new Date(Date.now() - 86_400_000) } },
    );

    const approved = await request(app)
      .post(`/api/v1/admin/payments/${submitted.body.payment.id}/approve`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ reviewNote: 'Received' });
    expect(approved.status).toBe(200);
    expect(approved.body.payment.status).toBe('approved');
    expect(approved.body.payment.amount).toBe(60000);
    expect(approved.body.owner).toMatchObject({
      plan: 'monthly',
      access: 'active',
      location: { id: 'loc-yangon', region: 'Yangon Region', township: 'Hlaing', monthlyPrice: 65000 },
    });
    const expiry = new Date(approved.body.owner.planExpiresAt).getTime();
    expect(expiry).toBeGreaterThan(Date.now() + 29 * 24 * 60 * 60 * 1000);

    const reviewedAgain = await request(app)
      .post(`/api/v1/admin/payments/${submitted.body.payment.id}/reject`)
      .set('Authorization', `Bearer ${admin}`)
      .send({});
    expect(reviewedAgain.status).toBe(409);
    expect(reviewedAgain.body.error.code).toBe('PAYMENT_ALREADY_REVIEWED');

    const second = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'yearly',
        method: 'bank',
        senderPhone: '09123456789',
        senderName: 'Daw Hla',
      });
    expect(second.status).toBe(201);
    expect(second.body.payment).toMatchObject({
      plan: 'yearly',
      durationMonths: 12,
      amount: 780000,
    });

    const rejected = await request(app)
      .post(`/api/v1/admin/payments/${second.body.payment.id}/reject`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ reviewNote: 'Transfer not found' });
    expect(rejected.status).toBe(200);
    expect(rejected.body.payment).toMatchObject({
      status: 'rejected',
      reviewNote: 'Transfer not found',
    });

    const removed = await request(app)
      .delete(`/api/v1/account/payments/${second.body.payment.id}`)
      .set('Authorization', `Bearer ${owner.token}`);
    expect(removed.status).toBe(200);
    expect(removed.body).toEqual({ ok: true });

    const afterDelete = await request(app)
      .get('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`);
    expect(afterDelete.body.items).toHaveLength(1);
    expect(afterDelete.body.items[0].id).toBe(submitted.body.payment.id);

    const audit = await request(app)
      .get('/api/v1/admin/payments')
      .set('Authorization', `Bearer ${admin}`);
    expect(audit.body.items).toHaveLength(2);
    const deletedAudit = audit.body.items.find(
      (item: { id: string }) => item.id === second.body.payment.id,
    );
    expect(deletedAudit.deletedByOwnerAt).toEqual(expect.any(String));
  });

  it('prices custom months from the assigned location and protects pending notices', async () => {
    const owner = await provisionOwner(app);
    const other = await provisionOwner(app, {
      phone: '09987654321',
      ownerName: 'Other Owner',
      fieldName: 'Other Field',
    });
    const admin = await adminToken();

    await request(app)
      .put('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${admin}`)
      .send({
        locations: [
          { id: 'loc-mandalay', region: 'Mandalay Region', township: 'Chanayethazan', monthlyPrice: 50000 },
          { id: 'loc-yangon', region: 'Yangon Region', township: 'Hlaing', monthlyPrice: 60000 },
        ],
      });
    await request(app)
      .patch(`/api/v1/admin/owners/${owner.owner.id}`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ locationId: 'loc-mandalay' });
    await request(app)
      .patch(`/api/v1/admin/owners/${other.owner.id}`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ locationId: 'loc-yangon' });

    const missingMonths = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'custom',
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'Daw Hla',
      });
    expect(missingMonths.status).toBe(400);
    expect(missingMonths.body.error.code).toBe('VALIDATION_ERROR');

    const invalidMonths = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'custom',
        durationMonths: 121,
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'Daw Hla',
      });
    expect(invalidMonths.status).toBe(400);

    const unknownPlan = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: '3m',
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'Daw Hla',
      });
    expect(unknownPlan.status).toBe(400);
    expect(unknownPlan.body.error.code).toBe('VALIDATION_ERROR');

    const before = new Date(owner.owner.planExpiresAt);
    const submitted = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'custom',
        durationMonths: 7,
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'Daw Hla',
      });
    expect(submitted.status).toBe(201);
    expect(submitted.body.payment).toMatchObject({
      plan: 'custom-7m',
      durationMonths: 7,
      amount: 350000,
      senderName: 'Daw Hla',
      status: 'pending',
    });

    const duplicate = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'monthly',
        method: 'wavepay',
        senderPhone: '09123456789',
        senderName: 'Daw Hla',
      });
    expect(duplicate.status).toBe(409);
    expect(duplicate.body.error.code).toBe('PAYMENT_PENDING_EXISTS');

    const deletePending = await request(app)
      .delete(`/api/v1/account/payments/${submitted.body.payment.id}`)
      .set('Authorization', `Bearer ${owner.token}`);
    expect(deletePending.status).toBe(409);
    expect(deletePending.body.error.code).toBe('PAYMENT_REVIEW_PENDING');

    const crossTenantDelete = await request(app)
      .delete(`/api/v1/account/payments/${submitted.body.payment.id}`)
      .set('Authorization', `Bearer ${other.token}`);
    expect(crossTenantDelete.status).toBe(404);

    const pending = await request(app)
      .get('/api/v1/admin/payments')
      .query({ status: 'pending' })
      .set('Authorization', `Bearer ${admin}`);
    expect(pending.body.items[0].senderName).toBe('Daw Hla');
    expect(pending.body.items[0].owner.location).toMatchObject({
      id: 'loc-mandalay',
      region: 'Mandalay Region',
      township: 'Chanayethazan',
      monthlyPrice: 50000,
    });

    const approved = await request(app)
      .post(`/api/v1/admin/payments/${submitted.body.payment.id}/approve`)
      .set('Authorization', `Bearer ${admin}`)
      .send({});
    expect(approved.status).toBe(200);
    expect(approved.body.owner).toMatchObject({
      plan: 'custom-7m',
      planMonths: 7,
      access: 'active',
    });
    const expiry = new Date(approved.body.owner.planExpiresAt).getTime();
    expect(expiry - before.getTime()).toBe(210 * 24 * 60 * 60 * 1000);

    const removed = await request(app)
      .delete(`/api/v1/account/payments/${submitted.body.payment.id}`)
      .set('Authorization', `Bearer ${owner.token}`);
    expect(removed.status).toBe(200);

    const mine = await request(app)
      .get('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`);
    expect(mine.body.items).toHaveLength(0);

    const audit = await request(app)
      .get('/api/v1/admin/payments')
      .set('Authorization', `Bearer ${admin}`);
    expect(audit.body.items).toHaveLength(1);
    expect(audit.body.items[0].deletedByOwnerAt).toEqual(expect.any(String));

    const second = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'custom',
        durationMonths: 2,
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'Daw Hla',
      });
    expect(second.status).toBe(201);
    expect(second.body.payment.amount).toBe(100000);
  });

  it('filters owners by location and clears assignments when a location is removed', async () => {
    const token = await adminToken();
    const first = await provisionOwner(app);
    const second = await provisionOwner(app, {
      phone: '09987654321',
      ownerName: 'Second Owner',
      fieldName: 'Second Field',
    });

    await request(app)
      .put('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${token}`)
      .send({
        locations: [
          { id: 'loc-yangon', region: 'Yangon Region', township: 'Hlaing', monthlyPrice: 60000 },
          { id: 'loc-taunggyi', region: 'Shan State', township: 'Taunggyi', monthlyPrice: 60000 },
          { id: 'loc-mandalay', region: 'Mandalay Region', township: 'Chanayethazan', monthlyPrice: 50000 },
        ],
      });
    await request(app)
      .patch(`/api/v1/admin/owners/${first.owner.id}`)
      .set('Authorization', `Bearer ${token}`)
      .send({ locationId: 'loc-mandalay' });
    await request(app)
      .patch(`/api/v1/admin/owners/${second.owner.id}`)
      .set('Authorization', `Bearer ${token}`)
      .send({ locationId: 'loc-taunggyi' });

    const filtered = await request(app)
      .get('/api/v1/admin/owners')
      .query({ locationId: 'loc-mandalay' })
      .set('Authorization', `Bearer ${token}`);
    expect(filtered.status).toBe(200);
    expect(filtered.body.total).toBe(1);
    expect(filtered.body.items[0]).toMatchObject({
      id: first.owner.id,
      locationId: 'loc-mandalay',
      location: { id: 'loc-mandalay', region: 'Mandalay Region', township: 'Chanayethazan', monthlyPrice: 50000 },
    });

    const reassigned = await request(app)
      .patch(`/api/v1/admin/owners/${first.owner.id}`)
      .set('Authorization', `Bearer ${token}`)
      .send({ locationId: 'loc-yangon' });
    expect(reassigned.status).toBe(200);
    expect(reassigned.body.owner.location).toEqual({
      id: 'loc-yangon',
      region: 'Yangon Region',
      township: 'Hlaing',
      monthlyPrice: 60000,
    });

    const beforePayment = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${first.token}`)
      .send({
        plan: 'custom',
        durationMonths: 2,
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'U Kyaw',
      });
    expect(beforePayment.status).toBe(201);
    expect(beforePayment.body.payment.amount).toBe(120000);

    // Removing a location unassigns owners who used it.
    const removedLocation = await request(app)
      .put('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${token}`)
      .send({
        locations: [
          { id: 'loc-taunggyi', region: 'Shan State', township: 'Taunggyi', monthlyPrice: 60000 },
          { id: 'loc-mandalay', region: 'Mandalay Region', township: 'Chanayethazan', monthlyPrice: 50000 },
        ],
      });
    expect(removedLocation.status).toBe(200);

    const cleared = await request(app)
      .get(`/api/v1/admin/owners/${first.owner.id}`)
      .set('Authorization', `Bearer ${token}`);
    expect(cleared.body.owner).toMatchObject({
      locationId: null,
      location: null,
    });
    const stillAssigned = await request(app)
      .get(`/api/v1/admin/owners/${second.owner.id}`)
      .set('Authorization', `Bearer ${token}`);
    expect(stillAssigned.body.owner.location).toMatchObject({
      id: 'loc-taunggyi',
      region: 'Shan State',
      township: 'Taunggyi',
      monthlyPrice: 60000,
    });

    const noLocation = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${second.token}`)
      .send({
        plan: 'monthly',
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'U Kyaw',
      });
    expect(noLocation.status).toBe(201);

    const blocked = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${first.token}`)
      .send({
        plan: 'monthly',
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'U Kyaw',
      });
    expect(blocked.status).toBe(409);
    expect(blocked.body.error.code).toBe('PRICING_NOT_SET');

    const manualExtend = await request(app)
      .post(`/api/v1/admin/owners/${second.owner.id}/extend`)
      .set('Authorization', `Bearer ${token}`)
      .send({ durationMonths: 3, plan: 'custom-3m' });
    expect(manualExtend.status).toBe(200);
    expect(manualExtend.body.owner).toMatchObject({
      plan: 'custom-3m',
      planMonths: 3,
      location: { id: 'loc-taunggyi', region: 'Shan State', township: 'Taunggyi', monthlyPrice: 60000 },
    });

    const invalidPlan = await request(app)
      .post(`/api/v1/admin/owners/${first.owner.id}/extend`)
      .set('Authorization', `Bearer ${token}`)
      .send({ plan: '3m' });
    expect(invalidPlan.status).toBe(400);
    expect(invalidPlan.body.error.code).toBe('VALIDATION_ERROR');
  });

  it('deletes an unused owner account with tenant data while keeping payment audit', async () => {
    const owner = await provisionOwner(app);
    const admin = await adminToken();

    const booking = await request(app)
      .post('/api/v1/bookings')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        teamName: 'Soon Gone FC',
        date: '2030-08-10',
        startTime: '19:00',
        durationMinutes: 60,
        price: 30000,
      });
    expect(booking.status).toBe(201);
    const expense = await request(app)
      .post('/api/v1/expenses')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({ date: '2030-08-10', category: 'water', amount: 5000 });
    expect(expense.status).toBe(201);
    await ExpenseCategoryModel.create({
      _id: '11111111-1111-4111-8111-111111111111',
      ownerId: owner.owner.id,
      name: 'Ground care',
    });

    await request(app)
      .put('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${admin}`)
      .send({
        locations: [{ id: 'loc-yangon', region: 'Yangon Region', township: 'Hlaing', monthlyPrice: 60000 }],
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
        senderName: 'Owner Name',
      });
    expect(payment.status).toBe(201);

    const forbidden = await request(app)
      .delete(`/api/v1/admin/owners/${owner.owner.id}`)
      .set('Authorization', `Bearer ${owner.token}`);
    expect(forbidden.status).toBe(401);

    const removed = await request(app)
      .delete(`/api/v1/admin/owners/${owner.owner.id}`)
      .set('Authorization', `Bearer ${admin}`);
    expect(removed.status).toBe(200);
    expect(removed.body).toEqual({
      ok: true,
      deletedOwnerId: owner.owner.id,
    });

    expect(await OwnerModel.findById(owner.owner.id)).toBeNull();
    expect(await SettingsModel.findById(owner.owner.id)).toBeNull();
    expect(await BookingModel.countDocuments({ ownerId: owner.owner.id })).toBe(0);
    expect(await ExpenseModel.countDocuments({ ownerId: owner.owner.id })).toBe(0);
    expect(
      await ExpenseCategoryModel.countDocuments({ ownerId: owner.owner.id }),
    ).toBe(0);

    // Payment records remain for audit, with owner now removed.
    expect(await PaymentModel.countDocuments({ ownerId: owner.owner.id })).toBe(1);
    const audit = await request(app)
      .get('/api/v1/admin/payments')
      .set('Authorization', `Bearer ${admin}`);
    const auditItem = audit.body.items.find(
      (item: { id: string }) => item.id === payment.body.payment.id,
    );
    expect(auditItem.owner).toBeNull();
    expect(auditItem.senderName).toBe('Owner Name');

    // Deleted owner can no longer log in or use an old token; public link is gone.
    const login = await request(app)
      .post('/api/v1/auth/login')
      .send({ phone: owner.phone, password: owner.password });
    expect(login.status).toBe(401);
    const oldToken = await request(app)
      .get('/api/v1/bookings')
      .set('Authorization', `Bearer ${owner.token}`);
    expect(oldToken.status).toBe(401);
    const publicLink = await request(app).get(
      `/api/v1/public/schedule/${owner.owner.publicId}`,
    );
    expect(publicLink.status).toBe(404);

    const again = await request(app)
      .delete(`/api/v1/admin/owners/${owner.owner.id}`)
      .set('Authorization', `Bearer ${admin}`);
    expect(again.status).toBe(404);
  });

  it('extends the owner plan only once when approve requests race', async () => {
    const owner = await provisionOwner(app);
    const admin = await adminToken();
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
    const submitted = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'monthly',
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'U Kyaw',
      });
    expect(submitted.status).toBe(201);
    const before = await OwnerModel.findById(owner.owner.id);
    const expiryBefore = before!.planExpiresAt.getTime();

    const results = await Promise.all(
      Array.from({ length: 5 }, () =>
        request(app)
          .post(`/api/v1/admin/payments/${submitted.body.payment.id}/approve`)
          .set('Authorization', `Bearer ${admin}`)
          .send({}),
      ),
    );
    const statuses = results.map((result) => result.status).sort();
    expect(statuses).toEqual([200, 409, 409, 409, 409]);
    for (const result of results.filter((item) => item.status === 409)) {
      expect(result.body.error.code).toBe('PAYMENT_ALREADY_REVIEWED');
    }

    const after = await OwnerModel.findById(owner.owner.id);
    expect(after!.planMonths).toBe(1);
    expect(after!.plan).toBe('monthly');
    expect(after!.planExpiresAt.getTime()).toBeGreaterThan(expiryBefore + 29 * 86400000);
    expect(after!.planExpiresAt.getTime()).toBeLessThan(expiryBefore + 31 * 86400000);
  });

  it('keeps both extensions when an admin extend races with payment approval', async () => {
    const owner = await provisionOwner(app);
    const admin = await adminToken();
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
    const submitted = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'monthly',
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'U Kyaw',
      });
    expect(submitted.status).toBe(201);

    const [approved, extended] = await Promise.all([
      request(app)
        .post(`/api/v1/admin/payments/${submitted.body.payment.id}/approve`)
        .set('Authorization', `Bearer ${admin}`)
        .send({}),
      request(app)
        .post(`/api/v1/admin/owners/${owner.owner.id}/extend`)
        .set('Authorization', `Bearer ${admin}`)
        .send({ plan: 'monthly' }),
    ]);
    expect(approved.status).toBe(200);
    expect(extended.status).toBe(200);

    const after = await OwnerModel.findById(owner.owner.id);
    expect(after!.planMonths).toBe(2);
    expect(after!.planExpiresAt.getTime()).toBeGreaterThan(
      Date.now() + 59 * 86400000,
    );
  });

  it('reviews a payment once when approve and reject race', async () => {
    const owner = await provisionOwner(app);
    const admin = await adminToken();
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
    const submitted = await request(app)
      .post('/api/v1/account/payments')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({
        plan: 'monthly',
        method: 'kbzpay',
        senderPhone: '09123456789',
        senderName: 'U Kyaw',
      });
    expect(submitted.status).toBe(201);

    const [approve, reject] = await Promise.all([
      request(app)
        .post(`/api/v1/admin/payments/${submitted.body.payment.id}/approve`)
        .set('Authorization', `Bearer ${admin}`)
        .send({}),
      request(app)
        .post(`/api/v1/admin/payments/${submitted.body.payment.id}/reject`)
        .set('Authorization', `Bearer ${admin}`)
        .send({ reviewNote: 'Duplicate' }),
    ]);
    expect([approve.status, reject.status].sort()).toEqual([200, 409]);

    const stored = await PaymentModel.findById(submitted.body.payment.id);
    const after = await OwnerModel.findById(owner.owner.id);
    if (approve.status === 200) {
      expect(stored!.status).toBe('approved');
      expect(after!.planMonths).toBe(1);
    } else {
      expect(stored!.status).toBe('rejected');
      expect(after!.planMonths).toBe(0);
    }
  });

  it('logs out an admin token', async () => {
    const token = await adminToken();
    const logout = await request(app)
      .post('/api/v1/admin/logout')
      .set('Authorization', `Bearer ${token}`);
    expect(logout.status).toBe(200);

    const after = await request(app)
      .get('/api/v1/admin/owners')
      .set('Authorization', `Bearer ${token}`);
    expect(after.status).toBe(401);
  });
});
