import { z, ZodError } from 'zod';
import { ApiError } from '../errors';

export function validationError(error: ZodError): ApiError {
  return new ApiError(
    400,
    'VALIDATION_ERROR',
    'Invalid request',
    error.issues.map((issue) => ({
      field: issue.path.length > 0 ? issue.path.join('.') : '(body)',
      message: issue.message,
    })),
  );
}

/** Parses `data` and throws a 400 ApiError with field details on failure. */
export function parse<S extends z.ZodTypeAny>(schema: S, data: unknown): z.output<S> {
  const result = schema.safeParse(data);
  if (!result.success) throw validationError(result.error);
  return result.data;
}
