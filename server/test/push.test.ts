import type { Express } from 'express';
import request from 'supertest';
import { createApp } from '../src/app';
import { PushTokenModel } from '../src/models/pushToken';
import {
  setPushTransportForTests,
  type PushMessage,
} from '../src/services/push';
import { addDays, myanmarNow } from '../src/utils/time';
import {
  closeTestDb,
  connectTestDb,
  loginAdmin,
  provisionOwner,
  resetTestDb,
  type TestOwner,
} from './helpers/db';

interface RecordedPush {
  ownerId: string;
  message: PushMessage;
}

function auth(token: string, builder: request.Test): request.Test {
  return builder.set('Authorization', `Bearer ${token}`);
}

describe('FCM push tokens and notification triggers', () => {
  let app: Express;
  let pushes: RecordedPush[];

  beforeAll(async () => {
    await connectTestDb();
    app = createApp();
  });

  beforeEach(async () => {
    await resetTestDb();
    pushes = [];
    setPushTransportForTests((ownerId, message) => {
      pushes.push({ ownerId, message });
    });
  });

  afterAll(async () => {
    setPushTransportForTests(null);
    await closeTestDb();
  });

  it('registers, reassigns and unregisters push tokens per owner', async () => {
    const ownerA = await provisionOwner(app, { phone: '09111111111' });
    const ownerB = await provisionOwner(app, { phone: '09222222222' });

    const unauth = await request(app)
      .post('/api/v1/push/register')
      .send({ token: 'fcm-token-1234567890' });
    expect(unauth.status).toBe(401);

    const invalid = await auth(
      ownerA.token,
      request(app).post('/api/v1/push/register'),
    ).send({ token: 'short' });
    expect(invalid.status).toBe(400);
    expect(invalid.body.error.code).toBe('VALIDATION_ERROR');

    const registered = await auth(
      ownerA.token,
      request(app).post('/api/v1/push/register'),
    ).send({ token: 'fcm-token-1234567890', platform: 'android' });
    expect(registered.status).toBe(200);
    expect(registered.body).toEqual({ ok: true });
    const stored = await PushTokenModel.findById('fcm-token-1234567890').lean();
    expect(stored?.ownerId).toBe(ownerA.owner.id);
    expect(stored?.platform).toBe('android');

    // Another owner signing in on the same device reassigns the token.
    const reassigned = await auth(
      ownerB.token,
      request(app).post('/api/v1/push/register'),
    ).send({ token: 'fcm-token-1234567890', platform: 'android' });
    expect(reassigned.status).toBe(200);
    expect(
      (await PushTokenModel.findById('fcm-token-1234567890').lean())?.ownerId,
    ).toBe(ownerB.owner.id);

    // The previous owner cannot unregister a token they no longer own.
    await auth(
      ownerA.token,
      request(app).post('/api/v1/push/unregister'),
    ).send({ token: 'fcm-token-1234567890' });
    expect(await PushTokenModel.findById('fcm-token-1234567890')).not.toBeNull();

    const unregistered = await auth(
      ownerB.token,
      request(app).post('/api/v1/push/unregister'),
    ).send({ token: 'fcm-token-1234567890' });
    expect(unregistered.status).toBe(200);
    expect(await PushTokenModel.findById('fcm-token-1234567890')).toBeNull();
  });

  it('pushes the owner when a customer submits payment or cancels a booking', async () => {
    const owner = await provisionOwner(app);
    const date = addDays(myanmarNow().date, 2);

    const settings = await auth(
      owner.token,
      request(app).patch('/api/v1/settings'),
    ).send({
      onlineBookingEnabled: true,
      onlineBookingPrice: 15000,
      paymentAccountName: 'Test Field KBZPay',
      paymentAccountPhone: '09555000111',
      paymentInstructions: 'Transfer and submit the reference.',
    });
    expect(settings.status).toBe(200);

    const hold = await request(app)
      .post(`/api/v1/public/schedule/${owner.owner.publicId}/online-bookings`)
      .send({
        teamName: 'Client FC',
        phone: '09987654321',
        date,
        startTime: '10:00',
      });
    expect(hold.status).toBe(201);
    const bookingId = hold.body.onlineBooking.id as string;
    expect(pushes).toHaveLength(0);

    const paid = await request(app)
      .post(`/api/v1/public/online-bookings/${bookingId}/payment`)
      .send({
        senderName: 'Client Payer',
        senderPhone: '09987654321',
        transactionRef: '123456789012345',
      });
    expect(paid.status).toBe(200);
    expect(pushes).toHaveLength(1);
    expect(pushes[0].ownerId).toBe(owner.owner.id);
    expect(pushes[0].message).toMatchObject({
      title: 'Online booking စောင့်ဆိုင်းနေပါသည်',
      data: {
        type: 'online_booking_pending_review',
        onlineBookingId: bookingId,
      },
    });
    expect(pushes[0].message.body).toContain('Client FC');
    expect(pushes[0].message.body).toContain('15000 MMK');

    const cancelled = await request(app).post(
      `/api/v1/public/online-bookings/${bookingId}/cancel`,
    );
    expect(cancelled.status).toBe(200);
    expect(pushes).toHaveLength(2);
    expect(pushes[1].message).toMatchObject({
      title: 'Online booking ပယ်ဖျက်ခံရပါပြီ',
      data: { type: 'online_booking_cancelled', onlineBookingId: bookingId },
    });
  });

  it('pushes the owner when the admin approves or rejects a payment', async () => {
    const owner: TestOwner = await provisionOwner(app);
    const admin = await loginAdmin(app);

    await request(app)
      .put('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${admin}`)
      .send({
        locations: [
          {
            id: 'loc-yangon',
            region: 'Yangon Region',
            township: 'Hlaing',
            monthlyPrice: 60000,
          },
        ],
      });
    const assigned = await request(app)
      .patch(`/api/v1/admin/owners/${owner.owner.id}`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ locationId: 'loc-yangon' });
    expect(assigned.status).toBe(200);

    const first = await auth(
      owner.token,
      request(app).post('/api/v1/account/payments'),
    ).send({
      plan: 'monthly',
      method: 'kbzpay',
      senderPhone: '09123456789',
      senderName: 'U Kyaw',
    });
    expect(first.status).toBe(201);
    const approve = await request(app)
      .post(`/api/v1/admin/payments/${first.body.payment.id}/approve`)
      .set('Authorization', `Bearer ${admin}`);
    expect(approve.status).toBe(200);

    expect(pushes).toHaveLength(1);
    expect(pushes[0].ownerId).toBe(owner.owner.id);
    expect(pushes[0].message).toMatchObject({
      title: 'ငွေပေးချေမှု အတည်ပြုပြီးပါပြီ',
      data: { type: 'payment_approved' },
    });
    expect(pushes[0].message.body).toContain('1 လ');

    const second = await auth(
      owner.token,
      request(app).post('/api/v1/account/payments'),
    ).send({
      plan: 'monthly',
      method: 'kbzpay',
      senderPhone: '09123456789',
      senderName: 'U Kyaw',
    });
    expect(second.status).toBe(201);
    const reject = await request(app)
      .post(`/api/v1/admin/payments/${second.body.payment.id}/reject`)
      .set('Authorization', `Bearer ${admin}`)
      .send({ reviewNote: 'Reference မတွေ့ပါ။' });
    expect(reject.status).toBe(200);

    expect(pushes).toHaveLength(2);
    expect(pushes[1].message).toMatchObject({
      title: 'ငွေပေးချေမှု ပယ်ဖျက်ခံရပါပြီ',
      body: 'Reference မတွေ့ပါ။',
      data: { type: 'payment_rejected' },
    });
  });
});
