import type { Express } from 'express';
import request from 'supertest';
import { createApp } from '../src/app';
import { OnlineBookingModel } from '../src/models/onlineBooking';
import { addDays, myanmarNow } from '../src/utils/time';
import { closeTestDb, connectTestDb, provisionOwner, resetTestDb, type TestOwner } from './helpers/db';

const QR_IMAGE = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

function futureDate(days = 2): string {
  return addDays(myanmarNow().date, days);
}

function auth(token: string, builder: request.Test): request.Test {
  return builder.set('Authorization', `Bearer ${token}`);
}

describe('online booking and MMQR prepayment', () => {
  let app: Express;
  let owner: TestOwner;
  let date: string;

  beforeAll(async () => {
    await connectTestDb();
    app = createApp();
  });

  beforeEach(async () => {
    await resetTestDb();
    owner = await provisionOwner(app);
    date = futureDate();
  });

  afterAll(() => closeTestDb());

  function schedulePath(targetDate = date): string {
    return `/api/v1/public/schedule/${owner.owner.publicId}?date=${targetDate}`;
  }

  async function enableOnlineBooking(overrides: Record<string, unknown> = {}) {
    const response = await auth(
      owner.token,
      request(app).patch('/api/v1/settings'),
    ).send({
      onlineBookingEnabled: true,
      onlineBookingPrice: 15000,
      paymentAccountName: 'Test Field KBZPay',
      paymentAccountPhone: '09555000111',
      paymentQrImage: QR_IMAGE,
      paymentInstructions: 'Scan MMQR and transfer the exact amount.',
      ...overrides,
    });
    expect(response.status).toBe(200);
    return response;
  }

  async function createHold(startTime = '10:00', targetDate = date) {
    return request(app)
      .post(`/api/v1/public/schedule/${owner.owner.publicId}/online-bookings`)
      .send({
        teamName: 'Client FC',
        phone: '09987654321',
        date: targetDate,
        startTime,
      });
  }

  async function pay(bookingId: string, overrides: Record<string, unknown> = {}) {
    return request(app)
      .post(`/api/v1/public/online-bookings/${bookingId}/payment`)
      .send({
        senderName: 'Client Payer',
        senderPhone: '09987654321',
        transactionRef: '123456789012345',
        ...overrides,
      });
  }

  it('is off by default and exposes no payment details until enabled', async () => {
    const schedule = await request(app).get(schedulePath());
    expect(schedule.status).toBe(200);
    expect(schedule.body.onlineBooking).toEqual({ enabled: false });
    expect(JSON.stringify(schedule.body)).not.toContain('price');

    const disabled = await createHold();
    expect(disabled.status).toBe(403);
    expect(disabled.body.error.code).toBe('ONLINE_BOOKING_DISABLED');

    const settings = await auth(owner.token, request(app).get('/api/v1/settings'));
    expect(settings.body).toMatchObject({
      onlineBookingEnabled: false,
      effectiveOnlineBookingPrice: 15000,
      paymentQrImage: null,
    });
  });

  it('publishes online booking price without exposing payment details publicly', async () => {
    const patch = await enableOnlineBooking();
    expect(patch.body).toMatchObject({
      onlineBookingEnabled: true,
      onlineBookingPrice: 15000,
      effectiveOnlineBookingPrice: 15000,
      paymentAccountName: 'Test Field KBZPay',
      paymentAccountPhone: '09555000111',
      paymentQrImage: QR_IMAGE,
      paymentInstructions: 'Scan MMQR and transfer the exact amount.',
    });

    const schedule = await request(app).get(schedulePath());
    expect(schedule.status).toBe(200);
    expect(schedule.body.onlineBooking).toEqual({
      enabled: true,
      price: 15000,
      noRefundNotice: expect.stringContaining('No refund'),
    });
    const serialized = JSON.stringify(schedule.body);
    expect(serialized).not.toContain('Test Field KBZPay');
    expect(serialized).not.toContain('09555000111');
    expect(serialized).not.toContain('Scan MMQR');
    expect(serialized).not.toContain(QR_IMAGE);
    expect(serialized).not.toContain('Client FC');
    expect(serialized).not.toContain('123456789012345');
  });

  it('validates booking windows and scheduled slot alignment', async () => {
    await enableOnlineBooking();

    const offGrid = await createHold('10:30');
    expect(offGrid.status).toBe(400);

    const tooFar = await createHold('10:00', futureDate(10));
    expect(tooFar.status).toBe(409);
    expect(tooFar.body.error.code).toBe('DATE_NOT_BOOKABLE');

    const past = await createHold('10:00', addDays(myanmarNow().date, -1));
    expect(past.status).toBe(409);
    expect(past.body.error.code).toBe('DATE_NOT_BOOKABLE');
  });

  it('holds a slot, blocks conflicts, and confirms after payment approval', async () => {
    await enableOnlineBooking();

    const hold = await createHold();
    expect(hold.status).toBe(201);
    expect(hold.body).toMatchObject({
      holdMinutes: 10,
      onlineBooking: {
        teamName: 'Client FC',
        date,
        startTime: '10:00',
        endTime: '11:00',
        price: 15000,
        status: 'awaiting_payment',
        paymentSubmitted: false,
        noRefund: false,
      },
      payment: {
        accountName: 'Test Field KBZPay',
        qrImage: QR_IMAGE,
      },
    });
    const id = hold.body.onlineBooking.id as string;
    const holdRemainingMs =
      Date.parse(hold.body.onlineBooking.holdExpiresAt) - Date.now();
    expect(holdRemainingMs).toBeGreaterThan(9 * 60 * 1000);
    expect(holdRemainingMs).toBeLessThanOrEqual(10 * 60 * 1000 + 2000);

    const heldSchedule = await request(app).get(schedulePath());
    const heldSlot = heldSchedule.body.slots.find(
      (slot: { startTime: string }) => slot.startTime === '10:00',
    );
    expect(heldSlot).toMatchObject({ available: false, pending: true });
    // Other visitors only see a pending slot, never the owner's QR/account.
    const heldJson = JSON.stringify(heldSchedule.body);
    expect(heldJson).not.toContain('Test Field KBZPay');
    expect(heldJson).not.toContain('09555000111');
    expect(heldJson).not.toContain(QR_IMAGE);

    const duplicate = await createHold();
    expect(duplicate.status).toBe(409);
    expect(duplicate.body.error.code).toBe('SLOT_TAKEN');

    // The paying client can restore their own unpaid request with payment info.
    const ownStatus = await request(app).get(`/api/v1/public/online-bookings/${id}`);
    expect(ownStatus.status).toBe(200);
    expect(ownStatus.body.payment).toMatchObject({
      accountName: 'Test Field KBZPay',
      accountPhone: '09555000111',
      qrImage: QR_IMAGE,
      instructions: 'Scan MMQR and transfer the exact amount.',
    });

    const ownerConflict = await auth(
      owner.token,
      request(app).post('/api/v1/bookings'),
    ).send({
      teamName: 'Manual FC',
      date,
      startTime: '10:00',
      durationMinutes: 60,
      price: 15000,
    });
    expect(ownerConflict.status).toBe(409);
    expect(ownerConflict.body.error.code).toBe('SLOT_TAKEN');

    const listBeforePayment = await auth(
      owner.token,
      request(app).get('/api/v1/online-bookings'),
    );
    expect(listBeforePayment.status).toBe(200);
    expect(listBeforePayment.body.total).toBe(1);
    expect(listBeforePayment.body.items[0]).toMatchObject({
      id,
      phone: '09987654321',
      status: 'awaiting_payment',
      payment: null,
    });

    const approveEarly = await auth(
      owner.token,
      request(app).post(`/api/v1/online-bookings/${id}/approve`),
    ).send({});
    expect(approveEarly.status).toBe(409);
    expect(approveEarly.body.error.code).toBe('PAYMENT_NOT_SUBMITTED');

    const paid = await pay(id, { slipImage: QR_IMAGE });
    expect(paid.status).toBe(200);
    expect(paid.body.onlineBooking).toMatchObject({
      status: 'pending_review',
      paymentSubmitted: true,
      senderName: 'Client Payer',
      transactionRef: '123456789012345',
      noRefund: false,
    });

    const duplicatePay = await pay(id);
    expect(duplicatePay.status).toBe(409);
    expect(duplicatePay.body.error.code).toBe('PAYMENT_ALREADY_SUBMITTED');

    // While awaiting owner review the slot stays locked as pending, other
    // clients cannot start a payment, and payment details are no longer sent
    // with the public status response.
    const pendingSchedule = await request(app).get(schedulePath());
    const pendingSlot = pendingSchedule.body.slots.find(
      (slot: { startTime: string }) => slot.startTime === '10:00',
    );
    expect(pendingSlot).toMatchObject({ available: false, pending: true });
    const pendingDuplicate = await createHold();
    expect(pendingDuplicate.status).toBe(409);
    expect(pendingDuplicate.body.error.code).toBe('SLOT_TAKEN');
    const pendingStatus = await request(app).get(`/api/v1/public/online-bookings/${id}`);
    expect(pendingStatus.body.onlineBooking.status).toBe('pending_review');
    expect(pendingStatus.body.payment).toBeUndefined();

    const ownerList = await auth(owner.token, request(app).get('/api/v1/online-bookings'));
    expect(ownerList.body.items[0].payment).toMatchObject({
      senderName: 'Client Payer',
      senderPhone: '09987654321',
      transactionRef: '123456789012345',
      slipImage: QR_IMAGE,
    });

    const approved = await auth(
      owner.token,
      request(app).post(`/api/v1/online-bookings/${id}/approve`),
    ).send({ reviewNote: 'Transfer received' });
    expect(approved.status).toBe(200);
    expect(approved.body.onlineBooking).toMatchObject({
      id,
      status: 'confirmed',
      reviewNote: 'Transfer received',
    });
    expect(approved.body.booking).toMatchObject({
      teamName: 'Client FC',
      phone: '09987654321',
      date,
      startTime: '10:00',
      endTime: '11:00',
      price: 15000,
      deposit: null,
      depositRefunded: null,
      status: 'booked',
      source: 'online',
      paymentStatus: 'paid',
      paidAmount: 15000,
      cancelledBy: null,
      onlineBookingId: id,
    });
    const bookingId = approved.body.booking._id as string;
    expect(approved.body.onlineBooking.bookingId).toBe(bookingId);

    const publicStatus = await request(app).get(`/api/v1/public/online-bookings/${id}`);
    expect(publicStatus.status).toBe(200);
    expect(publicStatus.body.onlineBooking).toMatchObject({
      id,
      status: 'confirmed',
      bookingId,
      noRefund: false,
    });
    expect(publicStatus.body.payment).toBeUndefined();

    const confirmedSchedule = await request(app).get(schedulePath());
    const confirmedSlot = confirmedSchedule.body.slots.find(
      (slot: { startTime: string }) => slot.startTime === '10:00',
    );
    expect(confirmedSlot).toMatchObject({ available: false, pending: false });

    const approveAgain = await auth(
      owner.token,
      request(app).post(`/api/v1/online-bookings/${id}/approve`),
    ).send({});
    expect(approveAgain.status).toBe(409);
    expect(approveAgain.body.error.code).toBe('ONLINE_BOOKING_NOT_PENDING');

    const bookings = await auth(owner.token, request(app).get(`/api/v1/bookings?date=${date}`));
    expect(bookings.body.total).toBe(1);
    expect(bookings.body.items[0]._id).toBe(bookingId);
  });

  it('prevents a public hold and a manual booking racing for overlapping times', async () => {
    await enableOnlineBooking();

    const [manual, hold] = await Promise.all([
      auth(owner.token, request(app).post('/api/v1/bookings')).send({
        teamName: 'Manual FC',
        date,
        startTime: '10:30',
        durationMinutes: 60,
        price: 15000,
      }),
      createHold('10:00'),
    ]);
    // Public slot 10:00-11:00 overlaps manual 10:30-11:30: exactly one wins.
    expect([manual.status, hold.status].sort()).toEqual([201, 409]);
    const conflict = manual.status === 409 ? manual : hold;
    expect(conflict.body.error.code).toBe('SLOT_TAKEN');
  });

  it('prevents an owner approval and a manual booking racing for overlapping times', async () => {
    await enableOnlineBooking();
    const hold = await createHold('10:00');
    const id = hold.body.onlineBooking.id as string;
    expect((await pay(id)).status).toBe(200);

    const [approved, manual] = await Promise.all([
      auth(owner.token, request(app).post(`/api/v1/online-bookings/${id}/approve`)).send({}),
      auth(owner.token, request(app).post('/api/v1/bookings')).send({
        teamName: 'Manual FC',
        date,
        startTime: '10:30',
        durationMinutes: 60,
        price: 15000,
      }),
    ]);
    expect([approved.status, manual.status].sort()).toEqual([200, 409]);
    const conflict = approved.status === 409 ? approved : manual;
    expect(conflict.body.error.code).toBe('SLOT_TAKEN');

    const bookings = await auth(owner.token, request(app).get(`/api/v1/bookings?date=${date}`));
    expect(bookings.body.total).toBe(1);
    const stored = await OnlineBookingModel.findById(id);
    expect(stored!.status).toBe(approved.status === 200 ? 'confirmed' : 'pending_review');
  });

  it('treats a paid cancellation as non-refundable and keeps the income', async () => {
    await enableOnlineBooking();
    const hold = await createHold('11:00');
    const id = hold.body.onlineBooking.id as string;
    expect((await pay(id)).status).toBe(200);
    const approved = await auth(
      owner.token,
      request(app).post(`/api/v1/online-bookings/${id}/approve`),
    ).send({});
    expect(approved.status).toBe(200);
    const bookingId = approved.body.booking._id as string;

    const cancelled = await request(app).post(`/api/v1/public/online-bookings/${id}/cancel`);
    expect(cancelled.status).toBe(200);
    expect(cancelled.body.onlineBooking).toMatchObject({
      status: 'cancelled',
      cancelledBy: 'client',
      noRefund: true,
    });
    expect(cancelled.body.onlineBooking.noRefundNotice).toContain('No refund');

    const cancelledAgain = await request(app).post(`/api/v1/public/online-bookings/${id}/cancel`);
    expect(cancelledAgain.status).toBe(200);
    expect(cancelledAgain.body.onlineBooking.noRefund).toBe(true);

    const booking = await auth(owner.token, request(app).get(`/api/v1/bookings/${bookingId}`));
    expect(booking.body).toMatchObject({
      status: 'cancelled',
      cancelledBy: 'client',
      paymentStatus: 'paid',
      paidAmount: 15000,
      deposit: null,
    });

    const schedule = await request(app).get(schedulePath());
    const freedSlot = schedule.body.slots.find(
      (slot: { startTime: string }) => slot.startTime === '11:00',
    );
    expect(freedSlot.available).toBe(true);

    const dailyReport = await auth(
      owner.token,
      request(app).get(`/api/v1/reports/daily?date=${date}`),
    );
    expect(dailyReport.status).toBe(200);
    expect(dailyReport.body.income).toBe(15000);

    const month = date.slice(0, 7);
    const monthlyReport = await auth(
      owner.token,
      request(app).get(`/api/v1/reports/monthly?month=${month}`),
    );
    expect(monthlyReport.body.income).toBe(15000);

    // The freed slot can be booked online again.
    const rebook = await createHold('11:00');
    expect(rebook.status).toBe(201);
  });

  it('lets the owner reject a request and free the slot', async () => {
    await enableOnlineBooking();
    const hold = await createHold('12:00');
    const id = hold.body.onlineBooking.id as string;
    expect((await pay(id)).status).toBe(200);

    const beforeReject = await request(app).get(schedulePath());
    expect(
      beforeReject.body.slots.find(
        (item: { startTime: string }) => item.startTime === '12:00',
      ),
    ).toMatchObject({ available: false, pending: true });

    const rejected = await auth(
      owner.token,
      request(app).post(`/api/v1/online-bookings/${id}/reject`),
    ).send({ reviewNote: 'Transaction not found' });
    expect(rejected.status).toBe(200);
    expect(rejected.body.onlineBooking).toMatchObject({
      status: 'rejected',
      reviewNote: 'Transaction not found',
      noRefund: false,
    });

    const schedule = await request(app).get(schedulePath());
    const slot = schedule.body.slots.find(
      (item: { startTime: string }) => item.startTime === '12:00',
    );
    expect(slot).toMatchObject({ available: true, pending: false });

    const publicStatus = await request(app).get(`/api/v1/public/online-bookings/${id}`);
    expect(publicStatus.body.onlineBooking.status).toBe('rejected');
    expect(publicStatus.body.onlineBooking.reviewNote).toBe('Transaction not found');
    expect(publicStatus.body.payment).toBeUndefined();

    // After rejection another customer can hold and pay for the slot again.
    const secondHold = await createHold('12:00');
    expect(secondHold.status).toBe(201);
    const secondPay = await pay(secondHold.body.onlineBooking.id as string);
    expect(secondPay.status).toBe(200);
    expect(secondPay.body.onlineBooking.status).toBe('pending_review');

    const again = await auth(
      owner.token,
      request(app).post(`/api/v1/online-bookings/${id}/reject`),
    ).send({});
    expect(again.status).toBe(409);
  });

  it('lets the owner cancel a confirmed paid booking with a no-refund notice', async () => {
    await enableOnlineBooking();
    const hold = await createHold('13:00');
    const id = hold.body.onlineBooking.id as string;
    expect((await pay(id)).status).toBe(200);
    const approved = await auth(
      owner.token,
      request(app).post(`/api/v1/online-bookings/${id}/approve`),
    ).send({});
    const bookingId = approved.body.booking._id as string;

    const ownerCancel = await auth(
      owner.token,
      request(app).post(`/api/v1/bookings/${bookingId}/cancel`),
    ).send({});
    expect(ownerCancel.status).toBe(200);
    expect(ownerCancel.body).toMatchObject({
      status: 'cancelled',
      cancelledBy: 'owner',
      paymentStatus: 'paid',
      paidAmount: 15000,
      noRefund: true,
    });
    expect(ownerCancel.body.noRefundNotice).toContain('No refund');

    const publicStatus = await request(app).get(`/api/v1/public/online-bookings/${id}`);
    expect(publicStatus.body.onlineBooking).toMatchObject({
      status: 'cancelled',
      cancelledBy: 'owner',
      noRefund: true,
    });
  });

  it('counts a paid request cancelled before approval as retained income', async () => {
    await enableOnlineBooking();
    const hold = await createHold('16:00');
    const id = hold.body.onlineBooking.id as string;
    expect((await pay(id)).status).toBe(200);

    const cancelled = await request(app).post(`/api/v1/public/online-bookings/${id}/cancel`);
    expect(cancelled.status).toBe(200);
    expect(cancelled.body.onlineBooking).toMatchObject({
      status: 'cancelled',
      cancelledBy: 'client',
      noRefund: true,
    });
    expect(cancelled.body.onlineBooking.noRefundNotice).toContain('No refund');
    const retainedId = cancelled.body.onlineBooking.bookingId as string;
    expect(retainedId).toBeTruthy();

    const booking = await auth(owner.token, request(app).get(`/api/v1/bookings/${retainedId}`));
    expect(booking.body).toMatchObject({
      status: 'cancelled',
      source: 'online',
      paymentStatus: 'paid',
      paidAmount: 15000,
      cancelledBy: 'client',
      deposit: null,
    });

    const dailyReport = await auth(
      owner.token,
      request(app).get(`/api/v1/reports/daily?date=${date}`),
    );
    expect(dailyReport.body.income).toBe(15000);

    const schedule = await request(app).get(schedulePath());
    const freedSlot = schedule.body.slots.find(
      (slot: { startTime: string }) => slot.startTime === '16:00',
    );
    expect(freedSlot.available).toBe(true);

    // The cancelled request can no longer be approved by the owner.
    const approve = await auth(
      owner.token,
      request(app).post(`/api/v1/online-bookings/${id}/approve`),
    ).send({});
    expect(approve.status).toBe(409);
    expect(approve.body.error.code).toBe('ONLINE_BOOKING_NOT_PENDING');
  });

  it('expires unpaid holds after the payment window', async () => {
    await enableOnlineBooking();
    const hold = await createHold('14:00');
    const id = hold.body.onlineBooking.id as string;

    await OnlineBookingModel.updateOne(
      { _id: id },
      { $set: { holdExpiresAt: new Date(Date.now() - 1000) } },
    );

    const schedule = await request(app).get(schedulePath());
    const slot = schedule.body.slots.find(
      (item: { startTime: string }) => item.startTime === '14:00',
    );
    expect(slot).toMatchObject({ available: true, pending: false });

    const status = await request(app).get(`/api/v1/public/online-bookings/${id}`);
    expect(status.body.onlineBooking.status).toBe('expired');

    const latePayment = await pay(id);
    expect(latePayment.status).toBe(409);
    expect(latePayment.body.error.code).toBe('ONLINE_BOOKING_NOT_PAYABLE');

    const newHold = await createHold('14:00');
    expect(newHold.status).toBe(201);
  });

  it('keeps online booking requests isolated per owner and requires login', async () => {
    await enableOnlineBooking();
    const hold = await createHold('15:00');
    const id = hold.body.onlineBooking.id as string;

    expect((await request(app).get('/api/v1/online-bookings')).status).toBe(401);

    const other = await provisionOwner(app, {
      phone: '09111111111',
      ownerName: 'Other Owner',
      fieldName: 'Other Field',
    });
    const otherList = await auth(other.token, request(app).get('/api/v1/online-bookings'));
    expect(otherList.body.total).toBe(0);

    const otherApprove = await auth(
      other.token,
      request(app).post(`/api/v1/online-bookings/${id}/approve`),
    ).send({});
    expect(otherApprove.status).toBe(404);

    const otherReject = await auth(
      other.token,
      request(app).post(`/api/v1/online-bookings/${id}/reject`),
    ).send({});
    expect(otherReject.status).toBe(404);
  });

  it('hides online booking when the owner subscription is suspended', async () => {
    await enableOnlineBooking();
    const existingHold = await createHold('17:00');
    const existingId = existingHold.body.onlineBooking.id as string;

    const { OwnerModel } = await import('../src/models/owner');
    await OwnerModel.updateOne(
      { _id: owner.owner.id },
      { $set: { status: 'suspended' } },
    );

    const schedule = await request(app).get(schedulePath());
    expect(schedule.body.onlineBooking).toEqual({ enabled: false });

    const hold = await createHold();
    expect(hold.status).toBe(403);
    expect(hold.body.error.code).toBe('ONLINE_BOOKING_DISABLED');

    const payment = await pay(existingId);
    expect(payment.status).toBe(403);
    expect(payment.body.error.code).toBe('ONLINE_BOOKING_DISABLED');
  });

  it('falls back to 15000 by default and accepts a custom online price', async () => {
    await enableOnlineBooking({ onlineBookingPrice: null });
    let schedule = await request(app).get(schedulePath());
    expect(schedule.body.onlineBooking.price).toBe(15000);

    const defaultHold = await createHold('16:00');
    expect(defaultHold.status).toBe(201);
    expect(defaultHold.body.onlineBooking.price).toBe(15000);

    const custom = await auth(
      owner.token,
      request(app).patch('/api/v1/settings'),
    ).send({ onlineBookingPrice: 25000 });
    expect(custom.status).toBe(200);
    expect(custom.body).toMatchObject({
      onlineBookingPrice: 25000,
      effectiveOnlineBookingPrice: 25000,
    });

    schedule = await request(app).get(schedulePath());
    expect(schedule.body.onlineBooking.price).toBe(25000);

    const customHold = await createHold('18:00');
    expect(customHold.status).toBe(201);
    expect(customHold.body.onlineBooking.price).toBe(25000);
  });

  it('propagates an owner cancellation from sync push with no-refund notice', async () => {
    await enableOnlineBooking();
    const hold = await createHold('16:00');
    const onlineId = hold.body.onlineBooking.id as string;
    await pay(onlineId);
    const approved = await auth(
      owner.token,
      request(app).post(`/api/v1/online-bookings/${onlineId}/approve`),
    ).send({});
    expect(approved.status).toBe(200);
    const booking = approved.body.booking as Record<string, unknown>;
    const bookingId = booking._id as string;
    const cancelledAt = new Date(Date.now() + 1000).toISOString();

    const pushed = await auth(
      owner.token,
      request(app).post('/api/v1/sync/push'),
    ).send({
      deviceId: 'test-device',
      changes: [
        {
          collection: 'bookings',
          op: 'update',
          id: bookingId,
          updatedAt: cancelledAt,
          data: {
            teamName: booking.teamName,
            phone: booking.phone,
            date: booking.date,
            startTime: booking.startTime,
            durationMinutes: booking.durationMinutes,
            price: booking.price,
            deposit: null,
            depositRefunded: null,
            status: 'cancelled',
            completedAt: null,
            cancelledAt,
            note: booking.note,
            createdAt: booking.createdAt,
          },
        },
      ],
    });
    expect(pushed.status).toBe(200);
    expect(pushed.body.results[0]).toMatchObject({ ok: true });

    const status = await request(app).get(`/api/v1/public/online-bookings/${onlineId}`);
    expect(status.body.onlineBooking).toMatchObject({
      status: 'cancelled',
      cancelledBy: 'owner',
      noRefund: true,
      noRefundNotice: expect.stringContaining('No refund'),
    });

    const schedule = await request(app).get(schedulePath());
    const slot = schedule.body.slots.find(
      (item: { startTime: string }) => item.startTime === '16:00',
    );
    expect(slot).toMatchObject({ available: true, pending: false });

    const daily = await auth(
      owner.token,
      request(app).get(`/api/v1/reports/daily?date=${date}`),
    );
    expect(daily.status).toBe(200);
    expect(daily.body.income).toBe(15000);
  });

  it('allows deleting finished requests only and keeps the linked Booking ledger', async () => {
    await enableOnlineBooking();

    // Active holds can never be manually deleted from the requests list.
    const awaiting = await createHold('09:00');
    const awaitingId = awaiting.body.onlineBooking.id as string;
    const deleteAwaiting = await auth(
      owner.token,
      request(app).delete(`/api/v1/online-bookings/${awaitingId}`),
    );
    expect(deleteAwaiting.status).toBe(409);
    expect(deleteAwaiting.body.error.code).toBe('ONLINE_BOOKING_NOT_DELETABLE');

    const pending = await createHold('10:00');
    const pendingId = pending.body.onlineBooking.id as string;
    expect((await pay(pendingId)).status).toBe(200);
    const deletePending = await auth(
      owner.token,
      request(app).delete(`/api/v1/online-bookings/${pendingId}`),
    );
    expect(deletePending.status).toBe(409);
    expect(deletePending.body.error.code).toBe('ONLINE_BOOKING_NOT_DELETABLE');

    // A confirmed request can be hidden from the list; its Booking row and
    // income reports stay exactly as they were.
    const approved = await auth(
      owner.token,
      request(app).post(`/api/v1/online-bookings/${pendingId}/approve`),
    ).send({});
    expect(approved.status).toBe(200);
    const bookingId = approved.body.booking._id as string;

    const dailyBefore = await auth(
      owner.token,
      request(app).get(`/api/v1/reports/daily?date=${date}`),
    );
    const deleted = await auth(
      owner.token,
      request(app).delete(`/api/v1/online-bookings/${pendingId}`),
    );
    expect(deleted.status).toBe(200);
    expect(deleted.body.onlineBooking).toMatchObject({
      id: pendingId,
      status: 'confirmed',
      bookingId,
      deletedBy: 'owner',
      deleteReason: 'manual',
    });
    expect(deleted.body.onlineBooking.deletedAt).toBeTruthy();

    const list = await auth(owner.token, request(app).get('/api/v1/online-bookings'));
    expect(list.body.total).toBe(1);
    expect(list.body.items[0].id).toBe(awaitingId);

    const bookings = await auth(owner.token, request(app).get(`/api/v1/bookings?date=${date}`));
    expect(bookings.body.total).toBe(1);
    expect(bookings.body.items[0]._id).toBe(bookingId);
    const daily = await auth(
      owner.token,
      request(app).get(`/api/v1/reports/daily?date=${date}`),
    );
    expect(daily.status).toBe(200);
    expect(daily.body).toEqual(dailyBefore.body);

    // The archived marker is delivered through sync pull as a delete op.
    const pull = await auth(
      owner.token,
      request(app).get('/api/v1/sync/pull?deviceId=test-device'),
    );
    const archived = pull.body.changes.find(
      (entry: { collection: string; id: string }) =>
        entry.collection === 'onlineBookings' && entry.id === pendingId,
    );
    expect(archived).toMatchObject({
      op: 'delete',
      data: {
        id: pendingId,
        deletedBy: 'owner',
        deleteReason: 'manual',
      },
    });

    // Deleting again is a 404; other owners cannot see/delete it.
    const again = await auth(
      owner.token,
      request(app).delete(`/api/v1/online-bookings/${pendingId}`),
    );
    expect(again.status).toBe(404);
    const other = await provisionOwner(app, {
      phone: '09222222222',
      ownerName: 'Other Owner',
      fieldName: 'Other Field',
    });
    const otherDelete = await auth(
      other.token,
      request(app).delete(`/api/v1/online-bookings/${pendingId}`),
    );
    expect(otherDelete.status).toBe(404);

    // Manual delete also works for rejected, cancelled and expired requests.
    const rejectedHold = await createHold('12:00');
    const rejectedId = rejectedHold.body.onlineBooking.id as string;
    await pay(rejectedId);
    await auth(
      owner.token,
      request(app).post(`/api/v1/online-bookings/${rejectedId}/reject`),
    ).send({});
    expect(
      (
        await auth(
          owner.token,
          request(app).delete(`/api/v1/online-bookings/${rejectedId}`),
        )
      ).status,
    ).toBe(200);

    await request(app).post(`/api/v1/public/online-bookings/${awaitingId}/cancel`);
    expect(
      (
        await auth(
          owner.token,
          request(app).delete(`/api/v1/online-bookings/${awaitingId}`),
        )
      ).status,
    ).toBe(200);

    const expiredHold = await createHold('13:00');
    const expiredId = expiredHold.body.onlineBooking.id as string;
    await OnlineBookingModel.updateOne(
      { _id: expiredId },
      { $set: { holdExpiresAt: new Date(Date.now() - 1000) } },
    );
    expect(
      (
        await auth(
          owner.token,
          request(app).delete(`/api/v1/online-bookings/${expiredId}`),
        )
      ).status,
    ).toBe(200);
  });

  it('refuses manual deletion when the owner subscription is suspended', async () => {
    await enableOnlineBooking();
    const hold = await createHold('09:00');
    const id = hold.body.onlineBooking.id as string;
    await request(app).post(`/api/v1/public/online-bookings/${id}/cancel`);

    const { OwnerModel } = await import('../src/models/owner');
    await OwnerModel.updateOne(
      { _id: owner.owner.id },
      { $set: { status: 'suspended' } },
    );
    const deleted = await auth(
      owner.token,
      request(app).delete(`/api/v1/online-bookings/${id}`),
    );
    expect(deleted.status).toBe(403);
    expect(deleted.body.error.code).toBe('ACCOUNT_SUSPENDED');
  });

  it('auto-archives confirmed requests after match end without touching Booking', async () => {
    await enableOnlineBooking();
    const hold = await createHold('10:00');
    const id = hold.body.onlineBooking.id as string;
    await pay(id);
    const approved = await auth(
      owner.token,
      request(app).post(`/api/v1/online-bookings/${id}/approve`),
    ).send({});
    const bookingId = approved.body.booking._id as string;

    // Simulate the match end time having passed (yesterday in Myanmar time).
    await OnlineBookingModel.updateOne(
      { _id: id },
      { $set: { date: addDays(myanmarNow().date, -1) } },
    );

    const dailyBefore = await auth(
      owner.token,
      request(app).get(`/api/v1/reports/daily?date=${date}`),
    );
    const list = await auth(owner.token, request(app).get('/api/v1/online-bookings'));
    expect(list.body.total).toBe(0);

    const notices = await auth(
      owner.token,
      request(app).get('/api/v1/online-bookings/notices'),
    );
    expect(notices.status).toBe(200);
    expect(notices.body.items).toHaveLength(1);
    expect(notices.body.items[0]).toMatchObject({
      id,
      status: 'confirmed',
      deletedBy: 'system',
      deleteReason: 'confirmed_ended',
    });

    // Linked Booking + income report remain intact after auto-archive.
    const bookings = await auth(owner.token, request(app).get(`/api/v1/bookings?date=${date}`));
    expect(bookings.body.total).toBe(1);
    expect(bookings.body.items[0]._id).toBe(bookingId);
    const daily = await auth(
      owner.token,
      request(app).get(`/api/v1/reports/daily?date=${date}`),
    );
    expect(daily.body).toEqual(dailyBefore.body);

    const stored = await OnlineBookingModel.findById(id).lean();
    expect(stored).toMatchObject({
      deletedBy: 'system',
      deleteReason: 'confirmed_ended',
    });
    expect(stored?.deletedAt).toBeTruthy();
  });

  it('auto-archives terminal requests 24 hours after their reference time', async () => {
    await enableOnlineBooking();
    const old = new Date(Date.now() - 25 * 60 * 60 * 1000);

    const rejectedHold = await createHold('11:00');
    const rejectedId = rejectedHold.body.onlineBooking.id as string;
    await pay(rejectedId);
    await auth(
      owner.token,
      request(app).post(`/api/v1/online-bookings/${rejectedId}/reject`),
    ).send({});
    await OnlineBookingModel.updateOne(
      { _id: rejectedId },
      { $set: { reviewedAt: old } },
    );

    const cancelledHold = await createHold('12:00');
    const cancelledId = cancelledHold.body.onlineBooking.id as string;
    await pay(cancelledId);
    const cancelled = await request(app).post(
      `/api/v1/public/online-bookings/${cancelledId}/cancel`,
    );
    expect(cancelled.status).toBe(200);
    await OnlineBookingModel.updateOne(
      { _id: cancelledId },
      { $set: { cancelledAt: old } },
    );

    const expiredHold = await createHold('13:00');
    const expiredId = expiredHold.body.onlineBooking.id as string;
    await OnlineBookingModel.updateOne(
      { _id: expiredId },
      { $set: { holdExpiresAt: old, status: 'expired' } },
    );

    const list = await auth(owner.token, request(app).get('/api/v1/online-bookings'));
    expect(list.body.total).toBe(0);

    const notices = await auth(
      owner.token,
      request(app).get('/api/v1/online-bookings/notices'),
    );
    const byId = new Map<string, Record<string, unknown>>(
      notices.body.items.map((item: Record<string, unknown>) => [item.id as string, item]),
    );
    for (const id of [rejectedId, cancelledId, expiredId]) {
      expect(byId.get(id)).toMatchObject({
        deletedBy: 'system',
        deleteReason: 'stale_24h',
      });
    }
  });

  it('times out pending review after 24 hours, archives it, and releases the slot', async () => {
    await enableOnlineBooking();
    const hold = await createHold('14:00');
    const id = hold.body.onlineBooking.id as string;
    await pay(id);
    const old = new Date(Date.now() - 25 * 60 * 60 * 1000);
    await OnlineBookingModel.updateOne(
      { _id: id },
      { $set: { 'payment.submittedAt': old } },
    );

    const schedule = await request(app).get(schedulePath());
    expect(
      schedule.body.slots.find(
        (slot: { startTime: string }) => slot.startTime === '14:00',
      ),
    ).toMatchObject({ available: true, pending: false });

    const list = await auth(owner.token, request(app).get('/api/v1/online-bookings'));
    expect(list.body.total).toBe(0);

    const notices = await auth(
      owner.token,
      request(app).get('/api/v1/online-bookings/notices'),
    );
    expect(notices.body.items[0]).toMatchObject({
      id,
      status: 'expired',
      deletedBy: 'system',
      deleteReason: 'pending_timeout',
      payment: { transactionRef: '123456789012345' },
    });

    const stored = await OnlineBookingModel.findById(id).lean();
    expect(stored).toMatchObject({
      status: 'expired',
      deletedBy: 'system',
      deleteReason: 'pending_timeout',
    });

    const bookings = await auth(owner.token, request(app).get(`/api/v1/bookings?date=${date}`));
    expect(bookings.body.total).toBe(0);

    // The released slot can be held again by another customer.
    const rebook = await createHold('14:00');
    expect(rebook.status).toBe(201);
  });

  it('does not archive an expired unpaid hold until 24 hours after expiry', async () => {
    await enableOnlineBooking();
    const hold = await createHold('15:00');
    const id = hold.body.onlineBooking.id as string;
    const twoHoursAgo = new Date(Date.now() - 2 * 60 * 60 * 1000);
    await OnlineBookingModel.updateOne(
      { _id: id },
      { $set: { holdExpiresAt: twoHoursAgo } },
    );

    const list = await auth(owner.token, request(app).get('/api/v1/online-bookings'));
    expect(list.body.total).toBe(1);
    expect(list.body.items[0]).toMatchObject({ id, status: 'expired' });
    expect(list.body.items[0].deletedAt).toBeNull();
  });

  it('pulls online booking requests through sync with payment details', async () => {
    await enableOnlineBooking();
    const hold = await createHold('16:00');
    const onlineId = hold.body.onlineBooking.id as string;
    await pay(onlineId, { senderName: 'Payer One', transactionRef: '987654321098765' });

    const pull = await auth(
      owner.token,
      request(app).get('/api/v1/sync/pull?deviceId=test-device'),
    ).send({});
    expect(pull.status).toBe(200);
    const change = pull.body.changes.find(
      (entry: { collection: string; id: string }) =>
        entry.collection === 'onlineBookings' && entry.id === onlineId,
    );
    expect(change).toBeDefined();
    expect(change.data).toMatchObject({
      id: onlineId,
      status: 'pending_review',
      phone: '09987654321',
      price: 15000,
      payment: {
        senderName: 'Payer One',
        senderPhone: '09987654321',
        transactionRef: '987654321098765',
      },
    });
  });

  it('rejects malformed online booking phones, sender phones and references', async () => {
    await enableOnlineBooking();

    for (const phone of ['123456', '091234', '08123456789', '0998765432a', '+95998765432']) {
      const badPhone = await request(app)
        .post(`/api/v1/public/schedule/${owner.owner.publicId}/online-bookings`)
        .send({
          teamName: 'Client FC',
          phone,
          date,
          startTime: '09:00',
        });
      expect(badPhone.status).toBe(400);
      expect(badPhone.body.error.details).toEqual(
        expect.arrayContaining([expect.objectContaining({ field: 'phone' })]),
      );
    }

    const hold = await request(app)
      .post(`/api/v1/public/schedule/${owner.owner.publicId}/online-bookings`)
      .send({
        teamName: 'Client FC',
        phone: '+95 9 987 654 321',
        date,
        startTime: '09:00',
      });
    expect(hold.status).toBe(201);
    const id = hold.body.onlineBooking.id as string;

    for (const senderPhone of ['123456', '091234', '0998765432a']) {
      const badSender = await pay(id, { senderPhone });
      expect(badSender.status).toBe(400);
      expect(badSender.body.error.details).toEqual(
        expect.arrayContaining([expect.objectContaining({ field: 'senderPhone' })]),
      );
    }

    for (const transactionRef of [
      'TXN-1234567890',
      '12345678901234',
      '12345678901234567890123456',
      '123456789012345abc',
      ' 12345 678901234 ',
    ]) {
      const badRef = await pay(id, { transactionRef });
      expect(badRef.status).toBe(400);
      expect(badRef.body.error.details).toEqual(
        expect.arrayContaining([expect.objectContaining({ field: 'transactionRef' })]),
      );
    }

    const valid = await pay(id, {
      senderPhone: '+95 9 987 654 321',
      transactionRef: '123456789012345',
    });
    expect(valid.status).toBe(200);
    expect(valid.body.onlineBooking).toMatchObject({
      status: 'pending_review',
      senderName: 'Client Payer',
      transactionRef: '123456789012345',
    });

    const listed = await auth(owner.token, request(app).get('/api/v1/online-bookings'));
    expect(listed.body.items[0]).toMatchObject({
      phone: '+95 9 987 654 321',
      payment: { senderPhone: '+95 9 987 654 321' },
    });
  });
});
