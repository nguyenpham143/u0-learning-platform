// Read-only lists for the pickers of every screen (spec 9.2, last row).
import { Router } from 'express';
import { getPool, sql } from '../db.js';
import { HttpError } from '../errors.js';

export const lookups = Router();

// Display name in Vietnamese order: family and middle names first, then the given name.
// The course routes use it too, so the edit dialog and Acting as write a name the same way.
export const FULL_NAME = "u.LastName + N' ' + u.FirstName";

// Categories as a flat list; the web app builds the tree from ParentCategoryID.
lookups.get('/categories', async (req, res) => {
  const pool = await getPool();
  const result = await pool.request().query(`
    SELECT c.CategoryID, c.Name, c.ParentCategoryID
    FROM dbo.CATEGORY AS c
    ORDER BY COALESCE(c.ParentCategoryID, c.CategoryID), c.ParentCategoryID, c.Name;`);
  res.json(result.recordset);
});

// Choices of the "Acting as instructor" picker (spec 9.3).
lookups.get('/instructors', async (req, res) => {
  const pool = await getPool();
  const result = await pool.request().query(`
    SELECT i.UserID, ${FULL_NAME} AS FullName, u.Email, i.Headline
    FROM dbo.INSTRUCTOR AS i
    JOIN dbo.USER_ACCOUNT AS u ON u.UserID = i.UserID
    ORDER BY u.FirstName, u.LastName, i.UserID;`);
  res.json(result.recordset);
});

lookups.get('/learners', async (req, res) => {
  const pool = await getPool();
  const result = await pool.request().query(`
    SELECT l.UserID, ${FULL_NAME} AS FullName, u.Email
    FROM dbo.LEARNER AS l
    JOIN dbo.USER_ACCOUNT AS u ON u.UserID = l.UserID
    ORDER BY u.FirstName, u.LastName, l.UserID;`);
  res.json(result.recordset);
});

lookups.get('/learners/:id/enrollments', async (req, res) => {
  const learnerId = Number(req.params.id);
  if (!Number.isInteger(learnerId) || learnerId <= 0) {
    throw new HttpError(400, 'BAD_REQUEST', 'Learner id must be a positive whole number.');
  }
  const pool = await getPool();
  const result = await pool.request()
    .input('LearnerID', sql.Int, learnerId)
    .query(`
      SELECT e.EnrollmentID, e.CourseID, c.Title AS CourseTitle, e.Status, e.EnrolledAt, e.CompletedAt
      FROM dbo.ENROLLMENT AS e
      JOIN dbo.COURSE AS c ON c.CourseID = e.CourseID
      WHERE e.LearnerID = @LearnerID
      ORDER BY e.EnrolledAt, e.EnrollmentID;`);
  res.json(result.recordset);
});
