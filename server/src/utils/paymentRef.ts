/** Transfer references (KBZPay / WavePay / bank slips) are 15-25 digits only. */
export const TRANSACTION_REF_PATTERN = /^\d{15,25}$/;

export function isValidTransactionRef(value: string): boolean {
  return TRANSACTION_REF_PATTERN.test(value.trim());
}
