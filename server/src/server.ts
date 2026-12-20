import { createApp } from './app';
import { env, jwtSecret } from './config/env';
import { connectDatabase } from './db/connect';

async function main(): Promise<void> {
  // Fail fast in production when the token secret is missing.
  jwtSecret();
  await connectDatabase();

  const app = createApp();
  app.listen(env.PORT, () => {
    console.log(`[api] listening on http://localhost:${env.PORT}`);
  });
}

main().catch((error: unknown) => {
  console.error('[api] failed to start', error);
  process.exit(1);
});
