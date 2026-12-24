import { Schema, model, models, type HydratedDocument } from 'mongoose';

export const SUPPORT_MESSAGE_SENDERS = ['owner', 'admin'] as const;
export type SupportMessageSender = (typeof SUPPORT_MESSAGE_SENDERS)[number];

/**
 * One message in an owner's private support thread with the platform admin.
 * Text-only by design for the MVP; replies poll every 30 seconds in the app.
 */
export interface SupportMessage {
  _id: string;
  ownerId: string;
  sender: SupportMessageSender;
  body: string;
  readByOwnerAt: Date | null;
  readByAdminAt: Date | null;
  createdAt: Date;
  updatedAt: Date;
}

export type SupportMessageDocument = HydratedDocument<SupportMessage>;

const supportMessageSchema = new Schema<SupportMessage>(
  {
    _id: { type: String, required: true },
    ownerId: { type: String, required: true, index: true },
    sender: { type: String, enum: SUPPORT_MESSAGE_SENDERS, required: true },
    body: { type: String, required: true, trim: true, maxlength: 1000 },
    readByOwnerAt: { type: Date, default: null },
    readByAdminAt: { type: Date, default: null },
  },
  { timestamps: true, versionKey: false },
);

supportMessageSchema.index({ ownerId: 1, createdAt: 1 });
supportMessageSchema.index({ sender: 1, readByAdminAt: 1 });

export const SupportMessageModel =
  (models.SupportMessage as typeof import('mongoose').Model<SupportMessage>) ??
  model<SupportMessage>('SupportMessage', supportMessageSchema);

export interface PublicSupportMessage {
  id: string;
  ownerId: string;
  sender: SupportMessageSender;
  body: string;
  createdAt: string;
}

export function publicSupportMessage(message: SupportMessage): PublicSupportMessage {
  return {
    id: message._id,
    ownerId: message.ownerId,
    sender: message.sender,
    body: message.body,
    createdAt: message.createdAt.toISOString(),
  };
}
