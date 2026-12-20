import mongoose from 'mongoose';
import { env } from '../config/env';

export async function connectDatabase(): Promise<void> {
  if (!env.MONGODB_URI) {
    if (env.NODE_ENV === 'production') {
      throw new Error('MONGODB_URI is required in production');
    }
    console.warn('[db] MONGODB_URI မရှိပါ — database မချိတ်ဘဲ ဆက်လုပ်မည်');
    return;
  }

  await mongoose.connect(env.MONGODB_URI);
  console.log('[db] MongoDB connected');
}

export function databaseStatus(): string {
  switch (mongoose.connection.readyState) {
    case 0:
      return 'disconnected';
    case 1:
      return 'connected';
    case 2:
      return 'connecting';
    case 3:
      return 'disconnecting';
    default:
      return 'unknown';
  }
}
