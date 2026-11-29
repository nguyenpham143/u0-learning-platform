-- Serves: Assignment 2, section 1.1, triggers of the Quiz cluster: R08, R09, R15, R24 (spec 6).
-- Author: role C, task B16 (written ahead by role A on 28 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Which statements can break each rule, and the trigger that checks them (spec 6, 5.5). The
-- declared halves live in 01-tables.sql: PK_ANSWER_OPTION with CK_ANSWER_OPTION_R08_MaxFive (at
-- most five options) and UQ_LESSON_R15_Order, UQ_QUIZ_R15_Order (no two lessons, or two quizzes,
-- at one position of a module).
--
-- | Rule | Table         | Statement that can break it                                   | Trigger                             |
-- | R08  | ANSWER_OPTION | INSERT; UPDATE of IsCorrect (or of a key that moves an option); DELETE | trg_ANSWER_OPTION_R08_OptionRules |
-- | R08  | QUIZ_QUESTION | UPDATE of QuestionType                                        | trg_QUIZ_QUESTION_R08_TypeChange    |
-- | R09  | SELECTS       | INSERT, UPDATE                                                | trg_SELECTS_R09_SingleChoice        |
-- | R09  | QUIZ_QUESTION | UPDATE of QuestionType to Multiple Choice                     | trg_QUIZ_QUESTION_R09_TypeChange    |
-- | R15  | LESSON        | INSERT, UPDATE                                                | trg_LESSON_R15_OrderVsQuiz          |
-- | R15  | QUIZ          | INSERT, UPDATE                                                | trg_QUIZ_R15_OrderVsLesson          |
-- | R24  | QUIZ_QUESTION | INSERT; UPDATE of RelatedLessonID or QuizID                   | trg_QUIZ_QUESTION_R24_RelatedLesson |
--
-- R08 only counts the correct options of a question that has at least one option, so a question
-- may still exist without options (partial participation of HAS_OPTION, note C09 of the data
-- dictionary). Insert all options of a question in one statement (spec 7.1).
-- Moving a lesson or a quiz to another course, which could break R24 from the other side, is
-- stopped by trg_LESSON_KeepCourse and trg_QUIZ_KeepCourse in 03-triggers-learning.sql.
-- A Multiple Selection question with options always has two or more correct ones, so turning it
-- into Multiple Choice is also stopped by R08; the R09 type change trigger is the second guard.
-- Every trigger follows spec 5.5: AFTER, set based, no cursor, THROW without ROLLBACK, and the
-- message names the first row that breaks the rule.
GO

-- R08, ANSWER_OPTION side: a Multiple Choice question has exactly one correct option and a
-- Multiple Selection question at least two, counted over every question the statement touched.
CREATE OR ALTER TRIGGER dbo.trg_ANSWER_OPTION_R08_OptionRules
ON dbo.ANSWER_OPTION AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @QuizID INT, @QuestionNo SMALLINT, @QuestionType VARCHAR(20), @Correct INT;
    SELECT TOP (1) @QuizID = q.QuizID, @QuestionNo = q.QuestionNo, @QuestionType = q.QuestionType, @Correct = n.Correct
    FROM (SELECT QuizID, QuestionNo FROM inserted UNION SELECT QuizID, QuestionNo FROM deleted) AS x
    JOIN dbo.QUIZ_QUESTION AS q ON q.QuizID = x.QuizID AND q.QuestionNo = x.QuestionNo
    CROSS APPLY (SELECT COUNT(*) AS Options, SUM(CAST(o.IsCorrect AS INT)) AS Correct
                 FROM dbo.ANSWER_OPTION AS o
                 WHERE o.QuizID = q.QuizID AND o.QuestionNo = q.QuestionNo) AS n
    WHERE n.Options > 0
      AND ((q.QuestionType = 'Multiple Choice' AND n.Correct <> 1)
        OR (q.QuestionType = 'Multiple Selection' AND n.Correct < 2))
    ORDER BY q.QuizID, q.QuestionNo;
    IF @QuizID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R08: Question ', @QuestionNo, N' of quiz ', @QuizID, N' is ', @QuestionType,
            N' and would have ', @Correct, N' correct option(s); it needs ',
            CASE WHEN @QuestionType = 'Multiple Choice' THEN N'exactly one.' ELSE N'at least two.' END);
        THROW 50008, @Msg, 1;
    END
END;
GO

-- R08, QUIZ_QUESTION side: a new QuestionType must fit the options the question already has.
CREATE OR ALTER TRIGGER dbo.trg_QUIZ_QUESTION_R08_TypeChange
ON dbo.QUIZ_QUESTION AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(QuestionType) RETURN;
    DECLARE @QuizID INT, @QuestionNo SMALLINT, @QuestionType VARCHAR(20), @Correct INT;
    SELECT TOP (1) @QuizID = i.QuizID, @QuestionNo = i.QuestionNo, @QuestionType = i.QuestionType, @Correct = n.Correct
    FROM inserted AS i
    CROSS APPLY (SELECT COUNT(*) AS Options, SUM(CAST(o.IsCorrect AS INT)) AS Correct
                 FROM dbo.ANSWER_OPTION AS o
                 WHERE o.QuizID = i.QuizID AND o.QuestionNo = i.QuestionNo) AS n
    WHERE n.Options > 0
      AND ((i.QuestionType = 'Multiple Choice' AND n.Correct <> 1)
        OR (i.QuestionType = 'Multiple Selection' AND n.Correct < 2))
    ORDER BY i.QuizID, i.QuestionNo;
    IF @QuizID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R08: Question ', @QuestionNo, N' of quiz ', @QuizID, N' cannot become ', @QuestionType,
            N' because it has ', @Correct, N' correct option(s); a ', @QuestionType, N' question needs ',
            CASE WHEN @QuestionType = 'Multiple Choice' THEN N'exactly one.' ELSE N'at least two.' END);
        THROW 50008, @Msg, 1;
    END
END;
GO

-- R09, SELECTS side: within one attempt, a Multiple Choice question has at most one selected option.
CREATE OR ALTER TRIGGER dbo.trg_SELECTS_R09_SingleChoice
ON dbo.SELECTS AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @AttemptID INT, @QuizID INT, @QuestionNo SMALLINT, @Selected INT;
    SELECT TOP (1) @AttemptID = x.AttemptID, @QuizID = x.QuizID, @QuestionNo = x.QuestionNo, @Selected = n.Selected
    FROM (SELECT DISTINCT AttemptID, QuizID, QuestionNo FROM inserted) AS x
    JOIN dbo.QUIZ_QUESTION AS q ON q.QuizID = x.QuizID AND q.QuestionNo = x.QuestionNo
    CROSS APPLY (SELECT COUNT(*) AS Selected FROM dbo.SELECTS AS s
                 WHERE s.AttemptID = x.AttemptID AND s.QuizID = x.QuizID AND s.QuestionNo = x.QuestionNo) AS n
    WHERE q.QuestionType = 'Multiple Choice' AND n.Selected > 1
    ORDER BY x.AttemptID, x.QuizID, x.QuestionNo;
    IF @AttemptID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R09: Attempt ', @AttemptID, N' would select ', @Selected, N' options of question ', @QuestionNo,
            N' of quiz ', @QuizID, N', which is Multiple Choice; only one may be selected.');
        THROW 50009, @Msg, 1;
    END
END;
GO

-- R09, QUIZ_QUESTION side: a question cannot become Multiple Choice while some attempt has
-- selected several of its options.
CREATE OR ALTER TRIGGER dbo.trg_QUIZ_QUESTION_R09_TypeChange
ON dbo.QUIZ_QUESTION AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(QuestionType) RETURN;
    DECLARE @AttemptID INT, @QuizID INT, @QuestionNo SMALLINT, @Selected INT;
    SELECT TOP (1) @AttemptID = s.AttemptID, @QuizID = i.QuizID, @QuestionNo = i.QuestionNo, @Selected = COUNT(*)
    FROM inserted AS i
    JOIN dbo.SELECTS AS s ON s.QuizID = i.QuizID AND s.QuestionNo = i.QuestionNo
    WHERE i.QuestionType = 'Multiple Choice'
    GROUP BY s.AttemptID, i.QuizID, i.QuestionNo
    HAVING COUNT(*) > 1
    ORDER BY i.QuizID, i.QuestionNo, s.AttemptID;
    IF @AttemptID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R09: Attempt ', @AttemptID, N' selected ', @Selected, N' options of question ', @QuestionNo,
            N' of quiz ', @QuizID, N', so the question cannot become Multiple Choice.');
        THROW 50009, @Msg, 1;
    END
END;
GO

-- R15, LESSON side: a lesson does not take a position that a quiz of the same module uses.
CREATE OR ALTER TRIGGER dbo.trg_LESSON_R15_OrderVsQuiz
ON dbo.LESSON AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @LessonID INT, @QuizID INT, @CourseID INT, @ModuleNo SMALLINT, @DisplayOrder SMALLINT;
    SELECT TOP (1) @LessonID = i.LessonID, @QuizID = q.QuizID, @CourseID = i.CourseID, @ModuleNo = i.ModuleNo, @DisplayOrder = i.DisplayOrder
    FROM inserted AS i
    JOIN dbo.QUIZ AS q ON q.CourseID = i.CourseID AND q.ModuleNo = i.ModuleNo AND q.DisplayOrder = i.DisplayOrder
    ORDER BY i.CourseID, i.ModuleNo, i.DisplayOrder;
    IF @LessonID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R15: Lesson ', @LessonID, N' would take position ', @DisplayOrder, N' of module ', @ModuleNo,
            N' of course ', @CourseID, N', which quiz ', @QuizID, N' already uses.');
        THROW 50015, @Msg, 1;
    END
END;
GO

-- R15, QUIZ side: a quiz does not take a position that a lesson of the same module uses.
CREATE OR ALTER TRIGGER dbo.trg_QUIZ_R15_OrderVsLesson
ON dbo.QUIZ AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @QuizID INT, @LessonID INT, @CourseID INT, @ModuleNo SMALLINT, @DisplayOrder SMALLINT;
    SELECT TOP (1) @QuizID = i.QuizID, @LessonID = l.LessonID, @CourseID = i.CourseID, @ModuleNo = i.ModuleNo, @DisplayOrder = i.DisplayOrder
    FROM inserted AS i
    JOIN dbo.LESSON AS l ON l.CourseID = i.CourseID AND l.ModuleNo = i.ModuleNo AND l.DisplayOrder = i.DisplayOrder
    ORDER BY i.CourseID, i.ModuleNo, i.DisplayOrder;
    IF @QuizID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R15: Quiz ', @QuizID, N' would take position ', @DisplayOrder, N' of module ', @ModuleNo,
            N' of course ', @CourseID, N', which lesson ', @LessonID, N' already uses.');
        THROW 50015, @Msg, 1;
    END
END;
GO

-- R24: the related lesson of a quiz question belongs to the course of the quiz.
CREATE OR ALTER TRIGGER dbo.trg_QUIZ_QUESTION_R24_RelatedLesson
ON dbo.QUIZ_QUESTION AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT (UPDATE(RelatedLessonID) OR UPDATE(QuizID)) RETURN;
    DECLARE @QuizID INT, @QuestionNo SMALLINT, @QuizCourseID INT, @LessonID INT, @LessonCourseID INT;
    SELECT TOP (1) @QuizID = i.QuizID, @QuestionNo = i.QuestionNo, @QuizCourseID = qz.CourseID,
                   @LessonID = l.LessonID, @LessonCourseID = l.CourseID
    FROM inserted AS i
    JOIN dbo.QUIZ AS qz ON qz.QuizID = i.QuizID
    JOIN dbo.LESSON AS l ON l.LessonID = i.RelatedLessonID
    WHERE l.CourseID <> qz.CourseID
    ORDER BY i.QuizID, i.QuestionNo;
    IF @QuizID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R24: Question ', @QuestionNo, N' of quiz ', @QuizID, N' (course ', @QuizCourseID,
            N') relates to lesson ', @LessonID, N' of course ', @LessonCourseID, N'; the related lesson must be in the course of the quiz.');
        THROW 50024, @Msg, 1;
    END
END;
GO
