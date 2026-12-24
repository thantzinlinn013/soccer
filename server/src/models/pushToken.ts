import { Schema, model, models, type HydratedDocument } from 'mongoose';

export const PUSH_PLATFORMS = ['android', 'ios'] as const;
export type PushPlatform = (typeof PUSH_PLATFORMS)[number];

/**
 * FCM device token registered by the owner app after login/unlock.
 * A physical device has one token; logging in as another owner reassigns it.
 */
export interface PushToken {
  /** FCM registration token (globally unique per app install). */
  _id: string;
  ownerId: string;
  platform: PushPlatform;
  createdAt: Date;
  updatedAt: Date;
}

export type PushTokenDocument = HydratedDocument<PushToken>;

const pushTokenSchema = new Schema<PushToken>(
  {
    _id: { type: String, required: true },
    ownerId: { type: String, required: true },
    platform: { type: String, enum: PUSH_PLATFORMS, default: 'android' },
  },
  { timestamps: true, versionKey: false },
);

pushTokenSchema.index({ ownerId: 1 });

export const PushTokenModel =
  (models.PushToken as typeof import('mongoose').Model<PushToken>) ??
  model<PushToken>('PushToken', pushTokenSchema);

/** Registers or reassigns a device token to the signed-in owner. */
export async function registerPushToken(
  ownerId: string,
  token: string,
  platform: PushPlatform,
): Promise<void> {
  await PushTokenModel.updateOne(
    { _id: token },
    { $set: { ownerId, platform } },
    { upsert: true },
  );
}

/** Removes a token only when it belongs to the given owner. */
export async function unregisterPushToken(
  ownerId: string,
  token: string,
): Promise<void> {
  await PushTokenModel.deleteOne({ _id: token, ownerId });
}

export async function pushTokensForOwner(ownerId: string): Promise<string[]> {
  const rows = await PushTokenModel.find({ ownerId })
    .select('_id')
    .lean<Array<{ _id: string }>>();
  return rows.map((row) => row._id);
}

export async function deletePushTokens(tokens: string[]): Promise<void> {
  if (tokens.length === 0) return;
  await PushTokenModel.deleteMany({ _id: { $in: tokens } });
}
