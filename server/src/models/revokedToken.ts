import { Schema, model, models } from 'mongoose';

export interface RevokedToken {
  jti: string;
  expiresAt: Date;
  createdAt: Date;
}

const revokedTokenSchema = new Schema<RevokedToken>(
  {
    jti: { type: String, required: true, unique: true },
    expiresAt: { type: Date, required: true },
  },
  { timestamps: { createdAt: true, updatedAt: false }, versionKey: false },
);

// MongoDB removes the marker automatically once the JWT itself has expired.
revokedTokenSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 });

export const RevokedToken =
  (models.RevokedToken as typeof import('mongoose').Model<RevokedToken>) ??
  model<RevokedToken>('RevokedToken', revokedTokenSchema);
