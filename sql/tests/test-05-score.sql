-- Serves: Assignment 2, section 2.2.2, tests of vw_AttemptQuestionResult and the five Score and Passed triggers (spec 8.3, 10).
-- Author: role C, task B22 (written ahead by role A on 30 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py test test-05-score.sql
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Sample rows used as they are (09-data-3, 09-data-5). Quiz 3 is the practice test of course 1 with
-- PassingScore 70 and four questions worth 1, 1, 2 and 2 points; the correct options are 1 for
-- question 1, 2 for question 2, 1 and 2 for question 3 (Multiple Selection) and 2 for question 4.
--   Attempt 1  submitted, selected 1.1, 2.2, 3.1, 3.2, 4.2  Score 6 of 6, Passed 1
--   Attempt 2  submitted, selected 1.1, 2.2, 3.1, 4.2       Score 4 of 6 (66.7 percent), Passed 0
--   Attempt 3  not submitted, selected 1.1, 2.2             Score 2, Passed NULL
-- Attempt 4 is on quiz 1, a plain quiz, so its Passed stays NULL.
-- Built here with keys from 9001 up (spec 10), in module 3 of course 1:
--   Quiz 9001  Practice Test, PassingScore 25, total 8 points.
--     Question 1  Multiple Selection, 2 points, options 1, 2 and 3 correct, 4 wrong
--     Question 2  Multiple Choice, 1 point, option 1 correct
--     Question 3  Multiple Selection, 1 point, options 1 and 2 correct
--     Question 4  Multiple Choice, 4 points, no option yet (HAS_OPTION is partial)
--   Attempt 9001  enrollment 2, submitted, selected 1.1, 1.2 and 2.1  Score 1 of 8 (12.5 percent), Passed 0
--   Attempt 9002  enrollment 4, not submitted, selected 1.1 and 1.2   Score 0, Passed NULL
--   Quiz 9002  Practice Test with no question at all; attempt 9003 (enrollment 5) is submitted.
-- A case changes rows, then raises 59999 with the stored values when Score or Passed of the listed
-- attempts is not as expected. The harness rolls every case back.

SET IDENTITY_INSERT dbo.QUIZ ON;
INSERT INTO dbo.QUIZ (QuizID, Title, QuizType, PassingScore, TimeLimitMinutes, DisplayOrder, CourseID, ModuleNo) VALUES
    (9001, N'Test practice test',       'Practice Test', 25, 10, 91, 1, 3),
    (9002, N'Test empty practice test', 'Practice Test', 50, 10, 92, 1, 3);
SET IDENTITY_INSERT dbo.QUIZ OFF;
INSERT INTO dbo.QUIZ_QUESTION (QuizID, QuestionNo, Prompt, QuestionType, Points) VALUES
    (9001, 1, N'Question 1', 'Multiple Selection', 2),
    (9001, 2, N'Question 2', 'Multiple Choice',    1),
    (9001, 3, N'Question 3', 'Multiple Selection', 1),
    (9001, 4, N'Question 4', 'Multiple Choice',    4);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (9001, 1, 1, N'A', 1), (9001, 1, 2, N'B', 1), (9001, 1, 3, N'C', 1), (9001, 1, 4, N'D', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (9001, 2, 1, N'A', 1), (9001, 2, 2, N'B', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (9001, 3, 1, N'A', 1), (9001, 3, 2, N'B', 1);
GO

SET IDENTITY_INSERT dbo.QUIZ_ATTEMPT ON;
INSERT INTO dbo.QUIZ_ATTEMPT (AttemptID, AttemptNo, StartedAt, SubmittedAt, EnrollmentID, QuizID) VALUES
    (9001, 1, '2026-10-25 09:00:00', '2026-10-25 09:08:00', 2, 9001),
    (9002, 1, '2026-10-26 09:00:00', NULL,                  4, 9001),
    (9003, 1, '2026-10-27 09:00:00', '2026-10-27 09:01:00', 5, 9002);
SET IDENTITY_INSERT dbo.QUIZ_ATTEMPT OFF;
INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES
    (9001, 9001, 1, 1), (9001, 9001, 1, 2), (9001, 9001, 2, 1),
    (9002, 9001, 1, 1), (9002, 9001, 1, 2);
GO


-- The view: one row per attempt and question, with 1 when the selected options are exactly the correct ones.
EXEC test.ExpectOk
    @Case = N'2.2.2 view: attempt 2 answers questions 1, 2 and 4 correctly and misses question 3 (one of two correct options)',
    @Sql = N'IF (SELECT COUNT(*) FROM dbo.vw_AttemptQuestionResult WHERE AttemptID = 2) <> 4
   OR EXISTS (SELECT 1 FROM (VALUES (1, 1, 1), (2, 1, 1), (3, 2, 0), (4, 2, 1)) AS e(QuestionNo, Points, Ok)
              LEFT JOIN dbo.vw_AttemptQuestionResult AS v ON v.AttemptID = 2 AND v.QuizID = 3 AND v.QuestionNo = e.QuestionNo
              WHERE v.AttemptID IS NULL OR v.Points <> e.Points OR v.IsCorrectlyAnswered <> e.Ok)
    THROW 59999, N''The view rows of attempt 2 are not as expected.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.2.2 view: a question with no selected option scores 0 (attempt 3, questions 3 and 4; attempt 9001, questions 3 and 4)',
    @Sql = N'IF EXISTS (SELECT 1 FROM dbo.vw_AttemptQuestionResult WHERE AttemptID = 3 AND QuestionNo IN (3, 4) AND IsCorrectlyAnswered = 1)
   OR EXISTS (SELECT 1 FROM dbo.vw_AttemptQuestionResult WHERE AttemptID = 9001 AND QuestionNo IN (3, 4) AND IsCorrectlyAnswered = 1)
   OR (SELECT COUNT(*) FROM dbo.vw_AttemptQuestionResult WHERE AttemptID = 9001) <> 4
    THROW 59999, N''An unanswered question was counted as correct, or a question row is missing.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.2.2 view: an attempt on a quiz without questions has no row (attempt 9003)',
    @Sql = N'IF EXISTS (SELECT 1 FROM dbo.vw_AttemptQuestionResult WHERE AttemptID = 9003) THROW 59999, N''Attempt 9003 has view rows.'', 1;';

-- Values right after the sample data and the rows above were inserted (INSERT on QUIZ_ATTEMPT and SELECTS).
EXEC test.ExpectOk
    @Case = N'2.2.2 loaded data: the three attempts of the practice test of course 1 (spec 7.3)',
    @Sql = N'IF EXISTS (SELECT 1 FROM (VALUES (1, 6, CAST(1 AS INT)), (2, 4, CAST(0 AS INT)), (3, 2, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1, 2, 3));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 loaded data: all fourteen sample attempts match the table of 09-data-5-attempts.sql',
    @Sql = N'IF EXISTS (SELECT 1 FROM (VALUES (1, 6, CAST(1 AS INT)), (2, 4, CAST(0 AS INT)), (3, 2, CAST(NULL AS INT)), (4, 3, CAST(NULL AS INT)), (5, 0, CAST(NULL AS INT)), (6, 3, CAST(NULL AS INT)), (7, 2, CAST(NULL AS INT)), (8, 1, CAST(NULL AS INT)), (9, 3, CAST(NULL AS INT)), (10, 1, CAST(0 AS INT)), (11, 4, CAST(1 AS INT)), (12, 2, CAST(NULL AS INT)), (13, 3, CAST(NULL AS INT)), (14, 2, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 loaded data: the attempts built by this file, and Passed NULL for a practice test without questions (no division by zero)',
    @Sql = N'IF EXISTS (SELECT 1 FROM (VALUES (9001, 1, CAST(0 AS INT)), (9002, 0, CAST(NULL AS INT)), (9003, 0, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (9001, 9002, 9003));
    THROW 59999, @m, 1;
END';

-- SELECTS: INSERT, UPDATE and DELETE change Score, and Passed follows.
EXEC test.ExpectOk
    @Case = N'2.2.2 SELECTS INSERT: attempt 2 adds the missing option 3.2 and now passes',
    @Sql = N'INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES (2, 3, 3, 2);
IF EXISTS (SELECT 1 FROM (VALUES (2, 6, CAST(1 AS INT)), (1, 6, CAST(1 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (2, 1));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 SELECTS INSERT: one INSERT adds two rows for attempt 3, which is not submitted, so Passed stays NULL',
    @Sql = N'INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES (3, 3, 3, 1), (3, 3, 3, 2);
IF EXISTS (SELECT 1 FROM (VALUES (3, 4, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (3));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 SELECTS INSERT: a wrong extra option on a Multiple Selection question loses its points',
    @Sql = N'INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES (1, 3, 3, 3);
IF EXISTS (SELECT 1 FROM (VALUES (1, 4, CAST(0 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 SELECTS DELETE: attempt 1 loses option 4.2 and no longer passes',
    @Sql = N'DELETE FROM dbo.SELECTS WHERE AttemptID = 1 AND QuestionNo = 4;
IF EXISTS (SELECT 1 FROM (VALUES (1, 4, CAST(0 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 SELECTS DELETE: one DELETE removes question 1 from three attempts at once',
    @Sql = N'DELETE FROM dbo.SELECTS WHERE QuizID = 3 AND QuestionNo = 1;
IF EXISTS (SELECT 1 FROM (VALUES (1, 5, CAST(1 AS INT)), (2, 3, CAST(0 AS INT)), (3, 1, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1, 2, 3));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 SELECTS UPDATE: attempt 1 changes its answer to question 4 from option 2 to option 1',
    @Sql = N'UPDATE dbo.SELECTS SET OptionNo = 1 WHERE AttemptID = 1 AND QuestionNo = 4;
IF EXISTS (SELECT 1 FROM (VALUES (1, 4, CAST(0 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 SELECTS UPDATE of AttemptID: option 3.2 moves from attempt 1 to attempt 2, and both attempts are recomputed',
    @Sql = N'UPDATE dbo.SELECTS SET AttemptID = 2 WHERE AttemptID = 1 AND QuestionNo = 3 AND OptionNo = 2;
IF EXISTS (SELECT 1 FROM (VALUES (1, 4, CAST(0 AS INT)), (2, 6, CAST(1 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1, 2));
    THROW 59999, @m, 1;
END';

-- ANSWER_OPTION: a change of the correct options changes Score of every attempt of the quiz.
EXEC test.ExpectOk
    @Case = N'2.2.2 ANSWER_OPTION UPDATE IsCorrect: option 3.3 becomes correct too, so attempt 1 no longer has question 3 right',
    @Sql = N'UPDATE dbo.ANSWER_OPTION SET IsCorrect = 1 WHERE QuizID = 3 AND QuestionNo = 3 AND OptionNo = 3;
IF EXISTS (SELECT 1 FROM (VALUES (1, 4, CAST(0 AS INT)), (2, 4, CAST(0 AS INT)), (3, 2, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1, 2, 3));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 ANSWER_OPTION UPDATE IsCorrect: one UPDATE moves the correct answer of question 4 from option 2 to option 1',
    @Sql = N'UPDATE dbo.ANSWER_OPTION SET IsCorrect = CASE WHEN OptionNo = 1 THEN 1 ELSE 0 END WHERE QuizID = 3 AND QuestionNo = 4;
IF EXISTS (SELECT 1 FROM (VALUES (1, 4, CAST(0 AS INT)), (2, 2, CAST(0 AS INT)), (3, 2, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1, 2, 3));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 ANSWER_OPTION INSERT: a new correct option makes an answer that was right wrong',
    @Sql = N'INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES (3, 3, 5, N''New correct option'', 1);
IF EXISTS (SELECT 1 FROM (VALUES (1, 4, CAST(0 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 ANSWER_OPTION DELETE: the correct option 1.3 that nobody selected is removed, so both attempts get question 1 right',
    @Sql = N'DELETE FROM dbo.ANSWER_OPTION WHERE QuizID = 9001 AND QuestionNo = 1 AND OptionNo = 3;
IF EXISTS (SELECT 1 FROM (VALUES (9001, 3, CAST(1 AS INT)), (9002, 2, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (9001, 9002));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 ANSWER_OPTION UPDATE of a key column: the unselected correct option 1.3 moves to question 3 without touching IsCorrect',
    @Sql = N'UPDATE dbo.ANSWER_OPTION SET QuestionNo = 3 WHERE QuizID = 9001 AND QuestionNo = 1 AND OptionNo = 3;
IF EXISTS (SELECT 1 FROM (VALUES (9001, 3, CAST(1 AS INT)), (9002, 2, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (9001, 9002));
    THROW 59999, @m, 1;
END';

-- QUIZ_QUESTION: Points and the list of questions change Score and the total, so Passed is recomputed even when Score stays.
EXEC test.ExpectOk
    @Case = N'2.2.2 QUIZ_QUESTION UPDATE Points: question 2 goes from 1 to 3 points, attempt 9001 reaches 3 of 10 and passes',
    @Sql = N'UPDATE dbo.QUIZ_QUESTION SET Points = 3 WHERE QuizID = 9001 AND QuestionNo = 2;
IF EXISTS (SELECT 1 FROM (VALUES (9001, 3, CAST(1 AS INT)), (9002, 0, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (9001, 9002));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 QUIZ_QUESTION DELETE: question 4 (4 points, no option) goes, Score stays 1 but 1 of 4 now passes',
    @Sql = N'DELETE FROM dbo.QUIZ_QUESTION WHERE QuizID = 9001 AND QuestionNo = 4;
IF EXISTS (SELECT 1 FROM (VALUES (9001, 1, CAST(1 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (9001));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 QUIZ_QUESTION INSERT: the question comes back, the total is 8 again and attempt 9001 fails again',
    @Sql = N'DELETE FROM dbo.QUIZ_QUESTION WHERE QuizID = 9001 AND QuestionNo = 4;
INSERT INTO dbo.QUIZ_QUESTION (QuizID, QuestionNo, Prompt, QuestionType, Points) VALUES (9001, 4, N''Question 4 again'', ''Multiple Choice'', 4);
IF EXISTS (SELECT 1 FROM (VALUES (9001, 1, CAST(0 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (9001));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 QUIZ_QUESTION UPDATE of a key column: question 4 moves from quiz 9001 to quiz 3, and the attempts of both quizzes are recomputed',
    @Sql = N'UPDATE dbo.QUIZ_QUESTION SET QuizID = 3, QuestionNo = 5 WHERE QuizID = 9001 AND QuestionNo = 4;
IF EXISTS (SELECT 1 FROM (VALUES (9001, 1, CAST(1 AS INT)), (1, 6, CAST(0 AS INT)), (2, 4, CAST(0 AS INT)), (3, 2, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (9001, 1, 2, 3));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 QUIZ_QUESTION UPDATE: one UPDATE doubles the points of every question of quizzes 3 and 9001',
    @Sql = N'UPDATE dbo.QUIZ_QUESTION SET Points = Points * 2 WHERE QuizID IN (3, 9001);
IF EXISTS (SELECT 1 FROM (VALUES (1, 12, CAST(1 AS INT)), (2, 8, CAST(0 AS INT)), (3, 4, CAST(NULL AS INT)), (9001, 2, CAST(0 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1, 2, 3, 9001));
    THROW 59999, @m, 1;
END';

-- QUIZ: PassingScore and QuizType change Passed only.
EXEC test.ExpectOk
    @Case = N'2.2.2 QUIZ UPDATE PassingScore: 70 goes down to 60, so attempt 2 with 4 of 6 passes',
    @Sql = N'UPDATE dbo.QUIZ SET PassingScore = 60 WHERE QuizID = 3;
IF EXISTS (SELECT 1 FROM (VALUES (1, 6, CAST(1 AS INT)), (2, 4, CAST(1 AS INT)), (3, 2, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1, 2, 3));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 QUIZ UPDATE QuizType: the practice test becomes a plain quiz and Passed becomes NULL',
    @Sql = N'UPDATE dbo.QUIZ SET QuizType = ''Quiz'', PassingScore = NULL, TimeLimitMinutes = NULL WHERE QuizID = 3;
IF EXISTS (SELECT 1 FROM (VALUES (1, 6, CAST(NULL AS INT)), (2, 4, CAST(NULL AS INT)), (3, 2, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1, 2, 3));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 QUIZ UPDATE: one UPDATE sets PassingScore 10 on quizzes 3 and 9001',
    @Sql = N'UPDATE dbo.QUIZ SET PassingScore = 10 WHERE QuizID IN (3, 9001);
IF EXISTS (SELECT 1 FROM (VALUES (2, 4, CAST(1 AS INT)), (9001, 1, CAST(1 AS INT)), (3, 2, CAST(NULL AS INT)), (9002, 0, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (2, 9001, 3, 9002));
    THROW 59999, @m, 1;
END';

-- QUIZ_ATTEMPT: every INSERT and UPDATE recomputes Score first and then Passed, so neither column keeps a hand-written value.
EXEC test.ExpectOk
    @Case = N'2.2.2 QUIZ_ATTEMPT UPDATE SubmittedAt: attempt 3 is submitted with 2 of 6 and Passed goes from NULL to 0',
    @Sql = N'UPDATE dbo.QUIZ_ATTEMPT SET SubmittedAt = ''2026-10-30 10:00:00'' WHERE AttemptID = 3;
IF EXISTS (SELECT 1 FROM (VALUES (3, 2, CAST(0 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (3));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 QUIZ_ATTEMPT UPDATE Score by hand: Score 100 goes back to the computed 4, and Passed is not computed from the fake score',
    @Sql = N'UPDATE dbo.QUIZ_ATTEMPT SET Score = 100 WHERE AttemptID = 2;
IF EXISTS (SELECT 1 FROM (VALUES (2, 4, CAST(0 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (2));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 QUIZ_ATTEMPT UPDATE Passed by hand: Passed 1 on the attempt with 4 of 6 goes back to 0',
    @Sql = N'UPDATE dbo.QUIZ_ATTEMPT SET Passed = 1 WHERE AttemptID = 2;
IF EXISTS (SELECT 1 FROM (VALUES (2, 4, CAST(0 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (2));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 QUIZ_ATTEMPT UPDATE: one UPDATE writes Score 99 on every attempt of quiz 3',
    @Sql = N'UPDATE dbo.QUIZ_ATTEMPT SET Score = 99, Passed = 1 WHERE QuizID = 3;
IF EXISTS (SELECT 1 FROM (VALUES (1, 6, CAST(1 AS INT)), (2, 4, CAST(0 AS INT)), (3, 2, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1, 2, 3));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 QUIZ_ATTEMPT INSERT with hand-written values: a new submitted attempt without any selection gets Score 0 and Passed 0',
    @Sql = N'SET IDENTITY_INSERT dbo.QUIZ_ATTEMPT ON;
INSERT INTO dbo.QUIZ_ATTEMPT (AttemptID, AttemptNo, StartedAt, SubmittedAt, EnrollmentID, QuizID, Score, Passed) VALUES (9010, 2, ''2026-10-30 09:00:00'', ''2026-10-30 09:05:00'', 1, 3, 100, 1);
SET IDENTITY_INSERT dbo.QUIZ_ATTEMPT OFF;
IF EXISTS (SELECT 1 FROM (VALUES (9010, 0, CAST(0 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (9010));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 QUIZ_ATTEMPT on a plain quiz: Passed stays NULL whatever is written (attempt 4 on quiz 1)',
    @Sql = N'UPDATE dbo.QUIZ_ATTEMPT SET Passed = 1 WHERE AttemptID = 4;
IF EXISTS (SELECT 1 FROM (VALUES (4, 3, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (4));
    THROW 59999, @m, 1;
END';

-- Review of section 2.2.2 by role C (B30 step 2, issue 15, 3 Dec 2026). Each case below covers a
-- statement of the DML table of spec 8.3 that the cases above did not try, or a boundary of the
-- Passed formula: a statement that touches two quizzes at once, a key change across quizzes, an
-- attempt moved to another quiz or reopened, PassingScore 0 and 100, the exact edge of
-- 100 * Score >= PassingScore * total, and a plain quiz turned into a practice test.
EXEC test.ExpectOk
    @Case = N'2.2.2 review: one INSERT adds rows for two attempts on two quizzes (attempt 2 on quiz 3 gets question 3 right, attempt 9002 on quiz 9001 gets question 2 right), both are recomputed',
    @Sql = N'INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES (2, 3, 3, 2), (9002, 9001, 2, 1);
IF EXISTS (SELECT 1 FROM (VALUES (2, 6, CAST(1 AS INT)), (9002, 1, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (2, 9002));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 review: ANSWER_OPTION UPDATE of QuizID: the unselected correct option 1.3 of quiz 9001 moves to question 3 of quiz 3, and the attempts of both quizzes are recomputed',
    @Sql = N'UPDATE dbo.ANSWER_OPTION SET QuizID = 3, QuestionNo = 3, OptionNo = 5 WHERE QuizID = 9001 AND QuestionNo = 1 AND OptionNo = 3;
IF EXISTS (SELECT 1 FROM (VALUES (1, 4, CAST(0 AS INT)), (2, 4, CAST(0 AS INT)), (3, 2, CAST(NULL AS INT)), (9001, 3, CAST(1 AS INT)), (9002, 2, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1, 2, 3, 9001, 9002));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 review: QUIZ_ATTEMPT UPDATE of QuizID: attempt 9003, submitted and without selections, moves from the empty quiz 9002 to quiz 9001',
    @Sql = N'UPDATE dbo.QUIZ_ATTEMPT SET QuizID = 9001 WHERE AttemptID = 9003;
IF EXISTS (SELECT 1 FROM (VALUES (9003, 0, CAST(0 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (9003));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 review: QUIZ_ATTEMPT UPDATE SubmittedAt back to NULL: attempt 2 is reopened, Score stays 4 and Passed goes back to NULL',
    @Sql = N'UPDATE dbo.QUIZ_ATTEMPT SET SubmittedAt = NULL WHERE AttemptID = 2;
IF EXISTS (SELECT 1 FROM (VALUES (2, 4, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (2));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 review: QUIZ UPDATE PassingScore 100: attempt 1 with exactly 6 of 6 passes (100 * Score equals PassingScore * total), attempt 2 fails',
    @Sql = N'UPDATE dbo.QUIZ SET PassingScore = 100 WHERE QuizID = 3;
IF EXISTS (SELECT 1 FROM (VALUES (1, 6, CAST(1 AS INT)), (2, 4, CAST(0 AS INT)), (3, 2, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1, 2, 3));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 review: QUIZ UPDATE PassingScore 0: every submitted attempt passes, the open attempt keeps Passed NULL',
    @Sql = N'UPDATE dbo.QUIZ SET PassingScore = 0 WHERE QuizID = 3;
IF EXISTS (SELECT 1 FROM (VALUES (1, 6, CAST(1 AS INT)), (2, 4, CAST(1 AS INT)), (3, 2, CAST(NULL AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (1, 2, 3));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 review: QUIZ UPDATE PassingScore on the edge of quiz 9001 (total 8): 12 lets attempt 9001 with 1 point pass, 13 does not',
    @Sql = N'UPDATE dbo.QUIZ SET PassingScore = 12 WHERE QuizID = 9001;
IF (SELECT Passed FROM dbo.QUIZ_ATTEMPT WHERE AttemptID = 9001) <> 1 THROW 59999, N''attempt 9001 does not pass with PassingScore 12'', 1;
UPDATE dbo.QUIZ SET PassingScore = 13 WHERE QuizID = 9001;
IF EXISTS (SELECT 1 FROM (VALUES (9001, 1, CAST(0 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (9001));
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.2.2 review: QUIZ UPDATE QuizType: plain quiz 1 becomes a practice test with PassingScore 50, so its submitted attempts get Passed',
    @Sql = N'UPDATE dbo.QUIZ SET QuizType = ''Practice Test'', PassingScore = 50, TimeLimitMinutes = 10 WHERE QuizID = 1;
IF EXISTS (SELECT 1 FROM (VALUES (4, 3, CAST(1 AS INT)), (5, 0, CAST(0 AS INT)), (6, 3, CAST(1 AS INT))) AS e(AttemptID, Score, Passed)
           LEFT JOIN dbo.QUIZ_ATTEMPT AS a ON a.AttemptID = e.AttemptID
           WHERE a.AttemptID IS NULL OR a.Score <> e.Score OR COALESCE(CAST(a.Passed AS INT), -1) <> COALESCE(e.Passed, -1))
BEGIN
    DECLARE @m NVARCHAR(400) = (SELECT STRING_AGG(CONCAT(N''attempt '', AttemptID, N'' has Score '', Score, N'', Passed '', COALESCE(CAST(CAST(Passed AS INT) AS NVARCHAR(4)), N''NULL'')), N''; '') FROM dbo.QUIZ_ATTEMPT WHERE AttemptID IN (4, 5, 6));
    THROW 59999, @m, 1;
END';
GO
