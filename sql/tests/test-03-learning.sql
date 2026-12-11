-- Serves: Assignment 2, section 1.1, tests of the Learning cluster triggers R11, R21, R22 and the three keep triggers (spec 6, 10).
-- Author: role D, task B17 (written ahead by role A on 28 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py test test-03-learning.sql
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Accounts come from 09-data-1-accounts.sql (instructors 6 and 7, learners 10, 11 and 12).
-- Everything else is built here with keys from 9001 up (spec 10). Both courses stay Draft, so R06
-- never interferes, and every move keeps a free position, so R15 never interferes either.
--   Course 9001, owner 6. Module 1: lesson 9001 at 1, lesson 9002 at 2, quiz 9001 at 3. Module 2 empty.
--   Course 9002, owner 7. Module 1: lesson 9003 at 1, quiz 9002 at 2.
--   Enrollment 9001: learner 10 in course 9001, progress on lesson 9001, course review 9001,
--                    attempt 9001 of quiz 9001.
--   Enrollment 9002: learner 11 in course 9001, no progress yet.
--   Enrollment 9003: learner 10 in course 9002, progress on lesson 9003, no review.

SET IDENTITY_INSERT dbo.CATEGORY ON;
INSERT INTO dbo.CATEGORY (CategoryID, Name, Description, ParentCategoryID) VALUES
    (9001, N'Test parent category', NULL, NULL),
    (9002, N'Test child category', NULL, 9001);
SET IDENTITY_INSERT dbo.CATEGORY OFF;

SET IDENTITY_INSERT dbo.COURSE ON;
INSERT INTO dbo.COURSE (CourseID, Title, Language, Status, CreatedAt, CategoryID) VALUES
    (9001, N'Test course one', N'English', 'Draft', '2026-10-01 08:00:00', 9002),
    (9002, N'Test course two', N'English', 'Draft', '2026-10-01 09:00:00', 9002);
SET IDENTITY_INSERT dbo.COURSE OFF;
GO

INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES
    (6, 9001, '2026-10-01 08:00:00', 1, 1),
    (7, 9002, '2026-10-01 09:00:00', 1, 1);

INSERT INTO dbo.MODULE (CourseID, ModuleNo, Title, DisplayOrder) VALUES
    (9001, 1, N'Test module one', 1),
    (9001, 2, N'Test module two', 2),
    (9002, 1, N'Test module', 1);

SET IDENTITY_INSERT dbo.LESSON ON;
INSERT INTO dbo.LESSON (LessonID, Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES
    (9001, N'Lesson 1', 'Video', 'https://example.com/test/9001', 5, 1, 1, 9001, 1),
    (9002, N'Lesson 2', 'Video', 'https://example.com/test/9002', 5, 2, 0, 9001, 1),
    (9003, N'Lesson 1', 'Video', 'https://example.com/test/9003', 5, 1, 1, 9002, 1);
SET IDENTITY_INSERT dbo.LESSON OFF;

SET IDENTITY_INSERT dbo.QUIZ ON;
INSERT INTO dbo.QUIZ (QuizID, Title, QuizType, PassingScore, TimeLimitMinutes, DisplayOrder, CourseID, ModuleNo) VALUES
    (9001, N'Test quiz one', 'Quiz', NULL, NULL, 3, 9001, 1),
    (9002, N'Test quiz two', 'Quiz', NULL, NULL, 2, 9002, 1);
SET IDENTITY_INSERT dbo.QUIZ OFF;

SET IDENTITY_INSERT dbo.ENROLLMENT ON;
INSERT INTO dbo.ENROLLMENT (EnrollmentID, EnrolledAt, Status, CompletedAt, LearnerID, CourseID) VALUES
    (9001, '2026-10-02 08:00:00', 'Active', NULL, 10, 9001),
    (9002, '2026-10-02 09:00:00', 'Active', NULL, 11, 9001),
    (9003, '2026-10-02 10:00:00', 'Active', NULL, 10, 9002);
SET IDENTITY_INSERT dbo.ENROLLMENT OFF;

INSERT INTO dbo.LESSON_PROGRESS (EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt) VALUES
    (9001, 9001, 'Completed', 300, '2026-10-03 08:10:00'),
    (9003, 9003, 'In Progress', 60, NULL);

SET IDENTITY_INSERT dbo.COURSE_REVIEW ON;
INSERT INTO dbo.COURSE_REVIEW (ReviewID, Rating, Comment, CreatedAt, UpdatedAt, Status, EnrollmentID) VALUES
    (9001, 4.5, N'Clear lessons.', '2026-10-04 08:00:00', NULL, 'Visible', 9001);
SET IDENTITY_INSERT dbo.COURSE_REVIEW OFF;

SET IDENTITY_INSERT dbo.QUIZ_ATTEMPT ON;
INSERT INTO dbo.QUIZ_ATTEMPT (AttemptID, AttemptNo, StartedAt, SubmittedAt, EnrollmentID, QuizID) VALUES
    (9001, 1, '2026-10-05 08:00:00', '2026-10-05 08:20:00', 9001, 9001);
SET IDENTITY_INSERT dbo.QUIZ_ATTEMPT OFF;
GO

-- R11 on COURSE_REVIEW (trg_COURSE_REVIEW_R11_Started): a review needs at least one progress row.
EXEC test.ExpectError
    @Case = N'R11 blocked: enrollment 9002, with no lesson progress, writes a review',
    @Sql = N'INSERT INTO dbo.COURSE_REVIEW (Rating, Comment, CreatedAt, Status, EnrollmentID) VALUES (4.0, N''Nice.'', ''2026-10-06 08:00:00'', ''Visible'', 9002);',
    @ErrorNumber = 50011, @MessageContains = N'R11: Enrollment 9002';
EXEC test.ExpectError
    @Case = N'R11 blocked: review 9001 is moved to enrollment 9002, which has not started',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET EnrollmentID = 9002 WHERE ReviewID = 9001;',
    @ErrorNumber = 50011, @MessageContains = N'R11: Enrollment 9002';
EXEC test.ExpectError
    @Case = N'R11 blocked: one INSERT adds reviews of enrollments 9003 (started) and 9002 (not started), only 9002 breaks the rule',
    @Sql = N'INSERT INTO dbo.COURSE_REVIEW (Rating, Comment, CreatedAt, Status, EnrollmentID) VALUES (4.0, N''Good.'', ''2026-10-06 08:00:00'', ''Visible'', 9003), (3.5, N''Fine.'', ''2026-10-06 08:00:00'', ''Visible'', 9002);',
    @ErrorNumber = 50011, @MessageContains = N'R11: Enrollment 9002';
EXEC test.ExpectOk
    @Case = N'R11 passes: enrollment 9003, which has progress, writes a review',
    @Sql = N'INSERT INTO dbo.COURSE_REVIEW (Rating, Comment, CreatedAt, Status, EnrollmentID) VALUES (4.0, N''Good.'', ''2026-10-06 08:00:00'', ''Visible'', 9003);';
EXEC test.ExpectOk
    @Case = N'R11 passes: enrollment 9002 starts lesson 9001, then writes a review',
    @Sql = N'INSERT INTO dbo.LESSON_PROGRESS (EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt) VALUES (9002, 9001, ''In Progress'', 30, NULL);
INSERT INTO dbo.COURSE_REVIEW (Rating, Comment, CreatedAt, Status, EnrollmentID) VALUES (4.0, N''Nice.'', ''2026-10-06 08:00:00'', ''Visible'', 9002);';
EXEC test.ExpectOk
    @Case = N'R11 passes: the rating and status of review 9001 change, its enrollment stays',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET Rating = 3.0, UpdatedAt = ''2026-10-07 08:00:00'', Status = ''Hidden'' WHERE ReviewID = 9001;';
GO

-- R11 on LESSON_PROGRESS (trg_LESSON_PROGRESS_R11_KeepStarted): a reviewed enrollment keeps a progress row.
EXEC test.ExpectError
    @Case = N'R11 blocked: the only progress row of enrollment 9001, which has review 9001, is deleted',
    @Sql = N'DELETE FROM dbo.LESSON_PROGRESS WHERE EnrollmentID = 9001 AND LessonID = 9001;',
    @ErrorNumber = 50011, @MessageContains = N'R11: Enrollment 9001';
EXEC test.ExpectError
    @Case = N'R11 blocked: one DELETE removes the progress of enrollments 9003 (no review) and 9001 (reviewed), only 9001 breaks the rule',
    @Sql = N'DELETE FROM dbo.LESSON_PROGRESS WHERE EnrollmentID IN (9001, 9003);',
    @ErrorNumber = 50011, @MessageContains = N'R11: Enrollment 9001';
EXEC test.ExpectOk
    @Case = N'R11 passes: the progress of enrollment 9003, which has no review, is deleted',
    @Sql = N'DELETE FROM dbo.LESSON_PROGRESS WHERE EnrollmentID = 9003;';
EXEC test.ExpectOk
    @Case = N'R11 passes: enrollment 9001 starts lesson 9002, then the progress row of lesson 9001 is deleted',
    @Sql = N'INSERT INTO dbo.LESSON_PROGRESS (EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt) VALUES (9001, 9002, ''In Progress'', 30, NULL);
DELETE FROM dbo.LESSON_PROGRESS WHERE EnrollmentID = 9001 AND LessonID = 9001;';
EXEC test.ExpectOk
    @Case = N'R11 passes: review 9001 is deleted first, then the last progress row of enrollment 9001',
    @Sql = N'DELETE FROM dbo.COURSE_REVIEW WHERE ReviewID = 9001;
DELETE FROM dbo.LESSON_PROGRESS WHERE EnrollmentID = 9001;';
GO

-- R21 (trg_LESSON_PROGRESS_R21_SameCourse): the lesson is in the course of the enrollment.
EXEC test.ExpectError
    @Case = N'R21 blocked: enrollment 9001 (course 9001) records progress on lesson 9003 of course 9002',
    @Sql = N'INSERT INTO dbo.LESSON_PROGRESS (EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt) VALUES (9001, 9003, ''In Progress'', 10, NULL);',
    @ErrorNumber = 50021, @MessageContains = N'R21: Lesson 9003';
EXEC test.ExpectError
    @Case = N'R21 blocked: the progress row of enrollment 9003 is switched to lesson 9001 of course 9001',
    @Sql = N'UPDATE dbo.LESSON_PROGRESS SET LessonID = 9001 WHERE EnrollmentID = 9003 AND LessonID = 9003;',
    @ErrorNumber = 50021, @MessageContains = N'R21: Lesson 9001';
EXEC test.ExpectError
    @Case = N'R21 blocked: the progress row on lesson 9003 is moved to enrollment 9002 of course 9001',
    @Sql = N'UPDATE dbo.LESSON_PROGRESS SET EnrollmentID = 9002 WHERE EnrollmentID = 9003 AND LessonID = 9003;',
    @ErrorNumber = 50021, @MessageContains = N'enrollment 9002';
EXEC test.ExpectError
    @Case = N'R21 blocked: one INSERT records lesson 9002 for enrollment 9001 and lesson 9003 for enrollment 9002, only the second breaks the rule',
    @Sql = N'INSERT INTO dbo.LESSON_PROGRESS (EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt) VALUES (9001, 9002, ''In Progress'', 10, NULL), (9002, 9003, ''In Progress'', 10, NULL);',
    @ErrorNumber = 50021, @MessageContains = N'enrollment 9002';
EXEC test.ExpectOk
    @Case = N'R21 passes: enrollment 9002 records progress on lesson 9002 of its own course',
    @Sql = N'INSERT INTO dbo.LESSON_PROGRESS (EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt) VALUES (9002, 9002, ''In Progress'', 10, NULL);';
EXEC test.ExpectOk
    @Case = N'R21 passes: enrollment 9003 finishes lesson 9003 (same rows, new status)',
    @Sql = N'UPDATE dbo.LESSON_PROGRESS SET CompletionStatus = ''Completed'', LastPositionSeconds = 300, CompletedAt = ''2026-10-06 09:00:00'' WHERE EnrollmentID = 9003 AND LessonID = 9003;';
GO

-- R22 (trg_QUIZ_ATTEMPT_R22_SameCourse): the quiz of an attempt is in the course of the enrollment.
EXEC test.ExpectError
    @Case = N'R22 blocked: enrollment 9003 (course 9002) starts an attempt of quiz 9001 of course 9001',
    @Sql = N'INSERT INTO dbo.QUIZ_ATTEMPT (AttemptNo, StartedAt, EnrollmentID, QuizID) VALUES (1, ''2026-10-06 08:00:00'', 9003, 9001);',
    @ErrorNumber = 50022, @MessageContains = N'R22: Enrollment 9003';
EXEC test.ExpectError
    @Case = N'R22 blocked: attempt 9001 is switched to quiz 9002 of course 9002',
    @Sql = N'UPDATE dbo.QUIZ_ATTEMPT SET QuizID = 9002 WHERE AttemptID = 9001;',
    @ErrorNumber = 50022, @MessageContains = N'attempt 9001';
EXEC test.ExpectError
    @Case = N'R22 blocked: attempt 9001 is moved to enrollment 9003 of course 9002',
    @Sql = N'UPDATE dbo.QUIZ_ATTEMPT SET EnrollmentID = 9003 WHERE AttemptID = 9001;',
    @ErrorNumber = 50022, @MessageContains = N'R22: Enrollment 9003';
EXEC test.ExpectError
    @Case = N'R22 blocked: one INSERT starts attempts of quiz 9001 for enrollments 9002 and 9003, only 9003 breaks the rule',
    @Sql = N'INSERT INTO dbo.QUIZ_ATTEMPT (AttemptNo, StartedAt, EnrollmentID, QuizID) VALUES (1, ''2026-10-06 08:00:00'', 9002, 9001), (1, ''2026-10-06 08:00:00'', 9003, 9001);',
    @ErrorNumber = 50022, @MessageContains = N'R22: Enrollment 9003';
EXEC test.ExpectOk
    @Case = N'R22 passes: enrollment 9002 starts an attempt of quiz 9001 of its own course',
    @Sql = N'INSERT INTO dbo.QUIZ_ATTEMPT (AttemptNo, StartedAt, EnrollmentID, QuizID) VALUES (1, ''2026-10-06 08:00:00'', 9002, 9001);';
EXEC test.ExpectOk
    @Case = N'R22 passes: attempt 9001 gets a new submission time',
    @Sql = N'UPDATE dbo.QUIZ_ATTEMPT SET SubmittedAt = ''2026-10-05 08:25:00'' WHERE AttemptID = 9001;';
GO

-- Keep triggers (trg_LESSON_KeepCourse, trg_QUIZ_KeepCourse, trg_ENROLLMENT_KeepCourse): the other
-- side of R21, R22, R24 and R25. Lessons, quizzes and enrollments stay in their course, error 50099.
EXEC test.ExpectError
    @Case = N'Keep blocked: lesson 9002 moves to course 9002 (module 1, free position 5)',
    @Sql = N'UPDATE dbo.LESSON SET CourseID = 9002, ModuleNo = 1, DisplayOrder = 5 WHERE LessonID = 9002;',
    @ErrorNumber = 50099, @MessageContains = N'R21 to R25: Lesson 9002';
EXEC test.ExpectError
    @Case = N'Keep blocked: one UPDATE moves lesson 9001 to module 2 of its course and lesson 9002 to course 9002, only 9002 breaks the rule',
    @Sql = N'UPDATE dbo.LESSON SET CourseID = CASE WHEN LessonID = 9002 THEN 9002 ELSE CourseID END,
    ModuleNo = CASE WHEN LessonID = 9001 THEN 2 ELSE 1 END,
    DisplayOrder = CASE WHEN LessonID = 9002 THEN 5 ELSE DisplayOrder END
WHERE LessonID IN (9001, 9002);',
    @ErrorNumber = 50099, @MessageContains = N'R21 to R25: Lesson 9002';
EXEC test.ExpectError
    @Case = N'Keep blocked: quiz 9001 moves to course 9002 (module 1, free position 5)',
    @Sql = N'UPDATE dbo.QUIZ SET CourseID = 9002, ModuleNo = 1, DisplayOrder = 5 WHERE QuizID = 9001;',
    @ErrorNumber = 50099, @MessageContains = N'R21 to R25: Quiz 9001';
EXEC test.ExpectError
    @Case = N'Keep blocked: one UPDATE moves quiz 9001 to module 2 of its course and quiz 9002 to course 9001, only 9002 breaks the rule',
    @Sql = N'UPDATE dbo.QUIZ SET CourseID = CASE WHEN QuizID = 9002 THEN 9001 ELSE CourseID END,
    ModuleNo = CASE WHEN QuizID = 9001 THEN 2 ELSE 1 END,
    DisplayOrder = CASE WHEN QuizID = 9002 THEN 6 ELSE DisplayOrder END
WHERE QuizID IN (9001, 9002);',
    @ErrorNumber = 50099, @MessageContains = N'R21 to R25: Quiz 9002';
EXEC test.ExpectError
    @Case = N'Keep blocked: enrollment 9002 moves to course 9002',
    @Sql = N'UPDATE dbo.ENROLLMENT SET CourseID = 9002 WHERE EnrollmentID = 9002;',
    @ErrorNumber = 50099, @MessageContains = N'R21 to R25: Enrollment 9002';
EXEC test.ExpectError
    @Case = N'Keep blocked: enrollment 9002 is handed to learner 12',
    @Sql = N'UPDATE dbo.ENROLLMENT SET LearnerID = 12 WHERE EnrollmentID = 9002;',
    @ErrorNumber = 50099, @MessageContains = N'R21 to R25: Enrollment 9002';
EXEC test.ExpectError
    @Case = N'Keep blocked: one UPDATE withdraws enrollment 9001 and moves enrollment 9002 to learner 12, only 9002 breaks the rule',
    @Sql = N'UPDATE dbo.ENROLLMENT SET Status = CASE WHEN EnrollmentID = 9001 THEN ''Withdrawn'' ELSE Status END,
    LearnerID = CASE WHEN EnrollmentID = 9002 THEN 12 ELSE LearnerID END
WHERE EnrollmentID IN (9001, 9002);',
    @ErrorNumber = 50099, @MessageContains = N'R21 to R25: Enrollment 9002';
EXEC test.ExpectOk
    @Case = N'Keep passes: lesson 9002 moves to module 2 of the same course',
    @Sql = N'UPDATE dbo.LESSON SET ModuleNo = 2 WHERE LessonID = 9002;';
EXEC test.ExpectOk
    @Case = N'Keep passes: quiz 9001 moves to module 2 of the same course',
    @Sql = N'UPDATE dbo.QUIZ SET ModuleNo = 2 WHERE QuizID = 9001;';
EXEC test.ExpectOk
    @Case = N'Keep passes: enrollment 9002 is withdrawn',
    @Sql = N'UPDATE dbo.ENROLLMENT SET Status = ''Withdrawn'' WHERE EnrollmentID = 9002;';
EXEC test.ExpectOk
    @Case = N'Keep passes: an UPDATE writes the same course and learner back into enrollment 9001',
    @Sql = N'UPDATE dbo.ENROLLMENT SET CourseID = 9001, LearnerID = 10 WHERE EnrollmentID = 9001;';
-- R11 on LESSON_PROGRESS, UPDATE side (added 2 Dec 2026 after the project review): moving the last
-- progress row of a reviewed enrollment to another enrollment of the same course empties it as a
-- DELETE would. Both enrollments are in course 9001, so R21 stays quiet.
EXEC test.ExpectError
    @Case = N'R11 blocked: the only progress row of enrollment 9001, which has review 9001, is moved to enrollment 9002 of the same course',
    @Sql = N'UPDATE dbo.LESSON_PROGRESS SET EnrollmentID = 9002 WHERE EnrollmentID = 9001 AND LessonID = 9001;',
    @ErrorNumber = 50011, @MessageContains = N'R11: Enrollment 9001 has course review 9001';
EXEC test.ExpectOk
    @Case = N'R11 passes: enrollment 9001 starts lesson 9002, then its progress row of lesson 9001 moves to enrollment 9002',
    @Sql = N'INSERT INTO dbo.LESSON_PROGRESS (EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt) VALUES (9001, 9002, ''In Progress'', 30, NULL);
UPDATE dbo.LESSON_PROGRESS SET EnrollmentID = 9002 WHERE EnrollmentID = 9001 AND LessonID = 9001;';
EXEC test.ExpectOk
    @Case = N'R11 passes: the progress row of enrollment 9001 changes status and position, its enrollment stays',
    @Sql = N'UPDATE dbo.LESSON_PROGRESS SET CompletionStatus = ''In Progress'', LastPositionSeconds = 120, CompletedAt = NULL WHERE EnrollmentID = 9001 AND LessonID = 9001;';

-- Review of the Learning cluster by role D (B30 step 1, 3 Dec 2026). Each case below covers an
-- operation the cases above did not try. Fixture rows are the ones described at the top of the file;
-- quiz 9003 is new and is created inside its own case.

-- R10, declared side: the wording says "regardless of the enrollment's Status".
EXEC test.ExpectError
    @Case = N'R10 blocked: learner 11 withdraws enrollment 9002, then enrolls in course 9001 again',
    @Sql = N'UPDATE dbo.ENROLLMENT SET Status = ''Withdrawn'' WHERE EnrollmentID = 9002;
INSERT INTO dbo.ENROLLMENT (EnrolledAt, Status, LearnerID, CourseID) VALUES (''2026-10-09 10:00:00'', ''Active'', 11, 9001);',
    @ErrorNumber = 2627, @MessageContains = N'UQ_ENROLLMENT_R10_LearnerCourse';
EXEC test.ExpectError
    @Case = N'R10 blocked: one INSERT enrolls learner 12 in course 9001 twice',
    @Sql = N'INSERT INTO dbo.ENROLLMENT (EnrolledAt, Status, LearnerID, CourseID) VALUES (''2026-10-09 10:00:00'', ''Active'', 12, 9001), (''2026-10-09 11:00:00'', ''Active'', 12, 9001);',
    @ErrorNumber = 2627, @MessageContains = N'UQ_ENROLLMENT_R10_LearnerCourse';
EXEC test.ExpectOk
    @Case = N'R10 passes: learner 12 enrolls in course 9001, which learners 10 and 11 already take',
    @Sql = N'INSERT INTO dbo.ENROLLMENT (EnrolledAt, Status, LearnerID, CourseID) VALUES (''2026-10-09 10:00:00'', ''Active'', 12, 9001);';

-- R12, declared side: the INSERT path and the edges of the nine levels.
EXEC test.ExpectError
    @Case = N'R12 blocked: enrollment 9003, which has progress, writes a review rated 3.7',
    @Sql = N'INSERT INTO dbo.COURSE_REVIEW (Rating, Comment, CreatedAt, Status, EnrollmentID) VALUES (3.7, N''Ok.'', ''2026-10-06 08:00:00'', ''Visible'', 9003);',
    @ErrorNumber = 547, @MessageContains = N'CK_COURSE_REVIEW_R12_Rating';
EXEC test.ExpectError
    @Case = N'R12 blocked: rating 5.5, above the highest level',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET Rating = 5.5 WHERE ReviewID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_COURSE_REVIEW_R12_Rating';
EXEC test.ExpectError
    @Case = N'R12 blocked: rating 4.25, which DECIMAL(2,1) rounds to 4.3',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET Rating = 4.25 WHERE ReviewID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_COURSE_REVIEW_R12_Rating';
EXEC test.ExpectOk
    @Case = N'R12 passes: the lowest level 1.0 and the highest level 5.0',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET Rating = 1.0 WHERE ReviewID = 9001;
UPDATE dbo.COURSE_REVIEW SET Rating = 5.0 WHERE ReviewID = 9001;';
-- Not a violation, recorded so the behaviour is known: DECIMAL(2,1) rounds 4.45 to 4.5 before the
-- CHECK runs, so the stored value is a valid level although the value sent was not one.
EXEC test.ExpectOk
    @Case = N'R12 note: rating 4.45 is accepted and stored as 4.5 (rounded before the CHECK)',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET Rating = 4.45 WHERE ReviewID = 9001;
IF NOT EXISTS (SELECT 1 FROM dbo.COURSE_REVIEW WHERE ReviewID = 9001 AND Rating = 4.5) THROW 50000, N''Rating was not stored as 4.5.'', 1;';

-- R11: the rule needs one progress row of any status, and keeps holding through updates that
-- change a row without emptying the enrollment.
EXEC test.ExpectOk
    @Case = N'R11 passes: enrollment 9002 opens lesson 9002 (In Progress at second 0), then writes a review',
    @Sql = N'INSERT INTO dbo.LESSON_PROGRESS (EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt) VALUES (9002, 9002, ''In Progress'', 0, NULL);
INSERT INTO dbo.COURSE_REVIEW (Rating, Comment, CreatedAt, Status, EnrollmentID) VALUES (3.0, N''Just started.'', ''2026-10-06 08:00:00'', ''Visible'', 9002);';
EXEC test.ExpectOk
    @Case = N'R11 passes: the only progress row of reviewed enrollment 9001 switches from lesson 9001 to lesson 9002 of the same course',
    @Sql = N'UPDATE dbo.LESSON_PROGRESS SET LessonID = 9002 WHERE EnrollmentID = 9001 AND LessonID = 9001;';
EXEC test.ExpectOk
    @Case = N'R11 passes: an UPDATE writes the same enrollment back into review 9001',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET EnrollmentID = 9001 WHERE ReviewID = 9001;';
EXEC test.ExpectOk
    @Case = N'R11 passes: reviewed enrollments 9001 and 9002 swap their only progress rows in one UPDATE',
    @Sql = N'INSERT INTO dbo.LESSON_PROGRESS (EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt) VALUES (9002, 9002, ''In Progress'', 30, NULL);
INSERT INTO dbo.COURSE_REVIEW (Rating, Comment, CreatedAt, Status, EnrollmentID) VALUES (4.0, N''Nice.'', ''2026-10-06 08:00:00'', ''Visible'', 9002);
UPDATE dbo.LESSON_PROGRESS SET EnrollmentID = CASE WHEN EnrollmentID = 9001 THEN 9002 ELSE 9001 END
WHERE (EnrollmentID = 9001 AND LessonID = 9001) OR (EnrollmentID = 9002 AND LessonID = 9002);';
EXEC test.ExpectError
    @Case = N'R11 blocked: one DELETE empties reviewed enrollments 9001 and 9002, the message names 9001 first',
    @Sql = N'INSERT INTO dbo.LESSON_PROGRESS (EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt) VALUES (9002, 9002, ''In Progress'', 30, NULL);
INSERT INTO dbo.COURSE_REVIEW (Rating, Comment, CreatedAt, Status, EnrollmentID) VALUES (4.0, N''Nice.'', ''2026-10-06 08:00:00'', ''Visible'', 9002);
DELETE FROM dbo.LESSON_PROGRESS WHERE EnrollmentID IN (9001, 9002);',
    @ErrorNumber = 50011, @MessageContains = N'R11: Enrollment 9001 has course review 9001';

-- R21 and R22: updates that change both foreign keys, or move the parent inside its course.
EXEC test.ExpectOk
    @Case = N'R21 passes: one UPDATE moves the progress row (9003, 9003) to (9002, 9002), both in course 9001',
    @Sql = N'UPDATE dbo.LESSON_PROGRESS SET EnrollmentID = 9002, LessonID = 9002 WHERE EnrollmentID = 9003 AND LessonID = 9003;';
EXEC test.ExpectOk
    @Case = N'Keep passes: lesson 9001, which has progress, moves to module 2 of the same course',
    @Sql = N'UPDATE dbo.LESSON SET ModuleNo = 2, DisplayOrder = 1 WHERE LessonID = 9001;';
EXEC test.ExpectOk
    @Case = N'R22 passes: attempt 9001 switches to new quiz 9003 of the same course 9001',
    @Sql = N'SET IDENTITY_INSERT dbo.QUIZ ON;
INSERT INTO dbo.QUIZ (QuizID, Title, QuizType, PassingScore, TimeLimitMinutes, DisplayOrder, CourseID, ModuleNo) VALUES (9003, N''Test quiz three'', ''Quiz'', NULL, NULL, 1, 9001, 2);
SET IDENTITY_INSERT dbo.QUIZ OFF;
UPDATE dbo.QUIZ_ATTEMPT SET QuizID = 9003 WHERE AttemptID = 9001;';

-- Parent side DELETE: the foreign keys stop a lesson, quiz or enrollment that still has children
-- from disappearing, which is why the keep triggers need not watch DELETE.
EXEC test.ExpectError
    @Case = N'Parent DELETE blocked: lesson 9001 still has progress of enrollment 9001',
    @Sql = N'DELETE FROM dbo.LESSON WHERE LessonID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'FK_LESSON_PROGRESS_LESSON';
EXEC test.ExpectError
    @Case = N'Parent DELETE blocked: enrollment 9003 still has progress on lesson 9003',
    @Sql = N'DELETE FROM dbo.ENROLLMENT WHERE EnrollmentID = 9003;',
    @ErrorNumber = 547, @MessageContains = N'FK_LESSON_PROGRESS_ENROLLMENT';
EXEC test.ExpectError
    @Case = N'Parent DELETE blocked: quiz 9001 still has attempt 9001',
    @Sql = N'DELETE FROM dbo.QUIZ WHERE QuizID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'FK_QUIZ_ATTEMPT_QUIZ';
GO
