import { randomUUID } from 'node:crypto';
import { ApiError } from '../errors';
import { SlotLockModel } from '../models/slotLock';

const LEASE_MS = 10_000;
const RETRY_DELAY_MS = 25;
const MAX_WAIT_MS = 3_000;

function delay(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function isDuplicateKey(error: unknown): boolean {
  return (
    typeof error === 'object' &&
    error !== null &&
    'code' in error &&
    (error as { code?: unknown }).code === 11000
  );
}

/**
 * Runs `work` while holding an atomic per-owner/per-date lock so concurrent
 * slot checks + inserts/updates cannot interleave and create overlapping
 * bookings or online holds. Works on standalone MongoDB and Atlas alike.
 */
export async function withSlotLock<T>(
  ownerId: string,
  date: string,
  work: () => Promise<T>,
): Promise<T> {
  const lockId = `${ownerId}:${date}`;
  const token = randomUUID();
  const deadline = Date.now() + MAX_WAIT_MS;
  let acquired = false;

  while (!acquired) {
    const now = new Date();
    try {
      const locked = await SlotLockModel.findOneAndUpdate(
        { _id: lockId, expiresAt: { $lte: now } },
        {
          $set: {
            token,
            expiresAt: new Date(now.getTime() + LEASE_MS),
          },
        },
        { upsert: true, returnDocument: 'after' },
      );
      if (locked) acquired = true;
    } catch (error) {
      // Another request inserted the same lock id first; retry after a short
      // wait (its holder normally releases within milliseconds).
      if (!isDuplicateKey(error)) throw error;
    }

    if (!acquired) {
      if (Date.now() >= deadline) {
        throw new ApiError(
          409,
          'SLOT_BUSY',
          'This time slot is being updated. Please try again.',
        );
      }
      await delay(RETRY_DELAY_MS);
    }
  }

  try {
    return await work();
  } finally {
    // Only delete our own lock token in case the lease expired and another
    // request took over while `work` was still running.
    await SlotLockModel.deleteOne({ _id: lockId, token }).catch(() => undefined);
  }
}
