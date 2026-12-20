import { randomInt } from 'node:crypto';
import bcrypt from 'bcryptjs';
import { env } from '../config/env';

export const RECOVERY_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
export const RECOVERY_LENGTH = 12;

export const PIN_PATTERN = /^\d{6}$/;

export function isValidPin(pin: string): boolean {
  return PIN_PATTERN.test(pin);
}

export function normalizeRecoveryCode(code: string): string {
  return code.toUpperCase().replace(/[^A-Z0-9]/g, '');
}

export function isWellFormedRecoveryCode(code: string): boolean {
  const normalized = normalizeRecoveryCode(code);
  if (normalized.length !== RECOVERY_LENGTH) return false;
  return [...normalized].every((character) => RECOVERY_ALPHABET.includes(character));
}

/** Uses crypto.randomInt so the code is safe to hand to a user. */
export function generateRecoveryCode(): string {
  let code = '';
  for (let index = 0; index < RECOVERY_LENGTH; index += 1) {
    code += RECOVERY_ALPHABET[randomInt(RECOVERY_ALPHABET.length)];
  }
  return code;
}

/** `ABCD-EFGH-JKLM` for display. */
export function formatRecoveryCode(code: string): string {
  return normalizeRecoveryCode(code).replace(/(.{4})(?=.)/g, '$1-');
}

export interface HashedSecret {
  hash: string;
  salt: string;
}

/** The bcrypt hash prefix already carries its salt. */
export function saltFromHash(hash: string): string {
  return hash.slice(0, 29);
}

export async function hashSecret(secret: string): Promise<HashedSecret> {
  const salt = await bcrypt.genSalt(env.BCRYPT_ROUNDS);
  const hash = await bcrypt.hash(secret, salt);
  return { hash, salt };
}

export function verifySecret(secret: string, hash: string): Promise<boolean> {
  return bcrypt.compare(secret, hash);
}
