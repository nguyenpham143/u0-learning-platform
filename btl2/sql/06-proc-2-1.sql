-- Serves: Assignment 2, section 2.1, usp_Course_Insert, usp_Course_Update, usp_Course_Delete (spec 8.1).
-- Author: role B, task B21 (written ahead by role A on 30 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- The three procedures are the only way the application writes to COURSE (spec 9.1). Each one checks
-- its input in the order of spec 8.1.2 or 8.1.4, stops at the first problem and raises it with THROW,
-- so the message names one specific issue. Checks run before the transaction opens; the writes run
-- inside TRY with one transaction, and CATCH rolls back and raises the error again. That way an
-- error of a trigger (R03, R06, R20) reaches the caller with its own number 5000n.
--
-- Text parameters are NVARCHAR(4000) although the columns are shorter. A parameter declared
-- NVARCHAR(120) would cut a longer title without any error, and the length check would never see it.
--
-- @ActorInstructorID is the instructor who performs the action; the application sends the one chosen
-- in "Acting as instructor" (spec 9.3). Any instructor who teaches the course may edit its content.
-- Only the owner may change its status or delete it.
GO

-- Checks of the columns that Insert and Update share (51001 to 51007), kept in one place so both
-- procedures always apply the same rules. It also cleans the values: Title and Language lose the
-- spaces around them, a blank Subtitle or Description becomes NULL, and Level takes its canonical
-- spelling. The cleaned values go back through the OUTPUT parameters.
CREATE OR ALTER PROCEDURE dbo.usp_Course_CheckFields
    @Title NVARCHAR(4000) OUTPUT, @Subtitle NVARCHAR(4000) OUTPUT, @Description NVARCHAR(MAX) OUTPUT,
    @Level VARCHAR(50) OUTPUT, @Language NVARCHAR(4000) OUTPUT, @CategoryID INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Msg NVARCHAR(2048), @CanonicalLevel VARCHAR(20), @CategoryFound BIT = 0,
            @CategoryName NVARCHAR(100), @ParentCategoryID INT;

    SET @Title = TRIM(@Title);
    SET @Subtitle = NULLIF(TRIM(@Subtitle), N'');
    IF @Description IS NOT NULL AND LEN(TRIM(@Description)) = 0 SET @Description = NULL;
    SET @Language = TRIM(@Language);

    IF @Title IS NULL OR LEN(@Title) = 0
    BEGIN
        ;THROW 51001, N'Course title is required.', 1;
    END
    IF LEN(@Title) < 5 OR LEN(@Title) > 120
    BEGIN
        SET @Msg = CONCAT(N'Course title must be 5 to 120 characters (got ', LEN(@Title), N').');
        THROW 51002, @Msg, 1;
    END
    IF LEN(@Subtitle) > 160
    BEGIN
        SET @Msg = CONCAT(N'Course subtitle must be at most 160 characters (got ', LEN(@Subtitle), N').');
        THROW 51003, @Msg, 1;
    END
    IF @Level IS NOT NULL
    BEGIN
        SELECT @CanonicalLevel = v.Value
        FROM (VALUES ('Beginner'), ('Intermediate'), ('Expert'), ('All Levels')) AS v(Value)
        WHERE v.Value = @Level;
        IF @CanonicalLevel IS NULL
        BEGIN
            SET @Msg = CONCAT(N'Level ''', @Level, N''' is not valid. Use Beginner, Intermediate, Expert or All Levels.');
            THROW 51004, @Msg, 1;
        END
        SET @Level = @CanonicalLevel;
    END
    IF @Language IS NULL OR LEN(@Language) = 0
    BEGIN
        ;THROW 51005, N'Course language is required.', 1;
    END
    IF LEN(@Language) > 40
    BEGIN
        SET @Msg = CONCAT(N'Course language must be at most 40 characters (got ', LEN(@Language), N').');
        THROW 51005, @Msg, 1;
    END

    SELECT @CategoryFound = 1, @CategoryName = Name, @ParentCategoryID = ParentCategoryID
    FROM dbo.CATEGORY WHERE CategoryID = @CategoryID;
    IF @CategoryID IS NULL
    BEGIN
        ;THROW 51006, N'Course category is required. Choose a subcategory.', 1;
    END
    IF @CategoryFound = 0
    BEGIN
        SET @Msg = CONCAT(N'Category ', @CategoryID, N' does not exist.');
        THROW 51006, @Msg, 1;
    END
    IF @ParentCategoryID IS NULL
    BEGIN
        SET @Msg = CONCAT(N'Category ''', @CategoryName, N''' is a top-level category. Choose one of its subcategories.');
        THROW 51007, @Msg, 1;
    END
END;
GO

-- Creates a course in Draft and makes @OwnerInstructorID its owner in the same transaction, so a
-- course never exists without an owner (constraint 3). The new key comes back in @NewCourseID.
CREATE OR ALTER PROCEDURE dbo.usp_Course_Insert
    @Title NVARCHAR(4000), @Subtitle NVARCHAR(4000) = NULL, @Description NVARCHAR(MAX) = NULL,
    @Level VARCHAR(50) = NULL, @Language NVARCHAR(4000), @CategoryID INT,
    @OwnerInstructorID INT, @NewCourseID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @Msg NVARCHAR(2048), @AccountStatus VARCHAR(20), @Now DATETIME2(0) = SYSDATETIME();
    SET @NewCourseID = NULL;

    EXEC dbo.usp_Course_CheckFields @Title OUTPUT, @Subtitle OUTPUT, @Description OUTPUT, @Level OUTPUT, @Language OUTPUT, @CategoryID;

    SELECT @AccountStatus = u.Status
    FROM dbo.INSTRUCTOR AS i
    JOIN dbo.USER_ACCOUNT AS u ON u.UserID = i.UserID
    WHERE i.UserID = @OwnerInstructorID;
    IF @OwnerInstructorID IS NULL
    BEGIN
        ;THROW 51010, N'Course owner is required.', 1;
    END
    IF @AccountStatus IS NULL
    BEGIN
        SET @Msg = CONCAT(N'User ', @OwnerInstructorID, N' is not an instructor.');
        THROW 51010, @Msg, 1;
    END
    IF @AccountStatus <> 'Active'
    BEGIN
        SET @Msg = CONCAT(N'Instructor ', @OwnerInstructorID, N' cannot create courses while the account is ', @AccountStatus, N'.');
        THROW 51011, @Msg, 1;
    END
    -- The database collation ignores letter case, so 'SQL basics' and 'sql BASICS' are the same title.
    IF EXISTS (SELECT 1
               FROM dbo.COURSE AS c
               JOIN dbo.TEACHES AS t ON t.CourseID = c.CourseID AND t.IsOwner = 1
               WHERE t.InstructorID = @OwnerInstructorID AND c.Title = @Title)
    BEGIN
        SET @Msg = CONCAT(N'Instructor ', @OwnerInstructorID, N' already owns a course titled ''', @Title, N'''.');
        THROW 51008, @Msg, 1;
    END

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO dbo.COURSE (Title, Subtitle, Description, Level, Language, Status, CreatedAt, PublishedAt, CategoryID)
        VALUES (@Title, @Subtitle, @Description, @Level, @Language, 'Draft', @Now, NULL, @CategoryID);
        SET @NewCourseID = SCOPE_IDENTITY();
        INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible)
        VALUES (@OwnerInstructorID, @NewCourseID, @Now, 1, 1);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @NewCourseID = NULL;
        THROW;
    END CATCH
END;
GO

-- Overwrites every column it receives; an optional column that receives NULL is cleared. A change
-- of @Status follows the table of spec 8.1.3:
--   Draft        to Draft or In Review
--   Needs Fixes  to Needs Fixes or In Review
--   In Review    cannot be edited at all until an administrator decides (51021)
--   Live         to Live or Unpublished
--   Unpublished  to Unpublished or Live
-- Sending a course for review (to In Review) also adds an open PUBLICATION_REVIEW row. The R06
-- trigger then checks the publication requirements, and going back to Live is checked by R20.
-- PublishedAt is never written here, so it keeps the day the course first went Live.
CREATE OR ALTER PROCEDURE dbo.usp_Course_Update
    @CourseID INT, @ActorInstructorID INT, @Title NVARCHAR(4000), @Subtitle NVARCHAR(4000) = NULL,
    @Description NVARCHAR(MAX) = NULL, @Level VARCHAR(50) = NULL, @Language NVARCHAR(4000),
    @CategoryID INT, @Status VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @Msg NVARCHAR(2048), @OldStatus VARCHAR(20), @NewStatus VARCHAR(20), @OwnerID INT,
            @Allowed NVARCHAR(60), @Now DATETIME2(0) = SYSDATETIME();

    IF @CourseID IS NULL
    BEGIN
        ;THROW 51020, N'Course ID is required.', 1;
    END
    SELECT @OldStatus = Status FROM dbo.COURSE WHERE CourseID = @CourseID;
    IF @OldStatus IS NULL
    BEGIN
        SET @Msg = CONCAT(N'Course ', @CourseID, N' does not exist.');
        THROW 51020, @Msg, 1;
    END
    IF @ActorInstructorID IS NULL
    BEGIN
        SET @Msg = CONCAT(N'An acting instructor is required to edit course ', @CourseID, N'.');
        THROW 51012, @Msg, 1;
    END
    IF NOT EXISTS (SELECT 1 FROM dbo.TEACHES WHERE CourseID = @CourseID AND InstructorID = @ActorInstructorID)
    BEGIN
        SET @Msg = CONCAT(N'Instructor ', @ActorInstructorID, N' does not teach course ', @CourseID, N'.');
        THROW 51012, @Msg, 1;
    END
    IF @OldStatus = 'In Review'
    BEGIN
        SET @Msg = CONCAT(N'Course ', @CourseID, N' is in review and cannot be edited until an administrator decides.');
        THROW 51021, @Msg, 1;
    END

    EXEC dbo.usp_Course_CheckFields @Title OUTPUT, @Subtitle OUTPUT, @Description OUTPUT, @Level OUTPUT, @Language OUTPUT, @CategoryID;

    SELECT @OwnerID = InstructorID FROM dbo.TEACHES WHERE CourseID = @CourseID AND IsOwner = 1;
    IF EXISTS (SELECT 1
               FROM dbo.COURSE AS c
               JOIN dbo.TEACHES AS t ON t.CourseID = c.CourseID AND t.IsOwner = 1
               WHERE t.InstructorID = @OwnerID AND c.CourseID <> @CourseID AND c.Title = @Title)
    BEGIN
        SET @Msg = CONCAT(N'Instructor ', @OwnerID, N' already owns a course titled ''', @Title, N'''.');
        THROW 51008, @Msg, 1;
    END

    SELECT @NewStatus = v.Value
    FROM (VALUES ('Draft'), ('In Review'), ('Needs Fixes'), ('Live'), ('Unpublished')) AS v(Value)
    WHERE v.Value = @Status;
    IF @Status IS NULL
    BEGIN
        ;THROW 51022, N'Course status is required.', 1;
    END
    IF @NewStatus IS NULL
    BEGIN
        SET @Msg = CONCAT(N'Status ''', @Status, N''' is not valid. Use Draft, In Review, Needs Fixes, Live or Unpublished.');
        THROW 51022, @Msg, 1;
    END
    IF @NewStatus <> @OldStatus AND (@OwnerID IS NULL OR @ActorInstructorID <> @OwnerID)
    BEGIN
        SET @Msg = CONCAT(N'Only the owner of course ', @CourseID, N' can change its status.');
        THROW 51013, @Msg, 1;
    END
    IF NOT (@NewStatus = @OldStatus
            OR (@OldStatus IN ('Draft', 'Needs Fixes') AND @NewStatus = 'In Review')
            OR (@OldStatus = 'Live' AND @NewStatus = 'Unpublished')
            OR (@OldStatus = 'Unpublished' AND @NewStatus = 'Live'))
    BEGIN
        SET @Allowed = CASE @OldStatus
                           WHEN 'Draft'       THEN N'Draft, In Review'
                           WHEN 'Needs Fixes' THEN N'Needs Fixes, In Review'
                           WHEN 'Live'        THEN N'Live, Unpublished'
                           ELSE N'Unpublished, Live'
                       END;
        SET @Msg = CONCAT(N'Course ', @CourseID, N' cannot move from ', @OldStatus, N' to ', @NewStatus,
                          N'. Allowed: ', @Allowed, N'.');
        THROW 51023, @Msg, 1;
    END

    BEGIN TRY
        BEGIN TRANSACTION;
        IF @NewStatus = 'In Review' AND @OldStatus <> 'In Review'
            INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES (@Now, @CourseID);
        UPDATE dbo.COURSE
        SET Title = @Title, Subtitle = @Subtitle, Description = @Description, Level = @Level,
            Language = @Language, CategoryID = @CategoryID, Status = @NewStatus
        WHERE CourseID = @CourseID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Why a course can be deleted at all: an instructor needs to clear a draft that was abandoned or
-- created by mistake, so the catalogue and the instructor's own list do not fill up with dead rows.
--
-- When deletion is allowed: only the owner may delete, and only a Draft course that has no learner
-- and no publication review.
--
-- When it is not, and why (checked in this order, so the message gives the root reason):
--   51032  the course has enrollments. It carries the learning history, reviews and questions of
--          other people, and deleting it would destroy their data.
--   51033  the course has publication reviews. They are the record of what the administrators
--          decided, and that record must stay.
--   51031  the course is not Draft. An instructor who wants a Live course out of the catalogue
--          unpublishes it instead (usp_Course_Update, Live to Unpublished), which keeps every row.
--
-- A course that passes these checks has no learning data, so only its content goes: answer options,
-- questions, quizzes, lessons and modules, in that order because of the foreign keys, then the
-- course itself. Its outcomes, requirements, topics and teaching rows follow by ON DELETE CASCADE
-- (decision D9). Everything happens in one transaction.
CREATE OR ALTER PROCEDURE dbo.usp_Course_Delete @CourseID INT, @ActorInstructorID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @Msg NVARCHAR(2048), @Status VARCHAR(20), @Count INT;

    IF @CourseID IS NULL
    BEGIN
        ;THROW 51030, N'Course ID is required.', 1;
    END
    SELECT @Status = Status FROM dbo.COURSE WHERE CourseID = @CourseID;
    IF @Status IS NULL
    BEGIN
        SET @Msg = CONCAT(N'Course ', @CourseID, N' does not exist.');
        THROW 51030, @Msg, 1;
    END
    IF @ActorInstructorID IS NULL
       OR NOT EXISTS (SELECT 1 FROM dbo.TEACHES
                      WHERE CourseID = @CourseID AND InstructorID = @ActorInstructorID AND IsOwner = 1)
    BEGIN
        SET @Msg = CONCAT(N'Only the owner of course ', @CourseID, N' can delete it.');
        THROW 51034, @Msg, 1;
    END
    SELECT @Count = COUNT(*) FROM dbo.ENROLLMENT WHERE CourseID = @CourseID;
    IF @Count > 0
    BEGIN
        SET @Msg = CONCAT(N'Course ', @CourseID, N' has ', @Count, N' enrollments. A course with learners cannot be deleted.');
        THROW 51032, @Msg, 1;
    END
    SELECT @Count = COUNT(*) FROM dbo.PUBLICATION_REVIEW WHERE CourseID = @CourseID;
    IF @Count > 0
    BEGIN
        SET @Msg = CONCAT(N'Course ', @CourseID, N' has ', @Count, N' publication reviews in its history and cannot be deleted.');
        THROW 51033, @Msg, 1;
    END
    IF @Status <> 'Draft'
    BEGIN
        SET @Msg = CONCAT(N'Course ', @CourseID, N' is ', @Status, N'. Only Draft courses can be deleted; unpublish a Live course instead.');
        THROW 51031, @Msg, 1;
    END

    BEGIN TRY
        BEGIN TRANSACTION;
        DELETE o FROM dbo.ANSWER_OPTION AS o JOIN dbo.QUIZ AS q ON q.QuizID = o.QuizID WHERE q.CourseID = @CourseID;
        DELETE n FROM dbo.QUIZ_QUESTION AS n JOIN dbo.QUIZ AS q ON q.QuizID = n.QuizID WHERE q.CourseID = @CourseID;
        DELETE FROM dbo.QUIZ WHERE CourseID = @CourseID;
        DELETE FROM dbo.LESSON WHERE CourseID = @CourseID;
        DELETE FROM dbo.MODULE WHERE CourseID = @CourseID;
        DELETE FROM dbo.COURSE WHERE CourseID = @CourseID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
