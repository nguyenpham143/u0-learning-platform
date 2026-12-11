-- Serves: Assignment 2, section 2.2.1, live demo of the R06 triggers (spec 8.2, paragraph Demo).
-- Author: role A, task B19 (name filled in after B01).
-- Run: python3 tools/chay_btl2.py demo demo-2-2-1.sql (on a database built by dung)
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
SET NOCOUNT ON;
GO
-- Five steps, each in its own transaction that ends with ROLLBACK, so the demo can run again.
-- Sending a course for review is written the way usp_Course_Update will do it (spec 8.1.3): a new
-- PUBLICATION_REVIEW row with only SubmittedAt, then the course goes In Review.
PRINT N'=== Section 2.2.1: R06, publication requirements (5 lessons, 15 video minutes, 4 outcomes) ===';
PRINT N'--- Before: the three numbers of courses 4, 7 and 8 ---';
SELECT c.CourseID, c.Title, c.Status, v.LessonCount, v.VideoMinutes, v.OutcomeCount, v.MeetsRequirements
FROM dbo.COURSE AS c
JOIN dbo.vw_CoursePublicationCheck AS v ON v.CourseID = c.CourseID
WHERE c.CourseID IN (4, 7, 8)
ORDER BY c.CourseID;
GO

PRINT N'--- Step 1, blocked: course 8 (Draft, 3 lessons, 2 outcomes) is sent for review ---';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES ('2026-10-30 09:00:00', 8);
    UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 8;
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 2, allowed: course 8 gets two lessons and two outcomes, then is sent again ---';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.LESSON (Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES
        (N'Managing risk', 'Video', 'https://example.com/courses/8/lessons/new-1', 6, 4, 0, 8, 1),
        (N'Closing a project', 'Article', 'https://example.com/courses/8/lessons/new-2', 3, 5, 0, 8, 1);
    INSERT INTO dbo.COURSE_LEARNING_OUTCOME (CourseID, LearningOutcome) VALUES
        (8, N'List and rank project risks'),
        (8, N'Close a project with a short report');
    PRINT N'Course 8 after adding content:';
    SELECT CourseID, LessonCount, VideoMinutes, OutcomeCount, MeetsRequirements
    FROM dbo.vw_CoursePublicationCheck WHERE CourseID = 8;
    INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES ('2026-10-30 09:00:00', 8);
    UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 8;
    PRINT N'Course 8 is now:';
    SELECT CourseID, Title, Status FROM dbo.COURSE WHERE CourseID = 8;
    ROLLBACK;
    PRINT N'Rolled back, so the demo can run again.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 3, allowed: course 7 (Needs Fixes, content now complete) is sent again ---';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES ('2026-10-30 09:00:00', 7);
    UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 7;
    SELECT CourseID, Title, Status FROM dbo.COURSE WHERE CourseID = 7;
    ROLLBACK;
    PRINT N'Rolled back, so the demo can run again.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 4, blocked: lesson 24 (an article) of the Live course 4 is deleted ---';
BEGIN TRY
    BEGIN TRANSACTION;
    DELETE FROM dbo.LESSON WHERE LessonID = 24;
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 5, blocked: lesson 23 (a 5 minute video) of the Live course 4 becomes an article ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.LESSON SET ContentType = 'Article' WHERE LessonID = 23;
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO
