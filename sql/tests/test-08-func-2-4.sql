-- Serves: Assignment 2, section 2.4, tests of fn_LearningStreakDays and fn_EnrollmentCompletionCheck (spec 8.5, 10).
-- Author: role E, task B24 (written ahead by role A on 30 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py test test-08-func-2-4.sql
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Sample rows used as they are (09-data-4, 09-data-5). Days on which a learner completed a lesson:
--   Learner 10  ..., 10 Oct, 12 Oct, 26 Oct, 27 Oct, 28 Oct, 29 Oct (over enrollments 1 and 7)
--   Learner 11  ..., 1 Oct, 20 Oct, 21 Oct, 23 Oct
--   Learner 14  21 to 26 Sep (six days in a row), 28 Sep, 29 Sep, 2 Oct, 3 Oct
--   Learner 17  4 Oct only (one of the two lessons started in enrollment 10)
--   Learner 18  21 Oct only (one lesson of enrollment 11)
-- Enrollments of course 1 (modules 'Getting started', 'Querying data', 'Summarising data' with 3, 3
-- and 1 lessons; practice test 3 is in module 3) and of course 3 (modules 'Components' and 'Hooks
-- and data' with 3 lessons each; practice test 6 is in module 2):
--   Enrollment 1   all 7 lessons, attempt 1 passes practice test 3
--   Enrollment 2   lessons 3, 2 and 0 per module; attempt 2 has 4 of 6 points and fails (PassingScore 70)
--   Enrollment 3   Withdrawn
--   Enrollment 12  lessons 2 and 1 per module; attempt 11 passes practice test 6
--   Enrollment 13  all 6 lessons, practice test 6 never taken
-- Built here with keys from 9001 up (spec 10):
--   Course 9001  Draft, owner 6, one module and no lesson; enrollment 9001 of learner 18.
--   Course 9002  Draft, owner 6, no module at all; enrollment 9002 of learner 17.
-- Functions cannot raise errors, so a case compares the returned value and raises 59999 with the
-- value it got when that is not the expected one.

SET IDENTITY_INSERT dbo.COURSE ON;
INSERT INTO dbo.COURSE (CourseID, Title, Language, Status, CreatedAt, CategoryID) VALUES
    (9001, N'Test course without lessons', N'English', 'Draft', '2026-10-01 08:00:00', 5),
    (9002, N'Test course without modules', N'English', 'Draft', '2026-10-01 09:00:00', 5);
SET IDENTITY_INSERT dbo.COURSE OFF;
GO
INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES
    (6, 9001, '2026-10-01 08:00:00', 1, 1), (6, 9002, '2026-10-01 09:00:00', 1, 1);
INSERT INTO dbo.MODULE (CourseID, ModuleNo, Title, DisplayOrder) VALUES (9001, 1, N'Empty module', 1);
SET IDENTITY_INSERT dbo.ENROLLMENT ON;
INSERT INTO dbo.ENROLLMENT (EnrollmentID, EnrolledAt, Status, CompletedAt, LearnerID, CourseID) VALUES
    (9001, '2026-10-05 09:00:00', 'Active', NULL, 18, 9001),
    (9002, '2026-10-05 10:00:00', 'Active', NULL, 17, 9002);
SET IDENTITY_INSERT dbo.ENROLLMENT OFF;
GO


-- fn_LearningStreakDays: input checks. A function cannot THROW, so -1 and -2 are the agreed error values.
EXEC test.ExpectOk
    @Case = N'2.4 streak: learner 999 does not exist, the result is -1',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(999, ''2026-10-30'');
IF @got IS NULL OR @got <> -1
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected -1'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: user 5 is an instructor and not a learner, the result is -1',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(5, ''2026-10-30'');
IF @got IS NULL OR @got <> -1
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected -1'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: a NULL learner gives -1',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(NULL, ''2026-10-30'');
IF @got IS NULL OR @got <> -1
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected -1'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: a NULL date gives -2',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(10, NULL);
IF @got IS NULL OR @got <> -2
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected -2'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: a NULL learner is reported before a NULL date',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(NULL, NULL);
IF @got IS NULL OR @got <> -1
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected -1'');
    THROW 59999, @m, 1;
END';

-- fn_LearningStreakDays: consecutive days counted back from the given day.
EXEC test.ExpectOk
    @Case = N'2.4 streak: learner 10 as of 30 Oct has 4 days (26 to 29 Oct; no lesson yet on 30 Oct keeps the streak of the day before)',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(10, ''2026-10-30'');
IF @got IS NULL OR @got <> 4
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 4'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: learner 10 as of 29 Oct has the same 4 days',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(10, ''2026-10-29'');
IF @got IS NULL OR @got <> 4
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 4'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: learner 10 as of 27 Oct has 2 days, later days are not read',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(10, ''2026-10-27'');
IF @got IS NULL OR @got <> 2
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 2'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: learner 10 as of 31 Oct has 0, because the last lesson is two days old',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(10, ''2026-10-31'');
IF @got IS NULL OR @got <> 0
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 0'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: learner 10 as of 12 Oct has 1 day, because 11 Oct is a gap',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(10, ''2026-10-12'');
IF @got IS NULL OR @got <> 1
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 1'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: learner 11 as of 23 Oct has 1 day, because 22 Oct is a gap',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(11, ''2026-10-23'');
IF @got IS NULL OR @got <> 1
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 1'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: learner 11 as of 21 Oct has 2 days',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(11, ''2026-10-21'');
IF @got IS NULL OR @got <> 2
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 2'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: learner 11 as of 22 Oct still has the 2 days that ended the day before',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(11, ''2026-10-22'');
IF @got IS NULL OR @got <> 2
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 2'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: learner 11 as of 30 Oct has 0',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(11, ''2026-10-30'');
IF @got IS NULL OR @got <> 0
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 0'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: learner 14 as of 26 Sep has 6 days',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(14, ''2026-09-26'');
IF @got IS NULL OR @got <> 6
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 6'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: learner 14 as of 29 Sep has 2 days, the six days before the gap of 27 Sep are not added',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(14, ''2026-09-29'');
IF @got IS NULL OR @got <> 2
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 2'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: a day before the first lesson of the learner gives 0',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(10, ''2026-09-01'');
IF @got IS NULL OR @got <> 0
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 0'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: a day far in the future gives 0',
    @Sql = N'DECLARE @got INT = dbo.fn_LearningStreakDays(10, ''2027-01-01'');
IF @got IS NULL OR @got <> 0
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 0'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: a learner with no completed lesson has 0',
    @Sql = N'UPDATE dbo.LESSON_PROGRESS SET CompletionStatus = ''In Progress'', CompletedAt = NULL WHERE EnrollmentID = 11;
DECLARE @got INT = dbo.fn_LearningStreakDays(18, ''2026-10-21'');
IF @got IS NULL OR @got <> 0
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 0'');
    THROW 59999, @m, 1;
END';
EXEC test.ExpectOk
    @Case = N'2.4 streak: two lessons completed on the same day count as one day (learner 17 finishes a second lesson on 4 Oct)',
    @Sql = N'UPDATE dbo.LESSON_PROGRESS SET CompletionStatus = ''Completed'', CompletedAt = ''2026-10-04 22:00:00'' WHERE EnrollmentID = 10 AND CompletionStatus = ''In Progress'';
IF (SELECT COUNT(*) FROM dbo.LESSON_PROGRESS WHERE EnrollmentID = 10 AND CompletionStatus = ''Completed'' AND CAST(CompletedAt AS DATE) = ''2026-10-04'') <> 2 THROW 59999, N''The case did not get two lessons on the same day.'', 1;
DECLARE @got INT = dbo.fn_LearningStreakDays(17, ''2026-10-04'');
IF @got IS NULL OR @got <> 1
BEGIN
    DECLARE @m NVARCHAR(100) = CONCAT(N''got '', COALESCE(CAST(@got AS NVARCHAR(12)), N''NULL''), N'', expected 1'');
    THROW 59999, @m, 1;
END';

-- fn_EnrollmentCompletionCheck: the three prefixes Invalid input, Not eligible and Eligible.
EXEC test.ExpectOk
    @Case = N'2.4 completion: a NULL enrollment is invalid input',
    @Sql = N'DECLARE @got NVARCHAR(1000) = dbo.fn_EnrollmentCompletionCheck(NULL);
IF @got IS NULL OR @got <> N''Invalid input: EnrollmentID is required.'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.4 completion: enrollment 999 does not exist',
    @Sql = N'DECLARE @got NVARCHAR(1000) = dbo.fn_EnrollmentCompletionCheck(999);
IF @got IS NULL OR @got <> N''Invalid input: enrollment 999 does not exist.'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.4 completion: enrollment 3 is Withdrawn',
    @Sql = N'DECLARE @got NVARCHAR(1000) = dbo.fn_EnrollmentCompletionCheck(3);
IF @got IS NULL OR @got <> N''Not eligible: enrollment 3 is Withdrawn.'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.4 completion: course 9001 has a module but no lesson',
    @Sql = N'DECLARE @got NVARCHAR(1000) = dbo.fn_EnrollmentCompletionCheck(9001);
IF @got IS NULL OR @got <> N''Not eligible: course 9001 has no lessons.'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.4 completion: course 9002 has no module, so it has no lesson either',
    @Sql = N'DECLARE @got NVARCHAR(1000) = dbo.fn_EnrollmentCompletionCheck(9002);
IF @got IS NULL OR @got <> N''Not eligible: course 9002 has no lessons.'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.4 completion: enrollment 1 finished every lesson and passed the practice test',
    @Sql = N'DECLARE @got NVARCHAR(1000) = dbo.fn_EnrollmentCompletionCheck(1);
IF @got IS NULL OR @got <> N''Eligible: 7/7 lessons completed, 1/1 practice tests passed.'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.4 completion: enrollment 2 lists the two modules that are not finished, and the first module is left out',
    @Sql = N'DECLARE @got NVARCHAR(1000) = dbo.fn_EnrollmentCompletionCheck(2);
IF @got IS NULL OR @got <> N''Not eligible: Module 2 ''''Querying data'''': 2/3 lessons, 0/0 practice tests passed; Module 3 ''''Summarising data'''': 0/1 lessons, 0/1 practice tests passed; '' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.4 completion: enrollment 13 finished every lesson but never took the practice test of module 2',
    @Sql = N'DECLARE @got NVARCHAR(1000) = dbo.fn_EnrollmentCompletionCheck(13);
IF @got IS NULL OR @got <> N''Not eligible: Module 2 ''''Hooks and data'''': 3/3 lessons, 0/1 practice tests passed; '' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.4 completion: enrollment 12 passed the practice test but misses lessons in both modules',
    @Sql = N'DECLARE @got NVARCHAR(1000) = dbo.fn_EnrollmentCompletionCheck(12);
IF @got IS NULL OR @got <> N''Not eligible: Module 1 ''''Components'''': 2/3 lessons, 0/0 practice tests passed; Module 2 ''''Hooks and data'''': 1/3 lessons, 1/1 practice tests passed; '' THROW 59999, @got, 1;';

-- fn_EnrollmentCompletionCheck reads Passed as stored by the triggers of section 2.2.2 and does not compute scores again.
EXEC test.ExpectOk
    @Case = N'2.4 completion: PassingScore of quiz 3 goes down to 60, the trigger sets Passed of attempt 2, and module 3 shows 1/1 tests',
    @Sql = N'UPDATE dbo.QUIZ SET PassingScore = 60 WHERE QuizID = 3;
DECLARE @got NVARCHAR(1000) = dbo.fn_EnrollmentCompletionCheck(2);
IF @got IS NULL OR @got <> N''Not eligible: Module 2 ''''Querying data'''': 2/3 lessons, 0/0 practice tests passed; Module 3 ''''Summarising data'''': 0/1 lessons, 1/1 practice tests passed; '' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.4 completion: enrollment 13 becomes eligible when quiz 6 is no longer a practice test',
    @Sql = N'UPDATE dbo.QUIZ SET QuizType = ''Quiz'', PassingScore = NULL, TimeLimitMinutes = NULL WHERE QuizID = 6;
DECLARE @got NVARCHAR(1000) = dbo.fn_EnrollmentCompletionCheck(13);
IF @got IS NULL OR @got <> N''Eligible: 6/6 lessons completed, 0/0 practice tests passed.'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.4 completion: enrollment 1 is no longer eligible when one of its lessons goes back to In Progress',
    @Sql = N'UPDATE p SET CompletionStatus = ''In Progress'', CompletedAt = NULL FROM dbo.LESSON_PROGRESS AS p JOIN dbo.LESSON AS l ON l.LessonID = p.LessonID WHERE p.EnrollmentID = 1 AND l.CourseID = 1 AND l.ModuleNo = 3;
DECLARE @got NVARCHAR(1000) = dbo.fn_EnrollmentCompletionCheck(1);
IF @got IS NULL OR @got <> N''Not eligible: Module 3 ''''Summarising data'''': 0/1 lessons, 1/1 practice tests passed; '' THROW 59999, @got, 1;';
GO
