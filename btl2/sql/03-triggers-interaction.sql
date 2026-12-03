-- Serves: Assignment 2, section 1.1, triggers of the Interaction cluster: R13, R14, R25 (spec 6).
-- Author: role E, task B18 (written ahead by role A on 28 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Which statements can break each rule, and the trigger that checks them (spec 6, 5.5). The
-- declared half of R14 lives in 01-tables.sql: UX_QUESTION_REPLY_R14_OneTop (at most one top
-- answer per question).
--
-- | Rule | Table           | Statement that can break it                                  | Trigger                                    |
-- | R13  | QUESTION_REPLY  | INSERT; UPDATE of AuthorID or QuestionID                      | trg_QUESTION_REPLY_R13_AuthorEligible      |
-- | R14  | QUESTION_REPLY  | INSERT with IsTopAnswer = 1; UPDATE of IsTopAnswer from 0 to 1 | trg_QUESTION_REPLY_R14_MarkedByInstructor |
-- |      |                 | or of QuestionID that moves a top answer. An UPDATE that      |                                            |
-- |      |                 | writes QuestionID, or ReplyNo and IsTopAnswer, rechecks every |                                            |
-- |      |                 | top answer it wrote                                           |                                            |
-- | R25  | COURSE_QUESTION | INSERT; UPDATE of LessonID or EnrollmentID                    | trg_COURSE_QUESTION_R25_SameCourse         |
-- | Keep | COURSE_QUESTION | UPDATE of EnrollmentID to an enrollment of another course     | trg_COURSE_QUESTION_KeepCourse             |
--
-- R13 is checked only when a reply is written (note C15 of the data dictionary): hiding an
-- instructor or removing a TEACHES row later does not make an old reply wrong. Moving a reply to
-- another question counts as writing it there, so R13 and R14 also run on UPDATE of QuestionID
-- (data dictionary v1.9). R14 pairs inserted with deleted by key to tell a newly marked top answer
-- from one that stayed, but one UPDATE can move a reply onto the key that another top answer has
-- just left (a swap of two top answers, or of reply numbers while IsTopAnswer changes). So when a
-- statement writes QuestionID, or ReplyNo together with IsTopAnswer, every top answer it wrote is
-- checked again (review of 3 Dec 2026, finding S6). Renumbering replies without writing IsTopAnswer
-- or QuestionID keeps the same reply as the top answer and is not checked.
-- R14 needs to know who marks the top answer, and the schema has no column for it, so the
-- application calls sp_set_session_context N'UserID' after it opens the connection and the trigger
-- reads SESSION_CONTEXT(N'UserID') (decision D5). Any TEACHES row of the course counts, hidden or
-- not. Unmarking a top answer and editing its text are not checked.
-- Moving a lesson or an enrollment to another course, which could break R25 from the other side,
-- is stopped by trg_LESSON_KeepCourse and trg_ENROLLMENT_KeepCourse in 03-triggers-learning.sql.
-- A question does not change course either (trg_COURSE_QUESTION_KeepCourse below, error 50099 like
-- the other keep triggers, data dictionary v1.10): its replies were checked for R13 and R14 in that
-- course, and a move would carry them, top answer included, into a course they never belonged to.
-- Every trigger follows spec 5.5: AFTER, set based, no cursor, THROW without ROLLBACK, and the
-- message names the first row that breaks the rule.
GO

-- R13: the author of a reply is a learner enrolled in the course of the question, or an instructor
-- who teaches that course with IsVisible = 1.
CREATE OR ALTER TRIGGER dbo.trg_QUESTION_REPLY_R13_AuthorEligible
ON dbo.QUESTION_REPLY AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT (UPDATE(AuthorID) OR UPDATE(QuestionID)) RETURN;
    DECLARE @AuthorID INT, @QuestionID INT, @ReplyNo SMALLINT, @CourseID INT;
    SELECT TOP (1) @AuthorID = i.AuthorID, @QuestionID = i.QuestionID, @ReplyNo = i.ReplyNo, @CourseID = e.CourseID
    FROM inserted AS i
    JOIN dbo.COURSE_QUESTION AS q ON q.QuestionID = i.QuestionID
    JOIN dbo.ENROLLMENT AS e ON e.EnrollmentID = q.EnrollmentID
    WHERE NOT EXISTS (SELECT 1 FROM dbo.ENROLLMENT AS le WHERE le.LearnerID = i.AuthorID AND le.CourseID = e.CourseID)
      AND NOT EXISTS (SELECT 1 FROM dbo.TEACHES AS t WHERE t.InstructorID = i.AuthorID AND t.CourseID = e.CourseID AND t.IsVisible = 1)
    ORDER BY i.QuestionID, i.ReplyNo;
    IF @AuthorID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R13: User ', @AuthorID, N' cannot write reply ', @ReplyNo, N' of question ', @QuestionID,
            N': only learners enrolled in course ', @CourseID, N' and its visible instructors may reply.');
        THROW 50013, @Msg, 1;
    END
END;
GO

-- R14: a reply becomes the top answer only when the acting user teaches the course of the question.
CREATE OR ALTER TRIGGER dbo.trg_QUESTION_REPLY_R14_MarkedByInstructor
ON dbo.QUESTION_REPLY AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT (UPDATE(IsTopAnswer) OR UPDATE(QuestionID)) RETURN;
    DECLARE @ActorID INT = TRY_CAST(SESSION_CONTEXT(N'UserID') AS INT);
    -- A statement that writes the key (QuestionID, or ReplyNo together with IsTopAnswer) can put a
    -- reply on the key that a top answer has just left, so its row of inserted cannot be paired with
    -- its own row of deleted. Then every top answer the statement wrote is checked (finding S6).
    DECLARE @KeyWritten BIT = CASE WHEN UPDATE(QuestionID) OR UPDATE(ReplyNo) THEN 1 ELSE 0 END;
    DECLARE @QuestionID INT, @ReplyNo SMALLINT, @CourseID INT;
    SELECT TOP (1) @QuestionID = i.QuestionID, @ReplyNo = i.ReplyNo, @CourseID = e.CourseID
    FROM inserted AS i
    LEFT JOIN deleted AS d ON d.QuestionID = i.QuestionID AND d.ReplyNo = i.ReplyNo
    JOIN dbo.COURSE_QUESTION AS q ON q.QuestionID = i.QuestionID
    JOIN dbo.ENROLLMENT AS e ON e.EnrollmentID = q.EnrollmentID
    WHERE i.IsTopAnswer = 1
      AND (@KeyWritten = 1 OR d.QuestionID IS NULL OR d.IsTopAnswer = 0)
      AND NOT EXISTS (SELECT 1 FROM dbo.TEACHES AS t WHERE t.InstructorID = @ActorID AND t.CourseID = e.CourseID)
    ORDER BY i.QuestionID, i.ReplyNo;
    IF @QuestionID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R14: Only an instructor of course ', @CourseID, N' may mark reply ', @ReplyNo,
            N' of question ', @QuestionID, N' as the top answer, but ',
            CASE WHEN @ActorID IS NULL THEN N'no user is set in SESSION_CONTEXT(N''UserID'').'
                 ELSE CONCAT(N'user ', @ActorID, N' does not teach it.') END);
        THROW 50014, @Msg, 1;
    END
END;
GO

-- R25: a question about a lesson refers to a lesson of the course the asker enrolled in.
CREATE OR ALTER TRIGGER dbo.trg_COURSE_QUESTION_R25_SameCourse
ON dbo.COURSE_QUESTION AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT (UPDATE(LessonID) OR UPDATE(EnrollmentID)) RETURN;
    DECLARE @QuestionID INT, @EnrollmentID INT, @EnrollmentCourseID INT, @LessonID INT, @LessonCourseID INT;
    SELECT TOP (1) @QuestionID = i.QuestionID, @EnrollmentID = e.EnrollmentID, @EnrollmentCourseID = e.CourseID,
                   @LessonID = l.LessonID, @LessonCourseID = l.CourseID
    FROM inserted AS i
    JOIN dbo.ENROLLMENT AS e ON e.EnrollmentID = i.EnrollmentID
    JOIN dbo.LESSON AS l ON l.LessonID = i.LessonID
    WHERE l.CourseID <> e.CourseID
    ORDER BY i.EnrollmentID, i.QuestionID;
    IF @QuestionID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R25: Lesson ', @LessonID, N' belongs to course ', @LessonCourseID,
            N', but question ', @QuestionID, N' comes from enrollment ', @EnrollmentID, N' of course ', @EnrollmentCourseID, N'.');
        THROW 50025, @Msg, 1;
    END
END;
GO

-- Keep trigger for COURSE_QUESTION: a question may move to another enrollment of the same course,
-- never to an enrollment of another course.
CREATE OR ALTER TRIGGER dbo.trg_COURSE_QUESTION_KeepCourse
ON dbo.COURSE_QUESTION AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(EnrollmentID) RETURN;
    DECLARE @QuestionID INT, @OldEnrollmentID INT, @OldCourseID INT, @NewEnrollmentID INT, @NewCourseID INT;
    SELECT TOP (1) @QuestionID = i.QuestionID, @OldEnrollmentID = d.EnrollmentID, @OldCourseID = de.CourseID,
                   @NewEnrollmentID = i.EnrollmentID, @NewCourseID = ie.CourseID
    FROM inserted AS i
    JOIN deleted AS d ON d.QuestionID = i.QuestionID
    JOIN dbo.ENROLLMENT AS ie ON ie.EnrollmentID = i.EnrollmentID
    JOIN dbo.ENROLLMENT AS de ON de.EnrollmentID = d.EnrollmentID
    WHERE ie.CourseID <> de.CourseID
    ORDER BY i.QuestionID;
    IF @QuestionID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R13, R14, R25: Question ', @QuestionID, N' belongs to course ', @OldCourseID,
            N' through enrollment ', @OldEnrollmentID, N', so it cannot move to enrollment ', @NewEnrollmentID,
            N' of course ', @NewCourseID, N'. Ask the question again in that course instead.');
        THROW 50099, @Msg, 1;
    END
END;
GO
