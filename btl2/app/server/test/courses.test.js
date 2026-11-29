// Tests of the course routes that need no database (spec 9.2). Run with: npm test
// The id check runs before the route asks for a connection, so these pass without SQL Server.
// The rows themselves were checked with curl against the sample data (plan, log of 29/11/2026).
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

for (const id of ['abc', '0', '-3', '1.5', '2147483648']) {
  test(`GET /api/courses/${id} is refused with 400 before the database is asked`, async () => {
    const response = await fetch(`${base}/courses/${id}`);
    assert.equal(response.status, 400);
    assert.deepEqual(await response.json(), { code: 'BAD_REQUEST', message: 'Course id must be a positive whole number.' });
  });
}
