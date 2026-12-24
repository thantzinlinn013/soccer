import type { Express } from 'express';
import request from 'supertest';
import { createApp } from '../src/app';
import { OwnerModel } from '../src/models/owner';
import {
  closeTestDb,
  connectTestDb,
  loginAdmin,
  provisionOwner,
  resetTestDb,
} from './helpers/db';

describe('owner support chat and admin contact channels', () => {
  let app: Express;

  beforeAll(async () => {
    await connectTestDb();
    app = createApp();
  });

  beforeEach(() => resetTestDb());
  afterAll(() => closeTestDb());

  it('publishes admin contact channels and lets the admin update them', async () => {
    const before = await request(app).get('/api/v1/public/platform');
    expect(before.status).toBe(200);
    expect(before.body).toMatchObject({
      adminContactPhone: '09-450516036',
      adminTelegramUrl: 'https://t.me/thant013',
      adminContactNote: '',
    });

    const token = await loginAdmin(app);
    const patched = await request(app)
      .put('/api/v1/admin/platform-settings')
      .set('Authorization', `Bearer ${token}`)
      .send({
        adminContactPhone: '09 999 000 111',
        adminTelegramUrl: 'https://t.me/other_admin',
        adminContactNote: 'Reply within 24 hours',
      });
    expect(patched.status).toBe(200);
    expect(patched.body).toMatchObject({
      adminContactPhone: '09 999 000 111',
      adminTelegramUrl: 'https://t.me/other_admin',
      adminContactNote: 'Reply within 24 hours',
    });

    const after = await request(app).get('/api/v1/public/platform');
    expect(after.body.adminTelegramUrl).toBe('https://t.me/other_admin');
    expect(after.body.adminContactPhone).toBe('09 999 000 111');
  });

  it('supports owner -> admin -> owner messages with unread counters and isolation', async () => {
    const ownerA = await provisionOwner(app, { phone: '09111111111' });
    const ownerB = await provisionOwner(app, { phone: '09222222222' });
    const adminToken = await loginAdmin(app);

    const missingAuth = await request(app).get('/api/v1/support/messages');
    expect(missingAuth.status).toBe(401);
    const adminUnauth = await request(app).get('/api/v1/admin/support/threads');
    expect(adminUnauth.status).toBe(401);

    const sent = await request(app)
      .post('/api/v1/support/messages')
      .set('Authorization', `Bearer ${ownerA.token}`)
      .send({ body: 'Please set my location fee.' });
    expect(sent.status).toBe(201);
    expect(sent.body.message).toMatchObject({
      sender: 'owner',
      body: 'Please set my location fee.',
      ownerId: ownerA.owner.id,
    });

    const tooLong = await request(app)
      .post('/api/v1/support/messages')
      .set('Authorization', `Bearer ${ownerA.token}`)
      .send({ body: 'x'.repeat(1001) });
    expect(tooLong.status).toBe(400);

    const threads = await request(app)
      .get('/api/v1/admin/support/threads')
      .set('Authorization', `Bearer ${adminToken}`);
    expect(threads.status).toBe(200);
    expect(threads.body.total).toBe(1);
    expect(threads.body.unreadTotal).toBe(1);
    expect(threads.body.items).toHaveLength(1);
    expect(threads.body.items[0]).toMatchObject({
      ownerId: ownerA.owner.id,
      lastMessage: 'Please set my location fee.',
      lastSender: 'owner',
      unread: 1,
      owner: { id: ownerA.owner.id, phone: '09111111111' },
    });
    expect(threads.body.items[0].owner.counts).toBeUndefined();

    const adminUnread = await request(app)
      .get('/api/v1/admin/support/unread')
      .set('Authorization', `Bearer ${adminToken}`);
    expect(adminUnread.body).toEqual({ unread: 1 });

    const ownerAMessages = await request(app)
      .get('/api/v1/support/messages')
      .set('Authorization', `Bearer ${ownerA.token}`);
    expect(ownerAMessages.status).toBe(200);
    expect(ownerAMessages.body.items).toHaveLength(1);

    const ownerBMessages = await request(app)
      .get('/api/v1/support/messages')
      .set('Authorization', `Bearer ${ownerB.token}`);
    expect(ownerBMessages.body.items).toEqual([]);

    const thread = await request(app)
      .get(`/api/v1/admin/support/threads/${ownerA.owner.id}/messages`)
      .set('Authorization', `Bearer ${adminToken}`);
    expect(thread.status).toBe(200);
    expect(thread.body.items).toHaveLength(1);
    expect(thread.body.owner.id).toBe(ownerA.owner.id);

    const adminUnreadAfterRead = await request(app)
      .get('/api/v1/admin/support/unread')
      .set('Authorization', `Bearer ${adminToken}`);
    expect(adminUnreadAfterRead.body).toEqual({ unread: 0 });

    const reply = await request(app)
      .post(`/api/v1/admin/support/threads/${ownerA.owner.id}/messages`)
      .set('Authorization', `Bearer ${adminToken}`)
      .send({ body: 'Your location is now set.' });
    expect(reply.status).toBe(201);
    expect(reply.body.message).toMatchObject({
      sender: 'admin',
      body: 'Your location is now set.',
    });

    const ownerAUnread = await request(app)
      .get('/api/v1/support/unread')
      .set('Authorization', `Bearer ${ownerA.token}`);
    expect(ownerAUnread.body).toEqual({ unread: 1 });
    const ownerBUnread = await request(app)
      .get('/api/v1/support/unread')
      .set('Authorization', `Bearer ${ownerB.token}`);
    expect(ownerBUnread.body).toEqual({ unread: 0 });

    const ownerAThread = await request(app)
      .get('/api/v1/support/messages')
      .set('Authorization', `Bearer ${ownerA.token}`);
    expect(ownerAThread.body.items).toHaveLength(2);
    expect(ownerAThread.body.items[1]).toMatchObject({
      sender: 'admin',
      body: 'Your location is now set.',
    });
    expect(ownerAThread.body.unread).toBe(0);

    const ownerAUnreadAfter = await request(app)
      .get('/api/v1/support/unread')
      .set('Authorization', `Bearer ${ownerA.token}`);
    expect(ownerAUnreadAfter.body).toEqual({ unread: 0 });
  });

  it('keeps support chat available for suspended owners', async () => {
    const owner = await provisionOwner(app, { phone: '09333333333' });
    await OwnerModel.updateOne(
      { _id: owner.owner.id },
      { $set: { status: 'suspended' } },
    );
    const sent = await request(app)
      .post('/api/v1/support/messages')
      .set('Authorization', `Bearer ${owner.token}`)
      .send({ body: 'Why is my account suspended?' });
    expect(sent.status).toBe(201);

    const listed = await request(app)
      .get('/api/v1/support/messages')
      .set('Authorization', `Bearer ${owner.token}`);
    expect(listed.status).toBe(200);
    expect(listed.body.items).toHaveLength(1);
  });

  it('returns 404 when the admin opens a thread for an unknown owner', async () => {
    const token = await loginAdmin(app);
    const response = await request(app)
      .get('/api/v1/admin/support/threads/missing-owner/messages')
      .set('Authorization', `Bearer ${token}`);
    expect(response.status).toBe(404);
  });
});
