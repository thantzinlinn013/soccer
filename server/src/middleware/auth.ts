import type { NextFunction, Request, Response } from 'express';
import { ApiError } from '../errors';
import { OwnerModel, ownerAccess, type OwnerDocument } from '../models/owner';
import {
  bearerToken,
  verifyToken,
  type AccessTokenPayload,
  type TokenRole,
} from '../security/tokens';

declare global {
  // eslint-disable-next-line @typescript-eslint/no-namespace
  namespace Express {
    interface Request {
      auth?: AccessTokenPayload;
      owner?: OwnerDocument;
    }
  }
}

async function requireRole(
  role: TokenRole,
  request: Request,
  _response: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const token = bearerToken(request.headers.authorization);
    if (!token) {
      throw new ApiError(401, 'UNAUTHORIZED', 'Missing bearer token');
    }
    const payload = await verifyToken(token);
    if (payload.role !== role) {
      throw new ApiError(401, 'UNAUTHORIZED', 'Invalid token role');
    }
    if (role === 'owner') {
      const exists = await OwnerModel.exists({ _id: payload.sub });
      if (!exists) {
        throw new ApiError(401, 'UNAUTHORIZED', 'Account no longer exists');
      }
    }
    request.auth = payload;
    next();
  } catch (error) {
    next(error);
  }
}

/** Owner account token (subject = ownerId). */
export function requireAuth(
  request: Request,
  response: Response,
  next: NextFunction,
): Promise<void> {
  return requireRole('owner', request, response, next);
}

/** Platform admin token (issued by POST /admin/login). */
export function requireAdmin(
  request: Request,
  response: Response,
  next: NextFunction,
): Promise<void> {
  return requireRole('admin', request, response, next);
}

/**
 * Write guard for expired trials/subscriptions and suspended accounts.
 * Read endpoints stay available so the owner can still view existing data.
 */
export async function requireActiveSubscription(
  request: Request,
  _response: Response,
  next: NextFunction,
): Promise<void> {
  try {
    if (!request.auth || request.auth.role !== 'owner') {
      throw new ApiError(401, 'UNAUTHORIZED', 'Owner login required');
    }

    const owner = await OwnerModel.findById(request.auth.sub);
    if (!owner) {
      throw new ApiError(401, 'UNAUTHORIZED', 'Account no longer exists');
    }
    request.owner = owner;

    const access = ownerAccess(owner);
    if (access === 'suspended') {
      throw new ApiError(
        403,
        'ACCOUNT_SUSPENDED',
        'This account is suspended. Please contact support.',
        { access, planExpiresAt: owner.planExpiresAt.toISOString() },
      );
    }
    if (access === 'expired') {
      throw new ApiError(
        403,
        'SUBSCRIPTION_EXPIRED',
        'Your subscription has expired. Renew to add or edit data.',
        { access, planExpiresAt: owner.planExpiresAt.toISOString() },
      );
    }
    next();
  } catch (error) {
    next(error);
  }
}
