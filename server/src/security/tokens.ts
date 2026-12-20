import { randomUUID } from 'node:crypto';
import jwt, { type JwtPayload } from 'jsonwebtoken';
import { env, jwtSecret } from '../config/env';
import { ApiError } from '../errors';
import { RevokedToken } from '../models/revokedToken';

export const OWNER_SUBJECT = 'owner';

export interface AccessTokenPayload extends JwtPayload {
  sub: string;
  jti: string;
  exp: number;
}

export interface IssuedToken {
  token: string;
  expiresAt: string;
}

export function issueToken(): IssuedToken {
  const token = jwt.sign({}, jwtSecret(), {
    subject: OWNER_SUBJECT,
    jwtid: randomUUID(),
    expiresIn: env.TOKEN_TTL_DAYS * 24 * 60 * 60,
  });

  const decoded = jwt.decode(token) as JwtPayload | null;
  if (!decoded?.exp) throw new Error('Issued token is missing an expiry');

  return {
    token,
    expiresAt: new Date(decoded.exp * 1000).toISOString(),
  };
}

export async function verifyToken(token: string): Promise<AccessTokenPayload> {
  let payload: JwtPayload | string;
  try {
    payload = jwt.verify(token, jwtSecret());
  } catch {
    throw new ApiError(401, 'UNAUTHORIZED', 'Invalid or expired token');
  }

  if (
    typeof payload === 'string' ||
    payload.sub !== OWNER_SUBJECT ||
    typeof payload.jti !== 'string' ||
    typeof payload.exp !== 'number'
  ) {
    throw new ApiError(401, 'UNAUTHORIZED', 'Invalid token payload');
  }

  const revoked = await RevokedToken.exists({ jti: payload.jti });
  if (revoked) {
    throw new ApiError(401, 'TOKEN_REVOKED', 'Token has been revoked');
  }

  return payload as AccessTokenPayload;
}

export async function revokeToken(payload: AccessTokenPayload): Promise<void> {
  await RevokedToken.updateOne(
    { jti: payload.jti },
    {
      $setOnInsert: {
        jti: payload.jti,
        expiresAt: new Date(payload.exp * 1000),
      },
    },
    { upsert: true },
  );
}

export function bearerToken(header: string | undefined): string | null {
  if (!header?.startsWith('Bearer ')) return null;
  const token = header.slice('Bearer '.length).trim();
  return token.length > 0 ? token : null;
}
