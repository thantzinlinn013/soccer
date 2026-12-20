import type { NextFunction, Request, Response } from 'express';
import { ApiError } from '../errors';
import { bearerToken, verifyToken, type AccessTokenPayload } from '../security/tokens';

declare global {
  // eslint-disable-next-line @typescript-eslint/no-namespace
  namespace Express {
    interface Request {
      auth?: AccessTokenPayload;
    }
  }
}

export async function requireAuth(
  request: Request,
  _response: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const token = bearerToken(request.headers.authorization);
    if (!token) {
      throw new ApiError(401, 'UNAUTHORIZED', 'Missing bearer token');
    }
    request.auth = await verifyToken(token);
    next();
  } catch (error) {
    next(error);
  }
}
