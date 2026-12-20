import type { Express } from 'express';
import request from 'supertest';
import { createApp } from '../src/app';
import { addDays, myanmarNow } from '../src/utils/time';
import { closeTestDb, connectTestDb, provision, resetTestDb } from './helpers/db';

describe('public schedule', () => {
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

  it('returns today’s free/busy schedule without authentication', async () => {
    const today = myanmarNow().date;

    const response = await request(app).get('/api/v1/public/schedule');

    expect(response.status).toBe(200);
    expect(response.body).toMatchObject({
      date: today,
      today,
      timezone: 'Asia/Yangon',
      slotMinutes: 60,
      openTime: '06:00',
      closeTime: '23:00',
      ownerPhone: null,
    });
    expect(response.body.days).toHaveLength(8);
    expect(response.body.days[0]).toBe(today);
    expect(response.body.slots).toHaveLength(17);
    expect(response.body.slots[0]).toEqual({
      startTime: '06:00',
      endTime: '07:00',
      available: expect.any(Boolean),
      past: expect.any(Boolean),
    });

    // No booking details or money may leak through the public payload.
    const serialized = JSON.stringify(response.body);
    expect(serialized).not.toContain('teamName');
    expect(serialized).not.toContain('price');
  });

  it('marks booked slots busy and frees them again after cancellation', async () => {
    const date = addDays(myanmarNow().date, 3);

    const created = await request(app)
      .post('/api/v1/bookings')
      .set('Authorization', `Bearer ${token}`)
      .send({
        teamName: 'Secret FC',
        phone: '09123456789',
        date,
        startTime: '10:00',
        durationMinutes: 60,
        price: 30000,
        deposit: 10000,
      });
    expect(created.status).toBe(201);

    const busy = await request(app)
      .get('/api/v1/public/schedule')
      .query({ date });

    expect(busy.status).toBe(200);
    const busySlot = busy.body.slots.find(
      (slot: { startTime: string }) => slot.startTime === '10:00',
    );
    expect(busySlot).toMatchObject({
      startTime: '10:00',
      endTime: '11:00',
      available: false,
      past: false,
    });
    expect(JSON.stringify(busy.body)).not.toContain('Secret FC');
    expect(JSON.stringify(busy.body)).not.toContain('09123456789');

    const cancelled = await request(app)
      .post(`/api/v1/bookings/${created.body._id}/cancel`)
      .set('Authorization', `Bearer ${token}`)
      .send({});
    expect(cancelled.status).toBe(200);

    const free = await request(app)
      .get('/api/v1/public/schedule')
      .query({ date });
    const freeSlot = free.body.slots.find(
      (slot: { startTime: string }) => slot.startTime === '10:00',
    );
    expect(freeSlot.available).toBe(true);
  });

  it('marks past dates as finished', async () => {
    const date = addDays(myanmarNow().date, -1);

    const response = await request(app)
      .get('/api/v1/public/schedule')
      .query({ date });

    expect(response.status).toBe(200);
    expect(response.body.slots).not.toHaveLength(0);
    for (const slot of response.body.slots) {
      expect(slot.past).toBe(true);
      expect(slot.available).toBe(false);
    }
  });

  it('rejects an invalid date', async () => {
    const response = await request(app)
      .get('/api/v1/public/schedule')
      .query({ date: '2026-13-01' });

    expect(response.status).toBe(400);
    expect(response.body.error.code).toBe('VALIDATION_ERROR');
  });

  it('publishes the owner phone saved from settings', async () => {
    const patch = await request(app)
      .patch('/api/v1/settings')
      .set('Authorization', `Bearer ${token}`)
      .send({ ownerPhone: '09 123 456 789' });

    expect(patch.status).toBe(200);
    expect(patch.body.ownerPhone).toBe('09 123 456 789');

    const response = await request(app).get('/api/v1/public/schedule');
    expect(response.status).toBe(200);
    expect(response.body.ownerPhone).toBe('09 123 456 789');

    const rejected = await request(app)
      .patch('/api/v1/settings')
      .send({ ownerPhone: '09 123 456 789' });
    expect(rejected.status).toBe(401);
  });
});
