import { mkdir, writeFile } from 'node:fs/promises';
import path from 'node:path';
import mongoose from 'mongoose';
import { EJSON } from 'bson';
import { env } from '../src/config/env';

/**
 * Read-only export of every collection in the configured MongoDB database to
 * canonical Extended JSON files. Safe to run against production at any time.
 *
 * Usage: npm run db:backup [-- --out /path/to/dir]
 */
async function main(): Promise<void> {
  if (!env.MONGODB_URI) throw new Error('MONGODB_URI is missing in server/.env');

  const args = process.argv.slice(2);
  const outArgIndex = args.indexOf('--out');
  const stamp = new Date().toISOString().replace(/[:.]/g, '-');
  const outDir = path.resolve(
    outArgIndex >= 0 && args[outArgIndex + 1]
      ? args[outArgIndex + 1]
      : path.join(__dirname, '..', 'backups', stamp),
  );

  await mkdir(outDir, { recursive: true });
  await mongoose.connect(env.MONGODB_URI, { serverSelectionTimeoutMS: 15000 });

  try {
    const db = mongoose.connection.db;
    if (!db) throw new Error('No database connection');

    const collections = await db.listCollections({}, { nameOnly: true }).toArray();
    const manifest: {
      database: string;
      createdAt: string;
      collections: Record<string, number>;
    } = {
      database: db.databaseName,
      createdAt: new Date().toISOString(),
      collections: {},
    };

    for (const info of collections.sort((a, b) => a.name.localeCompare(b.name))) {
      if (info.name.startsWith('system.')) continue;
      const docs = await db.collection(info.name).find({}).toArray();
      const lines = docs.map((doc) => EJSON.stringify(doc, { relaxed: false }));
      await writeFile(path.join(outDir, `${info.name}.json`), lines.join('\n') + (lines.length ? '\n' : ''), 'utf8');
      manifest.collections[info.name] = docs.length;
      console.log(`  ${info.name}: ${docs.length} document(s)`);
    }

    await writeFile(path.join(outDir, 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n', 'utf8');
    console.log(`Backup written to ${outDir}`);
    console.log(`Database "${manifest.database}", ${collections.length} collection(s), ${manifest.createdAt}`);
  } finally {
    await mongoose.disconnect();
  }
}

main().catch((error: unknown) => {
  console.error('Backup failed:', error instanceof Error ? error.message : error);
  process.exit(1);
});
