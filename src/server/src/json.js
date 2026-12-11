// DATETIME2 and DATE values have no time zone in the database. mssql reads them as UTC
// (its default useUTC), so the UTC fields of the Date hold the stored wall clock. Sending them
// as "YYYY-MM-DDTHH:mm:ss" without "Z" keeps that wall clock: the browser reads it as local
// time and shows the hour that is stored, whatever its own time zone (spec 9.2).
export function wallClockDates(key, value) {
  const raw = this[key];
  return raw instanceof Date ? raw.toISOString().slice(0, 19) : value;
}
