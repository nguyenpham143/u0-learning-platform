-- Serves: Assignment 2, section 2.3, usp_Course_Search and usp_Course_Statistics (spec 8.4).
-- Author: role D, task B23 (written ahead by role A on 30 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Two procedures that only read. Every parameter is a value of the WHERE or HAVING clause, or picks
-- the ORDER BY, and a parameter left NULL switches its condition off. A wrong parameter is raised
-- with THROW before the query runs.
--   usp_Course_Search      the course list of screen 3.2: joins COURSE (the table of section 2.1),
--                          CATEGORY twice, TEACHES and USER_ACCOUNT, with WHERE and ORDER BY.
--   usp_Course_Statistics  the statistics of screen 3.3: joins COURSE, CATEGORY, ENROLLMENT and
--                          COURSE_REVIEW, with WHERE, GROUP BY, aggregate functions, HAVING and
--                          ORDER BY. It is also the only place that computes COURSE.AverageRating.
GO

-- Lists courses. WHERE has four optional conditions: @Keyword is found in Title or Subtitle,
-- @CategoryID is the category of the course or the parent of that category, @Level and @Status.
-- The characters \, %, _ and [ of the keyword are escaped, so LIKE searches them as plain text.
-- ORDER BY cannot take the column or the direction from a parameter, and one CASE that mixes text
-- and date columns fails on type conversion. So each pair of column and direction has its own CASE,
-- only one of them is not NULL, and CourseID breaks ties. No dynamic SQL is used.
-- @SortDir is wider than its values need, so a longer wrong value is not cut down to DESC.
-- @Keyword is NVARCHAR(4000) for the same reason: a narrower parameter cuts a long keyword without
-- a word and then finds courses that hold only its first part. A keyword longer than 1000
-- characters finds nothing and LIKE is not run for it: Subtitle, the longest column searched, has
-- 160 characters, and LIKE refuses a pattern longer than 4000 (error 8152), which a long keyword
-- with every character escaped would reach.
CREATE OR ALTER PROCEDURE dbo.usp_Course_Search
    @Keyword NVARCHAR(4000) = NULL, @CategoryID INT = NULL, @Level VARCHAR(50) = NULL,
    @Status VARCHAR(50) = NULL, @SortBy VARCHAR(20) = 'CreatedAt', @SortDir VARCHAR(20) = 'DESC'
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Msg NVARCHAR(2048), @Pattern NVARCHAR(2010), @KeywordTooLong BIT = 0;
    SET @SortBy = COALESCE(@SortBy, 'CreatedAt');
    SET @SortDir = COALESCE(@SortDir, 'DESC');

    IF @SortBy NOT IN ('Title', 'CreatedAt', 'PublishedAt', 'Level', 'Status')
    BEGIN
        ;THROW 52001, N'SortBy must be one of Title, CreatedAt, PublishedAt, Level, Status.', 1;
    END
    IF @SortDir NOT IN ('ASC', 'DESC')
    BEGIN
        ;THROW 52002, N'SortDir must be ASC or DESC.', 1;
    END
    IF @Level IS NOT NULL AND @Level NOT IN ('Beginner', 'Intermediate', 'Expert', 'All Levels')
    BEGIN
        SET @Msg = CONCAT(N'Level ''', @Level, N''' is not valid. Use Beginner, Intermediate, Expert or All Levels.');
        THROW 52003, @Msg, 1;
    END
    IF @Status IS NOT NULL AND @Status NOT IN ('Draft', 'In Review', 'Needs Fixes', 'Live', 'Unpublished')
    BEGIN
        SET @Msg = CONCAT(N'Status ''', @Status, N''' is not valid. Use Draft, In Review, Needs Fixes, Live or Unpublished.');
        THROW 52004, @Msg, 1;
    END
    IF @CategoryID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.CATEGORY WHERE CategoryID = @CategoryID)
    BEGIN
        SET @Msg = CONCAT(N'Category ', @CategoryID, N' does not exist.');
        THROW 52005, @Msg, 1;
    END

    SET @Keyword = NULLIF(TRIM(@Keyword), N'');
    IF LEN(@Keyword) > 1000
        SET @KeywordTooLong = 1;
    ELSE IF @Keyword IS NOT NULL
        SET @Pattern = N'%' + REPLACE(REPLACE(REPLACE(REPLACE(@Keyword, N'\', N'\\'), N'%', N'\%'), N'_', N'\_'), N'[', N'\[') + N'%';

    SELECT c.CourseID, c.Title, c.Subtitle, c.Level, c.Language, c.Status, c.CategoryID,
           cat.Name AS CategoryName, parent.Name AS ParentCategoryName,
           t.InstructorID AS OwnerID, u.LastName + N' ' + u.FirstName AS OwnerName,
           c.CreatedAt, c.PublishedAt
    FROM dbo.COURSE AS c
    JOIN dbo.CATEGORY AS cat ON cat.CategoryID = c.CategoryID
    LEFT JOIN dbo.CATEGORY AS parent ON parent.CategoryID = cat.ParentCategoryID
    LEFT JOIN dbo.TEACHES AS t ON t.CourseID = c.CourseID AND t.IsOwner = 1
    LEFT JOIN dbo.USER_ACCOUNT AS u ON u.UserID = t.InstructorID
    WHERE @KeywordTooLong = 0
      AND (@Pattern IS NULL OR c.Title LIKE @Pattern ESCAPE N'\' OR c.Subtitle LIKE @Pattern ESCAPE N'\')
      AND (@CategoryID IS NULL OR c.CategoryID = @CategoryID OR cat.ParentCategoryID = @CategoryID)
      AND (@Level IS NULL OR c.Level = @Level)
      AND (@Status IS NULL OR c.Status = @Status)
    ORDER BY
        CASE WHEN @SortBy = 'Title'       AND @SortDir = 'ASC'  THEN c.Title       END ASC,
        CASE WHEN @SortBy = 'Title'       AND @SortDir = 'DESC' THEN c.Title       END DESC,
        CASE WHEN @SortBy = 'CreatedAt'   AND @SortDir = 'ASC'  THEN c.CreatedAt   END ASC,
        CASE WHEN @SortBy = 'CreatedAt'   AND @SortDir = 'DESC' THEN c.CreatedAt   END DESC,
        CASE WHEN @SortBy = 'PublishedAt' AND @SortDir = 'ASC'  THEN c.PublishedAt END ASC,
        CASE WHEN @SortBy = 'PublishedAt' AND @SortDir = 'DESC' THEN c.PublishedAt END DESC,
        CASE WHEN @SortBy = 'Level'       AND @SortDir = 'ASC'  THEN c.Level       END ASC,
        CASE WHEN @SortBy = 'Level'       AND @SortDir = 'DESC' THEN c.Level       END DESC,
        CASE WHEN @SortBy = 'Status'      AND @SortDir = 'ASC'  THEN c.Status      END ASC,
        CASE WHEN @SortBy = 'Status'      AND @SortDir = 'DESC' THEN c.Status      END DESC,
        c.CourseID;
END;
GO

-- Statistics of the courses that learners can have joined (Live or Unpublished). WHERE keeps the
-- enrollments made from @FromDate to the end of @ToDate (the day of EnrolledAt is compared, so
-- @ToDate 9999-12-31 needs no day added and cannot overflow) and the courses of @CategoryID or of its
-- subcategories. GROUP BY gives one row per course, with the number of enrollments, how many of
-- them are Completed, the completion rate in percent, the number of visible reviews and their
-- average rating. HAVING keeps the courses with at least @MinEnrollments enrollments and, when
-- @MinAvgRating is given, an average rating of at least that value, compared with one decimal as the
-- column shows it (4.75 shows 4.8 and passes 4.8). ORDER BY puts the best average, again as
-- shown, first and a course without any visible review last, so two courses that both show 4.8
-- are ordered by their number of enrollments, then by Title and CourseID so equal rows keep one order.
-- @MinAvgRating is DECIMAL(38,2), much wider than the 1.0 to 5.0 it allows. With DECIMAL(2,1) a value
-- such as 10 stopped on the type conversion (error 8114) before the range check could raise 52013,
-- and 5.01 was rounded to 5.0 and accepted.
-- COURSE_REVIEW is joined with LEFT JOIN and is 1:1 with ENROLLMENT, so a review never repeats an
-- enrollment row and COUNT(*) stays the number of enrollments. ENROLLMENT is joined with an inner
-- join, so a course without enrollments has no row, and @MinEnrollments = 0 returns the same rows as 1.
-- SQL Server prints the warning that NULL values are eliminated by an aggregate. Those NULLs are the
-- enrollments without a visible review, which COUNT(r.ReviewID) and AVG(r.Rating) must skip.
CREATE OR ALTER PROCEDURE dbo.usp_Course_Statistics
    @CategoryID INT = NULL, @FromDate DATE = NULL, @ToDate DATE = NULL,
    @MinEnrollments INT = 1, @MinAvgRating DECIMAL(38,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Msg NVARCHAR(2048);
    SET @MinEnrollments = COALESCE(@MinEnrollments, 1);

    IF @CategoryID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.CATEGORY WHERE CategoryID = @CategoryID)
    BEGIN
        SET @Msg = CONCAT(N'Category ', @CategoryID, N' does not exist.');
        THROW 52005, @Msg, 1;
    END
    IF @FromDate > @ToDate
    BEGIN
        SET @Msg = CONCAT(N'FromDate ', CONVERT(NVARCHAR(10), @FromDate, 23), N' is after ToDate ', CONVERT(NVARCHAR(10), @ToDate, 23), N'.');
        THROW 52011, @Msg, 1;
    END
    IF @MinEnrollments < 0
    BEGIN
        ;THROW 52012, N'MinEnrollments cannot be negative.', 1;
    END
    IF @MinAvgRating < 1.0 OR @MinAvgRating > 5.0
    BEGIN
        ;THROW 52013, N'MinAvgRating must be between 1.0 and 5.0.', 1;
    END

    SELECT c.CourseID, c.Title, cat.Name AS CategoryName, c.Status,
           COUNT(*) AS EnrollmentCount,
           SUM(CASE WHEN e.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedCount,
           CAST(100.0 * SUM(CASE WHEN e.Status = 'Completed' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS CompletionRate,
           COUNT(r.ReviewID) AS ReviewCount,
           CAST(AVG(r.Rating) AS DECIMAL(2,1)) AS AverageRating
    FROM dbo.COURSE AS c
    JOIN dbo.CATEGORY AS cat ON cat.CategoryID = c.CategoryID
    JOIN dbo.ENROLLMENT AS e ON e.CourseID = c.CourseID
    LEFT JOIN dbo.COURSE_REVIEW AS r ON r.EnrollmentID = e.EnrollmentID AND r.Status = 'Visible'
    WHERE c.Status IN ('Live', 'Unpublished')
      AND (@FromDate IS NULL OR e.EnrolledAt >= @FromDate)
      AND (@ToDate IS NULL OR CAST(e.EnrolledAt AS DATE) <= @ToDate)
      AND (@CategoryID IS NULL OR c.CategoryID = @CategoryID OR cat.ParentCategoryID = @CategoryID)
    GROUP BY c.CourseID, c.Title, cat.Name, c.Status
    HAVING COUNT(*) >= @MinEnrollments
       AND (@MinAvgRating IS NULL OR CAST(AVG(r.Rating) AS DECIMAL(2,1)) >= @MinAvgRating)
    ORDER BY CASE WHEN AVG(r.Rating) IS NULL THEN 1 ELSE 0 END,
             CAST(AVG(r.Rating) AS DECIMAL(2,1)) DESC, COUNT(*) DESC, c.Title, c.CourseID;
END;
GO
