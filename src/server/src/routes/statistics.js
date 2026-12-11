// Routes of screen 3.3 (spec 9.2, 9.5, task B32): course statistics from usp_Course_Statistics of
// section 2.3, and the two functions of section 2.4. Mounted at /api, so the paths below are full.
// A function cannot THROW, so it reports a bad input with its own value (-1, -2, "Invalid input: ");
// those answers come back with 200 for the page to turn into a sentence (spec 8.5).
import { Router } from 'express';
import { getPool, sql } from '../db.js';
import { optionalId, positiveId } from '../ids.js';
import { queryDate, queryDecimal21, queryInt, queryValue } from '../params.js';

export const statistics = Router();

// Course statistics. Dates go down as the strings YYYY-MM-DD; the procedure counts every
// enrollment up to the end of ToDate and refuses FromDate after ToDate (52011).
statistics.get('/statistics/courses', async (req, res) => {
  const categoryId = optionalId(queryValue(req, 'categoryId'), 'Category');
  const from = queryDate(req, 'from');
  const to = queryDate(req, 'to');
  const minEnrollments = queryInt(req, 'minEnrollments');
  const minAvgRating = queryDecimal21(req, 'minAvgRating');
  const pool = await getPool();
  const result = await pool.request()
    .input('CategoryID', sql.Int, categoryId)
    .input('FromDate', sql.Date, from)
    .input('ToDate', sql.Date, to)
    .input('MinEnrollments', sql.Int, minEnrollments)
    .input('MinAvgRating', sql.Decimal(2, 1), minAvgRating)
    .execute('dbo.usp_Course_Statistics');
  res.json(result.recordset);
});

// Learning streak in days as of a date; a missing asOf goes down as NULL and the function answers -2.
statistics.get('/learners/:id/streak', async (req, res) => {
  const learnerId = positiveId(req.params.id, 'Learner');
  const asOf = queryDate(req, 'asOf');
  const pool = await getPool();
  const result = await pool.request()
    .input('LearnerID', sql.Int, learnerId)
    .input('AsOfDate', sql.Date, asOf)
    .query('SELECT dbo.fn_LearningStreakDays(@LearnerID, @AsOfDate) AS Value;');
  res.json(result.recordset[0]);
});

// Whether an enrollment may become Completed; the text starts with Eligible, Not eligible or Invalid input.
statistics.get('/enrollments/:id/completion-check', async (req, res) => {
  const enrollmentId = positiveId(req.params.id, 'Enrollment');
  const pool = await getPool();
  const result = await pool.request()
    .input('EnrollmentID', sql.Int, enrollmentId)
    .query('SELECT dbo.fn_EnrollmentCompletionCheck(@EnrollmentID) AS Value;');
  res.json(result.recordset[0]);
});
