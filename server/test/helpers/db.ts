import type { Express } from 'express';
import { MongoMemoryServer } from 'mongodb-memory-server';
import mongoose from 'mongoose';
import os from 'node:os';
import request from 'supertest';
import { BookingModel } from '../../src/models/booking';
import { ExpenseModel } from '../../src/models/expense';
import { ExpenseCategoryModel } from '../../src/models/expenseCategory';
import { OnlineBookingModel } from '../../src/models/onlineBooking';
import { OwnerModel } from '../../src/models/owner';
import { PaymentModel } from '../../src/models/payment';
import { PlatformSettingsModel } from '../../src/models/platformSettings';
import { PushTokenModel } from '../../src/models/pushToken';
import { RevokedToken } from '../../src/models/revokedToken';
import { SettingsModel } from '../../src/models/settings';
import { SlotLockModel } from '../../src/models/slotLock';
import { SupportMessageModel } from '../../src/models/supportMessage';

export const TEST_DEVICE_ID = 'test-device-0001';
export const TEST_OWNER = {
  ownerName: 'Test Owner',
  fieldName: 'Test Field',
  phone: '09123456789',
  password: 'password123',
};
export const TEST_ADMIN = {
  username: 'admin',
  password: 'admin-dev-password',
};

export interface TestOwner {
  token: string;
  owner: {
    id: string;
    phone: string;
    ownerName: string;
    fieldName: string;
    publicId: string;
    status: string;
    plan: string;
    planExpiresAt: string;
    access: string;
    trial: boolean;
  };
  phone: string;
  password: string;
}

let mongo: MongoMemoryServer | null = null;

export async function connectTestDb(): Promise<void> {
  mongo = await MongoMemoryServer.create();
  await mongoose.connect(mongo.getUri(), {
    dbName: 'soccer-test',
    // Jest's CJS runtime cannot resolve the driver's dynamic `import('os')`.
    runtimeAdapters: { os },
  } as mongoose.ConnectOptions);
  await Promise.all([
    OwnerModel.init(),
    PaymentModel.init(),
    PlatformSettingsModel.init(),
    SettingsModel.init(),
    BookingModel.init(),
    OnlineBookingModel.init(),
    ExpenseModel.init(),
    ExpenseCategoryModel.init(),
    RevokedToken.init(),
    SupportMessageModel.init(),
    PushTokenModel.init(),
    SlotLockModel.init(),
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

export async function provisionOwner(
  app: Express,
  overrides: Partial<typeof TEST_OWNER> = {},
): Promise<TestOwner> {
  const body = { ...TEST_OWNER, ...overrides };
  const response = await request(app).post('/api/v1/auth/register').send(body);

  if (response.status !== 201) {
    throw new Error(`register failed: ${response.status} ${response.text}`);
  }
  return {
    token: response.body.token as string,
    owner: response.body.owner,
    phone: body.phone,
    password: body.password,
  };
}

export async function provision(app: Express, overrides: Partial<typeof TEST_OWNER> = {}): Promise<string> {
  return (await provisionOwner(app, overrides)).token;
}

export async function loginOwner(
  app: Express,
  phone = TEST_OWNER.phone,
  password = TEST_OWNER.password,
): Promise<string> {
  const response = await request(app).post('/api/v1/auth/login').send({ phone, password });

  if (response.status !== 200) {
    throw new Error(`login failed: ${response.status} ${response.text}`);
  }
  return response.body.token as string;
}

export async function loginAdmin(
  app: Express,
  credentials: { username: string; password: string } = TEST_ADMIN,
): Promise<string> {
  const response = await request(app).post('/api/v1/admin/login').send(credentials);
  if (response.status !== 200) {
    throw new Error(`admin login failed: ${response.status} ${response.text}`);
  }
  return response.body.token as string;
}
