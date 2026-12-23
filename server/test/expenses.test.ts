import type { Express } from 'express';
import request, { type Response, type Test } from 'supertest';
import { createApp } from '../src/app';
import { ExpenseModel } from '../src/models/expense';
import { closeTestDb, connectTestDb, provision, resetTestDb } from './helpers/db';

const DATE = '2030-06-15';

describe('expenses API', () => {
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

  async function createExpense(overrides: Record<string, unknown> = {}): Promise<Response> {
    return auth(request(app).post('/api/v1/expenses')).send({
      date: DATE,
      category: 'electricity',
      amount: 50000,
      note: 'ဒီလ မီးဖိုး',
      ...overrides,
    });
  }

  it('creates, lists and updates an expense', async () => {
    const created = await createExpense({
      _id: 'e1000000-0000-4000-8000-000000000001',
    });
    expect(created.status).toBe(201);
    expect(created.body).toMatchObject({
      _id: 'e1000000-0000-4000-8000-000000000001',
      date: DATE,
      category: 'electricity',
      amount: 50000,
      deletedAt: null,
    });

    const updated = await auth(request(app).patch(`/api/v1/expenses/${created.body._id}`)).send({
      amount: 60000,
      category: 'water',
    });
    expect(updated.status).toBe(200);
    expect(updated.body.amount).toBe(60000);
    expect(updated.body.category).toBe('water');

    const list = await auth(request(app).get('/api/v1/expenses'));
    expect(list.status).toBe(200);
    expect(list.body.total).toBe(1);
    expect(list.body.items[0].amount).toBe(60000);
  });

  it('soft deletes: excludes from list but keeps the tombstone', async () => {
    const created = await createExpense();

    const deleted = await auth(request(app).delete(`/api/v1/expenses/${created.body._id}`));
    expect(deleted.status).toBe(200);
    expect(deleted.body.ok).toBe(true);
    expect(deleted.body.deletedAt).toEqual(expect.any(String));

    const list = await auth(request(app).get('/api/v1/expenses'));
    expect(list.status).toBe(200);
    expect(list.body.total).toBe(0);

    const raw = await ExpenseModel.findById(created.body._id);
    expect(raw?.deletedAt).toBeInstanceOf(Date);

    const editDeleted = await auth(request(app).patch(`/api/v1/expenses/${created.body._id}`)).send(
      { amount: 1 },
    );
    expect(editDeleted.status).toBe(409);
    expect(editDeleted.body.error.code).toBe('DELETED_CANNOT_EDIT');

    const deleteAgain = await auth(request(app).delete(`/api/v1/expenses/${created.body._id}`));
    expect(deleteAgain.status).toBe(200);
    expect(deleteAgain.body.deletedAt).toBe(deleted.body.deletedAt);
  });

  it('filters by date range and category', async () => {
    await createExpense({ category: 'electricity' });
    await createExpense({ category: 'water', date: '2030-07-01' });
    const deleted = await createExpense({ category: 'staff' });
    await auth(request(app).delete(`/api/v1/expenses/${deleted.body._id}`));

    const filtered = await auth(
      request(app).get('/api/v1/expenses').query({
        from: '2030-06-01',
        to: '2030-06-30',
        category: 'electricity',
      }),
    );
    expect(filtered.status).toBe(200);
    expect(filtered.body.total).toBe(1);
    expect(filtered.body.items[0].category).toBe('electricity');
  });

  it('accepts a custom category UUID', async () => {
    const created = await createExpense({
      category: 'c1000000-0000-4000-8000-000000000001',
    });
    expect(created.status).toBe(201);
    expect(created.body.category).toBe('c1000000-0000-4000-8000-000000000001');

    const filtered = await auth(
      request(app)
        .get('/api/v1/expenses')
        .query({ category: 'c1000000-0000-4000-8000-000000000001' }),
    );
    expect(filtered.body.total).toBe(1);
  });

  it('validates category, amount and date', async () => {
    const zero = await createExpense({ amount: 0 });
    expect(zero.status).toBe(400);

    const badCategory = await createExpense({ category: 'tax' });
    expect(badCategory.status).toBe(400);

    const badDate = await createExpense({ date: '2030-13-01' });
    expect(badDate.status).toBe(400);
  });
});
