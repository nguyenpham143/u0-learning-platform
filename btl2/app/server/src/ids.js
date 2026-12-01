// Checks an id taken from the URL before any database work (spec 9.2, 9.6). Only plain digits
// without a leading zero pass, up to the largest SQL Server INT, so "1e3", "1.5" and "2147483648"
// get 400 instead of becoming learner 1000 or breaking the INT parameter in SQL Server.
// Path ids always go through it. A query or body id goes through it only when present; a missing
// one is passed on as NULL so the procedure can report it (spec 9.6).
import { HttpError } from './errors.js';

const INT_MAX = 2147483647;

export function positiveId(value, what) {
  const plain = typeof value === 'string' || typeof value === 'number';
  const id = plain && /^[1-9][0-9]*$/.test(String(value)) ? Number(value) : NaN;
  if (!(id <= INT_MAX)) {
    throw new HttpError(400, 'BAD_REQUEST', `${what} id must be a positive whole number.`);
  }
  return id;
}

// A query or body id: missing (undefined, null or "") becomes NULL for the procedure, anything
// else must pass positiveId. Only strings and numbers count, so [5] or true are refused.
export function optionalId(value, what) {
  return value === undefined || value === null || value === '' ? null : positiveId(value, what);
}
