/** Myanmar Standard Time (UTC+06:30) helpers — mirrors the Flutter MmtTime. */

export const MYANMAR_OFFSET_MS = (6 * 60 + 30) * 60 * 1000;

const DATE_PATTERN = /^(\d{4})-(\d{2})-(\d{2})$/;
const TIME_PATTERN = /^(\d{2}):(\d{2})$/;
const MONTH_PATTERN = /^(\d{4})-(\d{2})$/;

export function parseDate(value: string): Date | null {
  const match = DATE_PATTERN.exec(value);
  if (!match) return null;

  const year = Number(match[1]);
  const month = Number(match[2]);
  const day = Number(match[3]);
  const parsed = new Date(Date.UTC(year, month - 1, day));

  if (
    parsed.getUTCFullYear() !== year ||
    parsed.getUTCMonth() !== month - 1 ||
    parsed.getUTCDate() !== day
  ) {
    return null;
  }
  return parsed;
}

export function isValidDate(value: string): boolean {
  return parseDate(value) !== null;
}

export function isValidMonth(value: string): boolean {
  const match = MONTH_PATTERN.exec(value);
  if (!match) return false;
  const month = Number(match[2]);
  return month >= 1 && month <= 12;
}

export function isValidTime(value: string): boolean {
  return minutesOfDay(value) !== null;
}

export function minutesOfDay(value: string): number | null {
  const match = TIME_PATTERN.exec(value);
  if (!match) return null;
  const hour = Number(match[1]);
  const minute = Number(match[2]);
  if (hour > 23 || minute > 59) return null;
  return hour * 60 + minute;
}

/** Adds minutes to `HH:mm`; `null` when the result leaves the same day. */
export function addMinutes(value: string, minutes: number): string | null {
  const start = minutesOfDay(value);
  if (start === null) return null;

  const total = start + minutes;
  if (total < 0 || total >= 24 * 60) return null;

  const hour = Math.floor(total / 60)
    .toString()
    .padStart(2, '0');
  const minute = (total % 60).toString().padStart(2, '0');
  return `${hour}:${minute}`;
}

/** Wall-clock date/time in Myanmar, derived from an absolute instant. */
export function myanmarNow(now = new Date()): { date: string; time: string } {
  const shifted = new Date(now.getTime() + MYANMAR_OFFSET_MS);
  return {
    date: shifted.toISOString().slice(0, 10),
    time: shifted.toISOString().slice(11, 16),
  };
}

/** `YYYY-MM-DD` shifted by a number of days (negative allowed). */
export function addDays(date: string, days: number): string {
  const parsed = parseDate(date);
  if (!parsed) return date;
  parsed.setUTCDate(parsed.getUTCDate() + days);
  return parsed.toISOString().slice(0, 10);
}

/** `YYYY-MM` shifted by a number of months (negative allowed). */
export function shiftMonth(month: string, months: number): string {
  const [yearPart, monthPart] = month.split('-');
  const year = Number(yearPart);
  const monthNumber = Number(monthPart);
  const total = year * 12 + (monthNumber - 1) + months;
  const nextYear = Math.floor(total / 12);
  const nextMonthNumber = (total % 12) + 1;
  return `${nextYear.toString().padStart(4, '0')}-${nextMonthNumber.toString().padStart(2, '0')}`;
}

export function monthsOfYear(year: number): string[] {
  return Array.from({ length: 12 }, (_, index) => {
    const month = (index + 1).toString().padStart(2, '0');
    return `${year}-${month}`;
  });
}
