-- Serves: Assignment 2, section 1.2, sample data of the Learning cluster (spec 7).
-- Author: role D, task B10 (written ahead by role A on 27 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Seventeen enrollments (spec 7.2): courses 1 to 5 have 6, 5, 3, 1 and 2 of them, all made while
-- the course was Live (published 7 to 12 Sep 2026; course 5 went Unpublished later). Learner 9
-- also teaches courses 2, 4 and 8, so they only take course 1.
--
-- | Enrollment | Learner | Course | Status    | Lessons completed      | Review            |
-- | 1          | 10      | 1      | Completed | 7 of 7                 | 5.0               |
-- | 2          | 11      | 1      | Active    | 5 of 7                 | 4.5               |
-- | 3          | 12      | 1      | Withdrawn | 1 of 7                 |                   |
-- | 4          | 13      | 1      | Active    | 3 of 7                 |                   |
-- | 5          | 14      | 1      | Active    | 4 of 7                 | 4.5               |
-- | 6          | 9       | 1      | Active    | 1 of 7                 | 4.0               |
-- | 7          | 10      | 2      | Completed | 6 of 6                 | 4.0               |
-- | 8          | 15      | 2      | Completed | 6 of 6                 | 3.5               |
-- | 9          | 16      | 2      | Active    | 2 of 6                 | 3.0               |
-- | 10         | 17      | 2      | Active    | 1 of 6                 |                   |
-- | 11         | 18      | 2      | Active    | 1 of 6                 |                   |
-- | 12         | 11      | 3      | Active    | 3 of 6                 | 4.5, edited later |
-- | 13         | 14      | 3      | Active    | 6 of 6, test not taken | 5.0               |
-- | 14         | 15      | 3      | Active    | 1 of 6                 | 2.0, Hidden       |
-- | 15         | 16      | 4      | Active    | 2 of 5                 | 3.0               |
-- | 16         | 12      | 5      | Completed | 6 of 6                 | 2.5               |
-- | 17         | 13      | 5      | Active    | 1 of 6                 |                   |
--
-- Rows used by demos and tests (spec 7.3):
--   2.3: visible ratings give course 1 an average of 4.5, course 2 3.5, course 3 about 4.8 (the
--   hidden 2.0 does not count), course 4 3.0, course 5 2.5; enrollments run from 10 Sep to 20 Oct.
--   2.4, streak: learner 10 completes lessons on 26, 27, 28 and 29 Oct and on no day between 25 and
--   30 Oct, so the streak is 4 days as of 30 Oct. Learner 11 completes lessons on 20, 21 and 23 Oct
--   and never on 22 Oct or later, so the streak is 0 as of 30 Oct and 2 as of 21 Oct.
--   2.4, completion check: enrollment 1 finished all 7 lessons and passes practice test 3
--   (attempt 1 of 09-data-5), so it is eligible. Enrollment 2 misses lessons 6 and 7 and fails
--   the practice test (attempt 2). Enrollment 3 is Withdrawn. Enrollment 13 finished every lesson
--   of course 3 but never took its practice test.
--   2.1: course 1 has enrollments, so it cannot be deleted (51032).
--   2.2.1: no row touches lesson 24 of course 4, which the demo deletes.
--   R11: every reviewed enrollment has lesson progress, inserted before the reviews.
--   R21: every lesson belongs to the course of its enrollment.

SET IDENTITY_INSERT dbo.ENROLLMENT ON;
INSERT INTO dbo.ENROLLMENT (EnrollmentID, EnrolledAt, Status, CompletedAt, LearnerID, CourseID) VALUES
    (1,  '2026-09-15 09:00:00', 'Completed', '2026-10-29 18:00:00', 10, 1),
    (2,  '2026-09-16 20:00:00', 'Active',    NULL,                  11, 1),
    (3,  '2026-09-18 21:00:00', 'Withdrawn', NULL,                  12, 1),
    (4,  '2026-10-01 19:00:00', 'Active',    NULL,                  13, 1),
    (5,  '2026-09-20 08:00:00', 'Active',    NULL,                  14, 1),
    (6,  '2026-10-10 10:00:00', 'Active',    NULL,                  9,  1),
    (7,  '2026-09-10 20:00:00', 'Completed', '2026-09-30 18:00:00', 10, 2),
    (8,  '2026-09-12 19:00:00', 'Completed', '2026-10-05 18:00:00', 15, 2),
    (9,  '2026-09-14 21:00:00', 'Active',    NULL,                  16, 2),
    (10, '2026-10-03 20:00:00', 'Active',    NULL,                  17, 2),
    (11, '2026-10-20 18:00:00', 'Active',    NULL,                  18, 2),
    (12, '2026-09-14 19:00:00', 'Active',    NULL,                  11, 3),
    (13, '2026-09-21 08:00:00', 'Active',    NULL,                  14, 3),
    (14, '2026-10-11 20:00:00', 'Active',    NULL,                  15, 3),
    (15, '2026-09-15 07:00:00', 'Active',    NULL,                  16, 4),
    (16, '2026-09-13 20:00:00', 'Completed', '2026-10-10 18:00:00', 12, 5),
    (17, '2026-09-25 21:00:00', 'Active',    NULL,                  13, 5);
SET IDENTITY_INSERT dbo.ENROLLMENT OFF;
GO

-- One row per (enrollment, lesson). A NULL CompletedAt means In Progress at the given position;
-- a completed lesson records its whole length as the last position.
INSERT INTO dbo.LESSON_PROGRESS (EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt)
SELECT v.EnrollmentID, v.LessonID,
       CASE WHEN v.CompletedAt IS NULL THEN 'In Progress' ELSE 'Completed' END,
       COALESCE(v.PositionSeconds, l.DurationMinutes * 60),
       CAST(v.CompletedAt AS DATETIME2(0))
FROM (VALUES
    -- Enrollment 1, learner 10, course 1: all seven lessons, the last five on 26 to 29 Oct.
    (1, 1, '2026-10-10 20:00:00', NULL), (1, 2, '2026-10-12 20:00:00', NULL), (1, 3, '2026-10-26 20:00:00', NULL),
    (1, 4, '2026-10-27 20:00:00', NULL), (1, 5, '2026-10-28 20:00:00', NULL), (1, 6, '2026-10-29 08:00:00', NULL),
    (1, 7, '2026-10-29 08:30:00', NULL),
    -- Enrollment 2, learner 11, course 1: completions on 20, 21 and 23 Oct; lesson 6 started, lesson 7 not.
    (2, 1, '2026-10-20 19:00:00', NULL), (2, 2, '2026-10-20 19:30:00', NULL), (2, 3, '2026-10-21 19:00:00', NULL),
    (2, 4, '2026-10-21 19:40:00', NULL), (2, 5, '2026-10-23 19:00:00', NULL), (2, 6, NULL, 120),
    -- Enrollment 3, learner 12, course 1, later withdrawn.
    (3, 1, '2026-09-20 21:00:00', NULL), (3, 2, NULL, 300),
    -- Enrollment 4, learner 13, course 1.
    (4, 1, '2026-10-02 19:00:00', NULL), (4, 2, '2026-10-04 19:00:00', NULL), (4, 3, '2026-10-06 19:00:00', NULL),
    -- Enrollment 5, learner 14, course 1.
    (5, 1, '2026-09-21 08:00:00', NULL), (5, 2, '2026-09-23 08:00:00', NULL), (5, 3, '2026-09-25 08:00:00', NULL),
    (5, 4, '2026-09-28 08:00:00', NULL),
    -- Enrollment 6, learner 9, course 1.
    (6, 1, '2026-10-11 10:00:00', NULL), (6, 2, NULL, 200),
    -- Enrollment 7, learner 10, course 2: finished in September, far from the late October streak.
    (7, 8, '2026-09-11 20:00:00', NULL), (7, 9, '2026-09-13 20:00:00', NULL), (7, 10, '2026-09-15 20:00:00', NULL),
    (7, 11, '2026-09-18 20:00:00', NULL), (7, 12, '2026-09-22 20:00:00', NULL), (7, 13, '2026-09-29 20:00:00', NULL),
    -- Enrollment 8, learner 15, course 2.
    (8, 8, '2026-09-13 19:00:00', NULL), (8, 9, '2026-09-15 19:00:00', NULL), (8, 10, '2026-09-19 19:00:00', NULL),
    (8, 11, '2026-09-24 19:00:00', NULL), (8, 12, '2026-09-30 19:00:00', NULL), (8, 13, '2026-10-04 19:00:00', NULL),
    -- Enrollments 9 to 11, course 2.
    (9, 8, '2026-09-15 21:00:00', NULL), (9, 9, '2026-09-17 21:00:00', NULL), (9, 10, NULL, 60),
    (10, 8, '2026-10-04 20:00:00', NULL), (10, 9, NULL, 400),
    (11, 8, '2026-10-21 18:00:00', NULL),
    -- Enrollment 12, learner 11, course 3: September and 1 Oct only, so the 20 to 23 Oct pattern holds.
    (12, 14, '2026-09-20 19:00:00', NULL), (12, 15, '2026-09-22 19:00:00', NULL), (12, 17, '2026-10-01 19:00:00', NULL),
    (12, 18, NULL, 150),
    -- Enrollment 13, learner 14, course 3: every lesson.
    (13, 14, '2026-09-22 08:00:00', NULL), (13, 15, '2026-09-24 08:00:00', NULL), (13, 16, '2026-09-26 08:00:00', NULL),
    (13, 17, '2026-09-29 08:00:00', NULL), (13, 18, '2026-10-02 08:00:00', NULL), (13, 19, '2026-10-03 08:00:00', NULL),
    -- Enrollment 14, learner 15, course 3.
    (14, 14, '2026-10-12 20:00:00', NULL), (14, 15, NULL, 100),
    -- Enrollment 15, learner 16, course 4: lessons 20, 21 and 23 only, never lesson 24.
    (15, 20, '2026-09-16 07:00:00', NULL), (15, 21, '2026-09-18 07:00:00', NULL), (15, 23, NULL, 120),
    -- Enrollment 16, learner 12, course 5: every lesson, before the course was unpublished.
    (16, 25, '2026-09-14 20:00:00', NULL), (16, 26, '2026-09-17 20:00:00', NULL), (16, 27, '2026-09-20 20:00:00', NULL),
    (16, 28, '2026-09-26 20:00:00', NULL), (16, 29, '2026-10-02 20:00:00', NULL), (16, 30, '2026-10-09 20:00:00', NULL),
    -- Enrollment 17, learner 13, course 5.
    (17, 25, '2026-09-26 21:00:00', NULL), (17, 26, NULL, 250)
) AS v (EnrollmentID, LessonID, CompletedAt, PositionSeconds)
JOIN dbo.LESSON AS l ON l.LessonID = v.LessonID;
GO

-- Reviews come after the progress rows (R11). Review 10 was hidden by a moderator.
SET IDENTITY_INSERT dbo.COURSE_REVIEW ON;
INSERT INTO dbo.COURSE_REVIEW (ReviewID, Rating, Comment, CreatedAt, UpdatedAt, Status, EnrollmentID) VALUES
    (1,  5.0, N'Clear and practical. The exercises helped a lot.',        '2026-10-29 20:00:00', NULL,                  'Visible', 1),
    (2,  4.5, N'Good pace, the JOIN lesson took me two tries.',            '2026-10-21 21:00:00', NULL,                  'Visible', 2),
    (3,  4.5, N'Great start for a beginner.',                              '2026-09-29 08:00:00', NULL,                  'Visible', 5),
    (4,  4.0, N'Useful so far.',                                           '2026-10-12 10:00:00', NULL,                  'Visible', 6),
    (5,  4.0, N'Real data sets, not toy examples.',                        '2026-09-30 20:00:00', NULL,                  'Visible', 7),
    (6,  3.5, N'Charts part was short.',                                   '2026-10-05 19:00:00', NULL,                  'Visible', 8),
    (7,  3.0, N'Setup video is outdated for Windows.',                     '2026-09-20 21:00:00', NULL,                  'Visible', 9),
    (8,  4.5, N'Hooks finally make sense.',                                '2026-10-02 19:00:00', '2026-10-06 19:00:00', 'Visible', 12),
    (9,  5.0, N'Best React course I have taken.',                          '2026-10-04 08:00:00', NULL,                  'Visible', 13),
    (10, 2.0, N'Off-topic message, hidden by a moderator.',                '2026-10-13 20:00:00', NULL,                  'Hidden',  14),
    (11, 3.0, N'Short and clear, I wanted more examples.',                 '2026-09-20 07:00:00', NULL,                  'Visible', 15),
    (12, 2.5, N'The database part needs more detail.',                     '2026-10-10 20:00:00', NULL,                  'Visible', 16);
SET IDENTITY_INSERT dbo.COURSE_REVIEW OFF;
GO
