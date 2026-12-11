-- Serves: Assignment 2, section 2.2.2, live demo of the Score and Passed triggers (spec 8.3, paragraph Demo).
-- Author: role C, task B22 (written ahead by role A on 30 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py demo demo-2-2-2.sql (on a database built by dung)
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
SET NOCOUNT ON;
GO
-- Every step changes one thing on quiz 3, the practice test of course 1, and shows Score and Passed
-- of its three attempts after the change. Each step runs in its own transaction that ends with
-- ROLLBACK, so the next step starts from the sample data again and the demo can be repeated.
-- Quiz 3 has PassingScore 70 and four questions worth 1, 1, 2 and 2 points.
PRINT N'=== Section 2.2.2: derived attributes Score and Passed of QUIZ_ATTEMPT ===';
PRINT N'--- Before: the result of each question (view), then Score and Passed of the three attempts ---';
SELECT AttemptID, QuestionNo, Points, IsCorrectlyAnswered FROM dbo.vw_AttemptQuestionResult WHERE AttemptID = 2 ORDER BY QuestionNo;
SELECT AttemptID, QuizID, CONVERT(VARCHAR(16), SubmittedAt, 120) AS SubmittedAt, Score, Passed FROM dbo.QUIZ_ATTEMPT WHERE QuizID = 3 ORDER BY AttemptID;
GO

PRINT N'--- Step 1: attempt 2 selects the missing option 3.2, so question 3 becomes right (INSERT on SELECTS) ---';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES (2, 3, 3, 2);
    SELECT AttemptID, QuizID, CONVERT(VARCHAR(16), SubmittedAt, 120) AS SubmittedAt, Score, Passed FROM dbo.QUIZ_ATTEMPT WHERE QuizID = 3 ORDER BY AttemptID;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 2: option 3 of question 3 becomes correct too, so the Score of every attempt is computed again (UPDATE on ANSWER_OPTION) ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.ANSWER_OPTION SET IsCorrect = 1 WHERE QuizID = 3 AND QuestionNo = 3 AND OptionNo = 3;
    SELECT AttemptID, QuizID, CONVERT(VARCHAR(16), SubmittedAt, 120) AS SubmittedAt, Score, Passed FROM dbo.QUIZ_ATTEMPT WHERE QuizID = 3 ORDER BY AttemptID;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 3: PassingScore goes from 70 down to 60, so 4 of 6 (66.7 percent) now passes (UPDATE on QUIZ) ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.QUIZ SET PassingScore = 60 WHERE QuizID = 3;
    SELECT AttemptID, QuizID, CONVERT(VARCHAR(16), SubmittedAt, 120) AS SubmittedAt, Score, Passed FROM dbo.QUIZ_ATTEMPT WHERE QuizID = 3 ORDER BY AttemptID;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 4: attempt 3 is submitted, so its Passed goes from NULL to a value (UPDATE on QUIZ_ATTEMPT) ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.QUIZ_ATTEMPT SET SubmittedAt = '2026-10-30 10:00:00' WHERE AttemptID = 3;
    SELECT AttemptID, QuizID, CONVERT(VARCHAR(16), SubmittedAt, 120) AS SubmittedAt, Score, Passed FROM dbo.QUIZ_ATTEMPT WHERE QuizID = 3 ORDER BY AttemptID;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 5: Score = 100 is written by hand on attempt 2; the trigger puts the computed 4 back ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.QUIZ_ATTEMPT SET Score = 100 WHERE AttemptID = 2;
    SELECT AttemptID, QuizID, CONVERT(VARCHAR(16), SubmittedAt, 120) AS SubmittedAt, Score, Passed FROM dbo.QUIZ_ATTEMPT WHERE QuizID = 3 ORDER BY AttemptID;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 6: Passed = 1 is written by hand on attempt 2 (4 of 6); the trigger puts 0 back ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.QUIZ_ATTEMPT SET Passed = 1 WHERE AttemptID = 2;
    SELECT AttemptID, QuizID, CONVERT(VARCHAR(16), SubmittedAt, 120) AS SubmittedAt, Score, Passed FROM dbo.QUIZ_ATTEMPT WHERE QuizID = 3 ORDER BY AttemptID;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 7: one UPDATE changes the answer to question 1 in all three attempts, from the right option 1 to option 3 ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.SELECTS SET OptionNo = 3 WHERE QuizID = 3 AND QuestionNo = 1;
    SELECT AttemptID, QuizID, CONVERT(VARCHAR(16), SubmittedAt, 120) AS SubmittedAt, Score, Passed FROM dbo.QUIZ_ATTEMPT WHERE QuizID = 3 ORDER BY AttemptID;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 8: question 4 gets 4 points instead of 2, so the total is 8 and attempt 1 has 8 of 8 while attempt 2 has 6 of 8 (UPDATE on QUIZ_QUESTION) ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.QUIZ_QUESTION SET Points = 4 WHERE QuizID = 3 AND QuestionNo = 4;
    SELECT AttemptID, QuizID, CONVERT(VARCHAR(16), SubmittedAt, 120) AS SubmittedAt, Score, Passed FROM dbo.QUIZ_ATTEMPT WHERE QuizID = 3 ORDER BY AttemptID;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO
