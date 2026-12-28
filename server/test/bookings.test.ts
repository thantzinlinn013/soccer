import type { Express } from 'express';
import request, { type Response, type Test } from 'supertest';
import { createApp } from '../src/app';
import { myanmarNow } from '../src/utils/time';
import { closeTestDb, connectTestDb, provision, resetTestDb } from './helpers/db';

const DATE = '2030-06-15';

describe('bookings API', () => {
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

  function auth(requestBuilder: Test): Test {
    return requestBuilder.set('Authorization', `Bearer ${token}`);
  }

  async function createBooking(overrides: Record<string, unknown> = {}): Promise<Response> {
    return auth(request(app).post('/api/v1/bookings')).send({
      teamName: 'Yangon United',
      phone: '09 123 456 789',
      date: DATE,
      startTime: '19:00',
      durationMinutes: 60,
      price: 30000,
      deposit: 10000,
      ...overrides,
    });
  }

  it('creates a booking and derives its end time', async () => {
    const response = await createBooking({
      _id: 'b1000000-0000-4000-8000-000000000001',
    });

    expect(response.status).toBe(201);
    expect(response.body).toMatchObject({
      _id: 'b1000000-0000-4000-8000-000000000001',
      teamName: 'Yangon United',
      date: DATE,
      startTime: '19:00',
      durationMinutes: 60,
      endTime: '20:00',
      status: 'booked',
      deposit: 10000,
      depositRefunded: null,
    });

    const fetched = await auth(request(app).get(`/api/v1/bookings/${response.body._id}`));
    expect(fetched.status).toBe(200);
    expect(fetched.body.endTime).toBe('20:00');
  });

  it('honours longer durations and rejects same-day rollover', async () => {
    const ninety = await createBooking({
      startTime: '18:00',
      durationMinutes: 90,
    });
    expect(ninety.status).toBe(201);
    expect(ninety.body.endTime).toBe('19:30');

    const rollover = await createBooking({ startTime: '23:30' });
    expect(rollover.status).toBe(400);
    expect(rollover.body.error.code).toBe('VALIDATION_ERROR');
  });

  it('rejects overlapping slots but allows adjacent ones', async () => {
    expect((await createBooking()).status).toBe(201);

    const same = await createBooking();
    expect(same.status).toBe(409);
    expect(same.body.error.code).toBe('SLOT_TAKEN');

    const overlapping = await createBooking({ startTime: '19:30' });
    expect(overlapping.status).toBe(409);

    const adjacent = await createBooking({ startTime: '20:00' });
    expect(adjacent.status).toBe(201);
  });

  it('prevents overlapping bookings created at the same time', async () => {
    const [first, second] = await Promise.all([
      createBooking({ startTime: '19:00', durationMinutes: 60 }),
      createBooking({ startTime: '19:30', durationMinutes: 60 }),
    ]);
    expect([first.status, second.status].sort()).toEqual([201, 409]);
    const rejected = first.status === 409 ? first : second;
    expect(rejected.body.error.code).toBe('SLOT_TAKEN');

    const list = await auth(request(app).get(`/api/v1/bookings?date=${DATE}`));
    expect(list.body.total).toBe(1);
  });

  it('prevents an overlapping booking racing with a booking update', async () => {
    const existing = await createBooking({ startTime: '19:00' });
    const movable = await createBooking({ startTime: '21:00' });
    expect(existing.status).toBe(201);
    expect(movable.status).toBe(201);

    const [created, moved] = await Promise.all([
      createBooking({ startTime: '20:30' }),
      auth(request(app).patch(`/api/v1/bookings/${movable.body._id}`)).send({
        startTime: '20:30',
      }),
    ]);
    // The existing 19:00-20:00 booking does not conflict with 20:30-21:30;
    // exactly one of the two new 20:30 bookings may win.
    expect([created.status, moved.status].sort()).toEqual([200, 409]);
    const conflict = created.status === 409 ? created : moved;
    expect(conflict.body.error.code).toBe('SLOT_TAKEN');

    const list = await auth(request(app).get(`/api/v1/bookings?date=${DATE}`));
    expect(list.body.total).toBe(2);
  });

  it('updates details and re-checks the slot', async () => {
    const first = await createBooking();
    const second = await createBooking({ startTime: '20:00' });

    const update = await auth(request(app).patch(`/api/v1/bookings/${second.body._id}`)).send({
      teamName: 'Shan United',
      price: 25000,
      durationMinutes: 90,
    });
    expect(update.status).toBe(200);
    expect(update.body.endTime).toBe('21:30');
    expect(update.body.teamName).toBe('Shan United');

    const conflict = await auth(request(app).patch(`/api/v1/bookings/${second.body._id}`)).send({
      startTime: first.body.startTime,
    });
    expect(conflict.status).toBe(409);
    expect(conflict.body.error.code).toBe('SLOT_TAKEN');

    const depositTooLarge = await auth(
      request(app).patch(`/api/v1/bookings/${second.body._id}`),
    ).send({ deposit: 999999 });
    expect(depositTooLarge.status).toBe(400);
  });

  it('completes and cancels bookings with deposit handling', async () => {
    const completed = await createBooking();
    const complete = await auth(
      request(app).post(`/api/v1/bookings/${completed.body._id}/complete`),
    ).send({ completedAt: '2030-06-15T12:00:00Z' });
    expect(complete.status).toBe(200);
    expect(complete.body.status).toBe('completed');
    expect(new Date(complete.body.completedAt).toISOString()).toBe('2030-06-15T12:00:00.000Z');

    const cancel = await createBooking({ startTime: '20:00' });
    const cancelled = await auth(
      request(app).post(`/api/v1/bookings/${cancel.body._id}/cancel`),
    ).send({ depositRefunded: true });
    expect(cancelled.status).toBe(200);
    expect(cancelled.body.status).toBe('cancelled');
    expect(cancelled.body.depositRefunded).toBe(true);

    const cannotComplete = await auth(
      request(app).post(`/api/v1/bookings/${cancel.body._id}/complete`),
    );
    expect(cannotComplete.status).toBe(409);
    expect(cannotComplete.body.error.code).toBe('CANCELLED_CANNOT_COMPLETE');
  });

  it('keeps depositRefunded null when there was no deposit', async () => {
    const created = await createBooking({ deposit: null });
    const cancelled = await auth(request(app).post(`/api/v1/bookings/${created.body._id}/cancel`));
    expect(cancelled.status).toBe(200);
    expect(cancelled.body.depositRefunded).toBeNull();
  });

  it('frees a slot after cancellation', async () => {
    const first = await createBooking();
    await auth(request(app).post(`/api/v1/bookings/${first.body._id}/cancel`));

    const replacement = await createBooking({ teamName: 'New Team' });
    expect(replacement.status).toBe(201);
  });

  it('auto-completes expired bookings when listed', async () => {
    const today = myanmarNow().date;
    const yesterdayDate = new Date(`${today}T00:00:00Z`);
    yesterdayDate.setUTCDate(yesterdayDate.getUTCDate() - 1);
    const yesterday = yesterdayDate.toISOString().slice(0, 10);

    const created = await createBooking({ date: yesterday });
    expect(created.status).toBe(201);

    const list = await auth(request(app).get('/api/v1/bookings').query({ date: yesterday }));
    expect(list.status).toBe(200);
    expect(list.body.total).toBe(1);
    expect(list.body.items[0].status).toBe('completed');
    expect(list.body.items[0].completedAt).toEqual(expect.any(String));
  });

  it('filters by status and paginates', async () => {
    const first = await createBooking();
    await createBooking({ startTime: '20:00' });
    await auth(request(app).post(`/api/v1/bookings/${first.body._id}/complete`));

    const completed = await auth(
      request(app).get('/api/v1/bookings').query({ status: 'completed' }),
    );
    expect(completed.status).toBe(200);
    expect(completed.body.total).toBe(1);
    expect(completed.body.items[0].status).toBe('completed');

    const page = await auth(request(app).get('/api/v1/bookings').query({ page: 2, limit: 1 }));
    expect(page.status).toBe(200);
    expect(page.body.items).toHaveLength(1);
    expect(page.body.total).toBe(2);
  });

  it('validates booking input', async () => {
    const missingTeam = await createBooking({ teamName: '' });
    expect(missingTeam.status).toBe(400);

    const tooLargeDeposit = await createBooking({ deposit: 50000 });
    expect(tooLargeDeposit.status).toBe(400);
    expect(tooLargeDeposit.body.error.details).toEqual(
      expect.arrayContaining([expect.objectContaining({ field: 'deposit' })]),
    );

    const badDate = await createBooking({ date: '2030-02-31' });
    expect(badDate.status).toBe(400);

    const badTime = await createBooking({ startTime: '25:00' });
    expect(badTime.status).toBe(400);

    for (const phone of ['123456', '091234', '0998765432a', '+95998765432']) {
      const badPhone = await createBooking({ phone });
      expect(badPhone.status).toBe(400);
      expect(badPhone.body.error.details).toEqual(
        expect.arrayContaining([expect.objectContaining({ field: 'phone' })]),
      );
    }

    const international = await createBooking({
      phone: '+95 9 555 444 333',
      startTime: '20:00',
    });
    expect(international.status).toBe(201);
    expect(international.body.phone).toBe('+95 9 555 444 333');
  });
});
