import cors from 'cors';
import express from 'express';
import helmet from 'helmet';
import path from 'node:path';
import { env } from './config/env';
import { errorHandler } from './middleware/errorHandler';
import { accountRouter } from './routes/account';
import { adminRouter } from './routes/admin';
import { authRouter } from './routes/auth';
import { bookingsRouter } from './routes/bookings';
import { expensesRouter } from './routes/expenses';
import { healthRouter } from './routes/health';
import { onlineBookingsRouter } from './routes/onlineBookings';
import { publicRouter } from './routes/public';
import { pushRouter } from './routes/push';
import { reportsRouter } from './routes/reports';
import { settingsRouter } from './routes/settings';
import { supportRouter } from './routes/support';
import { syncRouter } from './routes/sync';

export function createApp(): express.Express {
  const app = express();

  // Render/Railway terminate TLS in front of the API; keep rate limits per client.
  if (env.NODE_ENV === 'production') app.set('trust proxy', 1);

  app.use(
    helmet({
      contentSecurityPolicy: {
        directives: {
          // In production TLS is terminated by the platform. Locally the app
          // and public page run over plain HTTP, where this directive would
          // upgrade same-origin CSS/JS/fetch requests to HTTPS and break them.
          'upgrade-insecure-requests':
            env.NODE_ENV === 'production' ? [] : null,
        },
      },
    }),
  );
  app.use(cors());
  app.use(express.json({ limit: '2mb' }));

  // Public, login-free schedule page + platform admin panel assets.
  const publicDir = path.join(__dirname, '..', 'public');
  const adminDir = path.join(__dirname, '..', 'admin');
  app.use('/public', express.static(publicDir));
  app.use('/admin-assets', express.static(adminDir));
  app.get('/', (_request, response) => response.redirect('/admin'));
  app.get('/admin', (_request, response) =>
    response.sendFile(path.join(adminDir, 'index.html')),
  );
  app.get('/schedule/:publicId', (_request, response) =>
    response.sendFile(path.join(publicDir, 'index.html')),
  );
  app.get('/schedule', (_request, response) =>
    response.sendFile(path.join(publicDir, 'index.html')),
  );
  app.get('/privacy', (_request, response) =>
    response.sendFile(path.join(publicDir, 'privacy.html')),
  );

  app.use('/api/v1/health', healthRouter);
  app.use('/api/v1/public', publicRouter);
  app.use('/api/v1/auth', authRouter);
  app.use('/api/v1/account', accountRouter);
  app.use('/api/v1/admin', adminRouter);
  app.use('/api/v1/settings', settingsRouter);
  app.use('/api/v1/bookings', bookingsRouter);
  app.use('/api/v1/online-bookings', onlineBookingsRouter);
  app.use('/api/v1/expenses', expensesRouter);
  app.use('/api/v1/reports', reportsRouter);
  app.use('/api/v1/support', supportRouter);
  app.use('/api/v1/push', pushRouter);
  app.use('/api/v1/sync', syncRouter);

  app.use((_request, response) => {
    response.status(404).json({
      error: { code: 'NOT_FOUND', message: 'Route not found' },
    });
  });

  app.use(errorHandler);

  return app;
}
