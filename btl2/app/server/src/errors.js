// Turns any error into an HTTP status and a JSON body { code, message } (spec 9.6).
// code is the SQL Server error number when SQL Server raised the error, otherwise a short word.

// Errors the routes raise themselves, for example a path parameter that is not a number.
export class HttpError extends Error {
  constructor(status, code, message) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

// Sentences for constraint names of btl2/sql/01-tables.sql that a user of the app can run into.
// A name missing here still gets a readable sentence that quotes the name.
export const CONSTRAINT_MESSAGES = {
  UQ_USER_ACCOUNT_Email: 'This email address is already registered.',
  CK_INSTRUCTOR_APPLICATION_R01_NotSelfDecided: 'An administrator cannot decide their own instructor application (rule 1).',
  UX_INSTRUCTOR_APPLICATION_R02_OnePending: 'This account already has a pending instructor application (rule 2).',
  UX_TEACHES_R03_OneOwner: 'A course can have only one owner (rule 3).',
  UX_TAGGED_WITH_R04_OnePrimary: 'A course can have only one primary topic (rule 4).',
  CK_ANSWER_OPTION_R08_MaxFive: 'A question can have at most five answer options (rule 8).',
  UQ_ENROLLMENT_R10_LearnerCourse: 'This learner is already enrolled in this course (rule 10).',
  CK_COURSE_REVIEW_R12_Rating: 'A rating must be one of 1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5 or 5.0 (rule 12).',
  UX_QUESTION_REPLY_R14_OneTop: 'A question can have only one top answer (rule 14).',
  UQ_LESSON_R15_Order: 'Another lesson in this module already uses this display order (rule 15).',
  UQ_QUIZ_R15_Order: 'Another quiz in this module already uses this display order (rule 15).',
  CK_INSTRUCTOR_APPLICATION_R17_Decision: 'A decided application needs a decider and a decision time after it was submitted (rule 17).',
  CK_PUBLICATION_REVIEW_R18_Processed: 'A processed review needs a decision, a reviewer and a review time after it was submitted (rule 18).',
  CK_QUIZ_R19_PracticeTestFields: 'A practice test needs a passing score from 0 to 100 and a time limit; a plain quiz has neither (rule 19).',
  FK_SELECTS_QUIZ_ATTEMPT_R23: 'The selected answer option does not belong to the quiz of this attempt (rule 23).',
  CK_COURSE_TitleNotBlank: 'The course title cannot be blank.',
  CK_COURSE_Level: 'Level must be Beginner, Intermediate, Expert or All Levels.',
  CK_COURSE_Status: 'Status must be Draft, In Review, Needs Fixes, Live or Unpublished.',
  CK_COURSE_PublishedAt: 'A course cannot be published before it was created.',
  FK_COURSE_CATEGORY: 'The selected category does not exist, or it still has courses.',
  FK_TEACHES_INSTRUCTOR: 'The selected user is not an instructor.',
  FK_ENROLLMENT_LEARNER: 'The selected user is not a learner.',
};

const CONSTRAINT_NUMBERS = new Set([547, 2601, 2627]);

// Driver codes that mean the database cannot be reached, as opposed to a failed statement.
const CONNECTION_CODES = new Set(['ESOCKET', 'ELOGIN', 'EINSTLOOKUP', 'ECONNCLOSED', 'ENOCONN', 'ENOTOPEN', 'ECONNREFUSED']);

// SQL Server quotes the name with double quotes for CHECK and FOREIGN KEY (547) and with single
// quotes for UNIQUE constraints (2627) and unique indexes (2601).
export function constraintName(message) {
  const match = /(?:constraint|index) ["']([^"']+)["']/i.exec(message ?? '');
  return match ? match[1] : null;
}

function isConnectionError(err) {
  return err?.name === 'ConnectionError' || CONNECTION_CODES.has(err?.code);
}

export function toHttpError(err) {
  if (err instanceof HttpError) {
    return { status: err.status, body: { code: err.code, message: err.message } };
  }
  // A request body that is not valid JSON, reported by express.json().
  if (err?.type === 'entity.parse.failed') {
    return { status: 400, body: { code: 'BAD_REQUEST', message: 'The request body is not valid JSON.' } };
  }
  // A body over the default limit of express.json().
  if (err?.type === 'entity.too.large') {
    return { status: 413, body: { code: 'PAYLOAD_TOO_LARGE', message: 'The request body is larger than the server accepts (100 kB).' } };
  }
  // A body that express.json() cannot decode: a charset other than UTF-8, or a Content-Encoding it
  // does not take. Both carry 415 and concern the body, not the address (review 3 Dec 2026, L5).
  if (err?.type === 'charset.unsupported' || err?.type === 'encoding.unsupported') {
    return {
      status: 415,
      body: { code: 'BAD_REQUEST', message: 'The request body must be JSON in UTF-8, without a content encoding the server does not accept.' },
    };
  }
  // Any other 4xx that Express raises before a route runs, for example a path parameter with a
  // broken percent escape, which the router tags with status 400.
  if (Number.isInteger(err?.status) && err.status >= 400 && err.status < 500) {
    return { status: err.status, body: { code: 'BAD_REQUEST', message: 'The address of the request is not valid.' } };
  }
  if (isConnectionError(err)) {
    return {
      status: 503,
      body: { code: 'DB_UNAVAILABLE', message: 'Cannot connect to the database. Check that SQL Server is running.' },
    };
  }
  const number = Number(err?.number);
  // THROW of the group: triggers 50001 to 50099, procedures 51001 to 52099. The text is meant
  // for the user, so it goes through word for word.
  if (number >= 50001 && number <= 52099) {
    return { status: 400, body: { code: number, message: err.message } };
  }
  if (CONSTRAINT_NUMBERS.has(number)) {
    const name = constraintName(err.message);
    const message = CONSTRAINT_MESSAGES[name]
      ?? (name ? `This change violates rule ${name}.` : 'This change violates a rule of the database.');
    return { status: 409, body: { code: number, message } };
  }
  return { status: 500, body: { code: 'INTERNAL', message: 'Unexpected database error.' } };
}
