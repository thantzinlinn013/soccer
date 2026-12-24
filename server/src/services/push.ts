import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import {
  cert,
  getApps,
  initializeApp,
  type App,
  type ServiceAccount,
} from 'firebase-admin/app';
import {
  getMessaging,
  type Messaging,
  type MulticastMessage,
} from 'firebase-admin/messaging';
import { env } from '../config/env';
import {
  deletePushTokens,
  pushTokensForOwner,
} from '../models/pushToken';

export interface PushMessage {
  title: string;
  body: string;
  data?: Record<string, string>;
}

type PushTransport = (ownerId: string, message: PushMessage) => void | Promise<void>;

let testTransport: PushTransport | null = null;
let cachedMessaging: Messaging | null = null;
let initFailed = false;

/** Test-only hook: records pushes instead of contacting Firebase. */
export function setPushTransportForTests(transport: PushTransport | null): void {
  testTransport = transport;
}

function parseServiceAccount(raw: string): ServiceAccount | null {
  try {
    const parsed: unknown = JSON.parse(raw);
    if (
      typeof parsed === 'object' &&
      parsed !== null &&
      'project_id' in parsed &&
      'client_email' in parsed &&
      'private_key' in parsed
    ) {
      return parsed as ServiceAccount;
    }
  } catch {
    // Handled by caller with a single warning.
  }
  return null;
}

function loadServiceAccount(): ServiceAccount | null {
  if (env.FIREBASE_SERVICE_ACCOUNT_BASE64) {
    try {
      const decoded = Buffer.from(
        env.FIREBASE_SERVICE_ACCOUNT_BASE64,
        'base64',
      ).toString('utf8');
      return parseServiceAccount(decoded);
    } catch {
      return null;
    }
  }
  if (env.FIREBASE_SERVICE_ACCOUNT_JSON) {
    return parseServiceAccount(env.FIREBASE_SERVICE_ACCOUNT_JSON);
  }
  if (env.FIREBASE_SERVICE_ACCOUNT_PATH) {
    try {
      return parseServiceAccount(
        readFileSync(resolve(env.FIREBASE_SERVICE_ACCOUNT_PATH), 'utf8'),
      );
    } catch {
      return null;
    }
  }
  return null;
}

function getFirebaseMessaging(): Messaging | null {
  if (cachedMessaging) return cachedMessaging;
  if (initFailed) return null;

  const account = loadServiceAccount();
  if (!account) {
    initFailed = true;
    if (env.NODE_ENV !== 'test') {
      console.warn('[push] Firebase service account is not configured; push disabled');
    }
    return null;
  }

  try {
    const existing = getApps().find((app: App) => app.name === 'soccer-push');
    const app =
      existing ?? initializeApp({ credential: cert(account) }, 'soccer-push');
    cachedMessaging = getMessaging(app);
    return cachedMessaging;
  } catch (error) {
    initFailed = true;
    console.warn('[push] Firebase Admin initialization failed', error);
    return null;
  }
}

/**
 * Sends a high-priority Android notification to every registered device of an
 * owner. Delivery is best-effort: callers fire-and-forget so a push outage
 * never fails the API request.
 */
export async function sendPushToOwner(
  ownerId: string,
  message: PushMessage,
): Promise<void> {
  if (testTransport) {
    try {
      await testTransport(ownerId, message);
    } catch (error) {
      console.warn('[push] test transport failed', error);
    }
    return;
  }

  try {
    const messaging = getFirebaseMessaging();
    if (!messaging) return;

    const tokens = await pushTokensForOwner(ownerId);
    if (tokens.length === 0) return;

    const payload: MulticastMessage = {
      tokens,
      notification: { title: message.title, body: message.body },
      data: message.data ?? {},
      android: {
        priority: 'high',
        notification: {
          channelId: 'soccer_updates',
          sound: 'default',
        },
      },
      apns: {
        headers: { 'apns-priority': '10' },
        payload: { aps: { sound: 'default' } },
      },
    };

    const result = await messaging.sendEachForMulticast(payload);
    const invalidTokens: string[] = [];
    result.responses.forEach((response, index) => {
      if (response.success) return;
      const code = response.error?.code ?? '';
      if (
        code === 'messaging/registration-token-not-registered' ||
        code === 'messaging/invalid-registration-token' ||
        code === 'messaging/invalid-argument'
      ) {
        invalidTokens.push(tokens[index]);
      } else {
        console.warn('[push] delivery failed', code || response.error?.message);
      }
    });
    if (invalidTokens.length > 0) {
      await deletePushTokens(invalidTokens);
    }
  } catch (error) {
    console.warn('[push] failed to send notification', error);
  }
}

export function paymentApprovedPush(
  durationMonths: number,
  expiresAt: Date,
): PushMessage {
  const expiry = expiresAt.toISOString().slice(0, 10);
  return {
    title: 'ငွေပေးချေမှု အတည်ပြုပြီးပါပြီ',
    body: `${durationMonths} လ သက်တမ်း တိုးပြီးပါပြီ · သက်တမ်းကုန်ဆုံးရက် ${expiry}`,
    data: { type: 'payment_approved' },
  };
}

export function paymentRejectedPush(reviewNote: string | null): PushMessage {
  return {
    title: 'ငွေပေးချေမှု ပယ်ဖျက်ခံရပါပြီ',
    body: reviewNote || 'အသေးစိတ်ကို app ထဲတွင် ကြည့်ပါ။',
    data: { type: 'payment_rejected' },
  };
}

export function onlineBookingPendingPush(input: {
  id: string;
  teamName: string;
  date: string;
  startTime: string;
  endTime: string;
  price: number;
}): PushMessage {
  return {
    title: 'Online booking စောင့်ဆိုင်းနေပါသည်',
    body: `${input.teamName} · ${input.date} ${input.startTime}-${input.endTime} · ${input.price} MMK`,
    data: { type: 'online_booking_pending_review', onlineBookingId: input.id },
  };
}

export function onlineBookingCancelledPush(input: {
  id: string;
  teamName: string;
  date: string;
  startTime: string;
  endTime: string;
}): PushMessage {
  return {
    title: 'Online booking ပယ်ဖျက်ခံရပါပြီ',
    body: `${input.teamName} · ${input.date} ${input.startTime}-${input.endTime}`,
    data: { type: 'online_booking_cancelled', onlineBookingId: input.id },
  };
}
