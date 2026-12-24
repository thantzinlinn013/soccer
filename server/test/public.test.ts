import type { Express } from 'express';
import request from 'supertest';
import { createApp } from '../src/app';
import { addDays, myanmarNow } from '../src/utils/time';
import { closeTestDb, connectTestDb, provisionOwner, resetTestDb, type TestOwner } from './helpers/db';

describe('public schedule', () => {
  let app: Express;
  let owner: TestOwner;

  beforeAll(async () => {
    await connectTestDb();
    app = createApp();
  });

  beforeEach(async () => {
    await resetTestDb();
    owner = await provisionOwner(app);
  });

  afterAll(() => closeTestDb());

  function schedulePath(date?: string) {
    const path = `/api/v1/public/schedule/${owner.owner.publicId}`;
    return date ? `${path}?date=${date}` : path;
  }

  it('returns the owner’s free/busy schedule without authentication', async () => {
    const today = myanmarNow().date;

    const response = await request(app).get(schedulePath());

    expect(response.status).toBe(200);
    expect(response.body).toMatchObject({
      fieldName: 'Test Field',
      date: today,
      today,
      timezone: 'Asia/Yangon',
      nowTime: expect.stringMatching(/^\d{2}:\d{2}$/),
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
      pending: expect.any(Boolean),
    });

    // No booking details or money may leak through the public payload.
    const serialized = JSON.stringify(response.body);
    expect(serialized).not.toContain('teamName');
    expect(serialized).not.toContain('price');
  });

  it('returns 404 for an unknown public link', async () => {
    const response = await request(app).get('/api/v1/public/schedule/unknown123');
    expect(response.status).toBe(404);
    expect(response.body.error.code).toBe('OWNER_NOT_FOUND');
  });

  it('marks booked slots busy and frees them again after cancellation', async () => {
    const date = addDays(myanmarNow().date, 3);

    const created = await request(app)
      .post('/api/v1/bookings')
      .set('Authorization', `Bearer ${owner.token}`)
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

    const busy = await request(app).get(schedulePath(date));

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
      .set('Authorization', `Bearer ${owner.token}`)
      .send({});
    expect(cancelled.status).toBe(200);

    const free = await request(app).get(schedulePath(date));
    const freeSlot = free.body.slots.find(
      (slot: { startTime: string }) => slot.startTime === '10:00',
    );
    expect(freeSlot.available).toBe(true);
  });

  it('marks past dates as finished', async () => {
    const date = addDays(myanmarNow().date, -1);

    const response = await request(app).get(schedulePath(date));

    expect(response.status).toBe(200);
    expect(response.body.slots).not.toHaveLength(0);
    for (const slot of response.body.slots) {
      expect(slot.past).toBe(true);
      expect(slot.available).toBe(false);
    }
  });

  it('rejects an invalid date', async () => {
    const response = await request(app).get(schedulePath('2026-13-01'));

    expect(response.status).toBe(400);
    expect(response.body.error.code).toBe('VALIDATION_ERROR');
  });

  it('publishes the owner phone saved from settings', async () => {
    const patch = await request(app)
      .patch('/api/v1/settings')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({ ownerPhone: '09 123 456 789' });

    expect(patch.status).toBe(200);
    expect(patch.body.ownerPhone).toBe('09 123 456 789');

    const response = await request(app).get(schedulePath());
    expect(response.status).toBe(200);
    expect(response.body.ownerPhone).toBe('09 123 456 789');

    const badPhone = await request(app)
      .patch('/api/v1/settings')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({ ownerPhone: '123456' });
    expect(badPhone.status).toBe(400);

    const rejected = await request(app)
      .patch('/api/v1/settings')
      .send({ ownerPhone: '09 123 456 789' });
    expect(rejected.status).toBe(401);
  });

  it('serves public platform pricing and payment instructions', async () => {
    const response = await request(app).get('/api/v1/public/platform');
    expect(response.status).toBe(200);
    expect(response.body).toMatchObject({
      kbzpayName: '',
      wavepayName: '',
      bankName: '',
      adminContactPhone: '09-450516036',
      adminTelegramUrl: 'https://t.me/thant013',
    });
    expect(response.body.locations).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          id: 'yangon-hlaing',
          region: 'Yangon Region',
          township: 'Hlaing',
          monthlyPrice: 0,
        }),
        expect.objectContaining({
          id: 'naypyitaw-zabuthiri',
          region: 'Naypyitaw Union Territory',
          township: 'Zabuthiri',
          monthlyPrice: 0,
        }),
      ]),
    );
    expect(response.body.locations.length).toBeGreaterThanOrEqual(30);
  });

  it('serves the schedule and admin HTML pages', async () => {
    const schedule = await request(app).get(`/schedule/${owner.owner.publicId}`);
    expect(schedule.status).toBe(200);
    expect(schedule.text).toContain('schedule.js?v=5');
    expect(schedule.text).toContain('now-time');

    const admin = await request(app).get('/admin');
    expect(admin.status).toBe(200);
    expect(admin.text).toContain('admin.js');
    expect(admin.text).toContain('/admin-assets/theme.js');
    expect(admin.text).toContain('User management');
    expect(admin.text).toContain('stats-grid');
    expect(admin.text).toContain('owner-location');
    expect(admin.text).toContain('locations-list');
    expect(admin.text).toContain('edit-location-modal');
    expect(admin.text).toContain('edit-owner-location-modal');
    expect(admin.text).toContain('admin.js?v=18');
    expect(admin.text).toContain('tab-support');
    expect(admin.text).toContain('support-threads');
    expect(admin.text).toContain('adminTelegramUrl');
    expect(admin.text).not.toContain('localStorage.getItem');

    const theme = await request(app).get('/admin-assets/theme.js');
    expect(theme.status).toBe(200);
    expect(theme.text).toContain('sfl.admin.theme');
  });
});
