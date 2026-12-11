// Tests of the statistics and function routes that need no database (spec 9.2, 9.6, task B32).
// Run with: npm test. Every check here runs before a route asks for a connection, so these pass
// without SQL Server. What the procedure and the functions answer was checked with curl against
// the sample data (README.md and the plan log of 1/12/2026).
import { after, before, test } from 'node:test';
import assert from 'node:assert/strict';
import { createApp } from '../src/app.js';

let server;
let base;

before(async () => {
  server = createApp().listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  base = `http://localhost:${server.address().port}/api`;
});

after(() => server.close());

async function get(path) {
  const response = await fetch(`${base}${path}`);
  return { status: response.status, body: await response.json() };
}

function badRequest(message) {
  return { status: 400, body: { code: 'BAD_REQUEST', message } };
}

const BAD_IDS = ['abc', '0', '-3', '1.5', '1e3', '2147483648'];

for (const id of BAD_IDS) {
  test(`GET /api/learners/${id}/streak is refused with 400 before the database is asked`, async () => {
    assert.deepEqual(await get(`/learners/${id}/streak?asOf=2026-10-30`), badRequest('Learner id must be a positive whole number.'));
  });
  test(`GET /api/enrollments/${id}/completion-check is refused with 400 before the database is asked`, async () => {
    assert.deepEqual(await get(`/enrollments/${id}/completion-check`), badRequest('Enrollment id must be a positive whole number.'));
  });
}

// Dates go to SQL Server as DATE, so only a real calendar day written YYYY-MM-DD passes.
const BAD_DATES = ['2026-02-30', '2026-13-01', '2026-10-32', '30/10/2026', '2026-1-5', '2026-10-30T00:00', 'abc', '0000-01-01'];

for (const value of BAD_DATES) {
  test(`GET /api/learners/10/streak?asOf=${value} is refused with 400`, async () => {
    assert.deepEqual(await get(`/learners/10/streak?asOf=${value}`), badRequest('Query parameter asOf must be a date written YYYY-MM-DD.'));
  });
  for (const name of ['from', 'to']) {
    test(`GET /api/statistics/courses?${name}=${value} is refused with 400`, async () => {
      assert.deepEqual(await get(`/statistics/courses?${name}=${value}`), badRequest(`Query parameter ${name} must be a date written YYYY-MM-DD.`));
    });
  }
}

for (const value of ['abc', '0', '1.5']) {
  test(`GET /api/statistics/courses?categoryId=${value} is refused with 400`, async () => {
    assert.deepEqual(await get(`/statistics/courses?categoryId=${value}`), badRequest('Category id must be a positive whole number.'));
  });
}

// MinEnrollments is an INT: a negative number still reaches the procedure (52012), but text,
// fractions and numbers beyond INT are refused here, where SQL Server would answer 500.
for (const value of ['abc', '1.5', '1e3', '2147483648', '-2147483649', '--1']) {
  test(`GET /api/statistics/courses?minEnrollments=${value} is refused with 400`, async () => {
    assert.deepEqual(await get(`/statistics/courses?minEnrollments=${value}`), badRequest('Query parameter minEnrollments must be a whole number.'));
  });
}

// MinAvgRating is a DECIMAL(2,1): one digit before the point and at most one after. A value that
// fits but lies outside 1.0 to 5.0 still reaches the procedure (52013).
for (const value of ['abc', '10', '4.55', '1e1', '.5', '4.', '+4']) {
  test(`GET /api/statistics/courses?minAvgRating=${value} is refused with 400`, async () => {
    assert.deepEqual(
      await get(`/statistics/courses?minAvgRating=${encodeURIComponent(value)}`),
      badRequest('Query parameter minAvgRating must be a number with one digit before the point and at most one after, for example 4.5.'),
    );
  });
}

for (const name of ['categoryId', 'from', 'to', 'minEnrollments', 'minAvgRating']) {
  test(`GET /api/statistics/courses with ${name} given twice is refused with 400`, async () => {
    assert.deepEqual(await get(`/statistics/courses?${name}=1&${name}=2`), badRequest(`Query parameter ${name} must be given only once.`));
  });
}

test('GET /api/learners/10/streak with asOf given twice is refused with 400', async () => {
  assert.deepEqual(await get('/learners/10/streak?asOf=2026-10-30&asOf=2026-10-29'), badRequest('Query parameter asOf must be given only once.'));
});
