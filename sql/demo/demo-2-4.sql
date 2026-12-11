-- Serves: Assignment 2, section 2.4, live demo of fn_LearningStreakDays and fn_EnrollmentCompletionCheck (spec 8.5, 7.3).
-- Author: role E, task B24 (written ahead by role A on 30 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py demo demo-2-4.sql (on a database built by dung)
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
SET NOCOUNT ON;
GO
-- Both functions only read, so nothing has to be rolled back. The steps call them on the rows of
-- spec 7.3: learner 10 with four days in a row, learner 11 with a gap, and enrollments 1, 2, 3 and 13.
PRINT N'=== Section 2.4: functions fn_LearningStreakDays and fn_EnrollmentCompletionCheck ===';
PRINT N'--- Before: the days on which learners 10 and 11 completed a lesson in October 2026 ---';
SELECT e.LearnerID, CAST(p.CompletedAt AS DATE) AS CompletedDay, COUNT(*) AS Lessons
FROM dbo.LESSON_PROGRESS AS p
JOIN dbo.ENROLLMENT AS e ON e.EnrollmentID = p.EnrollmentID
WHERE e.LearnerID IN (10, 11) AND p.CompletionStatus = 'Completed' AND p.CompletedAt >= '2026-10-01'
GROUP BY e.LearnerID, CAST(p.CompletedAt AS DATE)
ORDER BY e.LearnerID, CompletedDay;
GO

PRINT N'--- Step 1: learner 10 studied on 26, 27, 28 and 29 Oct, so the streak as of 30 Oct is 4 days ---';
SELECT dbo.fn_LearningStreakDays(10, '2026-10-30') AS StreakAsOf30Oct, dbo.fn_LearningStreakDays(10, '2026-10-27') AS StreakAsOf27Oct,
       dbo.fn_LearningStreakDays(10, '2026-10-31') AS StreakAsOf31Oct;
GO

PRINT N'--- Step 2: learner 11 studied on 20, 21 and 23 Oct; the gap of 22 Oct breaks the streak ---';
SELECT dbo.fn_LearningStreakDays(11, '2026-10-21') AS StreakAsOf21Oct, dbo.fn_LearningStreakDays(11, '2026-10-23') AS StreakAsOf23Oct,
       dbo.fn_LearningStreakDays(11, '2026-10-30') AS StreakAsOf30Oct;
GO

PRINT N'--- Step 3: wrong input comes back as a negative value, because a function cannot raise an error ---';
SELECT dbo.fn_LearningStreakDays(999, '2026-10-30') AS UnknownLearner, dbo.fn_LearningStreakDays(5, '2026-10-30') AS NotALearner,
       dbo.fn_LearningStreakDays(10, NULL) AS MissingDate;
GO

PRINT N'--- Step 4: the function in a query, the streak of every learner as of 30 Oct 2026 ---';
SELECT l.UserID AS LearnerID, CAST(u.LastName + N' ' + u.FirstName AS NVARCHAR(24)) AS Learner,
       dbo.fn_LearningStreakDays(l.UserID, '2026-10-30') AS StreakDays
FROM dbo.LEARNER AS l
JOIN dbo.USER_ACCOUNT AS u ON u.UserID = l.UserID
ORDER BY StreakDays DESC, l.UserID;
GO

PRINT N'--- Step 5: completion check of four enrollments (eligible, unfinished, withdrawn, practice test not taken) ---';
SELECT EnrollmentID, LearnerID, CourseID, CAST(Status AS VARCHAR(10)) AS Status FROM dbo.ENROLLMENT WHERE EnrollmentID IN (1, 2, 3, 13) ORDER BY EnrollmentID;
PRINT CONCAT(N'Enrollment 1:  ', dbo.fn_EnrollmentCompletionCheck(1));
PRINT CONCAT(N'Enrollment 2:  ', dbo.fn_EnrollmentCompletionCheck(2));
PRINT CONCAT(N'Enrollment 3:  ', dbo.fn_EnrollmentCompletionCheck(3));
PRINT CONCAT(N'Enrollment 13: ', dbo.fn_EnrollmentCompletionCheck(13));
GO

PRINT N'--- Step 6: wrong input comes back with the prefix Invalid input ---';
PRINT CONCAT(N'Enrollment 999:  ', dbo.fn_EnrollmentCompletionCheck(999));
PRINT CONCAT(N'Enrollment NULL: ', dbo.fn_EnrollmentCompletionCheck(NULL));
GO

PRINT N'--- Step 7: the function reads Passed stored by the triggers of section 2.2.2 ---';
PRINT N'PassingScore of practice test 3 goes from 70 to 60, attempt 2 (4 of 6 points) now passes, and module 3 of enrollment 2 shows 1/1 tests';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.QUIZ SET PassingScore = 60 WHERE QuizID = 3;
    PRINT CONCAT(N'Enrollment 2:  ', dbo.fn_EnrollmentCompletionCheck(2));
    ROLLBACK;
    PRINT N'Rolled back, so the demo can run again.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO
