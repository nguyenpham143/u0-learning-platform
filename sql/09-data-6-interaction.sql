-- Serves: Assignment 2, section 1.2, sample data of the Interaction cluster (spec 7).
-- Author: role E, task B11 (written ahead by role A on 27 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Six course questions and ten replies (spec 7.2).
--
-- | Question | Enrollment (learner, course) | Lesson | Replies (author)                               | Top answer      |
-- | 1        | 2 (11, 1)                    | 5      | 1 (instructor 6), 2 (learner 10)               | reply 1, by 6   |
-- | 2        | 4 (13, 1)                    | 1      | 1 (learner 14), 2 (instructor 6)               | reply 2, by 6   |
-- | 3        | 8 (15, 2)                    | 10     | 1 (instructor 8), 2 (learner 16, Hidden)       | reply 1, by 8   |
-- | 4        | 12 (11, 3)                   | 17     | 1 (co-teacher 5), 2 (learner 14)               |                 |
-- | 5        | 15 (16, 4)                   | 23     | 1 (instructor 9)                               |                 |
-- | 6        | 16 (12, 5)                   |        | 1 (instructor 7)                               |                 |
--
-- Rows used by demos and tests (spec 7.3, 6):
--   R14: the three top answers are inserted after sp_set_session_context sets UserID to an
--   instructor of the course (decision D5): 6 for course 1, 8 for course 2. Question 4 has no top
--   answer yet, so marking one is a demo: instructor 7 or 5 may do it, learner 14 may not.
--   R13: every author is a learner enrolled in the course or a visible instructor of it. Instructor
--   9 co-teaches course 2 but is not visible, so they could not reply to question 3.
--   R25: every LessonID belongs to the course of the asking enrollment; question 5 points to
--   lesson 23, not lesson 24, which the 2.2.1 demo deletes.

SET IDENTITY_INSERT dbo.COURSE_QUESTION ON;
INSERT INTO dbo.COURSE_QUESTION (QuestionID, Title, Body, CreatedAt, Status, EnrollmentID, LessonID) VALUES
    (1, N'Why does my JOIN return duplicate rows?',
        N'I join orders to customers and every order shows up three times.', '2026-10-21 20:00:00', 'Visible', 2, 5),
    (2, N'Which SQL Server edition should I install?',
        N'The download page lists Express, Developer and Evaluation.', '2026-10-02 21:00:00', 'Visible', 4, 1),
    (3, N'read_csv shows strange characters',
        N'Vietnamese names turn into symbols after loading the file.', '2026-09-16 20:00:00', 'Visible', 8, 10),
    (4, N'Why does useEffect run twice?',
        N'My fetch call runs two times when the page opens.', '2026-10-01 21:00:00', 'Visible', 12, 17),
    (5, N'How long should a sprint be for a team of three?',
        NULL, '2026-09-19 07:30:00', 'Visible', 15, 23),
    (6, N'PUT or PATCH for a partial update?',
        N'The client only sends the fields that changed.', '2026-09-27 21:00:00', 'Visible', 16, NULL);
SET IDENTITY_INSERT dbo.COURSE_QUESTION OFF;
GO

-- Course 1: instructor 6 is acting, so the top answers of questions 1 and 2 are allowed (R14).
EXEC sys.sp_set_session_context @key = N'UserID', @value = 6;
INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES
    (1, 1, N'The join column is not unique on the customer side. Join on CustomerID, which is the key.', '2026-10-22 09:00:00', 1, 'Visible', 6),
    (1, 2, N'Same problem here, joining on the key fixed it.',                                     '2026-10-22 12:00:00', 0, 'Visible', 10),
    (2, 1, N'I use Developer edition, it is free for learning.',                                    '2026-10-03 08:00:00', 0, 'Visible', 14),
    (2, 2, N'Install Developer edition. It has every feature and is free for development and learning.', '2026-10-03 09:00:00', 1, 'Visible', 6);

-- Course 2: instructor 8 is acting.
EXEC sys.sp_set_session_context @key = N'UserID', @value = 8;
INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES
    (3, 1, N'Pass encoding="utf-8" to read_csv. Files saved by Excel may need "utf-8-sig".', '2026-09-17 09:00:00', 1, 'Visible', 8),
    (3, 2, N'Off-topic message, hidden by a moderator.',                                         '2026-09-17 10:00:00', 0, 'Hidden',  16);

-- The other replies mark no top answer, so no acting instructor is needed.
EXEC sys.sp_set_session_context @key = N'UserID', @value = NULL;
INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES
    (4, 1, N'React runs effects twice in development Strict Mode to find bugs. In production it runs once.', '2026-10-02 09:00:00', 0, 'Visible', 5),
    (4, 2, N'Thanks, I saw the same thing in my project.',                                                  '2026-10-02 10:00:00', 0, 'Visible', 14),
    (5, 1, N'Two weeks is a good start. Shorter sprints give feedback sooner.',                              '2026-09-19 12:00:00', 0, 'Visible', 9),
    (6, 1, N'Use PATCH when the client sends only the changed fields; PUT replaces the whole resource.',     '2026-09-28 09:00:00', 0, 'Visible', 7);
GO
