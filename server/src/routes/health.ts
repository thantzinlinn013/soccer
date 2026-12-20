import { Router } from 'express';
import { databaseStatus } from '../db/connect';

export const healthRouter = Router();

healthRouter.get('/', (_req, res) => {
  res.json({
    ok: true,
    db: databaseStatus(),
    time: new Date().toISOString(),
  });
});
