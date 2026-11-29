-- Serves: Assignment 2, section 1.1, tests of the Quizzes cluster triggers R08, R09, R15 and R24 (spec 6, 10).
-- Author: role C, task B16 (written ahead by role A on 28 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py test test-03-quizzes.sql
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Accounts come from 09-data-1-accounts.sql (instructors 6 and 7, learner 10). Everything else is
-- built here with keys from 9001 up (spec 10). Both courses stay Draft, so R06 never interferes.
--   Course 9001, owner 6. Module 1: lesson 9001 at position 1, lesson 9002 at 2, quiz 9001 at 3.
--                         Module 2: lesson 9003 at position 3.
--   Course 9002, owner 7. Module 1: lesson 9004 at position 1, quiz 9002 at 2.
--   Quiz 9001 questions: 1 Multiple Choice, options 1 (correct), 2, 3, related to lesson 9001
--                        2 Multiple Selection, options 1 (correct), 2 (correct), 3
--                        3 Multiple Choice without any option yet, related to lesson 9001
--                        4 Multiple Choice, options 1 (correct), 2
--                        5 Multiple Selection, options 1 (correct), 2 (correct), 3
--   Quiz 9002 question 1: Multiple Choice, options 1 (correct), 2, related to lesson 9004.
--   Learner 10 has enrollment 9001 in course 9001 with attempts 9001 and 9002 of quiz 9001.
--   Attempt 9001 selected option 1 of question 1 and options 1 and 3 of question 2; attempt 9002
--   has selected nothing yet.
-- Two triggers sit on UPDATE of QUIZ_QUESTION.QuestionType (R08 and R09). A Multiple Selection
-- question with options always has two or more correct ones, so turning it into Multiple Choice
-- always breaks R08 too. The R09 type change case therefore disables the R08 trigger inside its
-- own transaction, which the harness rolls back; the next case shows the R08 trigger is back.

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
    (9003, N'Lesson 3', 'Video', 'https://example.com/test/9003', 5, 3, 0, 9001, 2),
    (9004, N'Lesson 1', 'Video', 'https://example.com/test/9004', 5, 1, 1, 9002, 1);
SET IDENTITY_INSERT dbo.LESSON OFF;

SET IDENTITY_INSERT dbo.QUIZ ON;
INSERT INTO dbo.QUIZ (QuizID, Title, QuizType, PassingScore, TimeLimitMinutes, DisplayOrder, CourseID, ModuleNo) VALUES
    (9001, N'Test quiz one', 'Quiz', NULL, NULL, 3, 9001, 1),
    (9002, N'Test quiz two', 'Quiz', NULL, NULL, 2, 9002, 1);
SET IDENTITY_INSERT dbo.QUIZ OFF;
GO

INSERT INTO dbo.QUIZ_QUESTION (QuizID, QuestionNo, Prompt, QuestionType, Points, RelatedLessonID) VALUES
    (9001, 1, N'Question 1', 'Multiple Choice', 1, 9001),
    (9001, 2, N'Question 2', 'Multiple Selection', 2, NULL),
    (9001, 3, N'Question 3', 'Multiple Choice', 1, 9001),
    (9001, 4, N'Question 4', 'Multiple Choice', 1, NULL),
    (9001, 5, N'Question 5', 'Multiple Selection', 2, NULL),
    (9002, 1, N'Question 1', 'Multiple Choice', 1, 9004);

-- The options of one question go in one INSERT (spec 7.1).
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (9001, 1, 1, N'Option 1', 1), (9001, 1, 2, N'Option 2', 0), (9001, 1, 3, N'Option 3', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (9001, 2, 1, N'Option 1', 1), (9001, 2, 2, N'Option 2', 1), (9001, 2, 3, N'Option 3', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (9001, 4, 1, N'Option 1', 1), (9001, 4, 2, N'Option 2', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (9001, 5, 1, N'Option 1', 1), (9001, 5, 2, N'Option 2', 1), (9001, 5, 3, N'Option 3', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (9002, 1, 1, N'Option 1', 1), (9002, 1, 2, N'Option 2', 0);

SET IDENTITY_INSERT dbo.ENROLLMENT ON;
INSERT INTO dbo.ENROLLMENT (EnrollmentID, EnrolledAt, Status, CompletedAt, LearnerID, CourseID) VALUES
    (9001, '2026-10-02 08:00:00', 'Active', NULL, 10, 9001);
SET IDENTITY_INSERT dbo.ENROLLMENT OFF;

SET IDENTITY_INSERT dbo.QUIZ_ATTEMPT ON;
INSERT INTO dbo.QUIZ_ATTEMPT (AttemptID, AttemptNo, StartedAt, SubmittedAt, EnrollmentID, QuizID) VALUES
    (9001, 1, '2026-10-03 08:00:00', '2026-10-03 08:20:00', 9001, 9001),
    (9002, 2, '2026-10-04 08:00:00', NULL, 9001, 9001);
SET IDENTITY_INSERT dbo.QUIZ_ATTEMPT OFF;

INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES
    (9001, 9001, 1, 1), (9001, 9001, 2, 1), (9001, 9001, 2, 3);
GO

-- R08 on ANSWER_OPTION (trg_ANSWER_OPTION_R08_OptionRules): number of correct options by type.
EXEC test.ExpectError
    @Case = N'R08 blocked: Multiple Choice question 1 gets a second correct option',
    @Sql = N'INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES (9001, 1, 4, N''Option 4'', 1);',
    @ErrorNumber = 50008, @MessageContains = N'R08: Question 1 of quiz 9001';
EXEC test.ExpectError
    @Case = N'R08 blocked: the correct option of Multiple Choice question 1 is marked wrong (no correct option left)',
    @Sql = N'UPDATE dbo.ANSWER_OPTION SET IsCorrect = 0 WHERE QuizID = 9001 AND QuestionNo = 1 AND OptionNo = 1;',
    @ErrorNumber = 50008, @MessageContains = N'R08: Question 1 of quiz 9001';
EXEC test.ExpectError
    @Case = N'R08 blocked: correct option 2 of Multiple Selection question 2 is deleted (one correct option left)',
    @Sql = N'DELETE FROM dbo.ANSWER_OPTION WHERE QuizID = 9001 AND QuestionNo = 2 AND OptionNo = 2;',
    @ErrorNumber = 50008, @MessageContains = N'R08: Question 2 of quiz 9001';
EXEC test.ExpectError
    @Case = N'R08 blocked: option 1 of Multiple Selection question 2 is marked wrong (one correct option left)',
    @Sql = N'UPDATE dbo.ANSWER_OPTION SET IsCorrect = 0 WHERE QuizID = 9001 AND QuestionNo = 2 AND OptionNo = 1;',
    @ErrorNumber = 50008, @MessageContains = N'R08: Question 2 of quiz 9001';
EXEC test.ExpectError
    @Case = N'R08 blocked: question 3 gets its options in one INSERT, none of them correct',
    @Sql = N'INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES (9001, 3, 1, N''Option 1'', 0), (9001, 3, 2, N''Option 2'', 0);',
    @ErrorNumber = 50008, @MessageContains = N'R08: Question 3 of quiz 9001';
EXEC test.ExpectError
    @Case = N'R08 blocked: one UPDATE marks option 2 of question 1 and option 3 of question 2 correct, only question 1 breaks the rule',
    @Sql = N'UPDATE dbo.ANSWER_OPTION SET IsCorrect = 1 WHERE QuizID = 9001 AND ((QuestionNo = 1 AND OptionNo = 2) OR (QuestionNo = 2 AND OptionNo = 3));',
    @ErrorNumber = 50008, @MessageContains = N'R08: Question 1 of quiz 9001';
EXEC test.ExpectError
    @Case = N'R08 blocked: correct option 2 of question 2, chosen by nobody, is moved to question 4 as option 3 (key change)',
    @Sql = N'UPDATE dbo.ANSWER_OPTION SET QuestionNo = 4, OptionNo = 3 WHERE QuizID = 9001 AND QuestionNo = 2 AND OptionNo = 2;',
    @ErrorNumber = 50008, @MessageContains = N'R08: Question 2 of quiz 9001';
EXEC test.ExpectOk
    @Case = N'R08 passes: question 3 gets options 1 (correct), 2 and 3 in one INSERT',
    @Sql = N'INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES (9001, 3, 1, N''Option 1'', 1), (9001, 3, 2, N''Option 2'', 0), (9001, 3, 3, N''Option 3'', 0);';
EXEC test.ExpectOk
    @Case = N'R08 passes: the correct answer of question 1 moves from option 1 to option 2 in a single UPDATE',
    @Sql = N'UPDATE dbo.ANSWER_OPTION SET IsCorrect = CASE WHEN OptionNo = 2 THEN 1 ELSE 0 END WHERE QuizID = 9001 AND QuestionNo = 1;';
EXEC test.ExpectOk
    @Case = N'R08 passes: Multiple Selection question 2 gets a third correct option',
    @Sql = N'INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES (9001, 2, 4, N''Option 4'', 1);';
EXEC test.ExpectOk
    @Case = N'R08 passes: every option of question 4 is deleted (a question may have no option yet)',
    @Sql = N'DELETE FROM dbo.ANSWER_OPTION WHERE QuizID = 9001 AND QuestionNo = 4;';
GO

-- R09 on SELECTS (trg_SELECTS_R09_SingleChoice): one option per Multiple Choice question per attempt.
EXEC test.ExpectError
    @Case = N'R09 blocked: attempt 9001 also selects option 2 of Multiple Choice question 1',
    @Sql = N'INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES (9001, 9001, 1, 2);',
    @ErrorNumber = 50009, @MessageContains = N'R09: Attempt 9001';
EXEC test.ExpectError
    @Case = N'R09 blocked: attempt 9002 selects options 1 and 2 of Multiple Choice question 4 in one INSERT',
    @Sql = N'INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES (9002, 9001, 4, 1), (9002, 9001, 4, 2);',
    @ErrorNumber = 50009, @MessageContains = N'R09: Attempt 9002';
EXEC test.ExpectError
    @Case = N'R09 blocked: the selection of option 3 of question 2 is moved to option 3 of question 1',
    @Sql = N'UPDATE dbo.SELECTS SET QuestionNo = 1 WHERE AttemptID = 9001 AND QuestionNo = 2 AND OptionNo = 3;',
    @ErrorNumber = 50009, @MessageContains = N'R09: Attempt 9001';
EXEC test.ExpectError
    @Case = N'R09 blocked: one INSERT selects option 2 of Multiple Selection question 2 and option 3 of question 1, only question 1 breaks the rule',
    @Sql = N'INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES (9001, 9001, 2, 2), (9001, 9001, 1, 3);',
    @ErrorNumber = 50009, @MessageContains = N'question 1 of quiz 9001';
EXEC test.ExpectOk
    @Case = N'R09 passes: attempt 9001 changes its answer to question 1 from option 1 to option 2',
    @Sql = N'UPDATE dbo.SELECTS SET OptionNo = 2 WHERE AttemptID = 9001 AND QuestionNo = 1;';
EXEC test.ExpectOk
    @Case = N'R09 passes: attempt 9001 also selects option 2 of Multiple Selection question 2',
    @Sql = N'INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES (9001, 9001, 2, 2);';
EXEC test.ExpectOk
    @Case = N'R09 passes: attempt 9002 selects option 2 of question 1, which attempt 9001 answered with option 1',
    @Sql = N'INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES (9002, 9001, 1, 2);';
GO

-- R09 on QUIZ_QUESTION (trg_QUIZ_QUESTION_R09_TypeChange), then R08 on the same statement
-- (trg_QUIZ_QUESTION_R08_TypeChange). See the note at the top about the overlap.
EXEC test.ExpectError
    @Case = N'R09 blocked: question 2, where attempt 9001 chose two options, becomes Multiple Choice (R08 trigger disabled in this case only)',
    @Sql = N'DISABLE TRIGGER dbo.trg_QUIZ_QUESTION_R08_TypeChange ON dbo.QUIZ_QUESTION;
UPDATE dbo.QUIZ_QUESTION SET QuestionType = ''Multiple Choice'' WHERE QuizID = 9001 AND QuestionNo = 2;',
    @ErrorNumber = 50009, @MessageContains = N'R09: Attempt 9001';
EXEC test.ExpectError
    @Case = N'R09 blocked: one UPDATE turns questions 2 and 5 into Multiple Choice, only question 2 has an attempt with two choices (R08 trigger disabled in this case only)',
    @Sql = N'DISABLE TRIGGER dbo.trg_QUIZ_QUESTION_R08_TypeChange ON dbo.QUIZ_QUESTION;
UPDATE dbo.QUIZ_QUESTION SET QuestionType = ''Multiple Choice'' WHERE QuizID = 9001 AND QuestionNo IN (2, 5);',
    @ErrorNumber = 50009, @MessageContains = N'question 2 of quiz 9001';
EXEC test.ExpectError
    @Case = N'R08 blocked: question 5 (two correct options, no attempt) becomes Multiple Choice, so the R08 trigger is enabled again',
    @Sql = N'UPDATE dbo.QUIZ_QUESTION SET QuestionType = ''Multiple Choice'' WHERE QuizID = 9001 AND QuestionNo = 5;',
    @ErrorNumber = 50008, @MessageContains = N'R08: Question 5 of quiz 9001';
EXEC test.ExpectError
    @Case = N'R08 blocked: Multiple Choice question 1 (one correct option) becomes Multiple Selection',
    @Sql = N'UPDATE dbo.QUIZ_QUESTION SET QuestionType = ''Multiple Selection'' WHERE QuizID = 9001 AND QuestionNo = 1;',
    @ErrorNumber = 50008, @MessageContains = N'R08: Question 1 of quiz 9001';
EXEC test.ExpectError
    @Case = N'R08 blocked: one UPDATE turns questions 3 (no option) and 4 into Multiple Selection, only question 4 breaks the rule',
    @Sql = N'UPDATE dbo.QUIZ_QUESTION SET QuestionType = ''Multiple Selection'' WHERE QuizID = 9001 AND QuestionNo IN (3, 4);',
    @ErrorNumber = 50008, @MessageContains = N'R08: Question 4 of quiz 9001';
EXEC test.ExpectOk
    @Case = N'R08 and R09 pass: question 3, which has no option yet, becomes Multiple Selection',
    @Sql = N'UPDATE dbo.QUIZ_QUESTION SET QuestionType = ''Multiple Selection'' WHERE QuizID = 9001 AND QuestionNo = 3;';
EXEC test.ExpectOk
    @Case = N'R08 and R09 pass: question 4 loses its options, then becomes Multiple Selection',
    @Sql = N'DELETE FROM dbo.ANSWER_OPTION WHERE QuizID = 9001 AND QuestionNo = 4;
UPDATE dbo.QUIZ_QUESTION SET QuestionType = ''Multiple Selection'' WHERE QuizID = 9001 AND QuestionNo = 4;';
EXEC test.ExpectOk
    @Case = N'R08 and R09 pass: question 5 loses its options, then becomes Multiple Choice (no attempt chose it)',
    @Sql = N'DELETE FROM dbo.ANSWER_OPTION WHERE QuizID = 9001 AND QuestionNo = 5;
UPDATE dbo.QUIZ_QUESTION SET QuestionType = ''Multiple Choice'' WHERE QuizID = 9001 AND QuestionNo = 5;';
EXEC test.ExpectOk
    @Case = N'R08 and R09 pass: the prompt and points of question 2 change, its type stays',
    @Sql = N'UPDATE dbo.QUIZ_QUESTION SET Prompt = N''Question 2, reworded'', Points = 3 WHERE QuizID = 9001 AND QuestionNo = 2;';
GO

-- R15 on LESSON (trg_LESSON_R15_OrderVsQuiz): a lesson does not take the position of a quiz.
-- UQ_LESSON_R15_Order already stops two lessons at one position; the trigger compares with QUIZ.
EXEC test.ExpectError
    @Case = N'R15 blocked: a new lesson takes position 3 of module 1 of course 9001, where quiz 9001 is',
    @Sql = N'INSERT INTO dbo.LESSON (Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES (N''New lesson'', ''Article'', ''https://example.com/test/new'', 3, 3, 0, 9001, 1);',
    @ErrorNumber = 50015, @MessageContains = N'R15: Lesson';
EXEC test.ExpectError
    @Case = N'R15 blocked: lesson 9002 moves to position 3 of its module, where quiz 9001 is',
    @Sql = N'UPDATE dbo.LESSON SET DisplayOrder = 3 WHERE LessonID = 9002;',
    @ErrorNumber = 50015, @MessageContains = N'R15: Lesson 9002';
EXEC test.ExpectError
    @Case = N'R15 blocked: lesson 9003 moves from module 2 to module 1 at position 3, where quiz 9001 is',
    @Sql = N'UPDATE dbo.LESSON SET ModuleNo = 1 WHERE LessonID = 9003;',
    @ErrorNumber = 50015, @MessageContains = N'R15: Lesson 9003';
EXEC test.ExpectError
    @Case = N'R15 blocked: one INSERT adds lessons at positions 4 and 3 of module 1, only position 3 is taken by a quiz',
    @Sql = N'INSERT INTO dbo.LESSON (Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES (N''Lesson at 4'', ''Article'', ''https://example.com/test/a'', 3, 4, 0, 9001, 1), (N''Lesson at 3'', ''Article'', ''https://example.com/test/b'', 3, 3, 0, 9001, 1);',
    @ErrorNumber = 50015, @MessageContains = N'position 3 of module 1';
EXEC test.ExpectOk
    @Case = N'R15 passes: a new lesson takes the free position 4 of module 1',
    @Sql = N'INSERT INTO dbo.LESSON (Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES (N''New lesson'', ''Article'', ''https://example.com/test/new'', 3, 4, 0, 9001, 1);';
EXEC test.ExpectOk
    @Case = N'R15 passes: lesson 9004 of course 9002 takes position 3, also used by quiz 9001 but in another module',
    @Sql = N'UPDATE dbo.LESSON SET DisplayOrder = 3 WHERE LessonID = 9004;';
GO

-- R15 on QUIZ (trg_QUIZ_R15_OrderVsLesson): a quiz does not take the position of a lesson.
EXEC test.ExpectError
    @Case = N'R15 blocked: a new quiz takes position 2 of module 1 of course 9001, where lesson 9002 is',
    @Sql = N'INSERT INTO dbo.QUIZ (Title, QuizType, DisplayOrder, CourseID, ModuleNo) VALUES (N''New quiz'', ''Quiz'', 2, 9001, 1);',
    @ErrorNumber = 50015, @MessageContains = N'R15: Quiz';
EXEC test.ExpectError
    @Case = N'R15 blocked: quiz 9001 moves to position 1 of its module, where lesson 9001 is',
    @Sql = N'UPDATE dbo.QUIZ SET DisplayOrder = 1 WHERE QuizID = 9001;',
    @ErrorNumber = 50015, @MessageContains = N'R15: Quiz 9001';
EXEC test.ExpectError
    @Case = N'R15 blocked: quiz 9001 moves to module 2 at position 3, where lesson 9003 is',
    @Sql = N'UPDATE dbo.QUIZ SET ModuleNo = 2 WHERE QuizID = 9001;',
    @ErrorNumber = 50015, @MessageContains = N'R15: Quiz 9001';
EXEC test.ExpectError
    @Case = N'R15 blocked: one INSERT adds quizzes at position 1 of module 2 and position 1 of module 1, only module 1 is taken',
    @Sql = N'INSERT INTO dbo.QUIZ (Title, QuizType, DisplayOrder, CourseID, ModuleNo) VALUES (N''Quiz A'', ''Quiz'', 1, 9001, 2), (N''Quiz B'', ''Quiz'', 1, 9001, 1);',
    @ErrorNumber = 50015, @MessageContains = N'position 1 of module 1';
EXEC test.ExpectOk
    @Case = N'R15 passes: a new quiz takes the free position 2 of module 2',
    @Sql = N'INSERT INTO dbo.QUIZ (Title, QuizType, DisplayOrder, CourseID, ModuleNo) VALUES (N''New quiz'', ''Quiz'', 2, 9001, 2);';
EXEC test.ExpectOk
    @Case = N'R15 passes: quiz 9001 moves to the free position 5 of its module',
    @Sql = N'UPDATE dbo.QUIZ SET DisplayOrder = 5 WHERE QuizID = 9001;';
GO

-- R24 (trg_QUIZ_QUESTION_R24_RelatedLesson): the related lesson is in the course of the quiz.
EXEC test.ExpectError
    @Case = N'R24 blocked: a new question of quiz 9001 (course 9001) relates to lesson 9004 of course 9002',
    @Sql = N'INSERT INTO dbo.QUIZ_QUESTION (QuizID, QuestionNo, Prompt, QuestionType, Points, RelatedLessonID) VALUES (9001, 6, N''Question 6'', ''Multiple Choice'', 1, 9004);',
    @ErrorNumber = 50024, @MessageContains = N'R24: Question 6 of quiz 9001';
EXEC test.ExpectError
    @Case = N'R24 blocked: question 1 of quiz 9001 now relates to lesson 9004 of course 9002',
    @Sql = N'UPDATE dbo.QUIZ_QUESTION SET RelatedLessonID = 9004 WHERE QuizID = 9001 AND QuestionNo = 1;',
    @ErrorNumber = 50024, @MessageContains = N'R24: Question 1 of quiz 9001';
EXEC test.ExpectError
    @Case = N'R24 blocked: question 3 (related to lesson 9001, no option) is moved to quiz 9002 of course 9002',
    @Sql = N'UPDATE dbo.QUIZ_QUESTION SET QuizID = 9002, QuestionNo = 2 WHERE QuizID = 9001 AND QuestionNo = 3;',
    @ErrorNumber = 50024, @MessageContains = N'R24: Question 2 of quiz 9002';
EXEC test.ExpectError
    @Case = N'R24 blocked: one INSERT adds question 6 (lesson 9002) and question 7 (lesson 9004), only question 7 breaks the rule',
    @Sql = N'INSERT INTO dbo.QUIZ_QUESTION (QuizID, QuestionNo, Prompt, QuestionType, Points, RelatedLessonID) VALUES (9001, 6, N''Question 6'', ''Multiple Choice'', 1, 9002), (9001, 7, N''Question 7'', ''Multiple Choice'', 1, 9004);',
    @ErrorNumber = 50024, @MessageContains = N'R24: Question 7 of quiz 9001';
EXEC test.ExpectOk
    @Case = N'R24 passes: a new question of quiz 9001 relates to lesson 9003, in another module of the same course',
    @Sql = N'INSERT INTO dbo.QUIZ_QUESTION (QuizID, QuestionNo, Prompt, QuestionType, Points, RelatedLessonID) VALUES (9001, 6, N''Question 6'', ''Multiple Choice'', 1, 9003);';
EXEC test.ExpectOk
    @Case = N'R24 passes: question 1 of quiz 9001 no longer relates to any lesson',
    @Sql = N'UPDATE dbo.QUIZ_QUESTION SET RelatedLessonID = NULL WHERE QuizID = 9001 AND QuestionNo = 1;';
EXEC test.ExpectOk
    @Case = N'R24 passes: question 3 drops its related lesson, then moves to quiz 9002',
    @Sql = N'UPDATE dbo.QUIZ_QUESTION SET RelatedLessonID = NULL WHERE QuizID = 9001 AND QuestionNo = 3;
UPDATE dbo.QUIZ_QUESTION SET QuizID = 9002, QuestionNo = 2 WHERE QuizID = 9001 AND QuestionNo = 3;';
GO
