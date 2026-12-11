-- Serves: Assignment 2, section 2.2.2, view vw_AttemptQuestionResult (spec 8.3).
-- Author: role C, task B22 (written ahead by role A on 30 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- One row for every attempt and every question of its quiz. IsCorrectlyAnswered is 1 when the set
-- of options selected in the attempt is exactly the set of options with IsCorrect = 1 (dictionary,
-- section 6). Three conditions say that with EXISTS:
--   the attempt selected at least one option of the question (no answer scores 0),
--   no correct option of the question is left unselected,
--   no selected option of the question is a wrong one.
-- The Score triggers of 05-trigger-2-2-2.sql add up Points over the rows with 1, so the rule for a
-- correct answer is written only here.
CREATE OR ALTER VIEW dbo.vw_AttemptQuestionResult AS
SELECT
    a.AttemptID,
    a.QuizID,
    n.QuestionNo,
    n.Points,
    CAST(CASE WHEN EXISTS (SELECT 1 FROM dbo.SELECTS AS s
                           WHERE s.AttemptID = a.AttemptID AND s.QuizID = n.QuizID AND s.QuestionNo = n.QuestionNo)
               AND NOT EXISTS (SELECT 1 FROM dbo.ANSWER_OPTION AS o
                               WHERE o.QuizID = n.QuizID AND o.QuestionNo = n.QuestionNo AND o.IsCorrect = 1
                                 AND NOT EXISTS (SELECT 1 FROM dbo.SELECTS AS s
                                                 WHERE s.AttemptID = a.AttemptID AND s.QuizID = o.QuizID
                                                   AND s.QuestionNo = o.QuestionNo AND s.OptionNo = o.OptionNo))
               AND NOT EXISTS (SELECT 1 FROM dbo.SELECTS AS s
                               JOIN dbo.ANSWER_OPTION AS o
                                 ON o.QuizID = s.QuizID AND o.QuestionNo = s.QuestionNo AND o.OptionNo = s.OptionNo
                               WHERE s.AttemptID = a.AttemptID AND s.QuizID = n.QuizID AND s.QuestionNo = n.QuestionNo
                                 AND o.IsCorrect = 0)
              THEN 1 ELSE 0 END AS BIT) AS IsCorrectlyAnswered
FROM dbo.QUIZ_ATTEMPT AS a
JOIN dbo.QUIZ_QUESTION AS n ON n.QuizID = a.QuizID;
GO
