-- Serves: Assignment 2, section 1.1, triggers of the Learning cluster: R11, R21, R22 and the three key guard triggers (spec 6).
-- Author: role D, task B17 (written ahead by role A on 28 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Which statements can break each rule, and the trigger that checks them (spec 6, 5.5).
--
-- | Rule       | Table           | Statement that can break it                     | Trigger                              |
-- | R11        | COURSE_REVIEW   | INSERT; UPDATE of EnrollmentID                  | trg_COURSE_REVIEW_R11_Started        |
-- | R11        | LESSON_PROGRESS | DELETE, or UPDATE of EnrollmentID, that takes   | trg_LESSON_PROGRESS_R11_KeepStarted  |
-- |            |                 | the last row away from a reviewed enrollment    |                                      |
-- | R21        | LESSON_PROGRESS | INSERT, UPDATE                                  | trg_LESSON_PROGRESS_R21_SameCourse   |
-- | R22        | QUIZ_ATTEMPT    | INSERT, UPDATE                                  | trg_QUIZ_ATTEMPT_R22_SameCourse      |
-- | R21 to R25 | LESSON          | UPDATE of CourseID                              | trg_LESSON_KeepCourse                |
-- | R21 to R25 | QUIZ            | UPDATE of CourseID                              | trg_QUIZ_KeepCourse                  |
-- | R21 to R25 | ENROLLMENT      | UPDATE of CourseID or LearnerID                 | trg_ENROLLMENT_KeepCourse            |
--
-- R21, R22, R24 and R25 all say that two paths from a row reach the same course. The child side
-- (LESSON_PROGRESS, QUIZ_ATTEMPT, QUIZ_QUESTION, COURSE_QUESTION) is checked by the rule's own
-- trigger. The parent side is closed by the three keep triggers: a lesson, a quiz or an enrollment
-- never changes course, so a child that was right when written stays right (error 50099). Moving
-- a lesson or a quiz between modules of the same course is still allowed.
-- The fourth keep trigger, for COURSE_QUESTION, sits in 03-triggers-interaction.sql (data dictionary v1.10).
-- Not checked because they cannot break the rule: INSERT on LESSON_PROGRESS for R11 (it only adds
-- progress), DELETE on COURSE_REVIEW, DELETE on QUIZ_ATTEMPT, INSERT or DELETE on LESSON, QUIZ and
-- ENROLLMENT (a new parent has no child yet, and a parent with children cannot be deleted because
-- of the foreign keys).
-- Every trigger follows spec 5.5: AFTER, set based, no cursor, THROW without ROLLBACK, and the
-- message names the first row that breaks the rule.
GO

-- R11, COURSE_REVIEW side: the enrollment of a review has at least one LESSON_PROGRESS row.
CREATE OR ALTER TRIGGER dbo.trg_COURSE_REVIEW_R11_Started
ON dbo.COURSE_REVIEW AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(EnrollmentID) RETURN;
    DECLARE @EnrollmentID INT;
    SELECT TOP (1) @EnrollmentID = i.EnrollmentID
    FROM inserted AS i
    WHERE NOT EXISTS (SELECT 1 FROM dbo.LESSON_PROGRESS AS lp WHERE lp.EnrollmentID = i.EnrollmentID)
    ORDER BY i.EnrollmentID;
    IF @EnrollmentID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R11: Enrollment ', @EnrollmentID,
            N' has no lesson progress yet, so the learner cannot review the course before starting it.');
        THROW 50011, @Msg, 1;
    END
END;
GO

-- R11, LESSON_PROGRESS side: deleting progress, or moving it to another enrollment, must not leave
-- a reviewed enrollment with none. On UPDATE, deleted holds the old EnrollmentID, so the same
-- query covers both statements.
CREATE OR ALTER TRIGGER dbo.trg_LESSON_PROGRESS_R11_KeepStarted
ON dbo.LESSON_PROGRESS AFTER UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @EnrollmentID INT, @ReviewID INT;
    SELECT TOP (1) @EnrollmentID = r.EnrollmentID, @ReviewID = r.ReviewID
    FROM (SELECT DISTINCT EnrollmentID FROM deleted) AS d
    JOIN dbo.COURSE_REVIEW AS r ON r.EnrollmentID = d.EnrollmentID
    WHERE NOT EXISTS (SELECT 1 FROM dbo.LESSON_PROGRESS AS lp WHERE lp.EnrollmentID = d.EnrollmentID)
    ORDER BY r.EnrollmentID;
    IF @EnrollmentID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R11: Enrollment ', @EnrollmentID, N' has course review ', @ReviewID,
            N', so its last lesson progress row cannot be deleted or moved to another enrollment. Delete the review first.');
        THROW 50011, @Msg, 1;
    END
END;
GO

-- R21: a progress row records a lesson of the course the learner enrolled in.
CREATE OR ALTER TRIGGER dbo.trg_LESSON_PROGRESS_R21_SameCourse
ON dbo.LESSON_PROGRESS AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @EnrollmentID INT, @EnrollmentCourseID INT, @LessonID INT, @LessonCourseID INT;
    SELECT TOP (1) @EnrollmentID = e.EnrollmentID, @EnrollmentCourseID = e.CourseID, @LessonID = l.LessonID, @LessonCourseID = l.CourseID
    FROM inserted AS i
    JOIN dbo.ENROLLMENT AS e ON e.EnrollmentID = i.EnrollmentID
    JOIN dbo.LESSON AS l ON l.LessonID = i.LessonID
    WHERE l.CourseID <> e.CourseID
    ORDER BY i.EnrollmentID, i.LessonID;
    IF @EnrollmentID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R21: Lesson ', @LessonID, N' belongs to course ', @LessonCourseID,
            N', but enrollment ', @EnrollmentID, N' is for course ', @EnrollmentCourseID, N'.');
        THROW 50021, @Msg, 1;
    END
END;
GO

-- R22: an attempt is of a quiz in the course the learner enrolled in.
CREATE OR ALTER TRIGGER dbo.trg_QUIZ_ATTEMPT_R22_SameCourse
ON dbo.QUIZ_ATTEMPT AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @AttemptID INT, @EnrollmentID INT, @EnrollmentCourseID INT, @QuizID INT, @QuizCourseID INT;
    SELECT TOP (1) @AttemptID = i.AttemptID, @EnrollmentID = e.EnrollmentID, @EnrollmentCourseID = e.CourseID,
                   @QuizID = q.QuizID, @QuizCourseID = q.CourseID
    FROM inserted AS i
    JOIN dbo.ENROLLMENT AS e ON e.EnrollmentID = i.EnrollmentID
    JOIN dbo.QUIZ AS q ON q.QuizID = i.QuizID
    WHERE q.CourseID <> e.CourseID
    ORDER BY i.EnrollmentID, i.QuizID, i.AttemptID;
    IF @AttemptID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R22: Enrollment ', @EnrollmentID, N' is for course ', @EnrollmentCourseID,
            N', but quiz ', @QuizID, N' of attempt ', @AttemptID, N' belongs to course ', @QuizCourseID, N'.');
        THROW 50022, @Msg, 1;
    END
END;
GO

-- Keep trigger for LESSON: a lesson never moves to another course (R21, R24, R25 stay true).
CREATE OR ALTER TRIGGER dbo.trg_LESSON_KeepCourse
ON dbo.LESSON AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(CourseID) RETURN;
    DECLARE @LessonID INT, @OldCourseID INT, @NewCourseID INT;
    SELECT TOP (1) @LessonID = i.LessonID, @OldCourseID = d.CourseID, @NewCourseID = i.CourseID
    FROM inserted AS i
    JOIN deleted AS d ON d.LessonID = i.LessonID
    WHERE i.CourseID <> d.CourseID
    ORDER BY i.LessonID;
    IF @LessonID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R21 to R25: Lesson ', @LessonID, N' cannot move from course ', @OldCourseID,
            N' to course ', @NewCourseID, N'. A lesson stays in its course; it may move between modules of the same course.');
        THROW 50099, @Msg, 1;
    END
END;
GO

-- Keep trigger for QUIZ: a quiz never moves to another course (R22, R24 stay true).
CREATE OR ALTER TRIGGER dbo.trg_QUIZ_KeepCourse
ON dbo.QUIZ AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(CourseID) RETURN;
    DECLARE @QuizID INT, @OldCourseID INT, @NewCourseID INT;
    SELECT TOP (1) @QuizID = i.QuizID, @OldCourseID = d.CourseID, @NewCourseID = i.CourseID
    FROM inserted AS i
    JOIN deleted AS d ON d.QuizID = i.QuizID
    WHERE i.CourseID <> d.CourseID
    ORDER BY i.QuizID;
    IF @QuizID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R21 to R25: Quiz ', @QuizID, N' cannot move from course ', @OldCourseID,
            N' to course ', @NewCourseID, N'. A quiz stays in its course; it may move between modules of the same course.');
        THROW 50099, @Msg, 1;
    END
END;
GO

-- Keep trigger for ENROLLMENT: an enrollment keeps its course and its learner (R21, R22, R25 stay
-- true, and the progress, attempts, review and questions keep their owner).
CREATE OR ALTER TRIGGER dbo.trg_ENROLLMENT_KeepCourse
ON dbo.ENROLLMENT AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT (UPDATE(CourseID) OR UPDATE(LearnerID)) RETURN;
    DECLARE @EnrollmentID INT, @OldCourseID INT, @NewCourseID INT, @OldLearnerID INT, @NewLearnerID INT;
    SELECT TOP (1) @EnrollmentID = i.EnrollmentID, @OldCourseID = d.CourseID, @NewCourseID = i.CourseID,
                   @OldLearnerID = d.LearnerID, @NewLearnerID = i.LearnerID
    FROM inserted AS i
    JOIN deleted AS d ON d.EnrollmentID = i.EnrollmentID
    WHERE i.CourseID <> d.CourseID OR i.LearnerID <> d.LearnerID
    ORDER BY i.EnrollmentID;
    IF @EnrollmentID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R21 to R25: Enrollment ', @EnrollmentID, N' cannot change its course or learner (course ',
            @OldCourseID, N' to ', @NewCourseID, N', learner ', @OldLearnerID, N' to ', @NewLearnerID,
            N'). Create a new enrollment instead.');
        THROW 50099, @Msg, 1;
    END
END;
GO
