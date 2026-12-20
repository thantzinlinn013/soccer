import type { Express } from 'express';
import request from 'supertest';
import { createApp } from '../src/app';
import { env } from '../src/config/env';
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

describe('auth + settings', () => {
  let app: Express;

  beforeAll(async () => {
    await connectTestDb();
    app = createApp();
  });

  beforeEach(() => resetTestDb());

  afterAll(() => closeTestDb());

  it('provisions once and signs in with the new PIN', async () => {
    const setup = await request(app).post('/api/v1/auth/setup').send({
      pin: TEST_PIN,
      recoveryCode: TEST_RECOVERY_CODE,
      deviceId: TEST_DEVICE_ID,
    });

    expect(setup.status).toBe(201);
    expect(setup.body.token).toEqual(expect.any(String));
    expect(setup.body.expiresAt).toEqual(expect.any(String));

    const again = await request(app).post('/api/v1/auth/setup').send({
      pin: TEST_PIN,
      recoveryCode: TEST_RECOVERY_CODE,
      deviceId: TEST_DEVICE_ID,
    });
    expect(again.status).toBe(409);
    expect(again.body.error.code).toBe('ALREADY_INITIALIZED');

    const token = await login(app);
    const settings = await request(app)
      .get('/api/v1/settings')
      .set('Authorization', `Bearer ${token}`);

    expect(settings.status).toBe(200);
    expect(settings.body).toMatchObject({
      currency: 'MMK',
      slotMinutes: 60,
      language: 'my',
      biometricEnabled: false,
      schemaVersion: 1,
    });
    expect(settings.body.pinHash).toBeUndefined();
  });

  it('provisions from client-side hashes for offline-first setup', async () => {
    const pin = await hashSecret(TEST_PIN);
    const recovery = await hashSecret(TEST_RECOVERY_CODE);
    const timestamp = new Date().toISOString();

    const setup = await request(app).post('/api/v1/auth/setup').send({
      pinHash: pin.hash,
      pinSalt: pin.salt,
      recoveryCodeHash: recovery.hash,
      recoveryCodeSalt: recovery.salt,
      pinUpdatedAt: timestamp,
      recoveryCodeCreatedAt: timestamp,
      deviceId: TEST_DEVICE_ID,
    });
    expect(setup.status).toBe(201);

    await login(app, TEST_PIN);

    const recovered = await request(app).post('/api/v1/auth/recovery').send({
      recoveryCode: TEST_RECOVERY_CODE,
      newPin: '654321',
      deviceId: TEST_DEVICE_ID,
    });
    expect(recovered.status).toBe(200);
    expect(recovered.body.newRecoveryCode).toMatch(/^[A-Z0-9]{12}$/);
  });

  it('rejects malformed setup payloads', async () => {
    const response = await request(app).post('/api/v1/auth/setup').send({
      pin: '12345',
      recoveryCode: 'too-short',
      deviceId: TEST_DEVICE_ID,
    });

    expect(response.status).toBe(400);
    expect(response.body.error.code).toBe('VALIDATION_ERROR');
    expect(response.body.error.details).toEqual(
      expect.arrayContaining([
        expect.objectContaining({ field: 'pin' }),
        expect.objectContaining({ field: 'recoveryCode' }),
      ]),
    );
  });

  it('requires setup before login', async () => {
    const response = await request(app).post('/api/v1/auth/login').send({
      pin: TEST_PIN,
      deviceId: TEST_DEVICE_ID,
    });

    expect(response.status).toBe(409);
    expect(response.body.error.code).toBe('SETUP_REQUIRED');
  });

  it('requires the setup token when one is configured', async () => {
    env.SETUP_TOKEN = 'secret-setup-token';
    const body = {
      pin: TEST_PIN,
      recoveryCode: TEST_RECOVERY_CODE,
      deviceId: TEST_DEVICE_ID,
    };

    try {
      const missing = await request(app).post('/api/v1/auth/setup').send(body);
      expect(missing.status).toBe(401);
      expect(missing.body.error.code).toBe('SETUP_TOKEN_REQUIRED');

      const wrong = await request(app)
        .post('/api/v1/auth/setup')
        .set('x-setup-token', 'wrong')
        .send(body);
      expect(wrong.status).toBe(401);

      const allowed = await request(app)
        .post('/api/v1/auth/setup')
        .set('x-setup-token', 'secret-setup-token')
        .send(body);
      expect(allowed.status).toBe(201);
    } finally {
      env.SETUP_TOKEN = undefined;
    }
  });

  it('locks the PIN for 30 seconds after five wrong attempts', async () => {
    await provision(app);

    for (let attempt = 1; attempt <= 4; attempt += 1) {
      const response = await request(app).post('/api/v1/auth/login').send({
        pin: '999999',
        deviceId: TEST_DEVICE_ID,
      });
      expect(response.status).toBe(401);
      expect(response.body.error.code).toBe('INVALID_PIN');
      expect(response.body.error.details.remainingAttempts).toBe(5 - attempt);
    }

    const fifth = await request(app).post('/api/v1/auth/login').send({
      pin: '999999',
      deviceId: TEST_DEVICE_ID,
    });
    expect(fifth.status).toBe(429);
    expect(fifth.body.error.code).toBe('LOCKED');
    expect(fifth.body.error.details.retryAfterSeconds).toBeGreaterThan(0);

    const correctButLocked = await request(app)
      .post('/api/v1/auth/login')
      .send({ pin: TEST_PIN, deviceId: TEST_DEVICE_ID });
    expect(correctButLocked.status).toBe(429);
  });

  it('refreshes and revokes the previous token', async () => {
    const token = await provision(app);

    const refreshed = await request(app)
      .post('/api/v1/auth/refresh')
      .set('Authorization', `Bearer ${token}`);

    expect(refreshed.status).toBe(200);
    expect(refreshed.body.token).not.toBe(token);

    const oldToken = await request(app)
      .get('/api/v1/settings')
      .set('Authorization', `Bearer ${token}`);
    expect(oldToken.status).toBe(401);
    expect(oldToken.body.error.code).toBe('TOKEN_REVOKED');

    const newToken = await request(app)
      .get('/api/v1/settings')
      .set('Authorization', `Bearer ${refreshed.body.token}`);
    expect(newToken.status).toBe(200);
  });

  it('revokes the token on logout', async () => {
    const token = await provision(app);

    const logout = await request(app)
      .post('/api/v1/auth/logout')
      .set('Authorization', `Bearer ${token}`);
    expect(logout.status).toBe(200);

    const afterLogout = await request(app)
      .get('/api/v1/settings')
      .set('Authorization', `Bearer ${token}`);
    expect(afterLogout.status).toBe(401);
    expect(afterLogout.body.error.code).toBe('TOKEN_REVOKED');
  });

  it('resets the PIN with a recovery code and rotates the code', async () => {
    await provision(app);

    const wrong = await request(app).post('/api/v1/auth/recovery').send({
      recoveryCode: 'ZZZZZZZZZZZZ',
      newPin: '654321',
      deviceId: TEST_DEVICE_ID,
    });
    expect(wrong.status).toBe(401);
    expect(wrong.body.error.code).toBe('INVALID_RECOVERY_CODE');

    const reset = await request(app).post('/api/v1/auth/recovery').send({
      recoveryCode: 'abcd-efgh-jklm',
      newPin: '654321',
      deviceId: TEST_DEVICE_ID,
    });
    expect(reset.status).toBe(200);
    expect(reset.body.token).toEqual(expect.any(String));
    expect(reset.body.newRecoveryCode).toMatch(/^[A-Z0-9]{12}$/);
    expect(reset.body.newRecoveryCode).not.toBe(TEST_RECOVERY_CODE);

    const oldPin = await request(app).post('/api/v1/auth/login').send({
      pin: TEST_PIN,
      deviceId: TEST_DEVICE_ID,
    });
    expect(oldPin.status).toBe(401);

    await login(app, '654321');

    const reusedCode = await request(app).post('/api/v1/auth/recovery').send({
      recoveryCode: TEST_RECOVERY_CODE,
      newPin: '111111',
      deviceId: TEST_DEVICE_ID,
    });
    expect(reusedCode.status).toBe(401);
  });

  it('changes the PIN, rotates recovery, and revokes the old token', async () => {
    const token = await provision(app);

    const wrong = await request(app)
      .post('/api/v1/auth/change-pin')
      .set('Authorization', `Bearer ${token}`)
      .send({ currentPin: '999999', newPin: '654321' });
    expect(wrong.status).toBe(401);
    expect(wrong.body.error.code).toBe('INVALID_CURRENT_PIN');

    const changed = await request(app)
      .post('/api/v1/auth/change-pin')
      .set('Authorization', `Bearer ${token}`)
      .send({ currentPin: TEST_PIN, newPin: '654321' });
    expect(changed.status).toBe(200);
    expect(changed.body.ok).toBe(true);
    expect(changed.body.newRecoveryCode).toMatch(/^[A-Z0-9]{12}$/);

    const oldToken = await request(app)
      .get('/api/v1/settings')
      .set('Authorization', `Bearer ${token}`);
    expect(oldToken.status).toBe(401);

    const newToken = await request(app)
      .get('/api/v1/settings')
      .set('Authorization', `Bearer ${changed.body.token}`);
    expect(newToken.status).toBe(200);

    await login(app, '654321');

    const recovered = await request(app).post('/api/v1/auth/recovery').send({
      recoveryCode: changed.body.newRecoveryCode,
      newPin: '222222',
      deviceId: TEST_DEVICE_ID,
    });
    expect(recovered.status).toBe(200);
  });

  it('updates language and default price in settings', async () => {
    const token = await provision(app);

    const patch = await request(app)
      .patch('/api/v1/settings')
      .set('Authorization', `Bearer ${token}`)
      .send({ language: 'en', defaultPrice: 35000 });

    expect(patch.status).toBe(200);
    expect(patch.body.language).toBe('en');
    expect(patch.body.defaultPrice).toBe(35000);

    const invalid = await request(app)
      .patch('/api/v1/settings')
      .set('Authorization', `Bearer ${token}`)
      .send({ language: 'fr' });
    expect(invalid.status).toBe(400);
    expect(invalid.body.error.code).toBe('VALIDATION_ERROR');
  });

  it('rejects protected routes without a token', async () => {
    const response = await request(app).get('/api/v1/bookings');
    expect(response.status).toBe(401);
    expect(response.body.error.code).toBe('UNAUTHORIZED');
  });
});
