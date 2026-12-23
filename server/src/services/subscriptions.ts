import {
  MONTHLY_DAYS,
  durationDays,
  effectivePlanMonths,
  type OwnerDocument,
} from '../models/owner';

const DAY_MS = 24 * 60 * 60 * 1000;

/**
 * Extends from the current expiry when still active, otherwise from now.
 * `planMonths` is cumulative: extending 1 month twice shows 2 months.
 */
export function extendOwnerPlanMonths(
  owner: OwnerDocument,
  durationMonths: number,
  planKey: string | undefined,
  now = new Date(),
): void {
  const current = owner.planExpiresAt.getTime();
  const base = current > now.getTime() ? current : now.getTime();
  const previousMonths = effectivePlanMonths(owner);
  owner.planExpiresAt = new Date(base + durationDays(durationMonths) * DAY_MS);
  owner.plan = planKey && planKey.trim().length > 0 ? planKey.trim() : owner.plan;
  owner.planMonths = previousMonths + durationMonths;
}

/**
 * Admin correction: set the total granted months (1-120) and adjust the expiry
 * by the month difference. Active plans shift from their current expiry; an
 * expired plan that is increased starts a fresh period from now.
 */
export function setOwnerPlanMonths(
  owner: OwnerDocument,
  months: number,
  now = new Date(),
): void {
  const previous = effectivePlanMonths(owner);
  const current = owner.planExpiresAt.getTime();
  const deltaMonths = months - previous;

  if (current > now.getTime()) {
    owner.planExpiresAt = new Date(
      current + deltaMonths * MONTHLY_DAYS * DAY_MS,
    );
  } else if (deltaMonths > 0) {
    owner.planExpiresAt = new Date(
      now.getTime() + durationDays(months) * DAY_MS,
    );
  }

  if (!owner.plan || owner.plan === 'trial') {
    owner.plan = `custom-${months}m`;
  }
  owner.planMonths = months;
}

/** Legacy helper: monthly = 1 month, yearly = 12 months (365 days). */
export function extendOwnerPlan(
  owner: OwnerDocument,
  plan: string,
  now = new Date(),
): void {
  const months = plan === 'yearly' ? 12 : plan === 'monthly' ? 1 : 0;
  if (months <= 0) throw new Error(`Unknown plan: ${plan}`);
  extendOwnerPlanMonths(owner, months, plan, now);
}
