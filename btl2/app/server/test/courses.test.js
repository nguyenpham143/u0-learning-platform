// Tests of the course routes that need no database (spec 9.2, 9.6). Run with: npm test
// Every check here runs before a route asks for a connection, so these pass without SQL Server.
// What the procedures answer was checked with curl against the sample data (README.md and the
// plan log of 29/11/2026 and 1/12/2026).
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

async function call(method, path, body) {
  const response = await fetch(`${base}${path}`, {
    method,
    headers: body === undefined ? undefined : { 'Content-Type': 'application/json' },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  return { status: response.status, body: await response.json() };
}

function badRequest(message) {
  return { status: 400, body: { code: 'BAD_REQUEST', message } };
}

const COURSE_ID = 'Course id must be a positive whole number.';
const OWNER_ID = 'Owner instructor id must be a positive whole number.';
const ACTOR_ID = 'Actor instructor id must be a positive whole number.';
const CATEGORY_ID = 'Category id must be a positive whole number.';

// A valid body, so that each case below breaks exactly one thing.
const NEW_COURSE = {
  title: 'Docker for Developers', subtitle: null, description: null, level: 'Beginner',
  language: 'English', categoryId: 3, ownerInstructorId: 7,
};
const EDIT_COURSE = {
  title: 'Intro to Project Management', subtitle: null, description: null, level: null,
  language: 'Vietnamese', categoryId: 7, status: 'Draft', actorInstructorId: 9,
};

// Path ids (spec 9.6): checked by positiveId on every route with :id.
for (const id of ['abc', '0', '-3', '1.5', '1e3', '2147483648']) {
  test(`GET /api/courses/${id} is refused with 400 before the database is asked`, async () => {
    assert.deepEqual(await call('GET', `/courses/${id}`), badRequest(COURSE_ID));
  });
  test(`PUT /api/courses/${id} is refused with 400 before the database is asked`, async () => {
    assert.deepEqual(await call('PUT', `/courses/${id}`, EDIT_COURSE), badRequest(COURSE_ID));
  });
  test(`PATCH /api/courses/${id}/status is refused with 400 before the database is asked`, async () => {
    assert.deepEqual(await call('PATCH', `/courses/${id}/status`, { status: 'Live', actorInstructorId: 7 }), badRequest(COURSE_ID));
  });
  test(`DELETE /api/courses/${id} is refused with 400 before the database is asked`, async () => {
    assert.deepEqual(await call('DELETE', `/courses/${id}?actorId=9`), badRequest(COURSE_ID));
  });
}

// Ids in a body (spec 9.6): checked only when present. [5] and true are refused too, because the
// digit test of positiveId alone would read [5] as "5".
for (const value of ['abc', 0, -3, 1.5, '1e3', 2147483648, [5], true, { id: 5 }]) {
  const shown = JSON.stringify(value);
  test(`POST /api/courses with ownerInstructorId ${shown} is refused with 400`, async () => {
    assert.deepEqual(await call('POST', '/courses', { ...NEW_COURSE, ownerInstructorId: value }), badRequest(OWNER_ID));
  });
  test(`PUT /api/courses/8 with actorInstructorId ${shown} is refused with 400`, async () => {
    assert.deepEqual(await call('PUT', '/courses/8', { ...EDIT_COURSE, actorInstructorId: value }), badRequest(ACTOR_ID));
  });
  test(`PATCH /api/courses/8/status with actorInstructorId ${shown} is refused with 400`, async () => {
    assert.deepEqual(await call('PATCH', '/courses/8/status', { status: 'Draft', actorInstructorId: value }), badRequest(ACTOR_ID));
  });
}

test('POST /api/courses with categoryId "x" is refused with 400', async () => {
  assert.deepEqual(await call('POST', '/courses', { ...NEW_COURSE, categoryId: 'x' }), badRequest(CATEGORY_ID));
});

test('PUT /api/courses/8 with categoryId 0 is refused with 400', async () => {
  assert.deepEqual(await call('PUT', '/courses/8', { ...EDIT_COURSE, categoryId: 0 }), badRequest(CATEGORY_ID));
});

// Ids in a query string (spec 9.6).
for (const value of ['abc', '0', '1.5', '2147483648']) {
  test(`DELETE /api/courses/8?actorId=${value} is refused with 400`, async () => {
    assert.deepEqual(await call('DELETE', `/courses/8?actorId=${value}`), badRequest(ACTOR_ID));
  });
  test(`GET /api/courses?categoryId=${value} is refused with 400`, async () => {
    assert.deepEqual(await call('GET', `/courses?categoryId=${value}`), badRequest(CATEGORY_ID));
  });
}

// A repeated query key arrives as an array, which no procedure parameter can take.
for (const name of ['keyword', 'categoryId', 'level', 'status', 'sortBy', 'sortDir']) {
  test(`GET /api/courses with ${name} given twice is refused with 400`, async () => {
    assert.deepEqual(await call('GET', `/courses?${name}=1&${name}=2`), badRequest(`Query parameter ${name} must be given only once.`));
  });
}

test('DELETE /api/courses/8 with actorId given twice is refused with 400', async () => {
  assert.deepEqual(await call('DELETE', '/courses/8?actorId=9&actorId=9'), badRequest('Query parameter actorId must be given only once.'));
});

// The body must be one JSON object.
for (const [method, path] of [['POST', '/courses'], ['PUT', '/courses/8'], ['PATCH', '/courses/8/status']]) {
  test(`${method} /api${path} with a JSON array body is refused with 400`, async () => {
    assert.deepEqual(await call(method, path, [NEW_COURSE]), badRequest('The request body must be a JSON object.'));
  });
}

// Text fields take a string or null; anything else would reach the NVARCHAR parameters as
// something the driver has to guess at.
for (const name of ['title', 'subtitle', 'description', 'level', 'language']) {
  test(`POST /api/courses with ${name} 123 is refused with 400`, async () => {
    assert.deepEqual(await call('POST', '/courses', { ...NEW_COURSE, [name]: 123 }), badRequest(`Field ${name} must be text.`));
  });
}

for (const name of ['title', 'status']) {
  test(`PUT /api/courses/8 with ${name} ["x"] is refused with 400`, async () => {
    assert.deepEqual(await call('PUT', '/courses/8', { ...EDIT_COURSE, [name]: ['x'] }), badRequest(`Field ${name} must be text.`));
  });
}

test('PATCH /api/courses/8/status with status true is refused with 400', async () => {
  assert.deepEqual(await call('PATCH', '/courses/8/status', { status: true, actorInstructorId: 9 }), badRequest('Field status must be text.'));
});

// Added 2 Dec 2026 after the project review: two errors raised before any route runs.
test('a JSON body over 100 kB gets 413 with a readable message', async () => {
  const result = await call('POST', '/courses', { ...NEW_COURSE, description: 'x'.repeat(120 * 1024) });
  assert.deepEqual(result, { status: 413, body: { code: 'PAYLOAD_TOO_LARGE', message: 'The request body is larger than the server accepts (100 kB).' } });
});

test('a course id with a broken percent escape gets 400, not 500', async () => {
  const result = await call('GET', '/courses/%E0');
  assert.deepEqual(result, badRequest('The address of the request is not valid.'));
});
