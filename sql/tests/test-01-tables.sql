-- Serves: Assignment 2, section 1.1, tests of the declared constraints in 01-tables.sql (spec 5.3, 6, 10).
-- Author: role A, task B06 (moved from role E on 7 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py test test-01-tables.sql
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Layout. Part 1 builds a small fixture. Part 2 covers the declared parts of the semantic
-- constraints in spec 6 (R01, R02, R03, R04, R08, R10, R12, R14, R15, R17, R18, R19, R23), each
-- with blocked cases and at least one case that passes. Part 3 covers every row of spec 5.3.
-- Part 4 covers the value sets, the remaining UNIQUE constraints, foreign keys to the subclasses
-- and the delete rule of decision D9.
-- Every blocked case passes @MessageContains with the constraint name, because all CHECK and
-- FOREIGN KEY violations raise the same number 547. Unique indexes (UX_) raise 2601, UNIQUE
-- constraints and primary keys raise 2627. Each case runs in its own transaction that the
-- harness rolls back, so cases never see each other's changes.
--
-- Part 1. Fixture.
-- Accounts come from 09-data-1-accounts.sql: admins 1 to 5, instructors 5 to 9, learners 9 to 18,
-- pending application 9 of user 12. Every other row is built here with keys from 9001 up, a range
-- the sample data never uses (spec 10), so this file does not depend on 09-data-2 to 09-data-6.
-- The fixture already obeys the triggers planned for Sprint 2: course 9001 is a Draft with an
-- owner, one primary topic, five lessons, 24 video minutes and four learning outcomes (R06 for
-- the pending publication review); lesson and quiz orders never collide inside a module (R15);
-- every related lesson, attempt and question stays in its own course (R21, R22, R24, R25); the
-- options of a question go in one INSERT with a valid number of correct answers (R08); a lesson
-- progress row exists before the review (R11); the top answer is written by an instructor of the
-- course with the session context set (R13, R14).

SET IDENTITY_INSERT dbo.CATEGORY ON;
INSERT INTO dbo.CATEGORY (CategoryID, Name, Description, ParentCategoryID) VALUES
    (9001, N'Test parent category', NULL, NULL),
    (9002, N'Test child category', NULL, 9001);
SET IDENTITY_INSERT dbo.CATEGORY OFF;

SET IDENTITY_INSERT dbo.TOPIC ON;
INSERT INTO dbo.TOPIC (TopicID, Name) VALUES (9001, N'Test topic A'), (9002, N'Test topic B'), (9003, N'Test topic C');
SET IDENTITY_INSERT dbo.TOPIC OFF;

SET IDENTITY_INSERT dbo.COURSE ON;
INSERT INTO dbo.COURSE (CourseID, Title, Subtitle, Description, Level, Language, Status, CreatedAt, PublishedAt, CategoryID) VALUES
    (9001, N'Test course one', NULL, NULL, 'Beginner', N'English', 'Draft', '2026-10-01 08:00:00', NULL, 9002),
    (9002, N'Test course two', NULL, NULL, 'Beginner', N'English', 'Draft', '2026-10-01 09:00:00', NULL, 9002);
SET IDENTITY_INSERT dbo.COURSE OFF;
GO

INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES
    (6, 9001, '2026-10-01 08:00:00', 1, 1),
    (7, 9001, '2026-10-01 08:30:00', 0, 1),
    (8, 9002, '2026-10-01 09:00:00', 1, 1);

INSERT INTO dbo.COURSE_LEARNING_OUTCOME (CourseID, LearningOutcome) VALUES
    (9001, N'Test outcome 1'), (9001, N'Test outcome 2'), (9001, N'Test outcome 3'), (9001, N'Test outcome 4');

INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (9001, 9001, 1), (9002, 9001, 0);

INSERT INTO dbo.MODULE (CourseID, ModuleNo, Title, Description, DisplayOrder) VALUES
    (9001, 1, N'Test module one', NULL, 1),
    (9001, 2, N'Test module two', NULL, 2),
    (9002, 1, N'Test module three', NULL, 1);
GO

-- Module (9001, 1) holds lessons at orders 1 to 3 and quiz 9001 at order 4.
-- Module (9001, 2) holds lessons at orders 1 and 2 and practice test 9002 at order 3.
SET IDENTITY_INSERT dbo.LESSON ON;
INSERT INTO dbo.LESSON (LessonID, Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES
    (9001, N'Test lesson 1', 'Video',   'https://example.com/test/9001', 10, 1, 1, 9001, 1),
    (9002, N'Test lesson 2', 'Article', 'https://example.com/test/9002',  5, 2, 0, 9001, 1),
    (9003, N'Test lesson 3', 'Video',   'https://example.com/test/9003',  8, 3, 0, 9001, 1),
    (9004, N'Test lesson 4', 'Video',   'https://example.com/test/9004',  6, 1, 0, 9001, 2),
    (9005, N'Test lesson 5', 'Article', 'https://example.com/test/9005',  4, 2, 0, 9001, 2),
    (9006, N'Test lesson 6', 'Video',   'https://example.com/test/9006',  7, 1, 0, 9002, 1);
SET IDENTITY_INSERT dbo.LESSON OFF;

SET IDENTITY_INSERT dbo.QUIZ ON;
INSERT INTO dbo.QUIZ (QuizID, Title, QuizType, PassingScore, TimeLimitMinutes, DisplayOrder, CourseID, ModuleNo) VALUES
    (9001, N'Test quiz',          'Quiz',          NULL, NULL, 4, 9001, 1),
    (9002, N'Test practice test', 'Practice Test', 70,   30,   3, 9001, 2);
SET IDENTITY_INSERT dbo.QUIZ OFF;
GO

INSERT INTO dbo.QUIZ_QUESTION (QuizID, QuestionNo, Prompt, QuestionType, Points, Explanation, RelatedLessonID) VALUES
    (9001, 1, N'Test question 1', 'Multiple Choice',    1, NULL, 9001),
    (9001, 2, N'Test question 2', 'Multiple Selection', 2, NULL, NULL),
    (9002, 1, N'Test question 3', 'Multiple Choice',    1, NULL, 9004);

INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (9001, 1, 1, N'Option A', 1), (9001, 1, 2, N'Option B', 0), (9001, 1, 3, N'Option C', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (9001, 2, 1, N'Option A', 1), (9001, 2, 2, N'Option B', 1), (9001, 2, 3, N'Option C', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (9002, 1, 1, N'Option A', 1), (9002, 1, 2, N'Option B', 0);

-- Publication review 9001 is submitted and not processed yet; course 9001 meets R06.
SET IDENTITY_INSERT dbo.PUBLICATION_REVIEW ON;
INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, Decision, Feedback, ReviewedAt, CourseID, ReviewerID) VALUES
    (9001, '2026-10-02 09:00:00', NULL, NULL, NULL, 9001, NULL);
SET IDENTITY_INSERT dbo.PUBLICATION_REVIEW OFF;
GO

-- Learners 10 and 11 both take course 9001.
SET IDENTITY_INSERT dbo.ENROLLMENT ON;
INSERT INTO dbo.ENROLLMENT (EnrollmentID, EnrolledAt, Status, CompletedAt, LearnerID, CourseID) VALUES
    (9001, '2026-10-05 10:00:00', 'Active', NULL, 10, 9001),
    (9002, '2026-10-05 11:00:00', 'Active', NULL, 11, 9001);
SET IDENTITY_INSERT dbo.ENROLLMENT OFF;

INSERT INTO dbo.LESSON_PROGRESS (EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt) VALUES
    (9001, 9001, 'Completed',   600, '2026-10-06 10:00:00'),
    (9002, 9001, 'In Progress', 120, NULL);

SET IDENTITY_INSERT dbo.QUIZ_ATTEMPT ON;
INSERT INTO dbo.QUIZ_ATTEMPT (AttemptID, AttemptNo, StartedAt, SubmittedAt, EnrollmentID, QuizID) VALUES
    (9001, 1, '2026-10-06 11:00:00', NULL, 9001, 9001);
SET IDENTITY_INSERT dbo.QUIZ_ATTEMPT OFF;
GO

SET IDENTITY_INSERT dbo.COURSE_QUESTION ON;
INSERT INTO dbo.COURSE_QUESTION (QuestionID, Title, Body, CreatedAt, Status, EnrollmentID, LessonID) VALUES
    (9001, N'Test question about lesson 1', NULL, '2026-10-06 12:00:00', 'Visible', 9001, 9001),
    (9002, N'Second test question',         NULL, '2026-10-06 13:00:00', 'Visible', 9002, NULL);
SET IDENTITY_INSERT dbo.COURSE_QUESTION OFF;

-- Instructor 6 owns course 9001 and marks the top answer (R14, decision D5).
EXEC sys.sp_set_session_context @key = N'UserID', @value = 6;
INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES
    (9001, 1, N'Instructor answer', '2026-10-06 14:00:00', 1, 'Visible', 6),
    (9001, 2, N'Learner answer',    '2026-10-06 15:00:00', 0, 'Visible', 11);

SET IDENTITY_INSERT dbo.COURSE_REVIEW ON;
INSERT INTO dbo.COURSE_REVIEW (ReviewID, Rating, Comment, CreatedAt, UpdatedAt, Status, EnrollmentID) VALUES
    (9001, 4.5, N'Clear and short.', '2026-10-07 09:00:00', NULL, 'Visible', 9001);
SET IDENTITY_INSERT dbo.COURSE_REVIEW OFF;
GO

-- Part 2. Declared parts of the semantic constraints (spec 6).

-- R01: an administrator does not decide their own application.
EXEC test.ExpectError
    @Case = N'R01 blocked: administrator 2 decides their own application',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, DecisionAt, ApplicantID, DeciderID) VALUES (''2026-10-01 10:00:00'', ''Rejected'', ''2026-10-02 10:00:00'', 2, 2);',
    @ErrorNumber = 547, @MessageContains = N'CK_INSTRUCTOR_APPLICATION_R01_NotSelfDecided';
EXEC test.ExpectOk
    @Case = N'R01 passes: administrator 1 decides the application of administrator 2',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, DecisionAt, ApplicantID, DeciderID) VALUES (''2026-10-01 10:00:00'', ''Rejected'', ''2026-10-02 10:00:00'', 2, 1);';
GO

-- R02: at most one pending application per account.
EXEC test.ExpectError
    @Case = N'R02 blocked: user 12 sends a second pending application',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, ApplicantID) VALUES (''2026-10-30 10:00:00'', ''Pending'', 12);',
    @ErrorNumber = 2601, @MessageContains = N'UX_INSTRUCTOR_APPLICATION_R02_OnePending';
EXEC test.ExpectOk
    @Case = N'R02 passes: user 13 sends a first pending application',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, ApplicantID) VALUES (''2026-10-30 10:00:00'', ''Pending'', 13);';
GO

-- R03, declared half: at most one owner per course.
EXEC test.ExpectError
    @Case = N'R03 blocked: a second owner for course 9001',
    @Sql = N'INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (8, 9001, ''2026-10-03 08:00:00'', 1, 1);',
    @ErrorNumber = 2601, @MessageContains = N'UX_TEACHES_R03_OneOwner';
EXEC test.ExpectOk
    @Case = N'R03 passes: a co-teacher who is not an owner',
    @Sql = N'INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (8, 9001, ''2026-10-03 08:00:00'', 0, 1);';
EXEC test.ExpectOk
    @Case = N'R03 passes: owner changes from 6 to 7 in a single UPDATE (spec 6)',
    @Sql = N'UPDATE dbo.TEACHES SET IsOwner = CASE WHEN InstructorID = 7 THEN 1 ELSE 0 END WHERE CourseID = 9001 AND InstructorID IN (6, 7);';
GO

-- R04, declared half: at most one primary topic per course.
EXEC test.ExpectError
    @Case = N'R04 blocked: a second primary topic for course 9001',
    @Sql = N'UPDATE dbo.TAGGED_WITH SET IsPrimary = 1 WHERE TopicID = 9002 AND CourseID = 9001;',
    @ErrorNumber = 2601, @MessageContains = N'UX_TAGGED_WITH_R04_OnePrimary';
EXEC test.ExpectOk
    @Case = N'R04 passes: primary topic moves from 9001 to 9002 in a single UPDATE',
    @Sql = N'UPDATE dbo.TAGGED_WITH SET IsPrimary = CASE WHEN TopicID = 9002 THEN 1 ELSE 0 END WHERE CourseID = 9001;';
GO

-- R08, declared half: at most five options per question (key plus CHECK on OptionNo).
EXEC test.ExpectError
    @Case = N'R08 blocked: option number 6',
    @Sql = N'INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES (9001, 1, 6, N''Option F'', 0);',
    @ErrorNumber = 547, @MessageContains = N'CK_ANSWER_OPTION_R08_MaxFive';
EXEC test.ExpectError
    @Case = N'R08 blocked: option number 1 used twice in the same question',
    @Sql = N'INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES (9001, 1, 1, N''Option again'', 0);',
    @ErrorNumber = 2627, @MessageContains = N'PK_ANSWER_OPTION';
EXEC test.ExpectOk
    @Case = N'R08 passes: options 4 and 5 bring the question to five options',
    @Sql = N'INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES (9001, 1, 4, N''Option D'', 0), (9001, 1, 5, N''Option E'', 0);';
GO

-- R10: one enrollment per learner and course.
EXEC test.ExpectError
    @Case = N'R10 blocked: learner 10 enrolls in course 9001 twice',
    @Sql = N'INSERT INTO dbo.ENROLLMENT (EnrolledAt, Status, LearnerID, CourseID) VALUES (''2026-10-09 10:00:00'', ''Active'', 10, 9001);',
    @ErrorNumber = 2627, @MessageContains = N'UQ_ENROLLMENT_R10_LearnerCourse';
EXEC test.ExpectOk
    @Case = N'R10 passes: learner 10 enrolls in course 9002',
    @Sql = N'INSERT INTO dbo.ENROLLMENT (EnrolledAt, Status, LearnerID, CourseID) VALUES (''2026-10-09 10:00:00'', ''Active'', 10, 9002);';
GO

-- R12: the rating is one of nine half-star levels.
EXEC test.ExpectError
    @Case = N'R12 blocked: rating 4.2',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET Rating = 4.2 WHERE ReviewID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_COURSE_REVIEW_R12_Rating';
EXEC test.ExpectError
    @Case = N'R12 blocked: rating 0.5, below the lowest level',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET Rating = 0.5 WHERE ReviewID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_COURSE_REVIEW_R12_Rating';
EXEC test.ExpectOk
    @Case = N'R12 passes: rating 4.0',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET Rating = 4.0 WHERE ReviewID = 9001;';
GO

-- R14, declared half: at most one top answer per question.
EXEC test.ExpectError
    @Case = N'R14 blocked: a second top answer for question 9001',
    @Sql = N'UPDATE dbo.QUESTION_REPLY SET IsTopAnswer = 1 WHERE QuestionID = 9001 AND ReplyNo = 2;',
    @ErrorNumber = 2601, @MessageContains = N'UX_QUESTION_REPLY_R14_OneTop';
EXEC test.ExpectOk
    @Case = N'R14 passes: instructor 6 writes the first top answer of question 9002',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = 6;
INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES (9002, 1, N''Instructor answer'', ''2026-10-07 10:00:00'', 1, ''Visible'', 6);';
GO

-- R15, declared half: no two lessons and no two quizzes share an order inside a module.
EXEC test.ExpectError
    @Case = N'R15 blocked: a lesson at order 1 of module (9001, 1), already used by lesson 9001',
    @Sql = N'INSERT INTO dbo.LESSON (Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES (N''Extra lesson'', ''Article'', ''https://example.com/test/x'', 3, 1, 0, 9001, 1);',
    @ErrorNumber = 2627, @MessageContains = N'UQ_LESSON_R15_Order';
EXEC test.ExpectOk
    @Case = N'R15 passes: a lesson at the free order 5 of module (9001, 1)',
    @Sql = N'INSERT INTO dbo.LESSON (Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES (N''Extra lesson'', ''Article'', ''https://example.com/test/x'', 3, 5, 0, 9001, 1);';
EXEC test.ExpectError
    @Case = N'R15 blocked: a quiz at order 4 of module (9001, 1), already used by quiz 9001',
    @Sql = N'INSERT INTO dbo.QUIZ (Title, QuizType, DisplayOrder, CourseID, ModuleNo) VALUES (N''Extra quiz'', ''Quiz'', 4, 9001, 1);',
    @ErrorNumber = 2627, @MessageContains = N'UQ_QUIZ_R15_Order';
EXEC test.ExpectOk
    @Case = N'R15 passes: a quiz at the free order 6 of module (9001, 1)',
    @Sql = N'INSERT INTO dbo.QUIZ (Title, QuizType, DisplayOrder, CourseID, ModuleNo) VALUES (N''Extra quiz'', ''Quiz'', 6, 9001, 1);';
GO

-- R17: the status of an application matches DecisionAt and the decider.
-- Application 9 of user 12 is pending, submitted at 2026-10-28 19:45.
EXEC test.ExpectError
    @Case = N'R17 blocked: rejected without a decider',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Rejected'', DecisionAt = ''2026-10-29 10:00:00'' WHERE ApplicationID = 9;',
    @ErrorNumber = 547, @MessageContains = N'CK_INSTRUCTOR_APPLICATION_R17_Decision';
EXEC test.ExpectError
    @Case = N'R17 blocked: rejected without a decision time',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Rejected'', DeciderID = 1 WHERE ApplicationID = 9;',
    @ErrorNumber = 547, @MessageContains = N'CK_INSTRUCTOR_APPLICATION_R17_Decision';
EXEC test.ExpectError
    @Case = N'R17 blocked: decision earlier than the submission',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Rejected'', DecisionAt = ''2026-10-28 19:00:00'', DeciderID = 1 WHERE ApplicationID = 9;',
    @ErrorNumber = 547, @MessageContains = N'CK_INSTRUCTOR_APPLICATION_R17_Decision';
EXEC test.ExpectError
    @Case = N'R17 blocked: decision at the same second as the submission',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Rejected'', DecisionAt = ''2026-10-28 19:45:00'', DeciderID = 1 WHERE ApplicationID = 9;',
    @ErrorNumber = 547, @MessageContains = N'CK_INSTRUCTOR_APPLICATION_R17_Decision';
EXEC test.ExpectError
    @Case = N'R17 blocked: a pending application with a decider',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET DeciderID = 1 WHERE ApplicationID = 9;',
    @ErrorNumber = 547, @MessageContains = N'CK_INSTRUCTOR_APPLICATION_R17_Decision';
EXEC test.ExpectOk
    @Case = N'R17 passes: rejected by administrator 1 the next morning',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Rejected'', DecisionAt = ''2026-10-29 10:00:00'', DeciderID = 1 WHERE ApplicationID = 9;';
GO

-- R18: a review that is not processed has no reviewer. Review 9001 was submitted at 2026-10-02 09:00.
EXEC test.ExpectError
    @Case = N'R18 blocked: decision without a reviewer',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Approved'', ReviewedAt = ''2026-10-03 09:00:00'' WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_PUBLICATION_REVIEW_R18_Processed';
EXEC test.ExpectError
    @Case = N'R18 blocked: decision without a review time',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Approved'', ReviewerID = 1 WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_PUBLICATION_REVIEW_R18_Processed';
EXEC test.ExpectError
    @Case = N'R18 blocked: review time earlier than the submission',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Approved'', ReviewedAt = ''2026-10-02 08:00:00'', ReviewerID = 1 WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_PUBLICATION_REVIEW_R18_Processed';
EXEC test.ExpectError
    @Case = N'R18 blocked: a reviewer on a review with no decision',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET ReviewerID = 1 WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_PUBLICATION_REVIEW_R18_Processed';
EXEC test.ExpectOk
    @Case = N'R18 passes: approved by administrator 1 the next day',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Approved'', ReviewedAt = ''2026-10-03 09:00:00'', ReviewerID = 1 WHERE PublicationReviewID = 9001;';
GO

-- R19: practice test fields. Quiz 9001 is a plain quiz, quiz 9002 a practice test.
-- The two NULL cases below failed on 27/11/2026 before IS NOT NULL was added to the CHECK: a NULL
-- makes the expression UNKNOWN, and a CHECK lets UNKNOWN through. The R18 case without a review
-- time failed for the same reason.
EXEC test.ExpectError
    @Case = N'R19 blocked: a plain quiz with a passing score',
    @Sql = N'UPDATE dbo.QUIZ SET PassingScore = 70 WHERE QuizID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_QUIZ_R19_PracticeTestFields';
EXEC test.ExpectError
    @Case = N'R19 blocked: a practice test without a time limit',
    @Sql = N'UPDATE dbo.QUIZ SET TimeLimitMinutes = NULL WHERE QuizID = 9002;',
    @ErrorNumber = 547, @MessageContains = N'CK_QUIZ_R19_PracticeTestFields';
EXEC test.ExpectError
    @Case = N'R19 blocked: a practice test without a passing score',
    @Sql = N'UPDATE dbo.QUIZ SET PassingScore = NULL WHERE QuizID = 9002;',
    @ErrorNumber = 547, @MessageContains = N'CK_QUIZ_R19_PracticeTestFields';
EXEC test.ExpectError
    @Case = N'R19 blocked: a practice test with passing score 101',
    @Sql = N'UPDATE dbo.QUIZ SET PassingScore = 101 WHERE QuizID = 9002;',
    @ErrorNumber = 547, @MessageContains = N'CK_QUIZ_R19_PracticeTestFields';
EXEC test.ExpectOk
    @Case = N'R19 passes: a practice test with passing score 100',
    @Sql = N'UPDATE dbo.QUIZ SET PassingScore = 100 WHERE QuizID = 9002;';
GO

-- R23: a selected option belongs to the quiz of the attempt. Attempt 9001 is for quiz 9001.
EXEC test.ExpectError
    @Case = N'R23 blocked: attempt 9001 selects an option of quiz 9002',
    @Sql = N'INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES (9001, 9002, 1, 1);',
    @ErrorNumber = 547, @MessageContains = N'FK_SELECTS_QUIZ_ATTEMPT_R23';
EXEC test.ExpectOk
    @Case = N'R23 passes: attempt 9001 selects an option of quiz 9001',
    @Sql = N'INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES (9001, 9001, 1, 1);';
GO

-- Part 3. Data constraints of spec 5.3, one or more blocked cases per row.

EXEC test.ExpectError
    @Case = N'5.3 CK_USER_ACCOUNT_Email blocked: no at sign',
    @Sql = N'INSERT INTO dbo.USER_ACCOUNT (Email, PasswordHash, FirstName, LastName, DateOfBirth, Status, CreatedAt) VALUES (''new.user.example.com'', ''x'', N''Test'', N''User'', ''2000-01-01'', ''Active'', ''2026-10-01 08:00:00'');',
    @ErrorNumber = 547, @MessageContains = N'CK_USER_ACCOUNT_Email';
EXEC test.ExpectError
    @Case = N'5.3 CK_USER_ACCOUNT_Email blocked: a space inside the address',
    @Sql = N'INSERT INTO dbo.USER_ACCOUNT (Email, PasswordHash, FirstName, LastName, DateOfBirth, Status, CreatedAt) VALUES (''new user@example.com'', ''x'', N''Test'', N''User'', ''2000-01-01'', ''Active'', ''2026-10-01 08:00:00'');',
    @ErrorNumber = 547, @MessageContains = N'CK_USER_ACCOUNT_Email';
EXEC test.ExpectError
    @Case = N'5.3 CK_USER_ACCOUNT_DateOfBirth blocked: born on the day the account was created',
    @Sql = N'INSERT INTO dbo.USER_ACCOUNT (Email, PasswordHash, FirstName, LastName, DateOfBirth, Status, CreatedAt) VALUES (''new.user@example.com'', ''x'', N''Test'', N''User'', ''2026-10-01'', ''Active'', ''2026-10-01 08:00:00'');',
    @ErrorNumber = 547, @MessageContains = N'CK_USER_ACCOUNT_DateOfBirth';
EXEC test.ExpectOk
    @Case = N'5.3 USER_ACCOUNT passes: valid email and date of birth',
    @Sql = N'INSERT INTO dbo.USER_ACCOUNT (Email, PasswordHash, FirstName, LastName, DateOfBirth, Status, CreatedAt) VALUES (''new.user@example.com'', ''x'', N''Test'', N''User'', ''2000-01-01'', ''Active'', ''2026-10-01 08:00:00'');';
GO

EXEC test.ExpectError
    @Case = N'5.3 CK_CATEGORY_NotOwnParent blocked: category 9002 becomes its own parent',
    @Sql = N'UPDATE dbo.CATEGORY SET ParentCategoryID = 9002 WHERE CategoryID = 9002;',
    @ErrorNumber = 547, @MessageContains = N'CK_CATEGORY_NotOwnParent';
EXEC test.ExpectOk
    @Case = N'5.3 CATEGORY passes: category 9002 becomes a top level category',
    @Sql = N'UPDATE dbo.CATEGORY SET ParentCategoryID = NULL WHERE CategoryID = 9002;';
GO

EXEC test.ExpectError
    @Case = N'5.3 CK_COURSE_TitleNotBlank blocked: a title of spaces only',
    @Sql = N'UPDATE dbo.COURSE SET Title = N''   '' WHERE CourseID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_COURSE_TitleNotBlank';
EXEC test.ExpectOk
    @Case = N'5.3 COURSE passes: a new non blank title',
    @Sql = N'UPDATE dbo.COURSE SET Title = N''Renamed test course'' WHERE CourseID = 9001;';
EXEC test.ExpectError
    @Case = N'5.3 CK_COURSE_PublishedAt blocked: published before it was created',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Unpublished'', PublishedAt = ''2026-09-30 08:00:00'' WHERE CourseID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'"CK_COURSE_PublishedAt"';
-- Added 1/12/2026 in B29 (dictionary v1.8): PublishedAt is set exactly when the course is Live or
-- Unpublished, so constraint 5, which reads PublishedAt as "has been Live", cannot be skipped.
EXEC test.ExpectError
    @Case = N'5.3 CK_COURSE_LivePublishedAt blocked: a Draft course gets a PublishedAt',
    @Sql = N'UPDATE dbo.COURSE SET PublishedAt = ''2026-10-02 08:00:00'' WHERE CourseID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_COURSE_LivePublishedAt';
EXEC test.ExpectError
    @Case = N'5.3 CK_COURSE_LivePublishedAt blocked: a course goes Live by hand without PublishedAt',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Live'' WHERE CourseID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_COURSE_LivePublishedAt';
EXEC test.ExpectError
    @Case = N'5.3 CK_COURSE_LivePublishedAt blocked: an Unpublished course is inserted without PublishedAt',
    @Sql = N'INSERT INTO dbo.COURSE (Title, Language, Status, CreatedAt, CategoryID) VALUES (N''Unpublished without date'', N''English'', ''Unpublished'', ''2026-10-01 08:00:00'', 9002);',
    @ErrorNumber = 547, @MessageContains = N'CK_COURSE_LivePublishedAt';
EXEC test.ExpectOk
    @Case = N'5.3 COURSE passes: an Unpublished course is inserted with its PublishedAt (R03 trigger on COURSE disabled in this case only)',
    @Sql = N'DISABLE TRIGGER dbo.trg_COURSE_R03_OwnerBeforeSubmit ON dbo.COURSE;
INSERT INTO dbo.COURSE (Title, Language, Status, CreatedAt, PublishedAt, CategoryID) VALUES (N''Unpublished with date'', N''English'', ''Unpublished'', ''2026-10-01 08:00:00'', ''2026-10-02 08:00:00'', 9002);';
GO

EXEC test.ExpectError
    @Case = N'5.3 UQ_MODULE_Order blocked: module 3 of course 9001 at the used order 1',
    @Sql = N'INSERT INTO dbo.MODULE (CourseID, ModuleNo, Title, DisplayOrder) VALUES (9001, 3, N''Extra module'', 1);',
    @ErrorNumber = 2627, @MessageContains = N'UQ_MODULE_Order';
EXEC test.ExpectOk
    @Case = N'5.3 MODULE passes: module 3 of course 9001 at the free order 3',
    @Sql = N'INSERT INTO dbo.MODULE (CourseID, ModuleNo, Title, DisplayOrder) VALUES (9001, 3, N''Extra module'', 3);';
EXEC test.ExpectError
    @Case = N'5.3 CK_MODULE_DisplayOrder blocked: order 0',
    @Sql = N'INSERT INTO dbo.MODULE (CourseID, ModuleNo, Title, DisplayOrder) VALUES (9001, 3, N''Extra module'', 0);',
    @ErrorNumber = 547, @MessageContains = N'CK_MODULE_DisplayOrder';
EXEC test.ExpectError
    @Case = N'5.3 CK_LESSON_DisplayOrder blocked: order 0',
    @Sql = N'INSERT INTO dbo.LESSON (Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES (N''Extra lesson'', ''Article'', ''https://example.com/test/x'', 3, 0, 0, 9001, 1);',
    @ErrorNumber = 547, @MessageContains = N'CK_LESSON_DisplayOrder';
EXEC test.ExpectError
    @Case = N'5.3 CK_QUIZ_DisplayOrder blocked: order 0',
    @Sql = N'INSERT INTO dbo.QUIZ (Title, QuizType, DisplayOrder, CourseID, ModuleNo) VALUES (N''Extra quiz'', ''Quiz'', 0, 9001, 1);',
    @ErrorNumber = 547, @MessageContains = N'CK_QUIZ_DisplayOrder';
GO

EXEC test.ExpectError
    @Case = N'5.3 CK_LESSON_Duration blocked: minus one minute',
    @Sql = N'UPDATE dbo.LESSON SET DurationMinutes = -1 WHERE LessonID = 9002;',
    @ErrorNumber = 547, @MessageContains = N'CK_LESSON_Duration';
EXEC test.ExpectOk
    @Case = N'5.3 LESSON passes: zero minutes, which the dictionary allows',
    @Sql = N'UPDATE dbo.LESSON SET DurationMinutes = 0 WHERE LessonID = 9002;';
EXEC test.ExpectError
    @Case = N'5.3 CK_QUIZ_QUESTION_Points blocked: zero points',
    @Sql = N'UPDATE dbo.QUIZ_QUESTION SET Points = 0 WHERE QuizID = 9001 AND QuestionNo = 1;',
    @ErrorNumber = 547, @MessageContains = N'CK_QUIZ_QUESTION_Points';
EXEC test.ExpectError
    @Case = N'5.3 CK_ANSWER_OPTION_R08_MaxFive blocked: option number 0',
    @Sql = N'INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES (9001, 1, 0, N''Option zero'', 0);',
    @ErrorNumber = 547, @MessageContains = N'CK_ANSWER_OPTION_R08_MaxFive';
-- Added 1/12/2026 in B29: the dictionary calls the partial keys ModuleNo, QuestionNo and ReplyNo positive.
EXEC test.ExpectError
    @Case = N'5.3 CK_MODULE_ModuleNo blocked: module number 0',
    @Sql = N'INSERT INTO dbo.MODULE (CourseID, ModuleNo, Title, DisplayOrder) VALUES (9001, 0, N''Module zero'', 3);',
    @ErrorNumber = 547, @MessageContains = N'CK_MODULE_ModuleNo';
EXEC test.ExpectError
    @Case = N'5.3 CK_QUIZ_QUESTION_QuestionNo blocked: question number 0',
    @Sql = N'INSERT INTO dbo.QUIZ_QUESTION (QuizID, QuestionNo, Prompt, QuestionType, Points) VALUES (9001, 0, N''Question zero'', ''Multiple Choice'', 1);',
    @ErrorNumber = 547, @MessageContains = N'CK_QUIZ_QUESTION_QuestionNo';
EXEC test.ExpectError
    @Case = N'5.3 CK_QUESTION_REPLY_ReplyNo blocked: reply number 0',
    @Sql = N'INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES (9001, 0, N''Reply zero'', ''2026-10-06 16:00:00'', 0, ''Visible'', 11);',
    @ErrorNumber = 547, @MessageContains = N'CK_QUESTION_REPLY_ReplyNo';
GO

-- Enrollment 9001 was enrolled at 2026-10-05 10:00 and is Active.
EXEC test.ExpectError
    @Case = N'5.3 CK_ENROLLMENT_Completed blocked: completed without a completion time',
    @Sql = N'UPDATE dbo.ENROLLMENT SET Status = ''Completed'' WHERE EnrollmentID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_ENROLLMENT_Completed';
EXEC test.ExpectError
    @Case = N'5.3 CK_ENROLLMENT_Completed blocked: active with a completion time',
    @Sql = N'UPDATE dbo.ENROLLMENT SET CompletedAt = ''2026-10-20 10:00:00'' WHERE EnrollmentID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_ENROLLMENT_Completed';
EXEC test.ExpectError
    @Case = N'5.3 CK_ENROLLMENT_Completed blocked: completed before the enrollment',
    @Sql = N'UPDATE dbo.ENROLLMENT SET Status = ''Completed'', CompletedAt = ''2026-10-04 10:00:00'' WHERE EnrollmentID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_ENROLLMENT_Completed';
EXEC test.ExpectOk
    @Case = N'5.3 ENROLLMENT passes: completed after the enrollment',
    @Sql = N'UPDATE dbo.ENROLLMENT SET Status = ''Completed'', CompletedAt = ''2026-10-20 10:00:00'' WHERE EnrollmentID = 9001;';
GO

-- Progress (9001, 9001) is Completed, progress (9002, 9001) is In Progress.
EXEC test.ExpectError
    @Case = N'5.3 CK_LESSON_PROGRESS_Completed blocked: in progress with a completion time',
    @Sql = N'UPDATE dbo.LESSON_PROGRESS SET CompletionStatus = ''In Progress'' WHERE EnrollmentID = 9001 AND LessonID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_LESSON_PROGRESS_Completed';
EXEC test.ExpectError
    @Case = N'5.3 CK_LESSON_PROGRESS_Completed blocked: completed without a completion time',
    @Sql = N'UPDATE dbo.LESSON_PROGRESS SET CompletionStatus = ''Completed'' WHERE EnrollmentID = 9002 AND LessonID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_LESSON_PROGRESS_Completed';
EXEC test.ExpectOk
    @Case = N'5.3 LESSON_PROGRESS passes: completed with a completion time',
    @Sql = N'UPDATE dbo.LESSON_PROGRESS SET CompletionStatus = ''Completed'', CompletedAt = ''2026-10-07 10:00:00'' WHERE EnrollmentID = 9002 AND LessonID = 9001;';
EXEC test.ExpectError
    @Case = N'5.3 CK_LESSON_PROGRESS_Position blocked: position minus one second',
    @Sql = N'UPDATE dbo.LESSON_PROGRESS SET LastPositionSeconds = -1 WHERE EnrollmentID = 9002 AND LessonID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_LESSON_PROGRESS_Position';
GO

-- Attempt 9001 started at 2026-10-06 11:00 and is not submitted.
EXEC test.ExpectError
    @Case = N'5.3 CK_QUIZ_ATTEMPT_Times blocked: submitted before it started',
    @Sql = N'UPDATE dbo.QUIZ_ATTEMPT SET SubmittedAt = ''2026-10-06 10:00:00'' WHERE AttemptID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_QUIZ_ATTEMPT_Times';
EXEC test.ExpectOk
    @Case = N'5.3 QUIZ_ATTEMPT passes: submitted half an hour after it started',
    @Sql = N'UPDATE dbo.QUIZ_ATTEMPT SET SubmittedAt = ''2026-10-06 11:30:00'' WHERE AttemptID = 9001;';
EXEC test.ExpectError
    @Case = N'5.3 CK_QUIZ_ATTEMPT_AttemptNo blocked: attempt number 0',
    @Sql = N'INSERT INTO dbo.QUIZ_ATTEMPT (AttemptNo, StartedAt, EnrollmentID, QuizID) VALUES (0, ''2026-10-07 11:00:00'', 9001, 9001);',
    @ErrorNumber = 547, @MessageContains = N'CK_QUIZ_ATTEMPT_AttemptNo';
EXEC test.ExpectError
    @Case = N'5.3 UQ_QUIZ_ATTEMPT_No blocked: attempt number 1 again for the same enrollment and quiz',
    @Sql = N'INSERT INTO dbo.QUIZ_ATTEMPT (AttemptNo, StartedAt, EnrollmentID, QuizID) VALUES (1, ''2026-10-07 11:00:00'', 9001, 9001);',
    @ErrorNumber = 2627, @MessageContains = N'UQ_QUIZ_ATTEMPT_No';
EXEC test.ExpectOk
    @Case = N'5.3 QUIZ_ATTEMPT passes: attempt number 2',
    @Sql = N'INSERT INTO dbo.QUIZ_ATTEMPT (AttemptNo, StartedAt, EnrollmentID, QuizID) VALUES (2, ''2026-10-07 11:00:00'', 9001, 9001);';
GO

-- Review 9001 was created at 2026-10-07 09:00.
EXEC test.ExpectError
    @Case = N'5.3 CK_COURSE_REVIEW_UpdatedAt blocked: updated before it was created',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET UpdatedAt = ''2026-10-06 09:00:00'' WHERE ReviewID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_COURSE_REVIEW_UpdatedAt';
EXEC test.ExpectOk
    @Case = N'5.3 COURSE_REVIEW passes: updated a day later',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET UpdatedAt = ''2026-10-08 09:00:00'' WHERE ReviewID = 9001;';
GO

-- Part 4. Value sets, other UNIQUE constraints, foreign keys to subclasses, and D9.

-- Value sets. Two value sets are left out on purpose: a wrong INSTRUCTOR_APPLICATION.Status also
-- breaks R17 and a wrong QUIZ.QuizType also breaks R19, so SQL Server may name either constraint.
EXEC test.ExpectError
    @Case = N'Value set CK_USER_ACCOUNT_Status blocked: Banned',
    @Sql = N'UPDATE dbo.USER_ACCOUNT SET Status = ''Banned'' WHERE UserID = 13;',
    @ErrorNumber = 547, @MessageContains = N'CK_USER_ACCOUNT_Status';
EXEC test.ExpectError
    @Case = N'Value set CK_COURSE_Level blocked: Advanced',
    @Sql = N'UPDATE dbo.COURSE SET Level = ''Advanced'' WHERE CourseID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_COURSE_Level';
EXEC test.ExpectError
    @Case = N'Value set CK_COURSE_Status blocked: Published',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Published'' WHERE CourseID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_COURSE_Status';
EXEC test.ExpectError
    @Case = N'Value set CK_PUBLICATION_REVIEW_Decision blocked: Rejected',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Rejected'', ReviewedAt = ''2026-10-03 09:00:00'', ReviewerID = 1 WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_PUBLICATION_REVIEW_Decision';
EXEC test.ExpectError
    @Case = N'Value set CK_LESSON_ContentType blocked: Podcast',
    @Sql = N'UPDATE dbo.LESSON SET ContentType = ''Podcast'' WHERE LessonID = 9002;',
    @ErrorNumber = 547, @MessageContains = N'CK_LESSON_ContentType';
EXEC test.ExpectError
    @Case = N'Value set CK_QUIZ_QUESTION_QuestionType blocked: True False',
    @Sql = N'UPDATE dbo.QUIZ_QUESTION SET QuestionType = ''True False'' WHERE QuizID = 9001 AND QuestionNo = 1;',
    @ErrorNumber = 547, @MessageContains = N'CK_QUIZ_QUESTION_QuestionType';
EXEC test.ExpectError
    @Case = N'Value set CK_ENROLLMENT_Status blocked: Paused',
    @Sql = N'UPDATE dbo.ENROLLMENT SET Status = ''Paused'' WHERE EnrollmentID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_ENROLLMENT_Status';
EXEC test.ExpectError
    @Case = N'Value set CK_LESSON_PROGRESS_CompletionStatus blocked: Started',
    @Sql = N'UPDATE dbo.LESSON_PROGRESS SET CompletionStatus = ''Started'' WHERE EnrollmentID = 9002 AND LessonID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_LESSON_PROGRESS_CompletionStatus';
EXEC test.ExpectError
    @Case = N'Value set CK_COURSE_QUESTION_Status blocked: Deleted',
    @Sql = N'UPDATE dbo.COURSE_QUESTION SET Status = ''Deleted'' WHERE QuestionID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_COURSE_QUESTION_Status';
EXEC test.ExpectError
    @Case = N'Value set CK_QUESTION_REPLY_Status blocked: Deleted',
    @Sql = N'UPDATE dbo.QUESTION_REPLY SET Status = ''Deleted'' WHERE QuestionID = 9001 AND ReplyNo = 2;',
    @ErrorNumber = 547, @MessageContains = N'CK_QUESTION_REPLY_Status';
EXEC test.ExpectError
    @Case = N'Value set CK_COURSE_REVIEW_Status blocked: Deleted',
    @Sql = N'UPDATE dbo.COURSE_REVIEW SET Status = ''Deleted'' WHERE ReviewID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_COURSE_REVIEW_Status';
EXEC test.ExpectError
    @Case = N'CK_QUIZ_ATTEMPT_Score blocked: score minus one',
    @Sql = N'UPDATE dbo.QUIZ_ATTEMPT SET Score = -1 WHERE AttemptID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_QUIZ_ATTEMPT_Score';
GO

EXEC test.ExpectError
    @Case = N'UQ_USER_ACCOUNT_Email blocked: the email of user 13 again',
    @Sql = N'INSERT INTO dbo.USER_ACCOUNT (Email, PasswordHash, FirstName, LastName, DateOfBirth, Status, CreatedAt) VALUES (''vy.do@example.com'', ''x'', N''Test'', N''User'', ''2000-01-01'', ''Active'', ''2026-10-01 08:00:00'');',
    @ErrorNumber = 2627, @MessageContains = N'UQ_USER_ACCOUNT_Email';
EXEC test.ExpectError
    @Case = N'UQ_COURSE_REVIEW_Enrollment blocked: a second review for enrollment 9001',
    @Sql = N'INSERT INTO dbo.COURSE_REVIEW (Rating, CreatedAt, Status, EnrollmentID) VALUES (3.0, ''2026-10-08 09:00:00'', ''Visible'', 9001);',
    @ErrorNumber = 2627, @MessageContains = N'UQ_COURSE_REVIEW_Enrollment';
GO

-- Foreign keys to the subclass tables carry the meaning of the specialization: only a learner
-- enrolls, only an instructor teaches, only an administrator decides or reviews.
EXEC test.ExpectError
    @Case = N'FK_ENROLLMENT_LEARNER blocked: administrator 1 is not a learner',
    @Sql = N'INSERT INTO dbo.ENROLLMENT (EnrolledAt, Status, LearnerID, CourseID) VALUES (''2026-10-09 10:00:00'', ''Active'', 1, 9001);',
    @ErrorNumber = 547, @MessageContains = N'FK_ENROLLMENT_LEARNER';
EXEC test.ExpectError
    @Case = N'FK_TEACHES_INSTRUCTOR blocked: learner 12 is not an instructor',
    @Sql = N'INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (12, 9001, ''2026-10-03 08:00:00'', 0, 1);',
    @ErrorNumber = 547, @MessageContains = N'FK_TEACHES_INSTRUCTOR';
EXEC test.ExpectError
    @Case = N'FK_INSTRUCTOR_APPLICATION_ADMINISTRATOR_Decider blocked: instructor 6 is not an administrator',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Rejected'', DecisionAt = ''2026-10-29 10:00:00'', DeciderID = 6 WHERE ApplicationID = 9;',
    @ErrorNumber = 547, @MessageContains = N'FK_INSTRUCTOR_APPLICATION_ADMINISTRATOR_Decider';
EXEC test.ExpectError
    @Case = N'FK_PUBLICATION_REVIEW_ADMINISTRATOR_Reviewer blocked: instructor 7 is not an administrator',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Approved'', ReviewedAt = ''2026-10-03 09:00:00'', ReviewerID = 7 WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'FK_PUBLICATION_REVIEW_ADMINISTRATOR_Reviewer';
GO

-- D9: the four tables that depend only on COURSE cascade; everything else blocks the delete.
EXEC test.ExpectError
    @Case = N'D9 blocked: course 9002 still has a module',
    @Sql = N'DELETE FROM dbo.COURSE WHERE CourseID = 9002;',
    @ErrorNumber = 547, @MessageContains = N'FK_MODULE_COURSE';
EXEC test.ExpectOk
    @Case = N'D9 passes: deleting a course removes its teaching, topic, outcome and requirement rows',
    @Sql = N'DECLARE @C INT;
INSERT INTO dbo.COURSE (Title, Language, Status, CreatedAt, CategoryID) VALUES (N''Course to delete'', N''English'', ''Draft'', ''2026-10-10 08:00:00'', 9002);
SET @C = SCOPE_IDENTITY();
INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (8, @C, ''2026-10-10 08:00:00'', 1, 1);
INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (9003, @C, 1);
INSERT INTO dbo.COURSE_LEARNING_OUTCOME (CourseID, LearningOutcome) VALUES (@C, N''Outcome'');
INSERT INTO dbo.COURSE_REQUIREMENT (CourseID, Requirement) VALUES (@C, N''Requirement'');
DELETE FROM dbo.COURSE WHERE CourseID = @C;
IF EXISTS (SELECT 1 FROM dbo.TEACHES WHERE CourseID = @C) OR EXISTS (SELECT 1 FROM dbo.TAGGED_WITH WHERE CourseID = @C)
   OR EXISTS (SELECT 1 FROM dbo.COURSE_LEARNING_OUTCOME WHERE CourseID = @C) OR EXISTS (SELECT 1 FROM dbo.COURSE_REQUIREMENT WHERE CourseID = @C)
    THROW 59999, N''Cascade left rows behind.'', 1;';
GO
