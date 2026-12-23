import { Schema, model, models, type HydratedDocument } from 'mongoose';

export const BOOKING_STATUSES = ['booked', 'completed', 'cancelled'] as const;
export type BookingStatus = (typeof BOOKING_STATUSES)[number];

export const BOOKING_SOURCES = ['manual', 'online'] as const;
export type BookingSource = (typeof BOOKING_SOURCES)[number];

export const BOOKING_PAYMENT_STATUSES = ['unpaid', 'paid'] as const;
export type BookingPaymentStatus = (typeof BOOKING_PAYMENT_STATUSES)[number];

export const BOOKING_CANCELLED_BY = ['owner', 'client'] as const;
export type BookingCancelledBy = (typeof BOOKING_CANCELLED_BY)[number];

export interface Booking {
  _id: string;
  ownerId: string;
  teamName: string;
  phone: string | null;
  date: string;
  startTime: string;
  durationMinutes: number;
  endTime: string;
  price: number;
  deposit: number | null;
  depositRefunded: boolean | null;
  status: BookingStatus;
  completedAt: Date | null;
  cancelledAt: Date | null;
  note: string | null;
  /** Where the booking came from: owner app entry or the public booking page. */
  source: BookingSource;
  /** Online prepayments are recorded as paid; manual bookings stay unpaid. */
  paymentStatus: BookingPaymentStatus;
  /** Amount prepaid online (MMK). Zero for manual bookings. */
  paidAmount: number;
  cancelledBy: BookingCancelledBy | null;
  onlineBookingId: string | null;
  createdAt: Date;
  updatedAt: Date;
}

export type BookingDocument = HydratedDocument<Booking>;

const bookingSchema = new Schema<Booking>(
  {
    _id: { type: String, required: true },
    ownerId: { type: String, required: true },
    teamName: { type: String, required: true, trim: true },
    phone: { type: String, default: null },
    date: { type: String, required: true },
    startTime: { type: String, required: true },
    durationMinutes: { type: Number, required: true, default: 60 },
    endTime: { type: String, required: true },
    price: { type: Number, required: true },
    deposit: { type: Number, default: null },
    depositRefunded: { type: Boolean, default: null },
    status: { type: String, enum: BOOKING_STATUSES, default: 'booked' },
    completedAt: { type: Date, default: null },
    cancelledAt: { type: Date, default: null },
    note: { type: String, default: null },
    source: { type: String, enum: BOOKING_SOURCES, default: 'manual' },
    paymentStatus: {
      type: String,
      enum: BOOKING_PAYMENT_STATUSES,
      default: 'unpaid',
    },
    paidAmount: { type: Number, default: 0, min: 0 },
    cancelledBy: {
      type: String,
      enum: BOOKING_CANCELLED_BY,
      default: null,
    },
    onlineBookingId: { type: String, default: null },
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

bookingSchema.index(
  { ownerId: 1, date: 1, startTime: 1 },
  {
    unique: true,
    partialFilterExpression: { status: { $in: ['booked', 'completed'] } },
  },
);
bookingSchema.index({ ownerId: 1, date: 1 });
bookingSchema.index({ ownerId: 1, status: 1, date: 1 });
bookingSchema.index({ ownerId: 1, updatedAt: 1 });

export const BookingModel =
  (models.Booking as typeof import('mongoose').Model<Booking>) ??
  model<Booking>('Booking', bookingSchema);
