import { readFile } from 'node:fs/promises';
import path from 'node:path';
import mongoose from 'mongoose';
import { EJSON } from 'bson';
import { env } from '../src/config/env';

/**
 * Restore a backup created by `npm run db:backup`.
 *
 * Safety: refuses to run without `--yes`, and by default refuses to restore a
 * collection that already has documents (pass `--drop` to replace existing data).
 *
 * Usage: npm run db:restore -- /path/to/backup-dir --yes [--drop]
 */
async function main(): Promise<void> {
  if (!env.MONGODB_URI) throw new Error('MONGODB_URI is missing in server/.env');

  const args = process.argv.slice(2);
  const dirArg = args.find((a) => !a.startsWith('--'));
  const confirmed = args.includes('--yes');
  const drop = args.includes('--drop');
  if (!dirArg) throw new Error('Backup directory is required');
  if (!confirmed) throw new Error('Refusing to restore without --yes');

  const dir = path.resolve(dirArg);
  const manifestRaw = await readFile(path.join(dir, 'manifest.json'), 'utf8');
  const manifest = JSON.parse(manifestRaw) as { database: string; collections: Record<string, number> };

  await mongoose.connect(env.MONGODB_URI, { serverSelectionTimeoutMS: 15000 });
  try {
    const db = mongoose.connection.db;
    if (!db) throw new Error('No database connection');

    for (const name of Object.keys(manifest.collections).sort()) {
      const raw = await readFile(path.join(dir, `${name}.json`), 'utf8');
      const lines = raw.split('\n').filter((line) => line.trim().length > 0);
      const docs = lines.map((line) => EJSON.parse(line, { relaxed: false }) as Record<string, unknown>);
      const collection = db.collection(name);
      const existing = await collection.countDocuments();
      if (existing > 0 && !drop) {
        throw new Error(
          `Collection "${name}" already has ${existing} document(s); pass --drop to replace (nothing changed)`,
        );
      }
      if (existing > 0) await collection.deleteMany({});
      if (docs.length > 0) await collection.insertMany(docs);
      console.log(`  ${name}: restored ${docs.length} document(s)`);
    }
    console.log(`Restore complete into database "${db.databaseName}"`);
  } finally {
    await mongoose.disconnect();
  }
}

main().catch((error: unknown) => {
  console.error('Restore failed:', error instanceof Error ? error.message : error);
  process.exit(1);
});
