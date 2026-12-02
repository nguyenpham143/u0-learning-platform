// Tests of toHttpError (plan B12 step 4). Run with: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import sql from 'mssql';
import { constraintName, toHttpError } from '../src/errors.js';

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
