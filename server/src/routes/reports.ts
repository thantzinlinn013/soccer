import { Router } from 'express';
import { z } from 'zod';
import { requireAuth } from '../middleware/auth';
import {
  ExpenseModel,
  emptyExpenseTotals,
  type Expense,
  type ExpenseTotals,
} from '../models/expense';
import { BookingModel, type Booking } from '../models/booking';
import { autoCompleteExpiredBookings, isReleasedCancellation } from '../services/bookings';
import { isValidDate, isValidMonth, monthsOfYear, shiftMonth } from '../utils/time';
import { parse } from '../utils/validation';

const dailySchema = z
  .object({
    date: z.string().refine(isValidDate, 'Use a valid YYYY-MM-DD date'),
  })
  .strict();

const monthlySchema = z
  .object({
    month: z.string().refine(isValidMonth, 'Use a valid YYYY-MM month'),
  })
  .strict();

const yearlySchema = z
  .object({
    year: z.coerce.number().int().min(2000).max(2100),
  })
  .strict();

interface MoneySummary {
  matchCount: number;
  income: number;
  expenseByCategory: ExpenseTotals;
  totalExpense: number;
}

function summarize(bookings: Booking[], expenses: Expense[]): MoneySummary {
  const expenseByCategory = emptyExpenseTotals();
  let matchCount = 0;
  let income = 0;
  let totalExpense = 0;

  for (const booking of bookings) {
    if (booking.status === 'completed') {
      matchCount += 1;
      income += booking.price;
    } else if (
      booking.status === 'cancelled' &&
      booking.paymentStatus === 'paid' &&
      (booking.paidAmount ?? 0) > 0
    ) {
      // Online prepayments are non-refundable once cancelled.
      income += booking.paidAmount ?? 0;
    } else if (
      booking.status === 'cancelled' &&
      (booking.deposit ?? 0) > 0 &&
      booking.depositRefunded !== true
    ) {
      // A deposit kept on a cancelled match counts as income.
      income += booking.deposit ?? 0;
    }
  }

  for (const expense of expenses) {
    expenseByCategory[expense.category] =
      (expenseByCategory[expense.category] ?? 0) + expense.amount;
    totalExpense += expense.amount;
  }

  return { matchCount, income, expenseByCategory, totalExpense };
}

async function loadRange(
  ownerId: string,
  from: string,
  to: string,
): Promise<{
  bookings: Booking[];
  expenses: Expense[];
}> {
  const [bookings, expenses] = await Promise.all([
    BookingModel.find({ ownerId, date: { $gte: from, $lt: to } }).lean<Booking[]>(),
    ExpenseModel.find({
      ownerId,
      date: { $gte: from, $lt: to },
      deletedAt: null,
    }).lean<Expense[]>(),
  ]);
  return { bookings, expenses };
}

export const reportsRouter = Router();

reportsRouter.use(requireAuth);

reportsRouter.get('/daily', async (request, response) => {
  const ownerId = request.auth!.sub;
  const query = parse(dailySchema, request.query);
  const now = new Date();
  await autoCompleteExpiredBookings(now, ownerId);

  const [bookings, expenses] = await Promise.all([
    BookingModel.find({ ownerId, date: query.date }).sort({ startTime: 1 }).lean<Booking[]>(),
    ExpenseModel.find({ ownerId, date: query.date, deletedAt: null }).lean<Expense[]>(),
  ]);
  const listedBookings = bookings.filter(
    (booking) => !isReleasedCancellation(booking, now),
  );

  const completed = bookings.filter((booking) => booking.status === 'completed');
  const income = bookings.reduce((sum, booking) => {
    if (booking.status === 'completed') return sum + booking.price;
    if (
      booking.status === 'cancelled' &&
      booking.paymentStatus === 'paid' &&
      (booking.paidAmount ?? 0) > 0
    ) {
      return sum + (booking.paidAmount ?? 0);
    }
    if (
      booking.status === 'cancelled' &&
      (booking.deposit ?? 0) > 0 &&
      booking.depositRefunded !== true
    ) {
      return sum + (booking.deposit ?? 0);
    }
    return sum;
  }, 0);
  const expense = expenses.reduce((sum, item) => sum + item.amount, 0);

  response.json({
    date: query.date,
    completedCount: completed.length,
    bookedCount: bookings.filter((booking) => booking.status === 'booked').length,
    cancelledCount: listedBookings.filter(
      (booking) => booking.status === 'cancelled',
    ).length,
    income,
    expense,
    net: income - expense,
    bookings: listedBookings.map((booking) => ({
      _id: booking._id,
      teamName: booking.teamName,
      startTime: booking.startTime,
      endTime: booking.endTime,
      price: booking.price,
      status: booking.status,
    })),
  });
});

reportsRouter.get('/monthly', async (request, response) => {
  const ownerId = request.auth!.sub;
  const query = parse(monthlySchema, request.query);
  await autoCompleteExpiredBookings(new Date(), ownerId);

  const from = `${query.month}-01`;
  const to = `${shiftMonth(query.month, 1)}-01`;
  const { bookings, expenses } = await loadRange(ownerId, from, to);
  const summary = summarize(bookings, expenses);

  response.json({
    month: query.month,
    matchCount: summary.matchCount,
    income: summary.income,
    expenseByCategory: summary.expenseByCategory,
    totalExpense: summary.totalExpense,
    net: summary.income - summary.totalExpense,
  });
});

reportsRouter.get('/yearly', async (request, response) => {
  const ownerId = request.auth!.sub;
  const query = parse(yearlySchema, request.query);
  await autoCompleteExpiredBookings(new Date(), ownerId);

  const from = `${query.year}-01-01`;
  const to = `${query.year + 1}-01-01`;
  const { bookings, expenses } = await loadRange(ownerId, from, to);
  const summary = summarize(bookings, expenses);

  const months = monthsOfYear(query.year).map((month) => {
    const monthBookings = bookings.filter((booking) => booking.date.startsWith(month));
    const monthExpenses = expenses.filter((expense) => expense.date.startsWith(month));
    const monthSummary = summarize(monthBookings, monthExpenses);

    return {
      month,
      matchCount: monthSummary.matchCount,
      income: monthSummary.income,
      totalExpense: monthSummary.totalExpense,
      net: monthSummary.income - monthSummary.totalExpense,
    };
  });

  response.json({
    year: query.year,
    matchCount: summary.matchCount,
    income: summary.income,
    expenseByCategory: summary.expenseByCategory,
    totalExpense: summary.totalExpense,
    net: summary.income - summary.totalExpense,
    months,
  });
});
