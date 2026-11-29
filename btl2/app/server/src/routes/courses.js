// Course routes of spec 9.2 (task B25). Only GET /api/courses/:id is here so far: it is a plain
// SELECT, written early on 29/11/2026 so the edit dialog of screen 3.1 can open a real course.
// The other five routes call the procedures of sections 2.1 and 2.3 and come with B25.
import { Router } from 'express';
import { getPool, sql } from '../db.js';
import { HttpError } from '../errors.js';
import { FULL_NAME } from './lookups.js';

export const courses = Router();

const INT_MAX = 2147483647;

// A path id that SQL Server INT can hold, or 400 before any database work.
function courseId(value) {
  const id = /^[1-9][0-9]*$/.test(value) ? Number(value) : NaN;
  if (!(id <= INT_MAX)) {
    throw new HttpError(400, 'BAD_REQUEST', 'Course id must be a positive whole number.');
  }
  return id;
}

// One COURSE row with its owner, for the edit dialog of screen 3.1. LEFT JOIN keeps a course
// that has no owner row, although the sample data gives every course one.
courses.get('/:id', async (req, res) => {
  const id = courseId(req.params.id);
  const pool = await getPool();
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
  if (result.recordset.length === 0) {
    throw new HttpError(404, 'NOT_FOUND', `Course ${id} does not exist.`);
  }
  res.json(result.recordset[0]);
});
