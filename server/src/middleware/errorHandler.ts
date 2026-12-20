import type { NextFunction, Request, Response } from 'express';
import { ZodError } from 'zod';
import { ApiError } from '../errors';
import { validationError } from '../utils/validation';

interface MongoLikeError {
  code?: number;
  name?: string;
  keyPattern?: Record<string, unknown>;
}

function isDuplicateKey(error: unknown): error is MongoLikeError {
  return typeof error === 'object' && error !== null && (error as MongoLikeError).code === 11000;
}

export function errorHandler(
  error: unknown,
  _request: Request,
  response: Response,
  _next: NextFunction,
): void {
  if (error instanceof ApiError) {
    response.status(error.status).json({
      error: {
        code: error.code,
        message: error.message,
        ...(error.details === undefined ? {} : { details: error.details }),
      },
    });
    return;
  }

  if (error instanceof ZodError) {
    const mapped = validationError(error);
    response.status(mapped.status).json({
      error: {
        code: mapped.code,
        message: mapped.message,
        details: mapped.details,
      },
    });
    return;
  }

  if (isDuplicateKey(error)) {
    const slotConflict = Object.prototype.hasOwnProperty.call(error.keyPattern ?? {}, 'startTime');
    response.status(409).json({
      error: {
        code: slotConflict ? 'SLOT_TAKEN' : 'CONFLICT',
        message: slotConflict ? 'This time slot is already booked' : 'Record already exists',
      },
    });
    return;
  }

  if (
    typeof error === 'object' &&
    error !== null &&
    (error as MongoLikeError).name === 'ValidationError'
  ) {
    response.status(400).json({
      error: {
        code: 'VALIDATION_ERROR',
        message: (error as Error).message,
      },
    });
    return;
  }

  console.error('[error]', error);
  response.status(500).json({
    error: {
      code: 'INTERNAL_ERROR',
      message: 'Internal server error',
    },
  });
}
