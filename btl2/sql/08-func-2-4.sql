-- Serves: Assignment 2, section 2.4, fn_LearningStreakDays and fn_EnrollmentCompletionCheck (spec 8.5).
-- Author: role E, task B24 (written ahead by role A on 30 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Two scalar functions that answer two different questions about a learner. SQL Server does not
-- allow THROW inside a function, so each function checks its parameters first and reports a wrong
-- one through its return value: a negative number for the streak, the prefix 'Invalid input: ' for
-- the completion check. Screen 3.3 turns those values into messages.
GO

-- How many days in a row, counted back from @AsOfDate, did the learner complete at least one lesson?
-- Returns -1 when @LearnerID is NULL or is not a learner, and -2 when @AsOfDate is NULL.
--
-- Why a cursor: the question compares every day with the day read just before it. The cursor reads
-- the distinct days with a completed lesson, over all enrollments of the learner, from @AsOfDate
-- backwards. The first day must be @AsOfDate or the day before; a learner who has not studied yet
-- today keeps the streak that ended yesterday. Every next day must be exactly one day earlier than
-- the previous one, and the loop stops at the first gap. A single SUM or COUNT cannot express that.
CREATE OR ALTER FUNCTION dbo.fn_LearningStreakDays (@LearnerID INT, @AsOfDate DATE)
RETURNS INT
AS
BEGIN
    IF @LearnerID IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.LEARNER WHERE UserID = @LearnerID)
        RETURN -1;
    IF @AsOfDate IS NULL
        RETURN -2;

    DECLARE @Streak INT = 0, @Day DATE, @ExpectedDay DATE;
    DECLARE DayCursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT DISTINCT CAST(p.CompletedAt AS DATE) AS CompletedDay
        FROM dbo.LESSON_PROGRESS AS p
        JOIN dbo.ENROLLMENT AS e ON e.EnrollmentID = p.EnrollmentID
        WHERE e.LearnerID = @LearnerID
          AND p.CompletionStatus = 'Completed'
          AND CAST(p.CompletedAt AS DATE) <= @AsOfDate
        ORDER BY CompletedDay DESC;

    OPEN DayCursor;
    FETCH NEXT FROM DayCursor INTO @Day;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF @Streak = 0
        BEGIN
            -- The most recent day: older than yesterday means the streak is already broken.
            IF @Day < DATEADD(DAY, -1, @AsOfDate) BREAK;
        END
        ELSE IF @Day <> @ExpectedDay
            BREAK;
        SET @Streak = @Streak + 1;
        SET @ExpectedDay = DATEADD(DAY, -1, @Day);
        FETCH NEXT FROM DayCursor INTO @Day;
    END
    CLOSE DayCursor;
    DEALLOCATE DayCursor;
    RETURN @Streak;
END;
GO

-- Can this enrollment be marked Completed, and if not, what is missing in which module?
-- The result starts with one of three prefixes, which screen 3.3 uses to pick a colour:
--   'Invalid input: '  @EnrollmentID is NULL or does not exist.
--   'Not eligible: '   the enrollment is Withdrawn, the course has no lesson, or something is
--                      missing; then every unfinished module is listed as
--                      Module {DisplayOrder} '{Title}': {done}/{total} lessons, {passed}/{tests} practice tests passed;
--   'Eligible: '       every lesson is completed and every practice test is passed, with the totals.
--
-- Why a cursor: the answer is built module by module, in DisplayOrder. For each module the loop
-- counts its lessons, the lessons this enrollment completed, its practice tests and the practice
-- tests with at least one passed attempt of this enrollment. An IF then decides whether the module
-- goes into the text. Passed is read as stored by the triggers of section 2.2.2, so the scoring
-- rule is not repeated here.
CREATE OR ALTER FUNCTION dbo.fn_EnrollmentCompletionCheck (@EnrollmentID INT)
RETURNS NVARCHAR(1000)
AS
BEGIN
    DECLARE @Status VARCHAR(20), @CourseID INT;
    IF @EnrollmentID IS NULL
        RETURN N'Invalid input: EnrollmentID is required.';
    SELECT @Status = Status, @CourseID = CourseID FROM dbo.ENROLLMENT WHERE EnrollmentID = @EnrollmentID;
    IF @CourseID IS NULL
        RETURN CONCAT(N'Invalid input: enrollment ', @EnrollmentID, N' does not exist.');
    IF @Status = 'Withdrawn'
        RETURN CONCAT(N'Not eligible: enrollment ', @EnrollmentID, N' is Withdrawn.');

    DECLARE @ModuleNo SMALLINT, @DisplayOrder SMALLINT, @Title NVARCHAR(120),
            @Lessons INT, @Done INT, @Tests INT, @Passed INT,
            @TotalLessons INT = 0, @TotalDone INT = 0, @TotalTests INT = 0, @TotalPassed INT = 0,
            @Missing NVARCHAR(MAX) = N'';
    DECLARE ModuleCursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT ModuleNo, DisplayOrder, Title
        FROM dbo.MODULE
        WHERE CourseID = @CourseID
        ORDER BY DisplayOrder;

    OPEN ModuleCursor;
    FETCH NEXT FROM ModuleCursor INTO @ModuleNo, @DisplayOrder, @Title;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SELECT @Lessons = COUNT(*), @Done = COUNT(p.LessonID)
        FROM dbo.LESSON AS l
        LEFT JOIN dbo.LESSON_PROGRESS AS p
               ON p.LessonID = l.LessonID AND p.EnrollmentID = @EnrollmentID AND p.CompletionStatus = 'Completed'
        WHERE l.CourseID = @CourseID AND l.ModuleNo = @ModuleNo;

        SELECT @Tests = COUNT(*)
        FROM dbo.QUIZ AS q
        WHERE q.CourseID = @CourseID AND q.ModuleNo = @ModuleNo AND q.QuizType = 'Practice Test';

        SELECT @Passed = COUNT(*)
        FROM dbo.QUIZ AS q
        WHERE q.CourseID = @CourseID AND q.ModuleNo = @ModuleNo AND q.QuizType = 'Practice Test'
          AND EXISTS (SELECT 1 FROM dbo.QUIZ_ATTEMPT AS a
                      WHERE a.QuizID = q.QuizID AND a.EnrollmentID = @EnrollmentID AND a.Passed = 1);

        IF @Done < @Lessons OR @Passed < @Tests
            SET @Missing = CONCAT(@Missing, N'Module ', @DisplayOrder, N' ''', @Title, N''': ', @Done, N'/', @Lessons,
                                  N' lessons, ', @Passed, N'/', @Tests, N' practice tests passed; ');

        SET @TotalLessons = @TotalLessons + @Lessons;
        SET @TotalDone = @TotalDone + @Done;
        SET @TotalTests = @TotalTests + @Tests;
        SET @TotalPassed = @TotalPassed + @Passed;
        FETCH NEXT FROM ModuleCursor INTO @ModuleNo, @DisplayOrder, @Title;
    END
    CLOSE ModuleCursor;
    DEALLOCATE ModuleCursor;

    IF @TotalLessons = 0
        RETURN CONCAT(N'Not eligible: course ', @CourseID, N' has no lessons.');
    IF @Missing <> N''
        RETURN LEFT(CONCAT(N'Not eligible: ', @Missing), 1000);
    RETURN CONCAT(N'Eligible: ', @TotalDone, N'/', @TotalLessons, N' lessons completed, ',
                  @TotalPassed, N'/', @TotalTests, N' practice tests passed.');
END;
GO
