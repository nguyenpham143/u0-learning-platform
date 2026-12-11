-- Serves: Assignment 2, section 2.3, tests of usp_Course_Search and usp_Course_Statistics (spec 8.4, 10).
-- Author: role D, task B23 (written ahead by role A on 30 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py test test-07-proc-2-3.sql
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Both procedures only read, so the cases use the sample data as it is (09-data-2, 09-data-4):
--   Course  Title                        Status       Level         Category             Enrollments  Completed  Visible ratings
--   1       SQL Server for Beginners     Live         Beginner      5 Databases          6            1          5.0 4.5 4.5 4.0 (4.5)
--   2       Python Data Analysis         Live         Intermediate  4 Data Science       5            2          4.0 3.5 3.0 (3.5)
--   3       React Web Apps               Live         Intermediate  3 Web Development    3            0          4.5 5.0 (4.75), one Hidden 2.0
--   4       Agile with Scrum             Live         All Levels    7 Project Management 1            0          3.0
--   5       Node.js REST APIs            Unpublished  Intermediate  3 Web Development    2            1          2.5
--   6       Machine Learning Basics      In Review    Beginner      4 Data Science       0
--   7       Mobile Apps with Flutter     Needs Fixes  Beginner      6 Mobile Development 0
--   8       Intro to Project Management  Draft        NULL          7 Project Management 0
-- Categories 3 to 6 belong to category 1 (Development) and category 7 to category 2 (Business).
-- Enrollments run from 10 Sep to 20 Oct 2026; the last one (enrollment 11, course 2) is on 20 Oct at 18:00.
-- A case stores the rows a procedure returns with INSERT ... EXEC into a temporary table whose
-- IDENTITY column Pos keeps their order, then raises 59999 with what it got when that is not the
-- expected list. The pattern follows test-04-r06.sql.
GO


-- usp_Course_Search: each error number of spec 8.4.
EXEC test.ExpectError
    @Case = N'2.3 Search blocked: SortBy is not one of the five columns',
    @Sql = N'EXEC dbo.usp_Course_Search @SortBy = ''Price'';',
    @ErrorNumber = 52001, @MessageContains = N'SortBy must be one of Title, CreatedAt, PublishedAt, Level, Status.';
EXEC test.ExpectError
    @Case = N'2.3 Search blocked: SortDir is not ASC or DESC',
    @Sql = N'EXEC dbo.usp_Course_Search @SortDir = ''UP'';',
    @ErrorNumber = 52002, @MessageContains = N'SortDir must be ASC or DESC.';
EXEC test.ExpectError
    @Case = N'2.3 Search blocked: the level is outside the value set',
    @Sql = N'EXEC dbo.usp_Course_Search @Level = ''Hard'';',
    @ErrorNumber = 52003, @MessageContains = N'Level ''Hard'' is not valid.';
EXEC test.ExpectError
    @Case = N'2.3 Search blocked: the status is outside the value set',
    @Sql = N'EXEC dbo.usp_Course_Search @Status = ''Archived'';',
    @ErrorNumber = 52004, @MessageContains = N'Status ''Archived'' is not valid. Use Draft, In Review, Needs Fixes, Live or Unpublished.';
EXEC test.ExpectError
    @Case = N'2.3 Search blocked: category 999 does not exist',
    @Sql = N'EXEC dbo.usp_Course_Search @CategoryID = 999;',
    @ErrorNumber = 52005, @MessageContains = N'Category 999 does not exist.';
EXEC test.ExpectError
    @Case = N'2.3 Search blocked: SortBy is checked before the category (first error wins)',
    @Sql = N'EXEC dbo.usp_Course_Search @CategoryID = 999, @SortBy = ''Price'';',
    @ErrorNumber = 52001;

-- usp_Course_Search: the WHERE conditions.
EXEC test.ExpectOk
    @Case = N'2.3 Search: no parameter returns all eight courses',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search ;
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY CourseID) FROM #r), N'''');
IF @got <> N''1,2,3,4,5,6,7,8'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: the keyword SQL finds course 1, whatever the letter case',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''sql'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY CourseID) FROM #r), N'''');
IF @got <> N''1'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: the keyword is also looked up in the subtitle (pandas is in the subtitle of course 2)',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''pandas'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY CourseID) FROM #r), N'''');
IF @got <> N''2'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: a keyword of spaces only does not filter',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''   '';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY CourseID) FROM #r), N'''');
IF @got <> N''1,2,3,4,5,6,7,8'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: the keyword 50% is searched as text, the percent sign is not a wildcard',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''50%'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY CourseID) FROM #r), N'''');
IF @got <> N'''' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: the keyword _ is searched as text, the underscore is not a wildcard',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''_'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY CourseID) FROM #r), N'''');
IF @got <> N'''' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: the keyword [a-z] is searched as text, the bracket does not open a range',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''[a-z]'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY CourseID) FROM #r), N'''');
IF @got <> N'''' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: the keyword O''Brien with a quote raises no error and finds nothing',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''O''''Brien'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY CourseID) FROM #r), N'''');
IF @got <> N'''' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: category 1 (Development) returns the courses of its subcategories 3 to 6',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @CategoryID = 1;
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY CourseID) FROM #r), N'''');
IF @got <> N''1,2,3,5,6,7'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: category 3 (Web Development) returns its own courses',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @CategoryID = 3;
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY CourseID) FROM #r), N'''');
IF @got <> N''3,5'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: level Beginner',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Level = ''Beginner'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY CourseID) FROM #r), N'''');
IF @got <> N''1,6,7'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: status Live',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Status = ''Live'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY CourseID) FROM #r), N'''');
IF @got <> N''1,2,3,4'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: the four conditions together',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''a'', @CategoryID = 1, @Level = ''Intermediate'', @Status = ''Live'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY CourseID) FROM #r), N'''');
IF @got <> N''2,3'' THROW 59999, @got, 1;';

-- usp_Course_Search: ORDER BY, read from the order of the returned rows.
EXEC test.ExpectOk
    @Case = N'2.3 Search: the default order is CreatedAt DESC',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search ;
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #r), N'''');
IF @got <> N''8,7,6,5,4,3,2,1'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: SortBy Title ASC',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @SortBy = ''Title'', @SortDir = ''ASC'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #r), N'''');
IF @got <> N''4,8,6,7,5,2,3,1'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: SortBy Title DESC',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @SortBy = ''Title'', @SortDir = ''DESC'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #r), N'''');
IF @got <> N''1,3,2,5,7,6,8,4'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: SortBy CreatedAt ASC',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @SortBy = ''CreatedAt'', @SortDir = ''ASC'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #r), N'''');
IF @got <> N''1,2,3,4,5,6,7,8'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: SortBy PublishedAt DESC puts the newest first and the unpublished courses last, by CourseID',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @SortBy = ''PublishedAt'', @SortDir = ''DESC'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #r), N'''');
IF @got <> N''5,3,4,2,1,6,7,8'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: SortBy Level ASC, ties by CourseID',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @SortBy = ''Level'', @SortDir = ''ASC'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #r), N'''');
IF @got <> N''8,4,1,6,7,2,3,5'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: SortBy Status ASC, ties by CourseID',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @SortBy = ''Status'', @SortDir = ''ASC'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #r), N'''');
IF @got <> N''8,6,1,2,3,4,7,5'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: NULL for SortBy and SortDir means the default order',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @SortBy = NULL, @SortDir = NULL;
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #r), N'''');
IF @got <> N''8,7,6,5,4,3,2,1'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: the columns of a row (course 1) carry the category, its parent and the owner',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''SQL Server'';
IF NOT EXISTS (SELECT 1 FROM #r WHERE CourseID = 1 AND Title = N''SQL Server for Beginners'' AND Level = ''Beginner'' AND Language = N''English'' AND Status = ''Live''
                 AND CategoryID = 5 AND CategoryName = N''Databases'' AND ParentCategoryName = N''Development'' AND OwnerID = 6
                 AND OwnerName = N''Đặng Quốc Bảo'' AND CreatedAt = ''2026-09-05 08:00:00'' AND PublishedAt = ''2026-09-07 10:00:00'')
    THROW 59999, N''The row of course 1 is not as expected.'', 1;';

-- usp_Course_Statistics: each error number of spec 8.4.
EXEC test.ExpectError
    @Case = N'2.3 Statistics blocked: category 999 does not exist',
    @Sql = N'EXEC dbo.usp_Course_Statistics @CategoryID = 999;',
    @ErrorNumber = 52005, @MessageContains = N'Category 999 does not exist.';
EXEC test.ExpectError
    @Case = N'2.3 Statistics blocked: FromDate is after ToDate',
    @Sql = N'EXEC dbo.usp_Course_Statistics @FromDate = ''2026-10-20'', @ToDate = ''2026-10-10'';',
    @ErrorNumber = 52011, @MessageContains = N'FromDate 2026-10-20 is after ToDate 2026-10-10.';
EXEC test.ExpectError
    @Case = N'2.3 Statistics blocked: MinEnrollments is negative',
    @Sql = N'EXEC dbo.usp_Course_Statistics @MinEnrollments = -1;',
    @ErrorNumber = 52012, @MessageContains = N'MinEnrollments cannot be negative.';
EXEC test.ExpectError
    @Case = N'2.3 Statistics blocked: MinAvgRating is below 1.0',
    @Sql = N'EXEC dbo.usp_Course_Statistics @MinAvgRating = 0.5;',
    @ErrorNumber = 52013, @MessageContains = N'MinAvgRating must be between 1.0 and 5.0.';
EXEC test.ExpectError
    @Case = N'2.3 Statistics blocked: MinAvgRating is above 5.0',
    @Sql = N'EXEC dbo.usp_Course_Statistics @MinAvgRating = 5.5;',
    @ErrorNumber = 52013;

-- usp_Course_Statistics: rows are CourseID:EnrollmentCount/CompletedCount/CompletionRate/ReviewCount/AverageRating, in the returned order.
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: no parameter returns the five courses that have learners, best average rating first',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics ;
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''3:3/0/0.0/2/4.8 1:6/1/16.7/4/4.5 2:5/2/40.0/3/3.5 4:1/0/0.0/1/3.0 5:2/1/50.0/1/2.5'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: HAVING MinEnrollments 3 keeps courses 1, 2 and 3',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @MinEnrollments = 3;
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''3:3/0/0.0/2/4.8 1:6/1/16.7/4/4.5 2:5/2/40.0/3/3.5'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: HAVING MinAvgRating 4.0 keeps courses 3 and 1',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @MinAvgRating = 4.0;
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''3:3/0/0.0/2/4.8 1:6/1/16.7/4/4.5'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: both HAVING conditions together keep course 1 only',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @MinEnrollments = 5, @MinAvgRating = 4.0;
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''1:6/1/16.7/4/4.5'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: HAVING compares the average as shown, so MinAvgRating 4.8 keeps course 3 (4.75 shown as 4.8)',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @MinAvgRating = 4.8;
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''3:3/0/0.0/2/4.8'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: MinEnrollments 0 gives the same rows as 1, because a course without enrollments has no row to count',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @MinEnrollments = 0;
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''3:3/0/0.0/2/4.8 1:6/1/16.7/4/4.5 2:5/2/40.0/3/3.5 4:1/0/0.0/1/3.0 5:2/1/50.0/1/2.5'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: category 2 (Business) returns course 4 of its subcategory 7',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @CategoryID = 2;
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''4:1/0/0.0/1/3.0'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: category 3 returns courses 3 and 5, the Unpublished course 5 included',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @CategoryID = 3;
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''3:3/0/0.0/2/4.8 5:2/1/50.0/1/2.5'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: ToDate 20 Oct counts the enrollment made on 20 Oct at 18:00 (the whole day is included)',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @FromDate = ''2026-10-20'', @ToDate = ''2026-10-20'';
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''2:1/0/0.0/0/NULL'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: ToDate 19 Oct leaves that enrollment out',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @FromDate = ''2026-10-12'', @ToDate = ''2026-10-19'';
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N'''' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: FromDate 1 Oct alone keeps the enrollments of October',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @FromDate = ''2026-10-01'';
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''1:2/0/0.0/1/4.0 2:2/0/0.0/0/NULL 3:1/0/0.0/0/NULL'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: ToDate 13 Sep alone keeps the three earliest enrollments',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @ToDate = ''2026-09-13'';
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''2:2/2/100.0/2/3.8 5:1/1/100.0/1/2.5'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: a course whose only review is hidden has a NULL average and comes last',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET Status = ''Hidden'' WHERE EnrollmentID = 15;
CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics ;
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''3:3/0/0.0/2/4.8 1:6/1/16.7/4/4.5 2:5/2/40.0/3/3.5 5:2/1/50.0/1/2.5 4:1/0/0.0/0/NULL'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: a course with a NULL average is left out when MinAvgRating is given',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET Status = ''Hidden'' WHERE EnrollmentID = 15;
CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @MinAvgRating = 1.0;
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''3:3/0/0.0/2/4.8 1:6/1/16.7/4/4.5 2:5/2/40.0/3/3.5 5:2/1/50.0/1/2.5'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: the columns of a row (course 1) carry the title, the category and the status',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @CategoryID = 5;
IF (SELECT COUNT(*) FROM #s) <> 1 OR NOT EXISTS (SELECT 1 FROM #s WHERE CourseID = 1 AND Title = N''SQL Server for Beginners'' AND CategoryName = N''Databases'' AND Status = ''Live'')
    THROW 59999, N''The row of course 1 is not as expected.'', 1;';
-- ORDER BY uses the average as shown (added 2 Dec 2026 after the project review). Course 1 gets
-- ratings 5.0 5.0 4.5 4.5 (4.75) and course 3 shows its hidden review as 5.0, so 4.5 5.0 5.0
-- (4.83). Both show 4.8, so the course with more enrollments (course 1, six) comes first.
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: two courses that both show 4.8 are ordered by enrollments, not by the unrounded averages 4.75 and 4.83',
    @Sql = N'UPDATE r SET Rating = 5.0 FROM dbo.COURSE_REVIEW AS r JOIN dbo.ENROLLMENT AS e ON e.EnrollmentID = r.EnrollmentID WHERE e.CourseID = 1 AND r.Rating = 4.0;
UPDATE r SET Rating = 5.0, Status = ''Visible'' FROM dbo.COURSE_REVIEW AS r JOIN dbo.ENROLLMENT AS e ON e.EnrollmentID = r.EnrollmentID WHERE e.CourseID = 3 AND r.Status = ''Hidden'';
CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics ;
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''1:6/1/16.7/4/4.8 3:3/0/0.0/3/4.8 2:5/2/40.0/3/3.5 4:1/0/0.0/1/3.0 5:2/1/50.0/1/2.5'' THROW 59999, @got, 1;';
-- Added 3 Dec 2026 after the project review of that day. L4: the widest period a DATE can hold
-- must not overflow when the procedure works out the end of @ToDate. L3: a title that really holds
-- %, _, [ and \ is found when the keyword holds them, the backslash case included, so dropping any
-- REPLACE of the keyword makes a case fail. Course 9001 is built inside the case and rolled back.
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: FromDate 1 Jan 0001 and ToDate 31 Dec 9999, the widest DATE range, keep every enrollment without an overflow',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @FromDate = ''0001-01-01'', @ToDate = ''9999-12-31'';
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''3:3/0/0.0/2/4.8 1:6/1/16.7/4/4.5 2:5/2/40.0/3/3.5 4:1/0/0.0/1/3.0 5:2/1/50.0/1/2.5'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: the keywords 100%, a_b, [x], C:\t and C:\ find only course 9001, whose title holds them as text',
    @Sql = N'SET IDENTITY_INSERT dbo.COURSE ON;
INSERT INTO dbo.COURSE (CourseID, Title, Language, Status, CreatedAt, CategoryID) VALUES
    (9001, N''Save 100% on a_b [x] in C:\temp or C:\'', N''English'', ''Draft'', ''2026-11-01 08:00:00'', 5);
SET IDENTITY_INSERT dbo.COURSE OFF;
CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''100%'';
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''a_b'';
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''[x]'';
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''C:\t'';
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''C:\'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #r), N'''');
IF @got <> N''9001,9001,9001,9001,9001'' THROW 59999, @got, 1;';

-- Review of section 2.3 by role D (B30 step 2, 3 Dec 2026). Each case below tries an input the cases
-- above did not. Two of them fail on purpose as evidence (see btl2/docs/giai-thich/muc-2-3.md):
-- a keyword longer than 100 characters is cut without a word, and MinAvgRating 10 or more stops with
-- a type conversion error instead of 52013.

-- Search: @Keyword is NVARCHAR(100). A longer keyword is cut to its first 100 characters before
-- the procedure sees it, the same silent cut that @SortDir VARCHAR(20) was widened to avoid. Course
-- 9001 holds only those first 100 characters, so it must not match the whole keyword.
EXEC test.ExpectOk
    @Case = N'2.3 Search: a keyword of 101 characters is not cut to 100, so a title holding only its first 100 characters is not found',
    @Sql = N'SET IDENTITY_INSERT dbo.COURSE ON;
INSERT INTO dbo.COURSE (CourseID, Title, Language, Status, CreatedAt, CategoryID) VALUES
    (9001, REPLICATE(N''Database '', 12), N''English'', ''Draft'', ''2026-11-01 08:00:00'', 5);
SET IDENTITY_INSERT dbo.COURSE OFF;
DECLARE @k NVARCHAR(200) = LEFT(REPLICATE(N''Database '', 12), 100) + N''#'';
CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = @k;
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #r), N'''');
IF @got <> N'''' THROW 59999, @got, 1;';

-- Search: inputs not tried above.
EXEC test.ExpectOk
    @Case = N'2.3 Search: category 2 (Business) returns courses 4 and 8 of its subcategory 7',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @CategoryID = 2;
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY CourseID) FROM #r), N'''');
IF @got <> N''4,8'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: lower case values (status live, sortBy title, sortDir asc) are taken as Live, Title, ASC',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Status = ''live'', @SortBy = ''title'', @SortDir = ''asc'';
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #r), N'''');
IF @got <> N''4,2,3,1'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: a Draft course without an owner row is listed with OwnerID NULL (LEFT JOIN of TEACHES)',
    @Sql = N'SET IDENTITY_INSERT dbo.COURSE ON;
INSERT INTO dbo.COURSE (CourseID, Title, Language, Status, CreatedAt, CategoryID) VALUES
    (9001, N''Ownerless test course'', N''English'', ''Draft'', ''2026-11-01 08:00:00'', 5);
SET IDENTITY_INSERT dbo.COURSE OFF;
CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = N''Ownerless'';
IF NOT EXISTS (SELECT 1 FROM #r WHERE CourseID = 9001 AND OwnerID IS NULL AND OwnerName IS NULL AND CategoryName = N''Databases'')
    THROW 59999, N''Course 9001 is missing or has an owner.'', 1;';

-- Statistics: @MinAvgRating is DECIMAL(2,1), so it holds -9.9 to 9.9. A value of 10 or more fails
-- while the value is converted, before the check that raises 52013 can run. The API refuses such a
-- value with 400 first, so only a direct EXEC (a demo, a question at the oral exam) meets it.
EXEC test.ExpectError
    @Case = N'2.3 Statistics blocked: MinAvgRating 10 is above 5.0 and gets 52013, not a conversion error',
    @Sql = N'EXEC dbo.usp_Course_Statistics @MinAvgRating = 10;',
    @ErrorNumber = 52013, @MessageContains = N'MinAvgRating must be between 1.0 and 5.0.';

-- Statistics: edges not tried above.
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: MinAvgRating at the edges, 1.0 keeps the five courses and 5.0 keeps none',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @MinAvgRating = 1.0;
DECLARE @low NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
DELETE FROM #s;
INSERT INTO #s EXEC dbo.usp_Course_Statistics @MinAvgRating = 5.0;
DECLARE @high NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @low <> N''3,1,2,4,5'' OR @high <> N'''' THROW 59999, @low, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: FromDate equal to ToDate (20 Oct) keeps the one enrollment of that day',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @FromDate = ''2026-10-20'', @ToDate = ''2026-10-20'';
DECLARE @got NVARCHAR(1000) = COALESCE((SELECT STRING_AGG(CONCAT(CourseID, N'':'', EnrollmentCount, N''/'', CompletedCount, N''/'', CompletionRate, N''/'', ReviewCount, N''/'', COALESCE(CAST(AverageRating AS NVARCHAR(5)), N''NULL'')), N'' '') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''2:1/0/0.0/0/NULL'' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Statistics: MinEnrollments NULL is taken as 1',
    @Sql = N'CREATE TABLE #s (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), CategoryName NVARCHAR(100), Status VARCHAR(20),
    EnrollmentCount INT, CompletedCount INT, CompletionRate DECIMAL(5,1), ReviewCount INT, AverageRating DECIMAL(2,1));
INSERT INTO #s EXEC dbo.usp_Course_Statistics @MinEnrollments = NULL;
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #s), N'''');
IF @got <> N''3,1,2,4,5'' THROW 59999, @got, 1;';
-- Cases added by role A on 5 Dec 2026 with the fix of the two FAIL cases above (@Keyword widened to
-- NVARCHAR(4000), @MinAvgRating to DECIMAL(38,2)). They guard the edges the fix itself creates: LIKE
-- refuses a pattern longer than 4000 characters with error 8152, and the wider keyword must still
-- find a course that really holds it.
EXEC test.ExpectOk
    @Case = N'2.3 Search: a keyword of 1000 and one of 2500 characters, every one escaped, return no course and no error',
    @Sql = N'CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
DECLARE @k NVARCHAR(4000) = REPLICATE(N''_'', 1000);
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = @k;
SET @k = REPLICATE(N''_'', 2500);
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = @k;
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #r), N'''');
IF @got <> N'''' THROW 59999, @got, 1;';
EXEC test.ExpectOk
    @Case = N'2.3 Search: a keyword of 120 characters that the subtitle of course 9002 holds finds that course',
    @Sql = N'SET IDENTITY_INSERT dbo.COURSE ON;
INSERT INTO dbo.COURSE (CourseID, Title, Subtitle, Language, Status, CreatedAt, CategoryID) VALUES
    (9002, N''Long subtitle test course'', REPLICATE(N''Keyword '', 18), N''English'', ''Draft'', ''2026-11-01 08:00:00'', 5);
SET IDENTITY_INSERT dbo.COURSE OFF;
DECLARE @k NVARCHAR(4000) = LEFT(REPLICATE(N''Keyword '', 18), 119);
CREATE TABLE #r (Pos INT IDENTITY(1,1), CourseID INT, Title NVARCHAR(120), Subtitle NVARCHAR(160), Level VARCHAR(20), Language NVARCHAR(40), Status VARCHAR(20),
    CategoryID INT, CategoryName NVARCHAR(100), ParentCategoryName NVARCHAR(100), OwnerID INT, OwnerName NVARCHAR(110), CreatedAt DATETIME2(0), PublishedAt DATETIME2(0));
INSERT INTO #r EXEC dbo.usp_Course_Search @Keyword = @k;
DECLARE @got NVARCHAR(400) = COALESCE((SELECT STRING_AGG(CAST(CourseID AS NVARCHAR(10)), N'','') WITHIN GROUP (ORDER BY Pos) FROM #r), N'''');
IF LEN(@k) <> 119 OR @got <> N''9002'' THROW 59999, @got, 1;';
EXEC test.ExpectError
    @Case = N'2.3 Statistics blocked: MinAvgRating -10 is below 1.0 and gets 52013, not a conversion error',
    @Sql = N'EXEC dbo.usp_Course_Statistics @MinAvgRating = -10;',
    @ErrorNumber = 52013, @MessageContains = N'MinAvgRating must be between 1.0 and 5.0.';
EXEC test.ExpectError
    @Case = N'2.3 Statistics blocked: MinAvgRating 5.01 is above 5.0 and is not rounded down to it',
    @Sql = N'EXEC dbo.usp_Course_Statistics @MinAvgRating = 5.01;',
    @ErrorNumber = 52013, @MessageContains = N'MinAvgRating must be between 1.0 and 5.0.';
GO
