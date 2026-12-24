import { Schema, model, models, type HydratedDocument } from 'mongoose';

export const ONLINE_BOOKING_STATUSES = [
  'awaiting_payment',
  'pending_review',
  'confirmed',
  'rejected',
  'cancelled',
  'expired',
] as const;
export type OnlineBookingStatus = (typeof ONLINE_BOOKING_STATUSES)[number];

/** Statuses that keep the requested slot blocked on the public schedule. */
export const ACTIVE_ONLINE_BOOKING_STATUSES: OnlineBookingStatus[] = [
  'awaiting_payment',
  'pending_review',
];

export const ONLINE_BOOKING_CANCELLED_BY = ['client', 'owner'] as const;
export type OnlineBookingCancelledBy =
  (typeof ONLINE_BOOKING_CANCELLED_BY)[number];

export const ONLINE_BOOKING_DELETED_BY = ['owner', 'system'] as const;
export type OnlineBookingDeletedBy =
  (typeof ONLINE_BOOKING_DELETED_BY)[number];

export const ONLINE_BOOKING_DELETE_REASONS = [
  'manual',
  'confirmed_ended',
  'stale_24h',
  'pending_timeout',
] as const;
export type OnlineBookingDeleteReason =
  (typeof ONLINE_BOOKING_DELETE_REASONS)[number];

/** Statuses the owner may remove from the online booking requests list. */
export const DELETABLE_ONLINE_BOOKING_STATUSES: OnlineBookingStatus[] = [
  'confirmed',
  'rejected',
  'cancelled',
  'expired',
];

export interface OnlineBookingPayment {
  senderName: string;
  senderPhone: string;
  transactionRef: string;
  slipImage: string | null;
  submittedAt: Date;
}

export interface OnlineBooking {
  _id: string;
  ownerId: string;
  teamName: string;
  phone: string;
  date: string;
  startTime: string;
  durationMinutes: number;
  endTime: string;
  price: number;
  status: OnlineBookingStatus;
  /** Payment must be submitted before this instant (awaiting_payment only). */
  holdExpiresAt: Date;
  payment: OnlineBookingPayment | null;
  reviewNote: string | null;
  reviewedAt: Date | null;
  bookingId: string | null;
  cancelledAt: Date | null;
  cancelledBy: OnlineBookingCancelledBy | null;
  /** Soft delete/archive: hidden from the owner requests list only. */
  deletedAt: Date | null;
  deletedBy: OnlineBookingDeletedBy | null;
  deleteReason: OnlineBookingDeleteReason | null;
  createdAt: Date;
  updatedAt: Date;
}

export type OnlineBookingDocument = HydratedDocument<OnlineBooking>;

const paymentSchema = new Schema<OnlineBookingPayment>(
  {
    senderName: { type: String, required: true, trim: true, maxlength: 100 },
    senderPhone: { type: String, required: true, trim: true, maxlength: 30 },
    transactionRef: { type: String, required: true, trim: true, maxlength: 120 },
    slipImage: { type: String, default: null, maxlength: 600_000 },
    submittedAt: { type: Date, required: true },
  },
  { _id: false },
);

const onlineBookingSchema = new Schema<OnlineBooking>(
  {
    _id: { type: String, required: true },
    ownerId: { type: String, required: true },
    teamName: { type: String, required: true, trim: true, maxlength: 100 },
    phone: { type: String, required: true, trim: true, maxlength: 30 },
    date: { type: String, required: true },
    startTime: { type: String, required: true },
    durationMinutes: { type: Number, required: true, default: 60 },
    endTime: { type: String, required: true },
    price: { type: Number, required: true, min: 0 },
    status: {
      type: String,
      enum: ONLINE_BOOKING_STATUSES,
      default: 'awaiting_payment',
    },
    holdExpiresAt: { type: Date, required: true },
    payment: { type: paymentSchema, default: null },
    reviewNote: { type: String, default: null, maxlength: 500 },
    reviewedAt: { type: Date, default: null },
    bookingId: { type: String, default: null },
    cancelledAt: { type: Date, default: null },
    cancelledBy: {
      type: String,
      enum: ONLINE_BOOKING_CANCELLED_BY,
      default: null,
    },
    deletedAt: { type: Date, default: null },
    deletedBy: {
      type: String,
      enum: ONLINE_BOOKING_DELETED_BY,
      default: null,
    },
    deleteReason: {
      type: String,
      enum: ONLINE_BOOKING_DELETE_REASONS,
      default: null,
    },
  },
  {
    timestamps: true,
    versionKey: false,
    toJSON: {
      transform: (_document, returned) => {
        delete (returned as Record<string, unknown>).__v;
        return returned;
      },
    },
  },
);

// A slot can only hold one active online request at a time. Once confirmed,
// the real Booking's unique slot index takes over; cancelled/expired records
// stay for history without blocking rebooking.
onlineBookingSchema.index(
  { ownerId: 1, date: 1, startTime: 1 },
  {
    name: 'online_booking_active_slot_unique',
    unique: true,
    partialFilterExpression: {
      status: { $in: ['awaiting_payment', 'pending_review'] },
    },
  },
);
onlineBookingSchema.index({ ownerId: 1, createdAt: -1 });
onlineBookingSchema.index({ ownerId: 1, status: 1, createdAt: -1 });
onlineBookingSchema.index({ status: 1, holdExpiresAt: 1 });
onlineBookingSchema.index({ ownerId: 1, deletedAt: 1 });

export const OnlineBookingModel =
  (models.OnlineBooking as typeof import('mongoose').Model<OnlineBooking>) ??
  model<OnlineBooking>('OnlineBooking', onlineBookingSchema);
