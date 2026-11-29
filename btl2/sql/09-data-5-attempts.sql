-- Serves: Assignment 2, section 1.2, sample data of quiz attempts (spec 7).
-- Author: role C, task B09 (written ahead by role A on 27 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Fourteen attempts and their selected options. Score and Passed are never written here: the
-- trigger of section 2.2.2 (B22) computes them from SELECTS (spec 7.2, decision D3). The expected
-- values below follow the formula of the dictionary, section 6: a question scores its Points when
-- the selected options are exactly its correct options.
--
-- | Attempt | Enrollment | Quiz | No | Submitted        | Expected Score | Expected Passed |
-- | 1       | 1          | 3    | 1  | 29 Oct 09:20     | 6 of 6         | 1               |
-- | 2       | 2          | 3    | 1  | 23 Oct 10:25     | 4 of 6 (66.7%) | 0               |
-- | 3       | 4          | 3    | 1  | not submitted    | 2 of 6         | NULL            |
-- | 4       | 1          | 1    | 1  | 12 Oct           | 3 of 3         | NULL (quiz)     |
-- | 5       | 2          | 1    | 1  | 20 Oct           | 0 of 3         | NULL (quiz)     |
-- | 6       | 5          | 1    | 1  | 2 Oct            | 3 of 3         | NULL (quiz)     |
-- | 7       | 7          | 4    | 1  | 18 Sep           | 2 of 2         | NULL (quiz)     |
-- | 8       | 8          | 4    | 1  | 20 Sep           | 1 of 2         | NULL (quiz)     |
-- | 9       | 8          | 5    | 1  | 28 Sep           | 3 of 3         | NULL (quiz)     |
-- | 10      | 12         | 6    | 1  | 2 Oct            | 1 of 4 (25%)   | 0               |
-- | 11      | 12         | 6    | 2  | 5 Oct            | 4 of 4         | 1               |
-- | 12      | 15         | 7    | 1  | 8 Oct            | 2 of 2         | NULL (quiz)     |
-- | 13      | 16         | 8    | 1  | 25 Sep           | 3 of 3         | NULL (quiz)     |
-- | 14      | 6          | 2    | 1  | 15 Oct           | 2 of 2         | NULL (quiz)     |
--
-- Rows used by demos and tests (spec 7.3):
--   2.2.2: attempts 1, 2 and 3 on practice test 3 of course 1 (PassingScore 70, Points 1, 1, 2, 2).
--   Attempt 2 picks only COUNT on question 3, so that question scores 0 and the total is 4.
--   Attempt 3 is not submitted and has picked the right answer of questions 1 and 2 only.
--   Lowering PassingScore from 70 to 60 turns attempt 2 into a pass; submitting attempt 3 gives
--   Passed 0. Attempts 10 and 11 show a failed then a passed practice test of course 3.
--   2.4: attempt 1 is the passed practice test that makes enrollment 1 eligible; attempt 2 is the
--   failed one of enrollment 2.
--   R09: a Multiple Choice question gets at most one selected option per attempt.
--   R22: every quiz belongs to the course of the enrollment. R23: QuizID of SELECTS is the quiz of
--   the attempt.

SET IDENTITY_INSERT dbo.QUIZ_ATTEMPT ON;
INSERT INTO dbo.QUIZ_ATTEMPT (AttemptID, AttemptNo, StartedAt, SubmittedAt, EnrollmentID, QuizID) VALUES
    (1,  1, '2026-10-29 09:00:00', '2026-10-29 09:20:00', 1,  3),
    (2,  1, '2026-10-23 10:00:00', '2026-10-23 10:25:00', 2,  3),
    (3,  1, '2026-10-30 09:00:00', NULL,                  4,  3),
    (4,  1, '2026-10-12 21:00:00', '2026-10-12 21:05:00', 1,  1),
    (5,  1, '2026-10-20 20:00:00', '2026-10-20 20:06:00', 2,  1),
    (6,  1, '2026-10-02 09:00:00', '2026-10-02 09:04:00', 5,  1),
    (7,  1, '2026-09-18 21:00:00', '2026-09-18 21:03:00', 7,  4),
    (8,  1, '2026-09-20 20:00:00', '2026-09-20 20:04:00', 8,  4),
    (9,  1, '2026-09-28 20:00:00', '2026-09-28 20:05:00', 8,  5),
    (10, 1, '2026-10-02 20:00:00', '2026-10-02 20:12:00', 12, 6),
    (11, 2, '2026-10-05 20:00:00', '2026-10-05 20:10:00', 12, 6),
    (12, 1, '2026-10-08 07:00:00', '2026-10-08 07:03:00', 15, 7),
    (13, 1, '2026-09-25 21:00:00', '2026-09-25 21:04:00', 16, 8),
    (14, 1, '2026-10-15 10:00:00', '2026-10-15 10:03:00', 6,  2);
SET IDENTITY_INSERT dbo.QUIZ_ATTEMPT OFF;
GO

INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES
    -- Attempt 1: every answer right, 1 + 1 + 2 + 2 = 6.
    (1, 3, 1, 1), (1, 3, 2, 2), (1, 3, 3, 1), (1, 3, 3, 2), (1, 3, 4, 2),
    -- Attempt 2: question 3 only half chosen, 1 + 1 + 0 + 2 = 4.
    (2, 3, 1, 1), (2, 3, 2, 2), (2, 3, 3, 1), (2, 3, 4, 2),
    -- Attempt 3: not submitted yet, questions 1 and 2 right, 2 points so far.
    (3, 3, 1, 1), (3, 3, 2, 2),
    -- Attempts 4 to 6 on quiz 1 (Points 1 and 2).
    (4, 1, 1, 1), (4, 1, 2, 1), (4, 1, 2, 2),
    (5, 1, 1, 2), (5, 1, 2, 1), (5, 1, 2, 3),
    (6, 1, 1, 1), (6, 1, 2, 1), (6, 1, 2, 2),
    -- Attempts 7 and 8 on quiz 4, attempt 9 on quiz 5.
    (7, 4, 1, 1), (7, 4, 2, 1),
    (8, 4, 1, 1), (8, 4, 2, 3),
    (9, 5, 1, 1), (9, 5, 1, 2), (9, 5, 2, 1),
    -- Attempts 10 and 11 on practice test 6 (Points 1, 1, 2; passing 60).
    (10, 6, 1, 1), (10, 6, 2, 2), (10, 6, 3, 1),
    (11, 6, 1, 1), (11, 6, 2, 1), (11, 6, 3, 1), (11, 6, 3, 2),
    -- Attempt 12 on quiz 7, attempt 13 on quiz 8, attempt 14 on quiz 2.
    (12, 7, 1, 1), (12, 7, 2, 1),
    (13, 8, 1, 1), (13, 8, 2, 1), (13, 8, 2, 2),
    (14, 2, 1, 1), (14, 2, 2, 2);
GO
