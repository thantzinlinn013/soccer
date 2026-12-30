import { Router } from 'express';
import { databaseStatus } from '../db/connect';
import { imageStorageMode } from '../services/imageStorage';

export const healthRouter = Router();

healthRouter.get('/', (_req, res) => {
  res.json({
    ok: true,
    db: databaseStatus(),
    imageStorage: imageStorageMode(),
    time: new Date().toISOString(),
  });
});
