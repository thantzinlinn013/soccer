import type { Express } from 'express';
import { MongoMemoryServer } from 'mongodb-memory-server';
import mongoose from 'mongoose';
import os from 'node:os';
import request from 'supertest';
import { BookingModel } from '../../src/models/booking';
import { ExpenseModel } from '../../src/models/expense';
import { RevokedToken } from '../../src/models/revokedToken';
import { SettingsModel } from '../../src/models/settings';

export const TEST_PIN = '123456';
export const TEST_RECOVERY_CODE = 'ABCDEFGHJKLM';
export const TEST_DEVICE_ID = 'test-device-0001';

let mongo: MongoMemoryServer | null = null;

export async function connectTestDb(): Promise<void> {
  mongo = await MongoMemoryServer.create();
  await mongoose.connect(mongo.getUri(), {
    dbName: 'soccer-test',
    // Jest's CJS runtime cannot resolve the driver's dynamic `import('os')`.
    runtimeAdapters: { os },
  } as mongoose.ConnectOptions);
  await Promise.all([
    SettingsModel.init(),
    BookingModel.init(),
    ExpenseModel.init(),
    RevokedToken.init(),
  ]);
}

export async function resetTestDb(): Promise<void> {
  const collections = mongoose.connection.collections;
  await Promise.all(Object.values(collections).map((collection) => collection.deleteMany({})));
}

export async function closeTestDb(): Promise<void> {
  await mongoose.disconnect();
  await mongo?.stop();
  mongo = null;
}

export async function provision(app: Express, pin = TEST_PIN): Promise<string> {
  const response = await request(app).post('/api/v1/auth/setup').send({
    pin,
    recoveryCode: TEST_RECOVERY_CODE,
    deviceId: TEST_DEVICE_ID,
  });

  if (response.status !== 201) {
    throw new Error(`setup failed: ${response.status} ${response.text}`);
  }
  return response.body.token as string;
}

export async function login(app: Express, pin = TEST_PIN): Promise<string> {
  const response = await request(app).post('/api/v1/auth/login').send({
    pin,
    deviceId: TEST_DEVICE_ID,
  });

  if (response.status !== 200) {
    throw new Error(`login failed: ${response.status} ${response.text}`);
  }
  return response.body.token as string;
}
