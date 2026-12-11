-- Serves: Assignment 2, section 1.1, tests of the Interaction cluster triggers R13, R14 and R25 (spec 6, 10).
-- Author: role E, task B18 (written ahead by role A on 28 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py test test-03-interaction.sql
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Accounts come from 09-data-1-accounts.sql: administrator 1 (neither learner nor instructor),
-- instructors 5 to 9, learners 10 to 13. Everything else is built here with keys from 9001 up
-- (spec 10). Both courses stay Draft.
--   Course 9001: owner 6, visible co-teacher 5, hidden co-teacher 8. Lesson 9001.
--   Course 9002: owner 7. Lesson 9002.
--   Enrollments: 9001 learner 10 and 9003 learner 12 in course 9001; 9002 learner 11 in course 9002.
--   Question 9001 (enrollment 9001, about lesson 9001): reply 1 by learner 12, reply 2 by owner 6.
--   Question 9002 (enrollment 9002, no lesson): reply 1 by learner 11, reply 2 by owner 7, which
--   instructor 7 marked as the top answer.
--   Question 9003 (enrollment 9002, no lesson): reply 1 by learner 11.
-- R14 reads the acting user from SESSION_CONTEXT(N'UserID') (decision D5). The session context
-- belongs to the connection and a ROLLBACK does not undo it, so every R14 case sets it first
-- (NULL means nobody is signed in) and the section clears it at the end.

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
    (5, 9001, '2026-10-01 08:10:00', 0, 1),
    (8, 9001, '2026-10-01 08:20:00', 0, 0),
    (7, 9002, '2026-10-01 09:00:00', 1, 1);

INSERT INTO dbo.MODULE (CourseID, ModuleNo, Title, DisplayOrder) VALUES
    (9001, 1, N'Test module', 1),
    (9002, 1, N'Test module', 1);

SET IDENTITY_INSERT dbo.LESSON ON;
INSERT INTO dbo.LESSON (LessonID, Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES
    (9001, N'Lesson 1', 'Video', 'https://example.com/test/9001', 5, 1, 1, 9001, 1),
    (9002, N'Lesson 1', 'Video', 'https://example.com/test/9002', 5, 1, 1, 9002, 1);
SET IDENTITY_INSERT dbo.LESSON OFF;

SET IDENTITY_INSERT dbo.ENROLLMENT ON;
INSERT INTO dbo.ENROLLMENT (EnrollmentID, EnrolledAt, Status, CompletedAt, LearnerID, CourseID) VALUES
    (9001, '2026-10-02 08:00:00', 'Active', NULL, 10, 9001),
    (9002, '2026-10-02 09:00:00', 'Active', NULL, 11, 9002),
    (9003, '2026-10-02 10:00:00', 'Active', NULL, 12, 9001);
SET IDENTITY_INSERT dbo.ENROLLMENT OFF;

SET IDENTITY_INSERT dbo.COURSE_QUESTION ON;
INSERT INTO dbo.COURSE_QUESTION (QuestionID, Title, Body, CreatedAt, Status, EnrollmentID, LessonID) VALUES
    (9001, N'Question about lesson 1', NULL, '2026-10-03 08:00:00', 'Visible', 9001, 9001),
    (9002, N'General question', NULL, '2026-10-03 09:00:00', 'Visible', 9002, NULL),
    (9003, N'Another question', NULL, '2026-10-03 10:00:00', 'Visible', 9002, NULL);
SET IDENTITY_INSERT dbo.COURSE_QUESTION OFF;

INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES
    (9001, 1, N'Reply by learner 12', '2026-10-03 08:30:00', 0, 'Visible', 12),
    (9001, 2, N'Reply by owner 6', '2026-10-03 08:40:00', 0, 'Visible', 6),
    (9002, 1, N'Reply by learner 11', '2026-10-03 09:30:00', 0, 'Visible', 11),
    (9003, 1, N'Reply by learner 11', '2026-10-03 10:30:00', 0, 'Visible', 11);

-- Instructor 7 marks their own reply as the top answer of question 9002 (spec 7.2, D5).
EXEC sys.sp_set_session_context @key = N'UserID', @value = 7;
INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES
    (9002, 2, N'Top answer by owner 7', '2026-10-03 09:40:00', 1, 'Visible', 7);
EXEC sys.sp_set_session_context @key = N'UserID', @value = NULL;
GO

-- R13 (trg_QUESTION_REPLY_R13_AuthorEligible): a reply is written by a learner enrolled in the
-- course or by a visible instructor of it. Only checked when written (note C15 of the dictionary).
EXEC test.ExpectError
    @Case = N'R13 blocked: learner 13, not enrolled in course 9001, replies to question 9001',
    @Sql = N'INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES (9001, 3, N''Hello'', ''2026-10-04 08:00:00'', 0, ''Visible'', 13);',
    @ErrorNumber = 50013, @MessageContains = N'R13: User 13';
EXEC test.ExpectError
    @Case = N'R13 blocked: instructor 7, who teaches course 9002 only, replies to question 9001',
    @Sql = N'INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES (9001, 3, N''Hello'', ''2026-10-04 08:00:00'', 0, ''Visible'', 7);',
    @ErrorNumber = 50013, @MessageContains = N'R13: User 7';
EXEC test.ExpectError
    @Case = N'R13 blocked: co-teacher 8, hidden on course 9001, replies to question 9001',
    @Sql = N'INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES (9001, 3, N''Hello'', ''2026-10-04 08:00:00'', 0, ''Visible'', 8);',
    @ErrorNumber = 50013, @MessageContains = N'R13: User 8';
EXEC test.ExpectError
    @Case = N'R13 blocked: reply 1 of question 9001 is reassigned to learner 13',
    @Sql = N'UPDATE dbo.QUESTION_REPLY SET AuthorID = 13 WHERE QuestionID = 9001 AND ReplyNo = 1;',
    @ErrorNumber = 50013, @MessageContains = N'R13: User 13';
EXEC test.ExpectError
    @Case = N'R13 blocked: one INSERT adds replies by learner 12 and administrator 1 to question 9001, only 1 breaks the rule',
    @Sql = N'INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES (9001, 3, N''Me again'', ''2026-10-04 08:00:00'', 0, ''Visible'', 12), (9001, 4, N''Admin here'', ''2026-10-04 08:05:00'', 0, ''Visible'', 1);',
    @ErrorNumber = 50013, @MessageContains = N'R13: User 1 ';
EXEC test.ExpectOk
    @Case = N'R13 passes: learner 10, who asked question 9001, replies to it',
    @Sql = N'INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES (9001, 3, N''Thanks'', ''2026-10-04 08:00:00'', 0, ''Visible'', 10);';
EXEC test.ExpectOk
    @Case = N'R13 passes: visible co-teacher 5 replies to question 9001',
    @Sql = N'INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES (9001, 3, N''See lesson 1'', ''2026-10-04 08:00:00'', 0, ''Visible'', 5);';
EXEC test.ExpectOk
    @Case = N'R13 passes: reply 1 of question 9001 is reassigned to learner 10, who is enrolled in course 9001',
    @Sql = N'UPDATE dbo.QUESTION_REPLY SET AuthorID = 10 WHERE QuestionID = 9001 AND ReplyNo = 1;';
EXEC test.ExpectOk
    @Case = N'R13 passes: owner 6 is hidden later, then the body of their old reply is edited (not checked again)',
    @Sql = N'UPDATE dbo.TEACHES SET IsVisible = 0 WHERE InstructorID = 6 AND CourseID = 9001;
UPDATE dbo.QUESTION_REPLY SET Body = N''Reply by owner 6, edited'' WHERE QuestionID = 9001 AND ReplyNo = 2;';
GO

-- R14 (trg_QUESTION_REPLY_R14_MarkedByInstructor): only an instructor of the course marks a top
-- answer. UX_QUESTION_REPLY_R14_OneTop already stops a second top answer for one question.
EXEC test.ExpectError
    @Case = N'R14 blocked: nobody is signed in and owner 6 adds a reply already marked as top answer',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = NULL;
INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES (9001, 3, N''Answer'', ''2026-10-04 08:00:00'', 1, ''Visible'', 6);',
    @ErrorNumber = 50014, @MessageContains = N'R14: ';
EXEC test.ExpectError
    @Case = N'R14 blocked: learner 13 marks reply 1 of question 9001 as the top answer',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = 13;
UPDATE dbo.QUESTION_REPLY SET IsTopAnswer = 1 WHERE QuestionID = 9001 AND ReplyNo = 1;',
    @ErrorNumber = 50014, @MessageContains = N'user 13';
EXEC test.ExpectError
    @Case = N'R14 blocked: instructor 7, who teaches course 9002 only, marks reply 1 of question 9001',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = 7;
UPDATE dbo.QUESTION_REPLY SET IsTopAnswer = 1 WHERE QuestionID = 9001 AND ReplyNo = 1;',
    @ErrorNumber = 50014, @MessageContains = N'user 7';
EXEC test.ExpectError
    @Case = N'R14 blocked: owner 6 marks reply 1 of questions 9001 and 9003 in one UPDATE, only 9003 is outside course 9001',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = 6;
UPDATE dbo.QUESTION_REPLY SET IsTopAnswer = 1 WHERE QuestionID IN (9001, 9003) AND ReplyNo = 1;',
    @ErrorNumber = 50014, @MessageContains = N'question 9003';
EXEC test.ExpectOk
    @Case = N'R14 passes: owner 6 marks reply 1 of question 9001 as the top answer',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = 6;
UPDATE dbo.QUESTION_REPLY SET IsTopAnswer = 1 WHERE QuestionID = 9001 AND ReplyNo = 1;';
EXEC test.ExpectOk
    @Case = N'R14 passes: owner 6 adds their own reply as the top answer of question 9001',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = 6;
INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID) VALUES (9001, 3, N''Answer'', ''2026-10-04 08:00:00'', 1, ''Visible'', 6);';
EXEC test.ExpectOk
    @Case = N'R14 passes: hidden co-teacher 8 still teaches course 9001 and marks reply 1 of question 9001',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = 8;
UPDATE dbo.QUESTION_REPLY SET IsTopAnswer = 1 WHERE QuestionID = 9001 AND ReplyNo = 1;';
EXEC test.ExpectOk
    @Case = N'R14 passes: owner 7 moves the top answer of question 9002 from reply 2 to reply 1 in a single UPDATE',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = 7;
UPDATE dbo.QUESTION_REPLY SET IsTopAnswer = CASE WHEN ReplyNo = 1 THEN 1 ELSE 0 END WHERE QuestionID = 9002;';
EXEC test.ExpectOk
    @Case = N'R14 passes: with nobody signed in, the body and status of the top answer of question 9002 change',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = NULL;
UPDATE dbo.QUESTION_REPLY SET Body = N''Top answer, edited'', Status = ''Hidden'' WHERE QuestionID = 9002 AND ReplyNo = 2;';
EXEC test.ExpectOk
    @Case = N'R14 passes: with nobody signed in, the top answer of question 9002 is unmarked',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = NULL;
UPDATE dbo.QUESTION_REPLY SET IsTopAnswer = 0 WHERE QuestionID = 9002 AND ReplyNo = 2;';
EXEC sys.sp_set_session_context @key = N'UserID', @value = NULL;
GO

-- R25 (trg_COURSE_QUESTION_R25_SameCourse): the lesson of a question is in the course of its enrollment.
EXEC test.ExpectError
    @Case = N'R25 blocked: enrollment 9001 (course 9001) asks about lesson 9002 of course 9002',
    @Sql = N'INSERT INTO dbo.COURSE_QUESTION (Title, CreatedAt, Status, EnrollmentID, LessonID) VALUES (N''Wrong lesson'', ''2026-10-04 08:00:00'', ''Visible'', 9001, 9002);',
    @ErrorNumber = 50025, @MessageContains = N'R25: Lesson 9002';
EXEC test.ExpectError
    @Case = N'R25 blocked: question 9001 now refers to lesson 9002 of course 9002',
    @Sql = N'UPDATE dbo.COURSE_QUESTION SET LessonID = 9002 WHERE QuestionID = 9001;',
    @ErrorNumber = 50025, @MessageContains = N'question 9001';
EXEC test.ExpectError
    @Case = N'R25 blocked: question 9001 (about lesson 9001) is moved to enrollment 9002 of course 9002 (keep trigger of COURSE_QUESTION disabled in this case only)',
    @Sql = N'DISABLE TRIGGER dbo.trg_COURSE_QUESTION_KeepCourse ON dbo.COURSE_QUESTION;
UPDATE dbo.COURSE_QUESTION SET EnrollmentID = 9002 WHERE QuestionID = 9001;',
    @ErrorNumber = 50025, @MessageContains = N'enrollment 9002';
EXEC test.ExpectError
    @Case = N'R25 blocked: one INSERT adds questions about lesson 9001 for enrollments 9001 and 9002, only 9002 breaks the rule',
    @Sql = N'INSERT INTO dbo.COURSE_QUESTION (Title, CreatedAt, Status, EnrollmentID, LessonID) VALUES (N''Right lesson'', ''2026-10-04 08:00:00'', ''Visible'', 9001, 9001), (N''Wrong lesson'', ''2026-10-04 08:00:00'', ''Visible'', 9002, 9001);',
    @ErrorNumber = 50025, @MessageContains = N'enrollment 9002';
EXEC test.ExpectOk
    @Case = N'R25 passes: enrollment 9002 asks about lesson 9002 of its own course',
    @Sql = N'INSERT INTO dbo.COURSE_QUESTION (Title, CreatedAt, Status, EnrollmentID, LessonID) VALUES (N''Right lesson'', ''2026-10-04 08:00:00'', ''Visible'', 9002, 9002);';
EXEC test.ExpectOk
    @Case = N'R25 passes: enrollment 9001 asks a question about no lesson in particular',
    @Sql = N'INSERT INTO dbo.COURSE_QUESTION (Title, CreatedAt, Status, EnrollmentID, LessonID) VALUES (N''General'', ''2026-10-04 08:00:00'', ''Visible'', 9001, NULL);';
EXEC test.ExpectOk
    @Case = N'R25 passes: question 9002 of enrollment 9002 now refers to lesson 9002',
    @Sql = N'UPDATE dbo.COURSE_QUESTION SET LessonID = 9002 WHERE QuestionID = 9002;';
EXEC test.ExpectOk
    @Case = N'R25 passes: question 9001 (about lesson 9001) is moved to enrollment 9003 of the same course',
    @Sql = N'UPDATE dbo.COURSE_QUESTION SET EnrollmentID = 9003 WHERE QuestionID = 9001;';
EXEC test.ExpectOk
    @Case = N'R25 passes: the title and status of question 9001 change',
    @Sql = N'UPDATE dbo.COURSE_QUESTION SET Title = N''Question about lesson 1, edited'', Status = ''Hidden'' WHERE QuestionID = 9001;';
-- R13 and R14 when a reply moves to another question (added 2 Dec 2026 after the project review).
-- Moving a reply counts as writing it under the new question, so its author must be eligible in
-- that course, and a top answer that moves must be marked by an instructor of that course. In the
-- R14 cases owner 7 first joins course 9001 as a visible co-teacher, so R13 passes and only R14 is
-- left to decide.
EXEC test.ExpectError
    @Case = N'R13 blocked: reply 1 of question 9001 by learner 12 (course 9001 only) is moved to question 9002 of course 9002',
    @Sql = N'UPDATE dbo.QUESTION_REPLY SET QuestionID = 9002, ReplyNo = 3 WHERE QuestionID = 9001 AND ReplyNo = 1;',
    @ErrorNumber = 50013, @MessageContains = N'R13: User 12 cannot write reply 3 of question 9002';
EXEC test.ExpectOk
    @Case = N'R13 passes: reply 1 of question 9003 by learner 11 moves to question 9002 of the same course',
    @Sql = N'UPDATE dbo.QUESTION_REPLY SET QuestionID = 9002, ReplyNo = 3 WHERE QuestionID = 9003 AND ReplyNo = 1;';
EXEC test.ExpectError
    @Case = N'R14 blocked: learner 10 moves the top answer of question 9002 to question 9001, whose course learner 10 does not teach',
    @Sql = N'INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (7, 9001, ''2026-10-01 08:30:00'', 0, 1);
EXEC sys.sp_set_session_context @key = N''UserID'', @value = 10;
UPDATE dbo.QUESTION_REPLY SET QuestionID = 9001, ReplyNo = 3 WHERE QuestionID = 9002 AND ReplyNo = 2;',
    @ErrorNumber = 50014, @MessageContains = N'R14: Only an instructor of course 9001 may mark reply 3 of question 9001';
EXEC test.ExpectOk
    @Case = N'R14 passes: owner 6 of course 9001 moves the top answer of question 9002 to question 9001',
    @Sql = N'INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (7, 9001, ''2026-10-01 08:30:00'', 0, 1);
EXEC sys.sp_set_session_context @key = N''UserID'', @value = 6;
UPDATE dbo.QUESTION_REPLY SET QuestionID = 9001, ReplyNo = 3 WHERE QuestionID = 9002 AND ReplyNo = 2;';
EXEC test.ExpectOk
    @Case = N'R14 passes: with nobody signed in, reply 1 of question 9003, not a top answer, moves to question 9002',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = NULL;
UPDATE dbo.QUESTION_REPLY SET QuestionID = 9002, ReplyNo = 3 WHERE QuestionID = 9003 AND ReplyNo = 1;';
EXEC sys.sp_set_session_context @key = N'UserID', @value = NULL;
-- Keep trigger of COURSE_QUESTION (trg_COURSE_QUESTION_KeepCourse, added 2 Dec 2026, data
-- dictionary v1.10): a question stays in its course, so its replies are never carried into a course
-- that their authors, or whoever marked the top answer, do not belong to. Questions 9002 and 9003
-- concern no lesson, so R25 has nothing to check and only the keep trigger can stop the move.
EXEC test.ExpectError
    @Case = N'Keep blocked: question 9002 (course 9002, with the top answer of owner 7) is moved to enrollment 9001 of course 9001',
    @Sql = N'UPDATE dbo.COURSE_QUESTION SET EnrollmentID = 9001 WHERE QuestionID = 9002;',
    @ErrorNumber = 50099, @MessageContains = N'R13, R14, R25: Question 9002 belongs to course 9002 through enrollment 9002, so it cannot move to enrollment 9001 of course 9001';
EXEC test.ExpectError
    @Case = N'Keep blocked: one UPDATE moves question 9001 within course 9001 and question 9003 to course 9001, only 9003 changes course',
    @Sql = N'UPDATE dbo.COURSE_QUESTION SET EnrollmentID = CASE QuestionID WHEN 9001 THEN 9003 ELSE 9001 END WHERE QuestionID IN (9001, 9003);',
    @ErrorNumber = 50099, @MessageContains = N'R13, R14, R25: Question 9003';
EXEC test.ExpectOk
    @Case = N'Keep passes: learner 13 enrolls in course 9002 and question 9003 moves to that enrollment of the same course',
    @Sql = N'SET IDENTITY_INSERT dbo.ENROLLMENT ON;
INSERT INTO dbo.ENROLLMENT (EnrollmentID, EnrolledAt, Status, CompletedAt, LearnerID, CourseID) VALUES (9004, ''2026-10-02 11:00:00'', ''Active'', NULL, 13, 9002);
SET IDENTITY_INSERT dbo.ENROLLMENT OFF;
UPDATE dbo.COURSE_QUESTION SET EnrollmentID = 9004 WHERE QuestionID = 9003;';
EXEC test.ExpectOk
    @Case = N'Keep passes: an UPDATE writes the same enrollment back into question 9002',
    @Sql = N'UPDATE dbo.COURSE_QUESTION SET EnrollmentID = 9002 WHERE QuestionID = 9002;';
-- R14 when one UPDATE puts a reply on the key that a top answer has just left (added 3 Dec 2026,
-- finding S6 of the project review of that day). inserted and deleted can only be paired by key,
-- so the reply that arrived looked like the top answer that stayed and R14 skipped it. In the swap
-- cases owner 7 joins course 9001 and owner 6 joins course 9002 as visible co-teachers, so R13
-- passes for both moved replies and only R14 is left to decide. The renumbering cases touch neither
-- AuthorID nor QuestionID, so R13 does not run.
EXEC test.ExpectError
    @Case = N'R14 blocked: learner 10 swaps the top answers of questions 9001 and 9002 (both reply 2) in one UPDATE',
    @Sql = N'INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES
    (7, 9001, ''2026-10-01 08:30:00'', 0, 1), (6, 9002, ''2026-10-01 09:30:00'', 0, 1);
EXEC sys.sp_set_session_context @key = N''UserID'', @value = 6;
UPDATE dbo.QUESTION_REPLY SET IsTopAnswer = 1 WHERE QuestionID = 9001 AND ReplyNo = 2;
EXEC sys.sp_set_session_context @key = N''UserID'', @value = 10;
UPDATE dbo.QUESTION_REPLY SET QuestionID = CASE QuestionID WHEN 9001 THEN 9002 ELSE 9001 END
WHERE QuestionID IN (9001, 9002) AND ReplyNo = 2;',
    @ErrorNumber = 50014, @MessageContains = N'R14: Only an instructor of course 9001 may mark reply 2 of question 9001 as the top answer, but user 10 does not teach it.';
EXEC test.ExpectOk
    @Case = N'R14 passes: owner 6, now also a co-teacher of course 9002, swaps the top answers of questions 9001 and 9002',
    @Sql = N'INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES
    (7, 9001, ''2026-10-01 08:30:00'', 0, 1), (6, 9002, ''2026-10-01 09:30:00'', 0, 1);
EXEC sys.sp_set_session_context @key = N''UserID'', @value = 6;
UPDATE dbo.QUESTION_REPLY SET IsTopAnswer = 1 WHERE QuestionID = 9001 AND ReplyNo = 2;
UPDATE dbo.QUESTION_REPLY SET QuestionID = CASE QuestionID WHEN 9001 THEN 9002 ELSE 9001 END
WHERE QuestionID IN (9001, 9002) AND ReplyNo = 2;';
EXEC test.ExpectError
    @Case = N'R14 blocked: with nobody signed in, one UPDATE swaps the numbers of replies 1 and 2 of question 9002 and makes the reply of learner 11 the top answer',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = NULL;
UPDATE dbo.QUESTION_REPLY SET ReplyNo = 3 - ReplyNo, IsTopAnswer = CASE WHEN ReplyNo = 1 THEN 1 ELSE 0 END WHERE QuestionID = 9002;',
    @ErrorNumber = 50014, @MessageContains = N'R14: Only an instructor of course 9002 may mark reply 2 of question 9002 as the top answer, but no user is set';
EXEC test.ExpectOk
    @Case = N'R14 passes: owner 7 swaps the numbers of replies 1 and 2 of question 9002 and makes the reply of learner 11 the top answer',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = 7;
UPDATE dbo.QUESTION_REPLY SET ReplyNo = 3 - ReplyNo, IsTopAnswer = CASE WHEN ReplyNo = 1 THEN 1 ELSE 0 END WHERE QuestionID = 9002;';
EXEC test.ExpectOk
    @Case = N'R14 passes: with nobody signed in, replies 1 and 2 of question 9002 swap numbers only, so the top answer stays the same reply',
    @Sql = N'EXEC sys.sp_set_session_context @key = N''UserID'', @value = NULL;
UPDATE dbo.QUESTION_REPLY SET ReplyNo = 3 - ReplyNo WHERE QuestionID = 9002;';
EXEC sys.sp_set_session_context @key = N'UserID', @value = NULL;
GO
