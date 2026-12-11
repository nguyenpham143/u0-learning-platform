// Tests of the lookup routes that need no database (spec 9.2). Run with: npm test
// The id check runs before the route asks for a connection, so these pass without SQL Server.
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

// Number() would read 1e3 as learner 1000 and send 2147483648 on to SQL Server, where it breaks
// the INT parameter; positiveId refuses both.
for (const id of ['abc', '0', '-3', '1.5', '1e3', '2147483648']) {
  test(`GET /api/lookups/learners/${id}/enrollments is refused with 400 before the database is asked`, async () => {
    const response = await fetch(`${base}/lookups/learners/${id}/enrollments`);
    assert.equal(response.status, 400);
    assert.deepEqual(await response.json(), { code: 'BAD_REQUEST', message: 'Learner id must be a positive whole number.' });
  });
}
