// Course routes of spec 9.2 (task B25). GET /:id is a plain SELECT, written early on 29/11/2026
// for the edit dialog of screen 3.1. The other routes call the procedures of section 2.1 (insert,
// update, delete) and 2.3 (search). The procedures decide every business rule; the routes only
// check the shape of the request, before any database work, so a bad request costs no connection
// (spec 9.6).
import { Router } from 'express';
import { getPool, sql } from '../db.js';
import { HttpError } from '../errors.js';
import { optionalId, positiveId } from '../ids.js';
import { queryValue } from '../params.js';
import { FULL_NAME } from './lookups.js';

export const courses = Router();

function badRequest(message) {
  return new HttpError(400, 'BAD_REQUEST', message);
}

// The JSON body as one object. A request without a body counts as an empty object, so the missing
// fields reach the procedure as NULL and the procedure reports them (51001, 51012, 51034).
function bodyOf(req) {
  const body = req.body ?? {};
  if (typeof body !== 'object' || Array.isArray(body)) {
    throw badRequest('The request body must be a JSON object.');
  }
  return body;
}

// A text field of the body: a string, or NULL when missing. Blank strings go down as they are,
// because the procedure decides what a blank title or subtitle means (spec 8.1.1).
function text(body, name) {
  const value = body[name];
  if (value === undefined || value === null) return null;
  if (typeof value !== 'string') throw badRequest(`Field ${name} must be text.`);
  return value;
}

// The content fields that usp_Course_Insert and usp_Course_Update share.
function courseFields(body) {
  return {
    title: text(body, 'title'),
    subtitle: text(body, 'subtitle'),
    description: text(body, 'description'),
    level: text(body, 'level'),
    language: text(body, 'language'),
    categoryId: optionalId(body.categoryId, 'Category'),
  };
}

function withFields(request, fields) {
  return request
    .input('Title', sql.NVarChar, fields.title)
    .input('Subtitle', sql.NVarChar, fields.subtitle)
    .input('Description', sql.NVarChar(sql.MAX), fields.description)
    .input('Level', sql.NVarChar, fields.level)
    .input('Language', sql.NVarChar, fields.language)
    .input('CategoryID', sql.Int, fields.categoryId);
}

// One COURSE row with its owner. LEFT JOIN keeps a course that has no owner row, although the
// sample data gives every course one.
async function readCourse(pool, id) {
  const result = await pool.request()
    .input('CourseID', sql.Int, id)
    .query(`
      SELECT c.CourseID, c.Title, c.Subtitle, c.Description, c.Level, c.Language, c.Status,
             c.CreatedAt, c.PublishedAt, c.CategoryID,
             t.InstructorID AS OwnerInstructorID, ${FULL_NAME} AS OwnerFullName
      FROM dbo.COURSE AS c
      LEFT JOIN dbo.TEACHES AS t ON t.CourseID = c.CourseID AND t.IsOwner = 1
      LEFT JOIN dbo.USER_ACCOUNT AS u ON u.UserID = t.InstructorID
      WHERE c.CourseID = @CourseID;`);
  return result.recordset[0];
}

// Course list of screen 3.2. ORDER BY lives in the procedure, so sortBy and sortDir go down as
// they are and the procedure refuses a wrong value (52001, 52002).
courses.get('/', async (req, res) => {
  const keyword = queryValue(req, 'keyword');
  const categoryId = optionalId(queryValue(req, 'categoryId'), 'Category');
  const level = queryValue(req, 'level');
  const status = queryValue(req, 'status');
  const sortBy = queryValue(req, 'sortBy');
  const sortDir = queryValue(req, 'sortDir');
  const pool = await getPool();
  const result = await pool.request()
    .input('Keyword', sql.NVarChar, keyword)
    .input('CategoryID', sql.Int, categoryId)
    .input('Level', sql.NVarChar, level)
    .input('Status', sql.NVarChar, status)
    .input('SortBy', sql.NVarChar, sortBy)
    .input('SortDir', sql.NVarChar, sortDir)
    .execute('dbo.usp_Course_Search');
  res.json(result.recordset);
});

// The edit dialog of screen 3.1 opens with this row.
courses.get('/:id', async (req, res) => {
  const id = positiveId(req.params.id, 'Course');
  const pool = await getPool();
  const row = await readCourse(pool, id);
  if (!row) throw new HttpError(404, 'NOT_FOUND', `Course ${id} does not exist.`);
  res.json(row);
});

// New course from screen 3.1. Answers 201 with the stored row, so the caller sees the trimmed
// title and the Draft status that the procedure set.
courses.post('/', async (req, res) => {
  const body = bodyOf(req);
  const fields = courseFields(body);
  const ownerId = optionalId(body.ownerInstructorId, 'Owner instructor');
  const pool = await getPool();
  const result = await withFields(pool.request(), fields)
    .input('OwnerInstructorID', sql.Int, ownerId)
    .output('NewCourseID', sql.Int)
    .execute('dbo.usp_Course_Insert');
  res.status(201).json(await readCourse(pool, result.output.NewCourseID));
});

// Edit from screen 3.1. A course that does not exist gets 51020 from the procedure.
courses.put('/:id', async (req, res) => {
  const id = positiveId(req.params.id, 'Course');
  const body = bodyOf(req);
  const fields = courseFields(body);
  const status = text(body, 'status');
  const actorId = optionalId(body.actorInstructorId, 'Actor instructor');
  const pool = await getPool();
  await withFields(pool.request(), fields)
    .input('CourseID', sql.Int, id)
    .input('ActorInstructorID', sql.Int, actorId)
    .input('Status', sql.NVarChar, status)
    .execute('dbo.usp_Course_Update');
  res.json(await readCourse(pool, id));
});

// Quick status change of screen 3.2 (spec 9.4). usp_Course_Update overwrites every column and the
// list rows carry no Description, so the server reads the stored row and sends it back with only
// Status replaced. For a course that does not exist the columns go down empty and the procedure
// answers 51020, as it does for PUT.
courses.patch('/:id/status', async (req, res) => {
  const id = positiveId(req.params.id, 'Course');
  const body = bodyOf(req);
  const status = text(body, 'status');
  const actorId = optionalId(body.actorInstructorId, 'Actor instructor');
  const pool = await getPool();
  const row = await readCourse(pool, id);
  await withFields(pool.request(), {
    title: row?.Title ?? null,
    subtitle: row?.Subtitle ?? null,
    description: row?.Description ?? null,
    level: row?.Level ?? null,
    language: row?.Language ?? null,
    categoryId: row?.CategoryID ?? null,
  })
    .input('CourseID', sql.Int, id)
    .input('ActorInstructorID', sql.Int, actorId)
    .input('Status', sql.NVarChar, status)
    .execute('dbo.usp_Course_Update');
  res.json(await readCourse(pool, id));
});

// Delete from screens 3.1 and 3.2. Answers 204 with no body.
courses.delete('/:id', async (req, res) => {
  const id = positiveId(req.params.id, 'Course');
  const actorId = optionalId(queryValue(req, 'actorId'), 'Actor instructor');
  const pool = await getPool();
  await pool.request()
    .input('CourseID', sql.Int, id)
    .input('ActorInstructorID', sql.Int, actorId)
    .execute('dbo.usp_Course_Delete');
  res.status(204).end();
});
