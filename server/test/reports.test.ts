import type { Express } from 'express';
import request, { type Response, type Test } from 'supertest';
import { createApp } from '../src/app';
import { closeTestDb, connectTestDb, provision, resetTestDb } from './helpers/db';

describe('reports API', () => {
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

  async function createBooking(options: {
    date: string;
    startTime: string;
    teamName?: string;
    price?: number;
    deposit?: number | null;
  }): Promise<Response> {
    return auth(request(app).post('/api/v1/bookings')).send({
      teamName: options.teamName ?? 'Test Team',
      date: options.date,
      startTime: options.startTime,
      durationMinutes: 60,
      price: options.price ?? 30000,
      ...(options.deposit === undefined ? {} : { deposit: options.deposit }),
    });
  }

  async function complete(id: string): Promise<void> {
    const response = await auth(request(app).post(`/api/v1/bookings/${id}/complete`));
    expect(response.status).toBe(200);
  }

  async function cancel(id: string, depositRefunded?: boolean): Promise<void> {
    const response = await auth(request(app).post(`/api/v1/bookings/${id}/cancel`)).send(
      depositRefunded === undefined ? {} : { depositRefunded },
    );
    expect(response.status).toBe(200);
  }

  async function createExpense(options: {
    date: string;
    category: string;
    amount: number;
  }): Promise<Response> {
    return auth(request(app).post('/api/v1/expenses')).send(options);
  }

  it('reports a day and excludes advance cancellations from the cancelled list', async () => {
    const completed = await createBooking({
      date: '2031-03-10',
      startTime: '19:00',
      price: 30000,
    });
    await complete(completed.body._id);

    await createBooking({
      date: '2031-03-10',
      startTime: '20:00',
      price: 30000,
    });

    const cancelled = await createBooking({
      date: '2031-03-10',
      startTime: '21:00',
      price: 30000,
    });
    await cancel(cancelled.body._id);

    await createExpense({
      date: '2031-03-10',
      category: 'electricity',
      amount: 5000,
    });
    await createExpense({
      date: '2031-03-10',
      category: 'water',
      amount: 7000,
    });

    const deleted = await createExpense({
      date: '2031-03-10',
      category: 'maintenance',
      amount: 99999,
    });
    await auth(request(app).delete(`/api/v1/expenses/${deleted.body._id}`));

    const report = await auth(
      request(app).get('/api/v1/reports/daily').query({ date: '2031-03-10' }),
    );

    expect(report.status).toBe(200);
    expect(report.body).toMatchObject({
      date: '2031-03-10',
      completedCount: 1,
      bookedCount: 1,
      cancelledCount: 0,
      income: 30000,
      expense: 12000,
      net: 18000,
    });
    expect(report.body.bookings).toHaveLength(2);
    expect(report.body.bookings.map((item: { startTime: string }) => item.startTime)).toEqual([
      '19:00',
      '20:00',
    ]);
  });

  it('reports a month by category and ignores soft-deleted expenses', async () => {
    const first = await createBooking({
      date: '2031-04-02',
      startTime: '19:00',
      price: 30000,
    });
    await complete(first.body._id);

    const second = await createBooking({
      date: '2031-04-15',
      startTime: '19:00',
      price: 45000,
    });
    await complete(second.body._id);

    await createBooking({
      date: '2031-04-20',
      startTime: '19:00',
      price: 50000,
    });

    const previousMonth = await createBooking({
      date: '2031-03-31',
      startTime: '19:00',
      price: 99999,
    });
    await complete(previousMonth.body._id);

    await createExpense({
      date: '2031-04-03',
      category: 'electricity',
      amount: 5000,
    });
    await createExpense({
      date: '2031-04-10',
      category: 'staff',
      amount: 20000,
    });
    const deleted = await createExpense({
      date: '2031-04-11',
      category: 'maintenance',
      amount: 90000,
    });
    await auth(request(app).delete(`/api/v1/expenses/${deleted.body._id}`));

    const report = await auth(
      request(app).get('/api/v1/reports/monthly').query({ month: '2031-04' }),
    );

    expect(report.status).toBe(200);
    expect(report.body).toMatchObject({
      month: '2031-04',
      matchCount: 2,
      income: 75000,
      totalExpense: 25000,
      net: 50000,
    });
    expect(report.body.expenseByCategory).toEqual({
      electricity: 5000,
      water: 0,
      maintenance: 0,
      staff: 20000,
      football: 0,
    });
  });

  it('reports a year with a 12-month breakdown', async () => {
    const january = await createBooking({
      date: '2032-01-05',
      startTime: '19:00',
      price: 30000,
    });
    await complete(january.body._id);

    const february = await createBooking({
      date: '2032-02-05',
      startTime: '19:00',
      price: 40000,
    });
    await complete(february.body._id);

    await createBooking({
      date: '2032-03-05',
      startTime: '19:00',
      price: 50000,
    });

    await createExpense({
      date: '2032-01-10',
      category: 'electricity',
      amount: 1000,
    });
    await createExpense({
      date: '2032-02-10',
      category: 'water',
      amount: 2000,
    });

    const report = await auth(request(app).get('/api/v1/reports/yearly').query({ year: 2032 }));

    expect(report.status).toBe(200);
    expect(report.body).toMatchObject({
      year: 2032,
      matchCount: 2,
      income: 70000,
      totalExpense: 3000,
      net: 67000,
    });
    expect(report.body.months).toHaveLength(12);

    const jan = report.body.months.find((month: { month: string }) => month.month === '2032-01');
    expect(jan).toEqual({
      month: '2032-01',
      matchCount: 1,
      income: 30000,
      totalExpense: 1000,
      net: 29000,
    });

    const march = report.body.months.find((month: { month: string }) => month.month === '2032-03');
    expect(march).toEqual({
      month: '2032-03',
      matchCount: 0,
      income: 0,
      totalExpense: 0,
      net: 0,
    });
  });

  it('counts a retained deposit on a cancelled booking as income', async () => {
    const completed = await createBooking({
      date: '2031-05-10',
      startTime: '18:00',
      price: 30000,
    });
    await complete(completed.body._id);

    const keptDeposit = await createBooking({
      date: '2031-05-10',
      startTime: '19:00',
      price: 30000,
      deposit: 10000,
    });
    await cancel(keptDeposit.body._id, false);

    const refundedDeposit = await createBooking({
      date: '2031-05-10',
      startTime: '20:00',
      price: 30000,
      deposit: 5000,
    });
    await cancel(refundedDeposit.body._id, true);

    const noDeposit = await createBooking({
      date: '2031-05-10',
      startTime: '21:00',
      price: 30000,
      deposit: null,
    });
    await cancel(noDeposit.body._id);

    const daily = await auth(
      request(app).get('/api/v1/reports/daily').query({ date: '2031-05-10' }),
    );
    expect(daily.status).toBe(200);
    expect(daily.body).toMatchObject({
      completedCount: 1,
      cancelledCount: 0,
      income: 40000,
    });
    expect(daily.body.bookings).toHaveLength(1);

    const monthly = await auth(
      request(app).get('/api/v1/reports/monthly').query({ month: '2031-05' }),
    );
    expect(monthly.status).toBe(200);
    expect(monthly.body).toMatchObject({ matchCount: 1, income: 40000 });

    const yearly = await auth(
      request(app).get('/api/v1/reports/yearly').query({ year: 2031 }),
    );
    expect(yearly.status).toBe(200);
    expect(yearly.body).toMatchObject({ matchCount: 1, income: 40000 });
    const may = yearly.body.months.find((month: { month: string }) => month.month === '2031-05');
    expect(may).toMatchObject({ matchCount: 1, income: 40000 });
  });

  it('counts a cancellation made at/after the match start in the daily cancelled list', async () => {
    const created = await createBooking({
      date: '2020-03-10',
      startTime: '19:00',
      price: 30000,
    });
    expect(created.status).toBe(201);
    await cancel(created.body._id);

    const report = await auth(
      request(app).get('/api/v1/reports/daily').query({ date: '2020-03-10' }),
    );
    expect(report.status).toBe(200);
    expect(report.body).toMatchObject({
      completedCount: 0,
      bookedCount: 0,
      cancelledCount: 1,
    });
    expect(report.body.bookings).toHaveLength(1);
    expect(report.body.bookings[0]).toMatchObject({
      _id: created.body._id,
      status: 'cancelled',
    });

    // Cancellation history is retained, never deleted.
    const stillThere = await auth(
      request(app).get(`/api/v1/bookings/${created.body._id}`),
    );
    expect(stillThere.status).toBe(200);
    expect(stillThere.body.status).toBe('cancelled');
  });

  it('lets an advance-cancelled slot be rebooked and lists only the new match', async () => {
    const first = await createBooking({
      date: '2031-06-10',
      startTime: '10:00',
      teamName: 'First Team',
      price: 30000,
    });
    expect(first.status).toBe(201);
    await cancel(first.body._id);

    const rebooked = await createBooking({
      date: '2031-06-10',
      startTime: '10:00',
      teamName: 'Rebooked Team',
      price: 35000,
    });
    expect(rebooked.status).toBe(201);

    const report = await auth(
      request(app).get('/api/v1/reports/daily').query({ date: '2031-06-10' }),
    );
    expect(report.status).toBe(200);
    expect(report.body.cancelledCount).toBe(0);
    expect(report.body.bookedCount).toBe(1);
    expect(report.body.bookings).toHaveLength(1);
    expect(report.body.bookings[0].teamName).toBe('Rebooked Team');
  });

  it('validates report query parameters', async () => {
    const daily = await auth(request(app).get('/api/v1/reports/daily'));
    expect(daily.status).toBe(400);

    const monthly = await auth(
      request(app).get('/api/v1/reports/monthly').query({ month: '2032-13' }),
    );
    expect(monthly.status).toBe(400);

    const yearly = await auth(request(app).get('/api/v1/reports/yearly').query({ year: 'abc' }));
    expect(yearly.status).toBe(400);
  });
});
