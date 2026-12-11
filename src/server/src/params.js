// Checks of query string values shared by the routes of B25 and B32 (spec 9.6). They refuse only
// what SQL Server could not take as a parameter (it would answer 500); a value that fits the type
// but breaks a business rule goes on, so the procedure or function can report it.
import { HttpError } from './errors.js';

function badRequest(message) {
  return new HttpError(400, 'BAD_REQUEST', message);
}

// A value of the query string. A key given twice arrives as an array, which no parameter can take.
// An empty value means the filter is off, so it becomes NULL.
export function queryValue(req, name) {
  const value = req.query[name];
  if (Array.isArray(value)) throw badRequest(`Query parameter ${name} must be given only once.`);
  return value === undefined || value === '' ? null : value;
}

// A DATE as the string YYYY-MM-DD of a real calendar day (spec 9.1). The string goes to SQL Server
// as it is, so the day never passes through a time zone on the way.
export function queryDate(req, name) {
  const value = queryValue(req, name);
  if (value === null) return null;
  // Month 13 makes an invalid Date and 30 February rolls over to March; both fail the round trip.
  const day = new Date(`${value}T00:00:00Z`);
  const real = /^\d{4}-\d{2}-\d{2}$/.test(value) && value >= '0001-01-01'
    && !Number.isNaN(day.getTime()) && day.toISOString().slice(0, 10) === value;
  if (!real) throw badRequest(`Query parameter ${name} must be a date written YYYY-MM-DD.`);
  return value;
}

const INT_MIN = -2147483648;
const INT_MAX = 2147483647;

// An INT that may be negative, so a business limit such as MinEnrollments >= 0 stays with the procedure.
export function queryInt(req, name) {
  const value = queryValue(req, name);
  if (value === null) return null;
  const number = /^-?\d+$/.test(value) ? Number(value) : NaN;
  if (!(number >= INT_MIN && number <= INT_MAX)) throw badRequest(`Query parameter ${name} must be a whole number.`);
  return number;
}

// A DECIMAL(2,1): one digit before the point and at most one after, sign allowed.
export function queryDecimal21(req, name) {
  const value = queryValue(req, name);
  if (value === null) return null;
  if (!/^-?\d(\.\d)?$/.test(value)) {
    throw badRequest(`Query parameter ${name} must be a number with one digit before the point and at most one after, for example 4.5.`);
  }
  return Number(value);
}
