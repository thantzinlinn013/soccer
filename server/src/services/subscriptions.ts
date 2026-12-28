import {
  MONTHLY_DAYS,
  OwnerModel,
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
 * Race-safe variant of `extendOwnerPlanMonths`: computes the new expiry and
 * cumulative months inside a single atomic MongoDB update so two concurrent
 * approvals/extensions cannot overwrite each other (lost update).
 */
export async function extendOwnerPlanMonthsAtomic(
  ownerId: string,
  durationMonths: number,
  planKey: string | undefined,
  now = new Date(),
): Promise<OwnerDocument | null> {
  const extraMs = durationDays(durationMonths) * DAY_MS;
  const trimmedPlan = planKey?.trim();
  const set: Record<string, unknown> = {
    planExpiresAt: {
      $add: [
        {
          $cond: [
            { $gt: ['$planExpiresAt', now] },
            '$planExpiresAt',
            now,
          ],
        },
        extraMs,
      ],
    },
    planMonths: {
      $add: [
        {
          $cond: [
            { $eq: [{ $ifNull: ['$plan', 'trial'] }, 'trial'] },
            0,
            {
              $cond: [
                { $gt: [{ $ifNull: ['$planMonths', 0] }, 0] },
                '$planMonths',
                { $cond: [{ $eq: ['$plan', 'yearly'] }, 12, 1] },
              ],
            },
          ],
        },
        durationMonths,
      ],
    },
    updatedAt: now,
  };
  if (trimmedPlan) set.plan = trimmedPlan;

  return OwnerModel.findOneAndUpdate(
    { _id: ownerId },
    [{ $set: set }],
    { returnDocument: 'after', updatePipeline: true },
  );
}

/**
 * Admin correction: set the total granted months (1-120) and optionally set
 * an exact expiry. Without `expiresAt`, active plans shift from their current
 * expiry by the month difference and an expired plan that is increased starts
 * a fresh period from now. With `expiresAt`, the expiry is overwritten so an
 * over-extended expiry can be corrected directly.
 */
export function setOwnerPlanMonths(
  owner: OwnerDocument,
  months: number,
  now = new Date(),
  expiresAt?: Date,
): void {
  const previous = effectivePlanMonths(owner);
  const current = owner.planExpiresAt.getTime();
  const deltaMonths = months - previous;

  if (expiresAt) {
    owner.planExpiresAt = expiresAt;
  } else if (current > now.getTime()) {
    owner.planExpiresAt = new Date(
      current + deltaMonths * MONTHLY_DAYS * DAY_MS,
    );
  } else if (deltaMonths > 0) {
    owner.planExpiresAt = new Date(
      now.getTime() + durationDays(months) * DAY_MS,
    );
  }

  if (
    !owner.plan ||
    owner.plan === 'trial' ||
    /^custom-\d+m$/.test(owner.plan)
  ) {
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
