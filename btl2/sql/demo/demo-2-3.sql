-- Serves: Assignment 2, section 2.3, live demo of usp_Course_Search and usp_Course_Statistics (spec 8.4).
-- Author: role D, task B23 (written ahead by role A on 30 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py demo demo-2-3.sql (on a database built by dung)
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
SET NOCOUNT ON;
GO
-- Both procedures only read, so nothing has to be rolled back. Each step prints the call, stores the
-- rows with INSERT ... EXEC and shows them with narrower columns so a row fits on one line; the
-- order of the rows is the order the procedure returned them in.
PRINT N'=== Section 2.3: query procedures usp_Course_Search and usp_Course_Statistics ===';
GO

PRINT N'--- Step 1: all courses of category 1 (Development) and its subcategories, sorted by Title ASC ---';
PRINT N'EXEC dbo.usp_Course_Search @CategoryID = 1, @SortBy = ''Title'', @SortDir = ''ASC'';';
CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @CategoryID = 1, @SortBy = 'Title', @SortDir = 'ASC';
SELECT CourseID, CAST(Title AS NVARCHAR(28)) AS Title, CAST(Level AS VARCHAR(12)) AS Level, CAST(Status AS VARCHAR(11)) AS Status,
       CAST(CategoryName AS NVARCHAR(18)) AS Category, CAST(ParentCategoryName AS NVARCHAR(11)) AS Parent, CAST(OwnerName AS NVARCHAR(14)) AS Owner,
       CONVERT(VARCHAR(10), CreatedAt, 23) AS Created, CONVERT(VARCHAR(10), PublishedAt, 23) AS Published
FROM #r ORDER BY Pos;
DROP TABLE #r;
GO

PRINT N'--- Step 2: WHERE with keyword, level and status together; the default order is CreatedAt DESC ---';
PRINT N'EXEC dbo.usp_Course_Search @Keyword = N''a'', @Level = ''Intermediate'', @Status = ''Live'';';
CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N'a', @Level = 'Intermediate', @Status = 'Live';
SELECT CourseID, CAST(Title AS NVARCHAR(28)) AS Title, CAST(Level AS VARCHAR(12)) AS Level, CAST(Status AS VARCHAR(11)) AS Status,
       CAST(CategoryName AS NVARCHAR(18)) AS Category, CAST(ParentCategoryName AS NVARCHAR(11)) AS Parent, CAST(OwnerName AS NVARCHAR(14)) AS Owner,
       CONVERT(VARCHAR(10), CreatedAt, 23) AS Created, CONVERT(VARCHAR(10), PublishedAt, 23) AS Published
FROM #r ORDER BY Pos;
DROP TABLE #r;
GO

PRINT N'--- Step 3: the same list sorted by PublishedAt ASC ---';
PRINT N'EXEC dbo.usp_Course_Search @Keyword = N''a'', @Level = ''Intermediate'', @Status = ''Live'', @SortBy = ''PublishedAt'', @SortDir = ''ASC'';';
CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N'a', @Level = 'Intermediate', @Status = 'Live', @SortBy = 'PublishedAt', @SortDir = 'ASC';
SELECT CourseID, CAST(Title AS NVARCHAR(28)) AS Title, CAST(Level AS VARCHAR(12)) AS Level, CAST(Status AS VARCHAR(11)) AS Status,
       CAST(CategoryName AS NVARCHAR(18)) AS Category, CAST(ParentCategoryName AS NVARCHAR(11)) AS Parent, CAST(OwnerName AS NVARCHAR(14)) AS Owner,
       CONVERT(VARCHAR(10), CreatedAt, 23) AS Created, CONVERT(VARCHAR(10), PublishedAt, 23) AS Published
FROM #r ORDER BY Pos;
DROP TABLE #r;
GO

PRINT N'--- Step 4: the keyword 50% is searched as plain text ---';
PRINT N'EXEC dbo.usp_Course_Search @Keyword = N''50%'';';
CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N'50%';
SELECT CourseID, CAST(Title AS NVARCHAR(28)) AS Title, CAST(Level AS VARCHAR(12)) AS Level, CAST(Status AS VARCHAR(11)) AS Status,
       CAST(CategoryName AS NVARCHAR(18)) AS Category, CAST(ParentCategoryName AS NVARCHAR(11)) AS Parent, CAST(OwnerName AS NVARCHAR(14)) AS Owner,
       CONVERT(VARCHAR(10), CreatedAt, 23) AS Created, CONVERT(VARCHAR(10), PublishedAt, 23) AS Published
FROM #r ORDER BY Pos;
DROP TABLE #r;
GO

PRINT N'--- Step 5, blocked: a sort column that does not exist, and a level outside the value set ---';
PRINT N'EXEC dbo.usp_Course_Search @SortBy = ''Price'';';
BEGIN TRY
    EXEC dbo.usp_Course_Search @SortBy = 'Price';
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
PRINT N'EXEC dbo.usp_Course_Search @Level = ''Hard'';';
BEGIN TRY
    EXEC dbo.usp_Course_Search @Level = 'Hard';
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Step 6: statistics of every course with learners; the best average rating comes first ---';
PRINT N'EXEC dbo.usp_Course_Statistics @MinEnrollments = 1;';
CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @MinEnrollments = 1;
SELECT CourseID, CAST(Title AS NVARCHAR(26)) AS Title, CAST(CategoryName AS NVARCHAR(18)) AS Category, CAST(Status AS VARCHAR(11)) AS Status,
       EnrollmentCount AS Enrollments, CompletedCount AS Completed, CompletionRate, ReviewCount AS Reviews, AverageRating
FROM #s ORDER BY Pos;
DROP TABLE #s;
GO

PRINT N'--- Step 7: HAVING keeps the courses with at least 3 enrollments and an average rating of at least 4.0 ---';
PRINT N'EXEC dbo.usp_Course_Statistics @MinEnrollments = 3, @MinAvgRating = 4.0;';
CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @MinEnrollments = 3, @MinAvgRating = 4.0;
SELECT CourseID, CAST(Title AS NVARCHAR(26)) AS Title, CAST(CategoryName AS NVARCHAR(18)) AS Category, CAST(Status AS VARCHAR(11)) AS Status,
       EnrollmentCount AS Enrollments, CompletedCount AS Completed, CompletionRate, ReviewCount AS Reviews, AverageRating
FROM #s ORDER BY Pos;
DROP TABLE #s;
GO

PRINT N'--- Step 8: WHERE keeps the enrollments made in October 2026 (the whole day of 20 Oct is included) ---';
PRINT N'EXEC dbo.usp_Course_Statistics @FromDate = ''2026-10-01'', @ToDate = ''2026-10-20'';';
CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @FromDate = '2026-10-01', @ToDate = '2026-10-20';
SELECT CourseID, CAST(Title AS NVARCHAR(26)) AS Title, CAST(CategoryName AS NVARCHAR(18)) AS Category, CAST(Status AS VARCHAR(11)) AS Status,
       EnrollmentCount AS Enrollments, CompletedCount AS Completed, CompletionRate, ReviewCount AS Reviews, AverageRating
FROM #s ORDER BY Pos;
DROP TABLE #s;
GO

PRINT N'--- Step 9: the same statistics for category 3 (Web Development) only ---';
PRINT N'EXEC dbo.usp_Course_Statistics @CategoryID = 3;';
CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @CategoryID = 3;
SELECT CourseID, CAST(Title AS NVARCHAR(26)) AS Title, CAST(CategoryName AS NVARCHAR(18)) AS Category, CAST(Status AS VARCHAR(11)) AS Status,
       EnrollmentCount AS Enrollments, CompletedCount AS Completed, CompletionRate, ReviewCount AS Reviews, AverageRating
FROM #s ORDER BY Pos;
DROP TABLE #s;
GO

PRINT N'--- Step 10, blocked: a date range that runs backwards, and a rating outside 1.0 to 5.0 ---';
PRINT N'EXEC dbo.usp_Course_Statistics @FromDate = ''2026-10-20'', @ToDate = ''2026-10-10'';';
BEGIN TRY
    EXEC dbo.usp_Course_Statistics @FromDate = '2026-10-20', @ToDate = '2026-10-10';
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
PRINT N'EXEC dbo.usp_Course_Statistics @MinAvgRating = 5.5;';
BEGIN TRY
    EXEC dbo.usp_Course_Statistics @MinAvgRating = 5.5;
    PRINT N'Not blocked (unexpected).';
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO
