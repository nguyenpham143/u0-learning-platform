// Tests of the JSON date format (spec 9.2). Run with: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { wallClockDates } from '../src/json.js';

test('a stored date time keeps its wall clock and loses the time zone mark', () => {
  // mssql returns DATETIME2 '2026-10-05 10:00:00' as this Date.
  const row = { EnrolledAt: new Date(Date.UTC(2026, 9, 5, 10, 0, 0)), CompletedAt: null, Title: 'Course' };
  assert.equal(JSON.stringify(row, wallClockDates), '{"EnrolledAt":"2026-10-05T10:00:00","CompletedAt":null,"Title":"Course"}');
});

test('dates inside arrays of rows are converted too', () => {
  const rows = [{ DateOfBirth: new Date(Date.UTC(2003, 1, 19)) }];
  assert.equal(JSON.stringify(rows, wallClockDates), '[{"DateOfBirth":"2003-02-19T00:00:00"}]');
});
