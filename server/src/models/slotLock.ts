import { Schema, model, models } from 'mongoose';

/**
 * Short-lived per-owner/per-date lock used to serialize overlapping slot
 * conflict checks + writes (Mongo unique indexes only catch identical
 * start times, not different overlapping intervals).
 */
export interface SlotLock {
  _id: string;
  token: string;
  expiresAt: Date;
}

const slotLockSchema = new Schema<SlotLock>(
  {
    _id: { type: String, required: true },
    token: { type: String, required: true },
    expiresAt: { type: Date, required: true },
  },
  { versionKey: false },
);

// Expired locks are cleaned up automatically; acquisition also treats an
// expired lease as free so a crashed request never blocks a slot forever.
slotLockSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 });

export const SlotLockModel =
  (models.SlotLock as typeof import('mongoose').Model<SlotLock>) ??
  model<SlotLock>('SlotLock', slotLockSchema);
