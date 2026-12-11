-- Serves: Assignment 2, section 2.2.1, view vw_CoursePublicationCheck (spec 8.2).
-- Author: role A, task B19 (name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- The three numbers of constraint 6 for every course, computed in one place so the four triggers
-- of 04-trigger-2-2-1.sql and the demo read the same values.
--   LessonCount   lessons in the modules of the course (LESSON keeps CourseID of its module)
--   VideoMinutes  sum of DurationMinutes over lessons whose ContentType is Video
--   OutcomeCount  rows of COURSE_LEARNING_OUTCOME
--   MeetsRequirements is 1 when there are at least 5 lessons, 15 video minutes and 4 outcomes.
-- A course with no lesson or no outcome gets 0, not NULL, thanks to the LEFT JOIN and COALESCE.
CREATE OR ALTER VIEW dbo.vw_CoursePublicationCheck AS
SELECT
    c.CourseID,
    COALESCE(l.LessonCount, 0)  AS LessonCount,
    COALESCE(l.VideoMinutes, 0) AS VideoMinutes,
    COALESCE(o.OutcomeCount, 0) AS OutcomeCount,
    CAST(CASE WHEN COALESCE(l.LessonCount, 0) >= 5
               AND COALESCE(l.VideoMinutes, 0) >= 15
               AND COALESCE(o.OutcomeCount, 0) >= 4
              THEN 1 ELSE 0 END AS BIT) AS MeetsRequirements
FROM dbo.COURSE AS c
LEFT JOIN (
    SELECT CourseID,
           COUNT(*) AS LessonCount,
           SUM(CASE WHEN ContentType = 'Video' THEN DurationMinutes ELSE 0 END) AS VideoMinutes
    FROM dbo.LESSON
    GROUP BY CourseID
) AS l ON l.CourseID = c.CourseID
LEFT JOIN (
    SELECT CourseID, COUNT(*) AS OutcomeCount
    FROM dbo.COURSE_LEARNING_OUTCOME
    GROUP BY CourseID
) AS o ON o.CourseID = c.CourseID;
GO
