import { ApiError } from '../errors';
import type { SettingsDocument } from '../models/settings';

export const MAX_ATTEMPTS = 5;
export const LOCK_SECONDS = 30;

export function assertNotLocked(settings: SettingsDocument, now = new Date()): void {
  if (settings.lockUntil && settings.lockUntil.getTime() > now.getTime()) {
    const retryAfterSeconds = Math.ceil((settings.lockUntil.getTime() - now.getTime()) / 1000);
    throw new ApiError(429, 'LOCKED', 'Too many wrong attempts', {
      retryAfterSeconds,
      lockUntil: settings.lockUntil.toISOString(),
    });
  }
}

export async function recordFailure(
  settings: SettingsDocument,
  now = new Date(),
): Promise<{ lockedUntil: Date | null; remainingAttempts: number }> {
  const attempts = settings.failedAttempts + 1;

  let lockedUntil: Date | null = null;
  if (attempts % MAX_ATTEMPTS === 0) {
    lockedUntil = new Date(
      now.getTime() + LOCK_SECONDS * 1000 * Math.floor(attempts / MAX_ATTEMPTS),
    );
  }

  settings.failedAttempts = attempts;
  settings.lockUntil = lockedUntil;
  await settings.save();

  return {
    lockedUntil,
    remainingAttempts: MAX_ATTEMPTS - (attempts % MAX_ATTEMPTS),
  };
}

export async function resetFailures(settings: SettingsDocument): Promise<void> {
  if (settings.failedAttempts === 0 && settings.lockUntil === null) return;
  settings.failedAttempts = 0;
  settings.lockUntil = null;
  await settings.save();
}
