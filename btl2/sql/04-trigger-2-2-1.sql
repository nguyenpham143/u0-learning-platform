-- Serves: Assignment 2, section 2.2.1, trigger for R06 (spec 8.2).
-- Author: role A, task B19 (name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Constraint 6 (section 1.3): a course submitted for publication review has at least 5 lessons in
-- its modules, at least 15 minutes of Video lessons and at least 4 learning outcomes. Decision D4:
-- the condition must hold during the whole time the course is In Review or Live, not only at the
-- moment it is sent, otherwise deleting a lesson right after sending would break it.
--
-- Which statements can break it (the question section 2.2.1 asks), and who checks them:
--
-- | Table                   | Statement                                              | Why it can break R06                                   | Trigger                                              |
-- | COURSE                  | UPDATE Status to In Review or Live; INSERT with it      | A course that is not ready reaches a status that needs it | trg_COURSE_R06_PublicationRequirements             |
-- | PUBLICATION_REVIEW      | INSERT; UPDATE CourseID                                | A course that is not ready is sent for review, or a submission is moved onto it | trg_PUBLICATION_REVIEW_R06_PublicationRequirements |
-- | LESSON                  | DELETE                                                 | An In Review or Live course drops below 5 lessons or 15 video minutes | trg_LESSON_R06_PublicationRequirements |
-- | LESSON                  | UPDATE DurationMinutes, ContentType, CourseID, ModuleNo | Fewer video minutes, a video turned into an article, a lesson moved away | trg_LESSON_R06_PublicationRequirements |
-- | COURSE_LEARNING_OUTCOME | DELETE, UPDATE                                         | An In Review or Live course drops below 4 outcomes     | trg_COURSE_LEARNING_OUTCOME_R06_PublicationRequirements |
--
-- Not checked, because they cannot break it: INSERT on LESSON or COURSE_LEARNING_OUTCOME (numbers
-- only grow), DELETE on MODULE (its foreign key blocks it while the module has lessons), UPDATE of
-- other COURSE columns (the three numbers do not change).
--
-- All four triggers read vw_CoursePublicationCheck (02-view-2-2-1.sql), follow spec 5.5 (AFTER, set
-- based, THROW 50006 without ROLLBACK) and report the first course that fails, with its numbers.
GO

-- COURSE: a row written with Status In Review or Live must meet the requirements.
CREATE OR ALTER TRIGGER dbo.trg_COURSE_R06_PublicationRequirements
ON dbo.COURSE AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(Status) RETURN;
    DECLARE @CourseID INT, @Title NVARCHAR(120), @Lessons INT, @Minutes INT, @Outcomes INT;
    SELECT TOP (1) @CourseID = i.CourseID, @Title = i.Title,
           @Lessons = v.LessonCount, @Minutes = v.VideoMinutes, @Outcomes = v.OutcomeCount
    FROM inserted AS i
    JOIN dbo.vw_CoursePublicationCheck AS v ON v.CourseID = i.CourseID
    WHERE i.Status IN ('In Review', 'Live') AND v.MeetsRequirements = 0
    ORDER BY i.CourseID;
    IF @CourseID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R06: Course ', @CourseID, N' ''', @Title,
            N''' does not meet the publication requirements: ', @Lessons, N' lessons (minimum 5), ',
            @Minutes, N' video minutes (minimum 15), ', @Outcomes, N' learning outcomes (minimum 4).');
        THROW 50006, @Msg, 1;
    END
END;
GO

-- PUBLICATION_REVIEW: every new row is a submission, whatever the current Status of the course, and
-- moving a submission to another course submits that course. UPDATE(CourseID) is true on INSERT.
CREATE OR ALTER TRIGGER dbo.trg_PUBLICATION_REVIEW_R06_PublicationRequirements
ON dbo.PUBLICATION_REVIEW AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(CourseID) RETURN;
    DECLARE @CourseID INT, @Title NVARCHAR(120), @Lessons INT, @Minutes INT, @Outcomes INT;
    SELECT TOP (1) @CourseID = c.CourseID, @Title = c.Title,
           @Lessons = v.LessonCount, @Minutes = v.VideoMinutes, @Outcomes = v.OutcomeCount
    FROM (SELECT DISTINCT CourseID FROM inserted) AS i
    JOIN dbo.COURSE AS c ON c.CourseID = i.CourseID
    JOIN dbo.vw_CoursePublicationCheck AS v ON v.CourseID = i.CourseID
    WHERE v.MeetsRequirements = 0
    ORDER BY c.CourseID;
    IF @CourseID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R06: Course ', @CourseID, N' ''', @Title,
            N''' does not meet the publication requirements: ', @Lessons, N' lessons (minimum 5), ',
            @Minutes, N' video minutes (minimum 15), ', @Outcomes, N' learning outcomes (minimum 4).');
        THROW 50006, @Msg, 1;
    END
END;
GO

-- LESSON: after a delete or a change of the four columns, every touched course that is In Review
-- or Live must still meet the requirements. deleted holds the old course of a moved lesson.
CREATE OR ALTER TRIGGER dbo.trg_LESSON_R06_PublicationRequirements
ON dbo.LESSON AFTER UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted)
       AND NOT (UPDATE(DurationMinutes) OR UPDATE(ContentType) OR UPDATE(CourseID) OR UPDATE(ModuleNo))
        RETURN;
    DECLARE @CourseID INT, @Title NVARCHAR(120), @Lessons INT, @Minutes INT, @Outcomes INT;
    SELECT TOP (1) @CourseID = c.CourseID, @Title = c.Title,
           @Lessons = v.LessonCount, @Minutes = v.VideoMinutes, @Outcomes = v.OutcomeCount
    FROM (SELECT CourseID FROM deleted UNION SELECT CourseID FROM inserted) AS t
    JOIN dbo.COURSE AS c ON c.CourseID = t.CourseID
    JOIN dbo.vw_CoursePublicationCheck AS v ON v.CourseID = t.CourseID
    WHERE c.Status IN ('In Review', 'Live') AND v.MeetsRequirements = 0
    ORDER BY c.CourseID;
    IF @CourseID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R06: Course ', @CourseID, N' ''', @Title,
            N''' does not meet the publication requirements: ', @Lessons, N' lessons (minimum 5), ',
            @Minutes, N' video minutes (minimum 15), ', @Outcomes, N' learning outcomes (minimum 4).');
        THROW 50006, @Msg, 1;
    END
END;
GO

-- COURSE_LEARNING_OUTCOME: same idea for the outcome count. The join with COURSE also skips a
-- course that is gone, for example when usp_Course_Delete removes a Draft course and ON DELETE
-- CASCADE (D9) removes its outcomes.
CREATE OR ALTER TRIGGER dbo.trg_COURSE_LEARNING_OUTCOME_R06_PublicationRequirements
ON dbo.COURSE_LEARNING_OUTCOME AFTER UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @CourseID INT, @Title NVARCHAR(120), @Lessons INT, @Minutes INT, @Outcomes INT;
    SELECT TOP (1) @CourseID = c.CourseID, @Title = c.Title,
           @Lessons = v.LessonCount, @Minutes = v.VideoMinutes, @Outcomes = v.OutcomeCount
    FROM (SELECT CourseID FROM deleted UNION SELECT CourseID FROM inserted) AS t
    JOIN dbo.COURSE AS c ON c.CourseID = t.CourseID
    JOIN dbo.vw_CoursePublicationCheck AS v ON v.CourseID = t.CourseID
    WHERE c.Status IN ('In Review', 'Live') AND v.MeetsRequirements = 0
    ORDER BY c.CourseID;
    IF @CourseID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R06: Course ', @CourseID, N' ''', @Title,
            N''' does not meet the publication requirements: ', @Lessons, N' lessons (minimum 5), ',
            @Minutes, N' video minutes (minimum 15), ', @Outcomes, N' learning outcomes (minimum 4).');
        THROW 50006, @Msg, 1;
    END
END;
GO
