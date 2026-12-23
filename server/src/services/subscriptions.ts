import { durationDays, type OwnerDocument } from '../models/owner';

const DAY_MS = 24 * 60 * 60 * 1000;

/** Extends from the current expiry when still active, otherwise from now. */
export function extendOwnerPlanMonths(
  owner: OwnerDocument,
  durationMonths: number,
  planKey: string | undefined,
  now = new Date(),
): void {
  const current = owner.planExpiresAt.getTime();
  const base = current > now.getTime() ? current : now.getTime();
  owner.planExpiresAt = new Date(base + durationDays(durationMonths) * DAY_MS);
  owner.plan = planKey && planKey.trim().length > 0 ? planKey.trim() : owner.plan;
  owner.planMonths = durationMonths;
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
