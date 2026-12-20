import mongoose from 'mongoose';
import { env } from '../src/config/env';

async function main(): Promise<void> {
  if (!env.MONGODB_URI) throw new Error('MONGODB_URI is missing in server/.env');
  await mongoose.connect(env.MONGODB_URI, { serverSelectionTimeoutMS: 10000 });
  const ping = await mongoose.connection.db?.admin().ping();
  console.log(`Connected to database "${mongoose.connection.name}"`, ping);
  await mongoose.disconnect();
}

main().catch((error: unknown) => {
  console.error('Database connection failed:', error instanceof Error ? error.message : error);
  process.exit(1);
});
