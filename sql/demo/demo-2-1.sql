-- Serves: Assignment 2, section 2.1, live demo of usp_Course_Insert, usp_Course_Update and usp_Course_Delete (spec 8.1, 7.3).
-- Author: role B, task B21 (written ahead by role A on 30 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py demo demo-2-1.sql (on a database built by dung)
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
SET NOCOUNT ON;
GO
-- Every step runs in its own transaction that ends with ROLLBACK, so the demo can run again on the
-- same data. The steps never print the key of a new course, because IDENTITY keeps counting after a
-- rollback and the number would differ on every run.
PRINT N'=== Section 2.1: insert, update and delete procedures of COURSE ===';
GO

PRINT N'--- Step 1, allowed: instructor 6 creates a course; it starts in Draft with 6 as its owner ---';
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @id INT;
    EXEC dbo.usp_Course_Insert @Title = N'  Database Design in Practice  ', @Subtitle = N'From requirements to tables',
        @Level = 'Intermediate', @Language = N'English', @CategoryID = 5, @OwnerInstructorID = 6, @NewCourseID = @id OUTPUT;
    SELECT CAST(c.Title AS NVARCHAR(30)) AS Title, CAST(c.Subtitle AS NVARCHAR(30)) AS Subtitle, CAST(c.Level AS VARCHAR(12)) AS Level, CAST(c.Status AS VARCHAR(8)) AS Status, c.CategoryID, t.InstructorID AS OwnerID, t.IsOwner
    FROM dbo.COURSE AS c JOIN dbo.TEACHES AS t ON t.CourseID = c.CourseID
    WHERE c.CourseID = @id;
    ROLLBACK;
    PRINT N'Rolled back, so the demo can run again.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 2, blocked: three inserts with bad input, each with its own message ---';
DECLARE @id INT;
BEGIN TRY
    EXEC dbo.usp_Course_Insert @Title = N'SQL', @Language = N'English', @CategoryID = 5, @OwnerInstructorID = 6, @NewCourseID = @id OUTPUT;
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
BEGIN TRY
    EXEC dbo.usp_Course_Insert @Title = N'Database Design in Practice', @Language = N'English', @CategoryID = 1, @OwnerInstructorID = 6, @NewCourseID = @id OUTPUT;
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
BEGIN TRY
    EXEC dbo.usp_Course_Insert @Title = N'sql server for beginners', @Language = N'English', @CategoryID = 5, @OwnerInstructorID = 6, @NewCourseID = @id OUTPUT;
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 3, allowed: owner 6 edits course 1 (Live) and keeps its status ---';
BEGIN TRY
    BEGIN TRANSACTION;
    SELECT CourseID, CAST(Title AS NVARCHAR(26)) AS Title, CAST(Subtitle AS NVARCHAR(48)) AS Subtitle, CAST(Level AS VARCHAR(12)) AS Level, CAST(Status AS VARCHAR(8)) AS Status FROM dbo.COURSE WHERE CourseID = 1;
    EXEC dbo.usp_Course_Update @CourseID = 1, @ActorInstructorID = 6, @Title = N'SQL Server for Beginners',
        @Subtitle = N'Queries, joins and grouping on a real database', @Description = N'Updated description.',
        @Level = 'All Levels', @Language = N'English', @CategoryID = 5, @Status = 'Live';
    SELECT CourseID, CAST(Title AS NVARCHAR(26)) AS Title, CAST(Subtitle AS NVARCHAR(48)) AS Subtitle, CAST(Level AS VARCHAR(12)) AS Level, CAST(Status AS VARCHAR(8)) AS Status FROM dbo.COURSE WHERE CourseID = 1;
    ROLLBACK;
    PRINT N'Rolled back, so the demo can run again.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 4, blocked: four updates that break a rule of who may edit and which status may follow ---';
BEGIN TRY
    EXEC dbo.usp_Course_Update 1, 7, N'SQL Server for Beginners', NULL, NULL, 'Beginner', N'English', 5, 'Live';
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
BEGIN TRY
    EXEC dbo.usp_Course_Update 6, 8, N'Machine Learning Basics', NULL, NULL, NULL, N'English', 4, 'In Review';
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
BEGIN TRY
    EXEC dbo.usp_Course_Update 2, 9, N'Python Data Analysis', NULL, NULL, 'Intermediate', N'English', 4, 'Unpublished';
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
BEGIN TRY
    EXEC dbo.usp_Course_Update 1, 6, N'SQL Server for Beginners', NULL, NULL, 'Beginner', N'English', 5, 'Draft';
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 5, blocked: owner 9 sends course 8 for review, and the trigger of section 2.2.1 answers through the procedure ---';
BEGIN TRY
    EXEC dbo.usp_Course_Update 8, 9, N'Intro to Project Management', NULL, NULL, NULL, N'English', 7, 'In Review';
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
SELECT CourseID, Status, (SELECT COUNT(*) FROM dbo.PUBLICATION_REVIEW AS p WHERE p.CourseID = c.CourseID) AS Reviews
FROM dbo.COURSE AS c WHERE CourseID = 8;
GO

PRINT N'--- Step 6, allowed: owner 8 sends course 7 (Needs Fixes) again; a new open review appears ---';
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.usp_Course_Update 7, 8, N'Mobile Apps with Flutter', NULL, NULL, NULL, N'English', 6, 'In Review';
    SELECT CourseID, CAST(Title AS NVARCHAR(26)) AS Title, Status FROM dbo.COURSE WHERE CourseID = 7;
    SELECT PublicationReviewID, CourseID, Decision, ReviewerID FROM dbo.PUBLICATION_REVIEW WHERE CourseID = 7 AND Decision IS NOT NULL
    UNION ALL
    SELECT NULL, CourseID, Decision, ReviewerID FROM dbo.PUBLICATION_REVIEW WHERE CourseID = 7 AND Decision IS NULL;
    ROLLBACK;
    PRINT N'Rolled back, so the demo can run again.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 7, allowed: owner 7 puts course 5 (Unpublished) back to Live; PublishedAt keeps the first day ---';
BEGIN TRY
    BEGIN TRANSACTION;
    SELECT CourseID, CAST(Title AS NVARCHAR(26)) AS Title, Status, PublishedAt FROM dbo.COURSE WHERE CourseID = 5;
    EXEC dbo.usp_Course_Update 5, 7, N'Node.js REST APIs', N'Design and build an API with Express', NULL, 'Intermediate', N'English', 3, 'Live';
    SELECT CourseID, CAST(Title AS NVARCHAR(26)) AS Title, Status, PublishedAt FROM dbo.COURSE WHERE CourseID = 5;
    ROLLBACK;
    PRINT N'Rolled back, so the demo can run again.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 8, blocked: three deletes, each refused for a different reason ---';
BEGIN TRY
    EXEC dbo.usp_Course_Delete 8, 7;
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
BEGIN TRY
    EXEC dbo.usp_Course_Delete 1, 6;
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
BEGIN TRY
    EXEC dbo.usp_Course_Delete 7, 8;
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 9, allowed: owner 9 deletes the Draft course 8; its content and links go with it ---';
BEGIN TRY
    BEGIN TRANSACTION;
    SELECT (SELECT COUNT(*) FROM dbo.COURSE WHERE CourseID = 8) AS Courses,
           (SELECT COUNT(*) FROM dbo.MODULE WHERE CourseID = 8) AS Modules,
           (SELECT COUNT(*) FROM dbo.LESSON WHERE CourseID = 8) AS Lessons,
           (SELECT COUNT(*) FROM dbo.TEACHES WHERE CourseID = 8) AS Teachers,
           (SELECT COUNT(*) FROM dbo.TAGGED_WITH WHERE CourseID = 8) AS Topics,
           (SELECT COUNT(*) FROM dbo.COURSE_LEARNING_OUTCOME WHERE CourseID = 8) AS Outcomes;
    EXEC dbo.usp_Course_Delete 8, 9;
    SELECT (SELECT COUNT(*) FROM dbo.COURSE WHERE CourseID = 8) AS Courses,
           (SELECT COUNT(*) FROM dbo.MODULE WHERE CourseID = 8) AS Modules,
           (SELECT COUNT(*) FROM dbo.LESSON WHERE CourseID = 8) AS Lessons,
           (SELECT COUNT(*) FROM dbo.TEACHES WHERE CourseID = 8) AS Teachers,
           (SELECT COUNT(*) FROM dbo.TAGGED_WITH WHERE CourseID = 8) AS Topics,
           (SELECT COUNT(*) FROM dbo.COURSE_LEARNING_OUTCOME WHERE CourseID = 8) AS Outcomes;
    ROLLBACK;
    PRINT N'Rolled back, so the demo can run again.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO
