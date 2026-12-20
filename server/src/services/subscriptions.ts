import { planDays, type OwnerDocument, type OwnerPlan } from '../models/owner';

/** Extends from the current expiry when still active, otherwise from now. */
export function extendOwnerPlan(
  owner: OwnerDocument,
  plan: Exclude<OwnerPlan, 'trial'>,
  now = new Date(),
): void {
  const current = owner.planExpiresAt.getTime();
  const base = current > now.getTime() ? current : now.getTime();
  owner.planExpiresAt = new Date(base + planDays(plan) * 24 * 60 * 60 * 1000);
  owner.plan = plan;
}
