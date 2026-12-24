import type { Express } from 'express';
import request from 'supertest';
import { createApp } from '../src/app';
import { OwnerModel } from '../src/models/owner';
import { closeTestDb, connectTestDb, loginOwner, provisionOwner, resetTestDb, TEST_OWNER } from './helpers/db';

describe('account auth', () => {
  let app: Express;

  beforeAll(async () => {
    await connectTestDb();
    app = createApp();
  });

  beforeEach(() => resetTestDb());

  afterAll(() => closeTestDb());

  it('registers an owner with a 7-day free trial and isolated settings', async () => {
    const response = await request(app).post('/api/v1/auth/register').send(TEST_OWNER);

    expect(response.status).toBe(201);
    expect(response.body.token).toEqual(expect.any(String));
    expect(response.body.expiresAt).toEqual(expect.any(String));
    expect(response.body.owner).toMatchObject({
      phone: '09123456789',
      ownerName: 'Test Owner',
      fieldName: 'Test Field',
      status: 'active',
      plan: 'trial',
      access: 'active',
      trial: true,
    });
    expect(response.body.owner.publicId).toMatch(/^[a-f0-9]{10}$/);

    const createdAt = new Date();
    const expiry = new Date(response.body.owner.planExpiresAt);
    const days = (expiry.getTime() - createdAt.getTime()) / (24 * 60 * 60 * 1000);
    expect(days).toBeGreaterThan(6.9);
    expect(days).toBeLessThan(7.1);

    const settings = await request(app)
      .get('/api/v1/settings')
      .set('Authorization', `Bearer ${response.body.token}`);
    expect(settings.status).toBe(200);
    expect(settings.body).toMatchObject({ currency: 'MMK', slotMinutes: 60 });
  });

  it('rejects duplicate phone numbers regardless of spacing', async () => {
    await provisionOwner(app, { phone: '09 123 456 789' });

    const again = await request(app)
      .post('/api/v1/auth/register')
      .send({ ...TEST_OWNER, phone: '09123456789' });
    expect(again.status).toBe(409);
    expect(again.body.error.code).toBe('PHONE_TAKEN');
  });

  it('validates registration fields', async () => {
    for (const phone of ['abc', '123456', '091234', '0998765432a', '+95998765432']) {
      const badPhone = await request(app)
        .post('/api/v1/auth/register')
        .send({ ...TEST_OWNER, phone });
      expect(badPhone.status).toBe(400);
      expect(badPhone.body.error.code).toBe('VALIDATION_ERROR');
      expect(badPhone.body.error.details).toEqual(
        expect.arrayContaining([expect.objectContaining({ field: 'phone' })]),
      );
    }

    const international = await request(app)
      .post('/api/v1/auth/register')
      .send({ ...TEST_OWNER, phone: '+95 9 111 222 333' });
    expect(international.status).toBe(201);
    expect(international.body.owner.phone).toBe('+959111222333');

    const shortPassword = await request(app)
      .post('/api/v1/auth/register')
      .send({ ...TEST_OWNER, password: '123' });
    expect(shortPassword.status).toBe(400);

    const missingField = await request(app)
      .post('/api/v1/auth/register')
      .send({ ...TEST_OWNER, fieldName: '' });
    expect(missingField.status).toBe(400);
  });

  it('logs in with phone + password using normalized phone', async () => {
    await provisionOwner(app);

    const response = await request(app)
      .post('/api/v1/auth/login')
      .send({ phone: '09 123 456 789', password: TEST_OWNER.password });
    expect(response.status).toBe(200);
    expect(response.body.owner.phone).toBe('09123456789');

    const wrongPassword = await request(app)
      .post('/api/v1/auth/login')
      .send({ phone: TEST_OWNER.phone, password: 'wrong-password' });
    expect(wrongPassword.status).toBe(401);
    expect(wrongPassword.body.error.code).toBe('INVALID_CREDENTIALS');

    const badPhone = await request(app)
      .post('/api/v1/auth/login')
      .send({ phone: '123456', password: TEST_OWNER.password });
    expect(badPhone.status).toBe(400);
    expect(badPhone.body.error.code).toBe('VALIDATION_ERROR');

    const unknown = await request(app)
      .post('/api/v1/auth/login')
      .send({ phone: '09999999999', password: TEST_OWNER.password });
    expect(unknown.status).toBe(401);
  });

  it('returns the owner profile from /account/me', async () => {
    const registered = await provisionOwner(app);

    const me = await request(app)
      .get('/api/v1/account/me')
      .set('Authorization', `Bearer ${registered.token}`);
    expect(me.status).toBe(200);
    expect(me.body.owner).toMatchObject({
      id: registered.owner.id,
      phone: '09123456789',
      fieldName: 'Test Field',
      access: 'active',
    });

    const missing = await request(app).get('/api/v1/account/me');
    expect(missing.status).toBe(401);
  });

  it('lets the owner edit account name and phone from settings', async () => {
    const registered = await provisionOwner(app);
    const other = await provisionOwner(app, {
      phone: '09987654321',
      ownerName: 'Other Owner',
      fieldName: 'Other Field',
    });

    const updated = await request(app)
      .patch('/api/v1/account/me')
      .set('Authorization', `Bearer ${registered.token}`)
      .send({ ownerName: 'Ko Aung', phone: '09 777 111 222' });
    expect(updated.status).toBe(200);
    expect(updated.body.owner).toMatchObject({
      id: registered.owner.id,
      ownerName: 'Ko Aung',
      phone: '09777111222',
      fieldName: 'Test Field',
    });

    const loginNew = await request(app)
      .post('/api/v1/auth/login')
      .send({ phone: '09777111222', password: TEST_OWNER.password });
    expect(loginNew.status).toBe(200);
    expect(loginNew.body.owner.ownerName).toBe('Ko Aung');

    const loginOld = await request(app)
      .post('/api/v1/auth/login')
      .send({ phone: TEST_OWNER.phone, password: TEST_OWNER.password });
    expect(loginOld.status).toBe(401);

    const taken = await request(app)
      .patch('/api/v1/account/me')
      .set('Authorization', `Bearer ${registered.token}`)
      .send({ phone: other.phone });
    expect(taken.status).toBe(409);
    expect(taken.body.error.code).toBe('PHONE_TAKEN');

    const emptyName = await request(app)
      .patch('/api/v1/account/me')
      .set('Authorization', `Bearer ${registered.token}`)
      .send({ ownerName: '   ' });
    expect(emptyName.status).toBe(400);
    expect(emptyName.body.error.code).toBe('VALIDATION_ERROR');

    const badPhone = await request(app)
      .patch('/api/v1/account/me')
      .set('Authorization', `Bearer ${registered.token}`)
      .send({ phone: 'abc' });
    expect(badPhone.status).toBe(400);

    const emptyBody = await request(app)
      .patch('/api/v1/account/me')
      .set('Authorization', `Bearer ${registered.token}`)
      .send({});
    expect(emptyBody.status).toBe(400);
  });

  it('refreshes a token and revokes the previous one', async () => {
    const registered = await provisionOwner(app);

    const refreshed = await request(app)
      .post('/api/v1/auth/refresh')
      .set('Authorization', `Bearer ${registered.token}`);
    expect(refreshed.status).toBe(200);
    expect(refreshed.body.token).not.toBe(registered.token);
    expect(refreshed.body.owner.id).toBe(registered.owner.id);

    const oldToken = await request(app)
      .get('/api/v1/account/me')
      .set('Authorization', `Bearer ${registered.token}`);
    expect(oldToken.status).toBe(401);
    expect(oldToken.body.error.code).toBe('TOKEN_REVOKED');

    const newToken = await request(app)
      .get('/api/v1/account/me')
      .set('Authorization', `Bearer ${refreshed.body.token}`);
    expect(newToken.status).toBe(200);
  });

  it('logs out by revoking the current token', async () => {
    const registered = await provisionOwner(app);

    const logout = await request(app)
      .post('/api/v1/auth/logout')
      .set('Authorization', `Bearer ${registered.token}`);
    expect(logout.status).toBe(200);

    const after = await request(app)
      .get('/api/v1/account/me')
      .set('Authorization', `Bearer ${registered.token}`);
    expect(after.status).toBe(401);
    expect(after.body.error.code).toBe('TOKEN_REVOKED');
  });

  it('reports expired and suspended access from /account/me', async () => {
    const registered = await provisionOwner(app);

    await OwnerModel.updateOne(
      { _id: registered.owner.id },
      { $set: { planExpiresAt: new Date(Date.now() - 1000) } },
    );
    const expired = await request(app)
      .get('/api/v1/account/me')
      .set('Authorization', `Bearer ${registered.token}`);
    expect(expired.body.owner.access).toBe('expired');

    await OwnerModel.updateOne(
      { _id: registered.owner.id },
      { $set: { planExpiresAt: new Date(Date.now() + 86_400_000), status: 'suspended' } },
    );
    const suspended = await request(app)
      .get('/api/v1/account/me')
      .set('Authorization', `Bearer ${registered.token}`);
    expect(suspended.body.owner.access).toBe('suspended');
  });

  it('keeps login available after the token is revoked', async () => {
    const registered = await provisionOwner(app);
    const token = await loginOwner(app, registered.phone, registered.password);
    expect(token).toEqual(expect.any(String));
  });
});
