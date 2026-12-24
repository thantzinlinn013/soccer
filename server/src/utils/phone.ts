const MYANMAR_PHONE_PATTERN = /^(?:\+?959|09)\d{9}$/;

/** Removes visual separators from a phone number without changing the dialable value. */
export function compactPhone(value: string): string {
  return value.trim().replace(/[\s\-()]/g, '');
}

/**
 * Accepts Myanmar mobile numbers in local or international form:
 * `09xxxxxxxxx`, `959xxxxxxxxx`, `+959xxxxxxxxx` (with optional separators).
 */
export function isValidMyanmarPhone(value: string): boolean {
  return MYANMAR_PHONE_PATTERN.test(compactPhone(value));
}
