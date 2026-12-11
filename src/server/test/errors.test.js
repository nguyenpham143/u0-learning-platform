// Tests of toHttpError (plan B12 step 4). Run with: npm test
import { after, before, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import sql from 'mssql';
import { createApp } from '../src/app.js';
import { constraintName, toHttpError } from '../src/errors.js';

const UNSUPPORTED_BODY = 'The request body must be JSON in UTF-8, without a content encoding the server does not accept.';

// Builds the RequestError that mssql raises for a failed statement, with its SQL Server number.
function requestError(number, message) {
  return new sql.RequestError(Object.assign(new Error(message), { info: { number } }));
}

test('a THROW of the group (51002) becomes 400 and keeps the message word for word', () => {
  const message = 'Title must have between 5 and 120 characters.';
  const { status, body } = toHttpError(requestError(51002, message));
  assert.equal(status, 400);
  assert.deepEqual(body, { code: 51002, message });
});

test('2627 on UQ_ENROLLMENT_R10_LearnerCourse becomes 409 with the sentence of the table', () => {
  const err = requestError(2627, "Violation of UNIQUE KEY constraint 'UQ_ENROLLMENT_R10_LearnerCourse'. Cannot insert duplicate key in object 'dbo.ENROLLMENT'. The duplicate key value is (10, 1).");
  const { status, body } = toHttpError(err);
  assert.equal(status, 409);
  assert.deepEqual(body, { code: 2627, message: 'This learner is already enrolled in this course (rule 10).' });
});

test('a connection failure becomes 503', () => {
  const err = new sql.ConnectionError('Failed to connect to localhost:1433 - Could not connect (sequence)', 'ESOCKET');
  const { status, body } = toHttpError(err);
  assert.equal(status, 503);
  assert.equal(body.message, 'Cannot connect to the database. Check that SQL Server is running.');
});

test('an unknown error becomes 500 and hides its details', () => {
  const { status, body } = toHttpError(requestError(208, "Invalid object name 'dbo.SECRET_TABLE'."));
  assert.equal(status, 500);
  assert.deepEqual(body, { code: 'INTERNAL', message: 'Unexpected database error.' });
  assert.ok(!JSON.stringify(body).includes('SECRET_TABLE'));
});

test('a constraint missing from the table still gets a sentence that names it', () => {
  const err = requestError(547, 'The UPDATE statement conflicted with the CHECK constraint "CK_LESSON_Duration". The conflict occurred in database "U0Learning", table "dbo.LESSON", column \'DurationMinutes\'.');
  const { status, body } = toHttpError(err);
  assert.equal(status, 409);
  assert.equal(body.message, 'This change violates rule CK_LESSON_Duration.');
});

test('constraint names are read from all three message shapes', () => {
  assert.equal(constraintName('conflicted with the CHECK constraint "CK_COURSE_Level". The conflict'), 'CK_COURSE_Level');
  assert.equal(constraintName("Violation of UNIQUE KEY constraint 'UQ_MODULE_Order'."), 'UQ_MODULE_Order');
  assert.equal(constraintName("Cannot insert duplicate key row in object 'dbo.TEACHES' with unique index 'UX_TEACHES_R03_OneOwner'."), 'UX_TEACHES_R03_OneOwner');
});

// Added 2 Dec 2026 after the project review: errors that Express or body-parser raise before a
// route runs carry their own 4xx status, which must reach the client instead of a 500.
test('a request body over the JSON limit becomes 413, not 500', () => {
  const err = Object.assign(new Error('request entity too large'), {
    type: 'entity.too.large', status: 413, statusCode: 413, expose: true,
  });
  const { status, body } = toHttpError(err);
  assert.equal(status, 413);
  assert.deepEqual(body, { code: 'PAYLOAD_TOO_LARGE', message: 'The request body is larger than the server accepts (100 kB).' });
});

test('a path that cannot be decoded (URIError tagged 400 by the router) becomes 400, not 500', () => {
  const err = Object.assign(new URIError("Failed to decode param '%E0'"), { status: 400, statusCode: 400 });
  const { status, body } = toHttpError(err);
  assert.equal(status, 400);
  assert.deepEqual(body, { code: 'BAD_REQUEST', message: 'The address of the request is not valid.' });
});

// Added 3 Dec 2026 after the project review of that day (findings L5 and L6): the error shapes that
// had no direct case yet, each checked on toHttpError and, where Express raises it, through the app.
test('a THROW of a trigger (50014) and of a procedure of 2.3 (52011) become 400 with the message word for word', () => {
  for (const [number, message] of [
    [50014, 'R14: Only an instructor of course 1 may mark reply 2 of question 4 as the top answer, but user 10 does not teach it.'],
    [52011, 'FromDate 2026-10-20 is after ToDate 2026-10-10.'],
  ]) {
    assert.deepEqual(toHttpError(requestError(number, message)), { status: 400, body: { code: number, message } });
  }
});

test('numbers just outside 50001 to 52099 are not passed through as messages of the group', () => {
  for (const number of [50000, 52100]) {
    assert.deepEqual(toHttpError(requestError(number, 'not ours')), { status: 500, body: { code: 'INTERNAL', message: 'Unexpected database error.' } });
  }
});

test('2601 on the unique index UX_TEACHES_R03_OneOwner becomes 409 with the sentence of the table', () => {
  const err = requestError(2601, "Cannot insert duplicate key row in object 'dbo.TEACHES' with unique index 'UX_TEACHES_R03_OneOwner'. The duplicate key value is (8).");
  assert.deepEqual(toHttpError(err), { status: 409, body: { code: 2601, message: 'A course can have only one owner (rule 3).' } });
});

test('a body that is not valid JSON (entity.parse.failed) becomes 400', () => {
  const err = Object.assign(new SyntaxError('Unexpected token'), { type: 'entity.parse.failed', status: 400, statusCode: 400 });
  assert.deepEqual(toHttpError(err), { status: 400, body: { code: 'BAD_REQUEST', message: 'The request body is not valid JSON.' } });
});

test('a body in a charset or encoding express.json does not take becomes 415 with a sentence about the body', () => {
  for (const type of ['charset.unsupported', 'encoding.unsupported']) {
    const err = Object.assign(new Error('unsupported'), { type, status: 415, statusCode: 415 });
    assert.deepEqual(toHttpError(err), { status: 415, body: { code: 'BAD_REQUEST', message: UNSUPPORTED_BODY } });
  }
});

describe('through the app, before any route asks for a connection', () => {
  let server;
  let base;
  before(async () => {
    server = createApp().listen(0);
    await new Promise((resolve) => server.once('listening', resolve));
    base = `http://localhost:${server.address().port}/api`;
  });
  after(() => server.close());

  const send = async (path, init) => {
    const response = await fetch(`${base}${path}`, init);
    return { status: response.status, body: await response.json() };
  };

  test('an unknown /api route answers 404 NOT_FOUND naming the method and path', async () => {
    assert.deepEqual(await send('/no-such-route?x=1'), {
      status: 404, body: { code: 'NOT_FOUND', message: 'No API route for GET /api/no-such-route?x=1.' },
    });
  });

  test('a POST body that is not valid JSON answers 400', async () => {
    assert.deepEqual(await send('/courses', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{"title": ' }), {
      status: 400, body: { code: 'BAD_REQUEST', message: 'The request body is not valid JSON.' },
    });
  });

  test('a JSON body declared as latin1 answers 415 with the sentence about the body', async () => {
    assert.deepEqual(await send('/courses', { method: 'POST', headers: { 'Content-Type': 'application/json; charset=latin1' }, body: '{}' }), {
      status: 415, body: { code: 'BAD_REQUEST', message: UNSUPPORTED_BODY },
    });
  });
});
