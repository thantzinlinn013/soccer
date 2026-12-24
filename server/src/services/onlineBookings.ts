import {
  ACTIVE_ONLINE_BOOKING_STATUSES,
  OnlineBookingModel,
  type OnlineBooking,
  type OnlineBookingCancelledBy,
  type OnlineBookingDeleteReason,
  type OnlineBookingDeletedBy,
  type OnlineBookingStatus,
} from '../models/onlineBooking';
import {
  effectiveOnlineBookingPrice,
  type Settings,
} from '../models/settings';
import { myanmarNow } from '../utils/time';

/** Opening window and booking horizon for the public page (Myanmar wall clock). */
export const PUBLIC_OPEN_TIME = '06:00';
export const PUBLIC_CLOSE_TIME = '23:00';
export const PUBLIC_DAYS = 8;

export const NO_REFUND_NOTICE =
  'ငွေလွှဲပြီးနောက် cancel လုပ်ပါက ငွေပြန်အမ်းမည်မဟုတ်ပါ။ / No refund after payment once cancelled.';

export interface PublicPaymentDetails {
  accountName: string | null;
  accountPhone: string | null;
  qrImage: string | null;
  instructions: string | null;
}

export interface PublicOnlineBookingConfig {
  enabled: boolean;
  price?: number;
  noRefundNotice?: string;
}

/**
 * Public schedule metadata. Payment/MMQR details are deliberately NOT part of
 * this payload: they are only returned to the client that holds a slot so
 * other visitors never see the owner's QR/account details.
 */
export function publicOnlineBookingConfig(
  settings: Settings | null,
  ownerActive: boolean,
): PublicOnlineBookingConfig {
  const enabled = ownerActive && (settings?.onlineBookingEnabled ?? false);
  if (!enabled || !settings) return { enabled: false };
  return {
    enabled: true,
    price: effectiveOnlineBookingPrice(settings),
    noRefundNotice: NO_REFUND_NOTICE,
  };
}

/** Payment instructions shown only to the client currently holding a slot. */
export function publicPaymentDetails(
  settings: Settings | null,
): PublicPaymentDetails {
  return {
    accountName: settings?.paymentAccountName?.trim() || null,
    accountPhone: settings?.paymentAccountPhone?.trim() || null,
    qrImage: settings?.paymentQrImage || null,
    instructions: settings?.paymentInstructions?.trim() || null,
  };
}

/** Marks unpaid holds past their payment deadline as expired. */
export async function expireStaleOnlineHolds(
  ownerId?: string,
  now = new Date(),
): Promise<number> {
  const filter: Record<string, unknown> = {
    status: 'awaiting_payment',
    holdExpiresAt: { $lte: now },
  };
  if (ownerId) filter.ownerId = ownerId;
  const result = await OnlineBookingModel.updateMany(filter, {
    $set: { status: 'expired' },
  });
  return result.modifiedCount;
}

const AUTO_DELETE_AFTER_MS = 24 * 60 * 60 * 1000;
const PENDING_NOTICE_WINDOW_MS = 7 * 24 * 60 * 60 * 1000;

/**
 * Soft-deletes stale online requests so the owner list only shows live work.
 *
 * - `confirmed` hides once the match end time has passed (Myanmar wall clock).
 * - `pending_review` expires + hides 24h after payment submission, releasing
 *   the slot (otherwise a hidden request would block the slot forever).
 * - `rejected` hides 24h after review; `cancelled` 24h after cancellation;
 *   `expired` 24h after hold expiry.
 *
 * Linked `Booking` rows, reports and history are never touched.
 */
export async function autoArchiveStaleOnlineBookings(
  ownerId?: string,
  now = new Date(),
): Promise<number> {
  await expireStaleOnlineHolds(ownerId, now);

  const baseFilter: Record<string, unknown> = ownerId ? { ownerId } : {};
  const { date, time } = myanmarNow(now);
  const cutoff = new Date(now.getTime() - AUTO_DELETE_AFTER_MS);

  const archive = (reason: OnlineBookingDeleteReason) => ({
    $set: {
      deletedAt: now,
      deletedBy: 'system' as const,
      deleteReason: reason,
    },
  });

  const [confirmed, pendingTimeout, rejected, cancelled, expired] =
    await Promise.all([
      OnlineBookingModel.updateMany(
        {
          ...baseFilter,
          status: 'confirmed',
          deletedAt: null,
          $or: [
            { date: { $lt: date } },
            { date, endTime: { $lte: time } },
          ],
        },
        archive('confirmed_ended'),
      ),
      OnlineBookingModel.updateMany(
        {
          ...baseFilter,
          status: 'pending_review',
          deletedAt: null,
          $or: [
            { 'payment.submittedAt': { $lte: cutoff } },
            { payment: null, updatedAt: { $lte: cutoff } },
          ],
        },
        {
          $set: {
            status: 'expired',
            deletedAt: now,
            deletedBy: 'system',
            deleteReason: 'pending_timeout',
          },
        },
      ),
      OnlineBookingModel.updateMany(
        {
          ...baseFilter,
          status: 'rejected',
          deletedAt: null,
          $or: [
            { reviewedAt: { $lte: cutoff } },
            { reviewedAt: null, updatedAt: { $lte: cutoff } },
          ],
        },
        archive('stale_24h'),
      ),
      OnlineBookingModel.updateMany(
        {
          ...baseFilter,
          status: 'cancelled',
          deletedAt: null,
          $or: [
            { cancelledAt: { $lte: cutoff } },
            { cancelledAt: null, updatedAt: { $lte: cutoff } },
          ],
        },
        archive('stale_24h'),
      ),
      OnlineBookingModel.updateMany(
        {
          ...baseFilter,
          status: 'expired',
          deletedAt: null,
          holdExpiresAt: { $lte: cutoff },
        },
        archive('stale_24h'),
      ),
    ]);

  return (
    confirmed.modifiedCount +
    pendingTimeout.modifiedCount +
    rejected.modifiedCount +
    cancelled.modifiedCount +
    expired.modifiedCount
  );
}

/** System auto-deleted requests shown as in-app notices for a short window. */
export async function recentAutoDeletedOnlineBookings(
  ownerId: string,
  now = new Date(),
): Promise<OnlineBooking[]> {
  const cutoff = new Date(now.getTime() - PENDING_NOTICE_WINDOW_MS);
  return OnlineBookingModel.find({
    ownerId,
    deletedBy: 'system',
    deletedAt: { $gte: cutoff },
  })
    .sort({ deletedAt: -1 })
    .limit(100)
    .lean<OnlineBooking[]>();
}

export interface SlotWindow {
  date: string;
  startTime: string;
  endTime: string;
}

/**
 * Finds an active online hold/request overlapping the requested slot.
 * Expired unpaid holds must be released first with `expireStaleOnlineHolds`.
 */
export async function findConflictingOnlineHold(
  ownerId: string,
  slot: SlotWindow,
  excludeId?: string,
): Promise<OnlineBooking | null> {
  const filter: Record<string, unknown> = {
    ownerId,
    date: slot.date,
    status: { $in: ACTIVE_ONLINE_BOOKING_STATUSES },
    deletedAt: null,
  };
  if (excludeId) filter._id = { $ne: excludeId };
  const candidates = await OnlineBookingModel.find(filter).lean<OnlineBooking[]>();
  return (
    candidates.find(
      (booking) =>
        booking.startTime < slot.endTime && booking.endTime > slot.startTime,
    ) ?? null
  );
}

/** True when a paid request was cancelled: the prepayment is not refunded. */
export function isOnlineBookingNoRefund(
  booking: Pick<OnlineBooking, 'status' | 'payment'>,
): boolean {
  return booking.status === 'cancelled' && booking.payment !== null;
}

export function onlineBookingIsPast(
  booking: Pick<OnlineBooking, 'date' | 'startTime'>,
  now = new Date(),
): boolean {
  const current = myanmarNow(now);
  return (
    booking.date < current.date ||
    (booking.date === current.date && booking.startTime <= current.time)
  );
}

export interface PublicOnlineBooking {
  id: string;
  teamName: string;
  date: string;
  startTime: string;
  endTime: string;
  durationMinutes: number;
  price: number;
  status: OnlineBookingStatus;
  holdExpiresAt: string;
  paymentSubmitted: boolean;
  senderName: string | null;
  transactionRef: string | null;
  reviewNote: string | null;
  bookingId: string | null;
  cancelledAt: string | null;
  cancelledBy: OnlineBookingCancelledBy | null;
  noRefund: boolean;
  noRefundNotice: string | null;
  createdAt: string;
  updatedAt: string;
}

/** Customer-facing view: no owner id, no internal fields. */
export function publicOnlineBooking(booking: OnlineBooking): PublicOnlineBooking {
  const noRefund = isOnlineBookingNoRefund(booking);
  return {
    id: booking._id,
    teamName: booking.teamName,
    date: booking.date,
    startTime: booking.startTime,
    endTime: booking.endTime,
    durationMinutes: booking.durationMinutes,
    price: booking.price,
    status: booking.status,
    holdExpiresAt: booking.holdExpiresAt.toISOString(),
    paymentSubmitted: booking.payment !== null,
    senderName: booking.payment?.senderName ?? null,
    transactionRef: booking.payment?.transactionRef ?? null,
    reviewNote: booking.reviewNote,
    bookingId: booking.bookingId,
    cancelledAt: booking.cancelledAt ? booking.cancelledAt.toISOString() : null,
    cancelledBy: booking.cancelledBy,
    noRefund,
    noRefundNotice: noRefund ? NO_REFUND_NOTICE : null,
    createdAt: booking.createdAt.toISOString(),
    updatedAt: booking.updatedAt.toISOString(),
  };
}

export interface OwnerOnlineBooking extends PublicOnlineBooking {
  ownerId: string;
  phone: string;
  payment: {
    senderName: string;
    senderPhone: string;
    transactionRef: string;
    slipImage: string | null;
    submittedAt: string;
  } | null;
  deletedAt: string | null;
  deletedBy: OnlineBookingDeletedBy | null;
  deleteReason: OnlineBookingDeleteReason | null;
}

/** Owner view: adds the customer's phone and full payment submission. */
export function ownerOnlineBooking(booking: OnlineBooking): OwnerOnlineBooking {
  return {
    ...publicOnlineBooking(booking),
    ownerId: booking.ownerId,
    phone: booking.phone,
    payment: booking.payment
      ? {
          senderName: booking.payment.senderName,
          senderPhone: booking.payment.senderPhone,
          transactionRef: booking.payment.transactionRef,
          slipImage: booking.payment.slipImage,
          submittedAt: booking.payment.submittedAt.toISOString(),
        }
      : null,
    deletedAt: booking.deletedAt ? booking.deletedAt.toISOString() : null,
    deletedBy: booking.deletedBy ?? null,
    deleteReason: booking.deleteReason ?? null,
  };
}
