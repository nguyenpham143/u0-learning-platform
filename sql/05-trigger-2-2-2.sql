-- Serves: Assignment 2, section 2.2.2, triggers that compute QUIZ_ATTEMPT.Score and QUIZ_ATTEMPT.Passed (spec 8.3).
-- Author: role C, task B22 (written ahead by role A on 30 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Two derived attributes of QUIZ_ATTEMPT are stored as columns (decision D3):
--   Score   total Points of the questions the attempt answered correctly (vw_AttemptQuestionResult).
--   Passed  only for a submitted attempt on a Practice Test that has questions:
--           1 when 100 * Score >= PassingScore * total Points of the quiz, otherwise 0.
--           NULL for a plain quiz, for an attempt not submitted yet and for a quiz without questions.
--
-- Passed depends on Score, so Score must be computed first. The structure of the triggers
-- guarantees that order. The triggers on SELECTS, ANSWER_OPTION and QUIZ_QUESTION write only Score.
-- That UPDATE of QUIZ_ATTEMPT fires the nested trigger trg_QUIZ_ATTEMPT_ScorePassed, which works in
-- two steps: it computes Score of the touched rows again from the view, and only then computes
-- Passed from the Score it has just stored. Every INSERT and every UPDATE of QUIZ_ATTEMPT goes
-- through that trigger as well, so a Score or Passed written by hand is replaced at once and
-- Passed is never computed from a fake score. RECURSIVE_TRIGGERS is OFF, so the writes inside
-- trg_QUIZ_ATTEMPT_ScorePassed do not fire it again.
--
-- Which statements change the derived values (the question section 2.2.2 asks), and who handles them:
--
-- | Table         | Statement                                                    | What changes                                              | Trigger                      |
-- | SELECTS       | INSERT, UPDATE, DELETE                                       | Score of the attempt of the new row and of the old row    | trg_SELECTS_Score            |
-- | ANSWER_OPTION | INSERT, UPDATE of IsCorrect or of a key column, DELETE        | Score of every attempt of the old quiz and the new quiz   | trg_ANSWER_OPTION_Score      |
-- | QUIZ_QUESTION | INSERT, DELETE, UPDATE of Points or of a key column           | Score and the total of the old quiz and the new quiz      | trg_QUIZ_QUESTION_Score      |
-- | QUIZ_ATTEMPT  | INSERT; every UPDATE (SubmittedAt, QuizID, Score, Passed)    | Score of the row itself, then Passed                      | trg_QUIZ_ATTEMPT_ScorePassed |
-- | QUIZ          | UPDATE of PassingScore or QuizType                           | Passed of every attempt of the quiz                       | trg_QUIZ_Passed              |
--
-- The triggers on ANSWER_OPTION, QUIZ_QUESTION and QUIZ_ATTEMPT run on every UPDATE and do not
-- filter by column with UPDATE(). A change of a key column also changes the derived values: an
-- option moved to another question changes the correct set of both questions, and a question moved
-- to another quiz changes the total of both quizzes. Each trigger therefore reads both inserted
-- and deleted. DELETE on QUIZ_ATTEMPT needs no trigger, because the row that held the values is gone.
-- All triggers are AFTER triggers, work on sets and use no cursor (spec 5.5).
GO

-- QUIZ_ATTEMPT: step 1 computes Score (B), step 2 computes Passed from it (A).
CREATE OR ALTER TRIGGER dbo.trg_QUIZ_ATTEMPT_ScorePassed
ON dbo.QUIZ_ATTEMPT AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;

    UPDATE a
    SET Score = (SELECT COALESCE(SUM(v.Points), 0)
                 FROM dbo.vw_AttemptQuestionResult AS v
                 WHERE v.AttemptID = a.AttemptID AND v.IsCorrectlyAnswered = 1)
    FROM dbo.QUIZ_ATTEMPT AS a
    WHERE a.AttemptID IN (SELECT AttemptID FROM inserted);

    UPDATE a
    SET Passed = CASE
                     WHEN q.QuizType = 'Practice Test' AND a.SubmittedAt IS NOT NULL AND t.TotalPoints > 0
                         THEN CASE WHEN 100 * a.Score >= q.PassingScore * t.TotalPoints THEN 1 ELSE 0 END
                     ELSE NULL
                 END
    FROM dbo.QUIZ_ATTEMPT AS a
    JOIN dbo.QUIZ AS q ON q.QuizID = a.QuizID
    CROSS APPLY (SELECT COALESCE(SUM(n.Points), 0) AS TotalPoints
                 FROM dbo.QUIZ_QUESTION AS n WHERE n.QuizID = a.QuizID) AS t
    WHERE a.AttemptID IN (SELECT AttemptID FROM inserted);
END;
GO

-- SELECTS: the attempt of every row written or removed gets its Score again. An UPDATE of AttemptID
-- moves a selection between two attempts, so both the old and the new attempt are taken.
CREATE OR ALTER TRIGGER dbo.trg_SELECTS_Score
ON dbo.SELECTS AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    UPDATE a
    SET Score = (SELECT COALESCE(SUM(v.Points), 0)
                 FROM dbo.vw_AttemptQuestionResult AS v
                 WHERE v.AttemptID = a.AttemptID AND v.IsCorrectlyAnswered = 1)
    FROM dbo.QUIZ_ATTEMPT AS a
    WHERE a.AttemptID IN (SELECT AttemptID FROM inserted UNION SELECT AttemptID FROM deleted);
END;
GO

-- ANSWER_OPTION: a change of the options changes which answers are correct, for every attempt of
-- the quiz the option belonged to and of the quiz it belongs to now.
CREATE OR ALTER TRIGGER dbo.trg_ANSWER_OPTION_Score
ON dbo.ANSWER_OPTION AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    UPDATE a
    SET Score = (SELECT COALESCE(SUM(v.Points), 0)
                 FROM dbo.vw_AttemptQuestionResult AS v
                 WHERE v.AttemptID = a.AttemptID AND v.IsCorrectlyAnswered = 1)
    FROM dbo.QUIZ_ATTEMPT AS a
    WHERE a.QuizID IN (SELECT QuizID FROM inserted UNION SELECT QuizID FROM deleted);
END;
GO

-- QUIZ_QUESTION: Points and the list of questions change Score and the total of the quiz. The UPDATE
-- below fires trg_QUIZ_ATTEMPT_ScorePassed even when Score keeps its value, so Passed follows a
-- change of the total alone.
CREATE OR ALTER TRIGGER dbo.trg_QUIZ_QUESTION_Score
ON dbo.QUIZ_QUESTION AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    UPDATE a
    SET Score = (SELECT COALESCE(SUM(v.Points), 0)
                 FROM dbo.vw_AttemptQuestionResult AS v
                 WHERE v.AttemptID = a.AttemptID AND v.IsCorrectlyAnswered = 1)
    FROM dbo.QUIZ_ATTEMPT AS a
    WHERE a.QuizID IN (SELECT QuizID FROM inserted UNION SELECT QuizID FROM deleted);
END;
GO

-- QUIZ: PassingScore and QuizType decide Passed. Score does not depend on them, so the trigger
-- writes Score back unchanged; that UPDATE passes the attempts of the quiz to
-- trg_QUIZ_ATTEMPT_ScorePassed, the one place where Passed is computed.
CREATE OR ALTER TRIGGER dbo.trg_QUIZ_Passed
ON dbo.QUIZ AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT (UPDATE(PassingScore) OR UPDATE(QuizType)) RETURN;
    UPDATE a
    SET Score = a.Score
    FROM dbo.QUIZ_ATTEMPT AS a
    WHERE a.QuizID IN (SELECT QuizID FROM inserted);
END;
GO
