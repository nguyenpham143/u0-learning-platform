-- Serves: Assignment 2, section 2.1, tests of usp_Course_Insert, usp_Course_Update and usp_Course_Delete (spec 8.1, 10).
-- Author: role B, task B21 (written ahead by role A on 30 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py test test-06-proc-2-1.sql
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Sample rows used as they are (09-data-1, 09-data-2): instructors 5 to 9, all Active; user 10 is a
-- learner only; categories 1 and 2 are top level, 3 to 7 are subcategories. Course 1 is Live, owner
-- 6, with 6 enrollments. Course 4 is Live, owner 9. Course 5 is Unpublished, owner 7, latest review
-- Approved. Course 6 is In Review and course 7 is Needs Fixes, both owned by 8 with 2 reviews each.
-- Course 8 is Draft, owner 9, with 3 lessons and 2 outcomes, so it does not meet R06.
-- Built here with keys from 9001 up (spec 10):
--   Course 9001  Draft, owner 6, co-teacher 8. One module with two lessons and one quiz that has one
--                question and two options, one topic, one outcome, one requirement. It is the
--                course that the delete cases empty table by table.
--   Course 9002  Draft, owner 6, titled 'Existing title', for the duplicate title cases (51008).
--   Course 9003  Draft, owner 7. Five video lessons of 5 minutes and four outcomes, so it meets R06
--                and can be sent for review.
-- Arguments are positional in most cases to keep them on one line:
--   usp_Course_Insert  Title, Subtitle, Description, Level, Language, CategoryID, OwnerInstructorID, NewCourseID OUTPUT
--   usp_Course_Update  CourseID, ActorInstructorID, Title, Subtitle, Description, Level, Language, CategoryID, Status
--   usp_Course_Delete  CourseID, ActorInstructorID
-- A case that checks a stored value runs the procedure and then raises 59999 when the row is not as
-- expected, the pattern of test-04-r06.sql.

SET IDENTITY_INSERT dbo.COURSE ON;
INSERT INTO dbo.COURSE (CourseID, Title, Language, Status, CreatedAt, CategoryID) VALUES
    (9001, N'Test course with content',     N'English', 'Draft', '2026-10-01 08:00:00', 5),
    (9002, N'Existing title',               N'English', 'Draft', '2026-10-01 09:00:00', 5),
    (9003, N'Test course ready for review', N'English', 'Draft', '2026-10-01 10:00:00', 5);
SET IDENTITY_INSERT dbo.COURSE OFF;
GO

INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES
    (6, 9001, '2026-10-01 08:00:00', 1, 1),
    (8, 9001, '2026-10-01 08:30:00', 0, 1),
    (6, 9002, '2026-10-01 09:00:00', 1, 1),
    (7, 9003, '2026-10-01 10:00:00', 1, 1);
INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (1, 9001, 1);
INSERT INTO dbo.COURSE_LEARNING_OUTCOME (CourseID, LearningOutcome) VALUES
    (9001, N'Outcome 1'),
    (9003, N'Outcome 1'), (9003, N'Outcome 2'), (9003, N'Outcome 3'), (9003, N'Outcome 4');
INSERT INTO dbo.COURSE_REQUIREMENT (CourseID, Requirement) VALUES (9001, N'Requirement 1');
INSERT INTO dbo.MODULE (CourseID, ModuleNo, Title, DisplayOrder) VALUES
    (9001, 1, N'Test module', 1),
    (9003, 1, N'Test module', 1);

SET IDENTITY_INSERT dbo.LESSON ON;
INSERT INTO dbo.LESSON (LessonID, Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES
    (9001, N'Lesson 1', 'Video',   'https://example.com/test/9001', 5, 1, 1, 9001, 1),
    (9002, N'Lesson 2', 'Article', 'https://example.com/test/9002', 3, 2, 0, 9001, 1),
    (9003, N'Lesson 1', 'Video',   'https://example.com/test/9003', 5, 1, 1, 9003, 1),
    (9004, N'Lesson 2', 'Video',   'https://example.com/test/9004', 5, 2, 0, 9003, 1),
    (9005, N'Lesson 3', 'Video',   'https://example.com/test/9005', 5, 3, 0, 9003, 1),
    (9006, N'Lesson 4', 'Video',   'https://example.com/test/9006', 5, 4, 0, 9003, 1),
    (9007, N'Lesson 5', 'Video',   'https://example.com/test/9007', 5, 5, 0, 9003, 1);
SET IDENTITY_INSERT dbo.LESSON OFF;

SET IDENTITY_INSERT dbo.QUIZ ON;
INSERT INTO dbo.QUIZ (QuizID, Title, QuizType, DisplayOrder, CourseID, ModuleNo) VALUES
    (9001, N'Test quiz', 'Quiz', 3, 9001, 1);
SET IDENTITY_INSERT dbo.QUIZ OFF;
INSERT INTO dbo.QUIZ_QUESTION (QuizID, QuestionNo, Prompt, QuestionType, Points, RelatedLessonID) VALUES
    (9001, 1, N'Test question', 'Multiple Choice', 1, 9001);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (9001, 1, 1, N'Right', 1), (9001, 1, 2, N'Wrong', 0);
GO


-- usp_Course_Insert: one case for each error number of spec 8.1.2, in the order the procedure checks.
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: the title is NULL',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert NULL, NULL, NULL, NULL, N''English'', 5, 6, @id OUTPUT;',
    @ErrorNumber = 51001, @MessageContains = N'Course title is required.';
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: the title is only spaces',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''     '', NULL, NULL, NULL, N''English'', 5, 6, @id OUTPUT;',
    @ErrorNumber = 51001;
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: the title has 3 characters',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''abc'', NULL, NULL, NULL, N''English'', 5, 6, @id OUTPUT;',
    @ErrorNumber = 51002, @MessageContains = N'(got 3)';
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: a title of 121 characters is not cut to 120 silently',
    @Sql = N'DECLARE @t NVARCHAR(4000) = REPLICATE(N''x'', 121);
DECLARE @id INT;
EXEC dbo.usp_Course_Insert @t, NULL, NULL, NULL, N''English'', 5, 6, @id OUTPUT;',
    @ErrorNumber = 51002, @MessageContains = N'(got 121)';
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: the subtitle has 161 characters',
    @Sql = N'DECLARE @s NVARCHAR(4000) = REPLICATE(N''x'', 161);
DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Valid title'', @s, NULL, NULL, N''English'', 5, 6, @id OUTPUT;',
    @ErrorNumber = 51003, @MessageContains = N'(got 161)';
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: the level is outside the value set',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Valid title'', NULL, NULL, ''Hard'', N''English'', 5, 6, @id OUTPUT;',
    @ErrorNumber = 51004, @MessageContains = N'Level ''Hard'' is not valid.';
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: the language is empty',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Valid title'', NULL, NULL, NULL, N'''', 5, 6, @id OUTPUT;',
    @ErrorNumber = 51005, @MessageContains = N'Course language is required.';
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: the language has 41 characters',
    @Sql = N'DECLARE @l NVARCHAR(4000) = REPLICATE(N''x'', 41);
DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Valid title'', NULL, NULL, NULL, @l, 5, 6, @id OUTPUT;',
    @ErrorNumber = 51005, @MessageContains = N'Course language must be at most 40 characters (got 41).';
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: the category is NULL',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Valid title'', NULL, NULL, NULL, N''English'', NULL, 6, @id OUTPUT;',
    @ErrorNumber = 51006, @MessageContains = N'Course category is required. Choose a subcategory.';
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: category 999 does not exist',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Valid title'', NULL, NULL, NULL, N''English'', 999, 6, @id OUTPUT;',
    @ErrorNumber = 51006, @MessageContains = N'Category 999 does not exist.';
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: category 1 is a top-level category',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Valid title'', NULL, NULL, NULL, N''English'', 1, 6, @id OUTPUT;',
    @ErrorNumber = 51007, @MessageContains = N'Category ''Development'' is a top-level category.';
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: user 10 is a learner, not an instructor',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Valid title'', NULL, NULL, NULL, N''English'', 5, 10, @id OUTPUT;',
    @ErrorNumber = 51010, @MessageContains = N'User 10 is not an instructor.';
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: no owner is given',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Valid title'', NULL, NULL, NULL, N''English'', 5, NULL, @id OUTPUT;',
    @ErrorNumber = 51010, @MessageContains = N'Course owner is required.';
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: the account of instructor 6 is Suspended',
    @Sql = N'UPDATE dbo.USER_ACCOUNT SET Status = ''Suspended'' WHERE UserID = 6;
DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Valid title'', NULL, NULL, NULL, N''English'', 5, 6, @id OUTPUT;',
    @ErrorNumber = 51011, @MessageContains = N'Instructor 6 cannot create courses while the account is Suspended.';
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: owner 6 already has a course with this title, whatever the letter case',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''EXISTING TITLE'', NULL, NULL, NULL, N''English'', 5, 6, @id OUTPUT;',
    @ErrorNumber = 51008, @MessageContains = N'Instructor 6 already owns a course titled';
EXEC test.ExpectError
    @Case = N'2.1 Insert blocked: the title is checked before the category (first error wins)',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''abc'', NULL, NULL, NULL, N''English'', 999, 6, @id OUTPUT;',
    @ErrorNumber = 51002;

-- usp_Course_Insert: rows that go through.
EXEC test.ExpectOk
    @Case = N'2.1 Insert passes: the course is created in Draft, with one owner row in TEACHES, and its key comes back',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Course made by a test'', N''A subtitle'', N''A description'', ''Beginner'', N''English'', 5, 6, @id OUTPUT;
IF @id IS NULL
   OR NOT EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = @id AND Title = N''Course made by a test'' AND Subtitle = N''A subtitle''
                    AND Level = ''Beginner'' AND Status = ''Draft'' AND PublishedAt IS NULL AND CategoryID = 5 AND CreatedAt >= ''2026-11-01'')
   OR (SELECT COUNT(*) FROM dbo.TEACHES WHERE CourseID = @id) <> 1
   OR NOT EXISTS (SELECT 1 FROM dbo.TEACHES WHERE CourseID = @id AND InstructorID = 6 AND IsOwner = 1 AND IsVisible = 1)
    THROW 59999, N''The new course or its owner row is not as expected.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Insert passes: a Vietnamese title keeps every letter and loses the spaces around it',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''  Lập trình cơ sở dữ liệu  '', N''   '', N''   '', NULL, N''Vietnamese'', 5, 6, @id OUTPUT;
IF NOT EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = @id AND Title = N''Lập trình cơ sở dữ liệu'' COLLATE Latin1_General_BIN2
                 AND Subtitle IS NULL AND Description IS NULL AND Level IS NULL)
    THROW 59999, N''The title was not stored trimmed and intact, or the blank subtitle and description were not stored as NULL.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Insert passes: titles of exactly 5 and exactly 120 characters',
    @Sql = N'DECLARE @t NVARCHAR(4000) = REPLICATE(N''y'', 120);
DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Abcde'', NULL, NULL, NULL, N''English'', 5, 6, @id OUTPUT;
EXEC dbo.usp_Course_Insert @t, NULL, NULL, NULL, N''English'', 5, 6, @id OUTPUT;';
EXEC test.ExpectOk
    @Case = N'2.1 Insert passes: instructor 7 may use a title that instructor 6 already uses',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Existing title'', NULL, NULL, NULL, N''English'', 5, 7, @id OUTPUT;';

-- usp_Course_Update: one case for each error number, in the order the procedure checks.
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: course 99 does not exist',
    @Sql = N'EXEC dbo.usp_Course_Update 99, 6, N''Valid title'', NULL, NULL, NULL, N''English'', 5, ''Draft'';',
    @ErrorNumber = 51020, @MessageContains = N'Course 99 does not exist.';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: no course is given',
    @Sql = N'EXEC dbo.usp_Course_Update NULL, 6, N''Valid title'', NULL, NULL, NULL, N''English'', 5, ''Draft'';',
    @ErrorNumber = 51020, @MessageContains = N'Course ID is required.';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: a missing course is reported before a missing actor',
    @Sql = N'EXEC dbo.usp_Course_Update 99, NULL, N''Valid title'', NULL, NULL, NULL, N''English'', 5, ''Draft'';',
    @ErrorNumber = 51020;
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: instructor 7 does not teach course 1',
    @Sql = N'EXEC dbo.usp_Course_Update 1, 7, N''SQL Server for Beginners'', NULL, NULL, NULL, N''English'', 5, ''Live'';',
    @ErrorNumber = 51012, @MessageContains = N'Instructor 7 does not teach course 1.';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: no actor is given',
    @Sql = N'EXEC dbo.usp_Course_Update 1, NULL, N''SQL Server for Beginners'', NULL, NULL, NULL, N''English'', 5, ''Live'';',
    @ErrorNumber = 51012, @MessageContains = N'An acting instructor is required to edit course 1.';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: course 6 is In Review',
    @Sql = N'EXEC dbo.usp_Course_Update 6, 8, N''Machine Learning Basics'', NULL, NULL, NULL, N''English'', 4, ''In Review'';',
    @ErrorNumber = 51021, @MessageContains = N'Course 6 is in review';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: an outsider of the In Review course 6 gets the teaching error first',
    @Sql = N'EXEC dbo.usp_Course_Update 6, 7, N''Machine Learning Basics'', NULL, NULL, NULL, N''English'', 4, ''In Review'';',
    @ErrorNumber = 51012;
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: the title is only spaces',
    @Sql = N'EXEC dbo.usp_Course_Update 9001, 6, N''   '', NULL, NULL, NULL, N''English'', 5, ''Draft'';',
    @ErrorNumber = 51001;
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: a title of 121 characters',
    @Sql = N'DECLARE @t NVARCHAR(4000) = REPLICATE(N''x'', 121);
EXEC dbo.usp_Course_Update 9001, 6, @t, NULL, NULL, NULL, N''English'', 5, ''Draft'';',
    @ErrorNumber = 51002, @MessageContains = N'(got 121)';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: the subtitle has 161 characters',
    @Sql = N'DECLARE @s NVARCHAR(4000) = REPLICATE(N''x'', 161);
EXEC dbo.usp_Course_Update 9001, 6, N''Valid title'', @s, NULL, NULL, N''English'', 5, ''Draft'';',
    @ErrorNumber = 51003, @MessageContains = N'(got 161)';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: the level is outside the value set',
    @Sql = N'EXEC dbo.usp_Course_Update 9001, 6, N''Valid title'', NULL, NULL, ''Hard'', N''English'', 5, ''Draft'';',
    @ErrorNumber = 51004;
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: the language is NULL',
    @Sql = N'EXEC dbo.usp_Course_Update 9001, 6, N''Valid title'', NULL, NULL, NULL, NULL, 5, ''Draft'';',
    @ErrorNumber = 51005;
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: category 999 does not exist',
    @Sql = N'EXEC dbo.usp_Course_Update 9001, 6, N''Valid title'', NULL, NULL, NULL, N''English'', 999, ''Draft'';',
    @ErrorNumber = 51006;
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: category 2 is a top-level category',
    @Sql = N'EXEC dbo.usp_Course_Update 9001, 6, N''Valid title'', NULL, NULL, NULL, N''English'', 2, ''Draft'';',
    @ErrorNumber = 51007, @MessageContains = N'Category ''Business'' is a top-level category.';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: course 9001 takes the title of course 9002 of the same owner',
    @Sql = N'EXEC dbo.usp_Course_Update 9001, 6, N''existing TITLE'', NULL, NULL, NULL, N''English'', 5, ''Draft'';',
    @ErrorNumber = 51008, @MessageContains = N'Instructor 6 already owns a course titled';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: the status is outside the value set',
    @Sql = N'EXEC dbo.usp_Course_Update 9001, 6, N''Valid title'', NULL, NULL, NULL, N''English'', 5, ''Archived'';',
    @ErrorNumber = 51022, @MessageContains = N'Status ''Archived'' is not valid. Use Draft, In Review, Needs Fixes, Live or Unpublished.';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: no status is given',
    @Sql = N'EXEC dbo.usp_Course_Update 9001, 6, N''Valid title'', NULL, NULL, NULL, N''English'', 5, NULL;',
    @ErrorNumber = 51022, @MessageContains = N'Course status is required.';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: co-teacher 8 changes the status of course 9001',
    @Sql = N'EXEC dbo.usp_Course_Update 9001, 8, N''Test course with content'', NULL, NULL, NULL, N''English'', 5, ''In Review'';',
    @ErrorNumber = 51013, @MessageContains = N'Only the owner of course 9001 can change its status.';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: Draft cannot go straight to Live',
    @Sql = N'EXEC dbo.usp_Course_Update 9001, 6, N''Test course with content'', NULL, NULL, NULL, N''English'', 5, ''Live'';',
    @ErrorNumber = 51023, @MessageContains = N'Course 9001 cannot move from Draft to Live. Allowed: Draft, In Review.';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: Live cannot go back to Draft',
    @Sql = N'EXEC dbo.usp_Course_Update 1, 6, N''SQL Server for Beginners'', NULL, NULL, ''Beginner'', N''English'', 5, ''Draft'';',
    @ErrorNumber = 51023, @MessageContains = N'Course 1 cannot move from Live to Draft. Allowed: Live, Unpublished.';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: Unpublished cannot go to Needs Fixes',
    @Sql = N'EXEC dbo.usp_Course_Update 5, 7, N''Node.js REST APIs'', NULL, NULL, NULL, N''English'', 3, ''Needs Fixes'';',
    @ErrorNumber = 51023, @MessageContains = N'Allowed: Unpublished, Live.';
EXEC test.ExpectError
    @Case = N'2.1 Update blocked: course 8 goes to In Review but does not meet R06, and the trigger error comes through',
    @Sql = N'EXEC dbo.usp_Course_Update 8, 9, N''Intro to Project Management'', NULL, NULL, NULL, N''English'', 7, ''In Review'';',
    @ErrorNumber = 50006, @MessageContains = N'R06: Course 8';

-- usp_Course_Update: rows that go through, one for each allowed move of spec 8.1.3.
EXEC test.ExpectOk
    @Case = N'2.1 Update passes: co-teacher 8 edits the content of course 9001 and keeps its status',
    @Sql = N'EXEC dbo.usp_Course_Update 9001, 8, N''  New title by a co-teacher  '', N''New subtitle'', N''New description'', ''Expert'', N''Vietnamese'', 4, ''Draft'';
IF NOT EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = 9001 AND Title = N''New title by a co-teacher'' AND Subtitle = N''New subtitle''
                 AND Level = ''Expert'' AND Language = N''Vietnamese'' AND CategoryID = 4 AND Status = ''Draft'')
   OR EXISTS (SELECT 1 FROM dbo.PUBLICATION_REVIEW WHERE CourseID = 9001)
    THROW 59999, N''Course 9001 was not updated as sent, or a publication review was created.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Update passes: a course keeps its own title (it is not a duplicate of itself)',
    @Sql = N'EXEC dbo.usp_Course_Update 9002, 6, N''Existing title'', NULL, NULL, NULL, N''English'', 5, ''Draft'';';
EXEC test.ExpectOk
    @Case = N'2.1 Update passes: NULL clears the optional columns',
    @Sql = N'EXEC dbo.usp_Course_Update 9001, 6, N''Test course with content'', N''Sub'', N''Desc'', ''Beginner'', N''English'', 5, ''Draft'';
EXEC dbo.usp_Course_Update 9001, 6, N''Test course with content'', NULL, NULL, NULL, N''English'', 5, ''Draft'';
IF NOT EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = 9001 AND Subtitle IS NULL AND Description IS NULL AND Level IS NULL)
    THROW 59999, N''Subtitle, Description and Level were not cleared.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Update passes: Draft to In Review creates exactly one open publication review',
    @Sql = N'EXEC dbo.usp_Course_Update 9003, 7, N''Test course ready for review'', NULL, NULL, NULL, N''English'', 5, ''In Review'';
IF NOT EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = 9003 AND Status = ''In Review'' AND PublishedAt IS NULL)
   OR (SELECT COUNT(*) FROM dbo.PUBLICATION_REVIEW WHERE CourseID = 9003) <> 1
   OR NOT EXISTS (SELECT 1 FROM dbo.PUBLICATION_REVIEW WHERE CourseID = 9003 AND Decision IS NULL AND ReviewerID IS NULL AND ReviewedAt IS NULL AND SubmittedAt >= ''2026-11-01'')
    THROW 59999, N''Course 9003 is not In Review with one open review.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Update passes: Needs Fixes to In Review sends course 7 again with a third review',
    @Sql = N'EXEC dbo.usp_Course_Update 7, 8, N''Mobile Apps with Flutter'', NULL, NULL, NULL, N''English'', 6, ''In Review'';
IF NOT EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = 7 AND Status = ''In Review'')
   OR (SELECT COUNT(*) FROM dbo.PUBLICATION_REVIEW WHERE CourseID = 7) <> 3
   OR (SELECT COUNT(*) FROM dbo.PUBLICATION_REVIEW WHERE CourseID = 7 AND Decision IS NULL) <> 1
    THROW 59999, N''Course 7 was not sent again with one new open review.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Update passes: Needs Fixes to Needs Fixes edits course 7 without a new review',
    @Sql = N'EXEC dbo.usp_Course_Update 7, 8, N''Mobile Apps with Flutter 2'', NULL, NULL, NULL, N''English'', 6, ''Needs Fixes'';
IF (SELECT COUNT(*) FROM dbo.PUBLICATION_REVIEW WHERE CourseID = 7) <> 2
    THROW 59999, N''A publication review was created for a plain edit.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Update passes: Live to Live edits course 1 and keeps PublishedAt',
    @Sql = N'EXEC dbo.usp_Course_Update 1, 6, N''SQL Server for Beginners'', N''New subtitle'', NULL, ''Beginner'', N''English'', 5, ''Live'';
IF NOT EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = 1 AND Status = ''Live'' AND Subtitle = N''New subtitle'' AND PublishedAt = ''2026-09-07 10:00:00'')
    THROW 59999, N''Course 1 is not Live with its first PublishedAt.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Update passes: Live to Unpublished takes course 4 out of the catalogue',
    @Sql = N'EXEC dbo.usp_Course_Update 4, 9, N''Agile with Scrum'', NULL, NULL, ''All Levels'', N''Vietnamese'', 7, ''Unpublished'';
IF NOT EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = 4 AND Status = ''Unpublished'' AND PublishedAt = ''2026-09-10 10:00:00'')
    THROW 59999, N''Course 4 is not Unpublished with its PublishedAt kept.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Update passes: Unpublished to Live puts course 5 back and keeps the day it first went Live',
    @Sql = N'DECLARE @before DATETIME2(0) = (SELECT PublishedAt FROM dbo.COURSE WHERE CourseID = 5);
EXEC dbo.usp_Course_Update 5, 7, N''Node.js REST APIs'', NULL, NULL, NULL, N''English'', 3, ''Live'';
IF @before IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = 5 AND Status = ''Live'' AND PublishedAt = @before)
    THROW 59999, N''Course 5 is not Live with its first PublishedAt.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Update passes: the level is stored in its canonical spelling',
    @Sql = N'EXEC dbo.usp_Course_Update 9002, 6, N''Existing title'', NULL, NULL, ''all levels'', N''English'', 5, ''draft'';
IF NOT EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = 9002 AND Level = ''All Levels'' COLLATE Latin1_General_BIN2 AND Status = ''Draft'' COLLATE Latin1_General_BIN2)
    THROW 59999, N''Level or Status was not stored in its canonical spelling.'', 1;';

-- usp_Course_Delete: one case for each error number of spec 8.1.4, in the order the procedure checks.
EXEC test.ExpectError
    @Case = N'2.1 Delete blocked: course 99 does not exist',
    @Sql = N'EXEC dbo.usp_Course_Delete 99, 6;',
    @ErrorNumber = 51030, @MessageContains = N'Course 99 does not exist.';
EXEC test.ExpectError
    @Case = N'2.1 Delete blocked: no course is given',
    @Sql = N'EXEC dbo.usp_Course_Delete NULL, 6;',
    @ErrorNumber = 51030, @MessageContains = N'Course ID is required.';
EXEC test.ExpectError
    @Case = N'2.1 Delete blocked: instructor 7 is not the owner of course 8',
    @Sql = N'EXEC dbo.usp_Course_Delete 8, 7;',
    @ErrorNumber = 51034, @MessageContains = N'Only the owner of course 8 can delete it.';
EXEC test.ExpectError
    @Case = N'2.1 Delete blocked: no actor is given',
    @Sql = N'EXEC dbo.usp_Course_Delete 8, NULL;',
    @ErrorNumber = 51034;
EXEC test.ExpectError
    @Case = N'2.1 Delete blocked: co-teacher 8 teaches course 9001 but does not own it',
    @Sql = N'EXEC dbo.usp_Course_Delete 9001, 8;',
    @ErrorNumber = 51034;
EXEC test.ExpectError
    @Case = N'2.1 Delete blocked: course 1 has learners',
    @Sql = N'EXEC dbo.usp_Course_Delete 1, 6;',
    @ErrorNumber = 51032, @MessageContains = N'Course 1 has 6 enrollments.';
EXEC test.ExpectError
    @Case = N'2.1 Delete blocked: an outsider of course 1 gets the ownership error before the enrollment error',
    @Sql = N'EXEC dbo.usp_Course_Delete 1, 7;',
    @ErrorNumber = 51034;
EXEC test.ExpectError
    @Case = N'2.1 Delete blocked: course 7 has publication reviews in its history',
    @Sql = N'EXEC dbo.usp_Course_Delete 7, 8;',
    @ErrorNumber = 51033, @MessageContains = N'Course 7 has 2 publication reviews';
EXEC test.ExpectError
    @Case = N'2.1 Delete blocked: course 6 is In Review, and its reviews are the reason given',
    @Sql = N'EXEC dbo.usp_Course_Delete 6, 8;',
    @ErrorNumber = 51033, @MessageContains = N'Course 6 has 2 publication reviews';
EXEC test.ExpectError
    @Case = N'2.1 Delete blocked: a course that is not Draft, has no learner and no review (set to Unpublished by a direct UPDATE, spec 8.1.4)',
    @Sql = N'SET IDENTITY_INSERT dbo.COURSE ON;
INSERT INTO dbo.COURSE (CourseID, Title, Language, Status, CreatedAt, PublishedAt, CategoryID) VALUES (9010, N''Unpublished by hand'', N''English'', ''Draft'', ''2026-10-02 08:00:00'', NULL, 5);
SET IDENTITY_INSERT dbo.COURSE OFF;
INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (6, 9010, ''2026-10-02 08:00:00'', 1, 1);
UPDATE dbo.COURSE SET Status = ''Unpublished'', PublishedAt = ''2026-10-03 08:00:00'' WHERE CourseID = 9010;
EXEC dbo.usp_Course_Delete 9010, 6;',
    @ErrorNumber = 51031, @MessageContains = N'Course 9010 is Unpublished. Only Draft courses can be deleted';

-- usp_Course_Delete: deletions that go through, with every trigger enabled.
EXEC test.ExpectOk
    @Case = N'2.1 Delete passes: owner 9 deletes the Draft course 8 and none of its rows stay behind',
    @Sql = N'EXEC dbo.usp_Course_Delete 8, 9;
IF EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = 8) OR EXISTS (SELECT 1 FROM dbo.MODULE WHERE CourseID = 8)
   OR EXISTS (SELECT 1 FROM dbo.LESSON WHERE CourseID = 8) OR EXISTS (SELECT 1 FROM dbo.QUIZ WHERE CourseID = 8)
   OR EXISTS (SELECT 1 FROM dbo.TEACHES WHERE CourseID = 8) OR EXISTS (SELECT 1 FROM dbo.TAGGED_WITH WHERE CourseID = 8)
   OR EXISTS (SELECT 1 FROM dbo.COURSE_LEARNING_OUTCOME WHERE CourseID = 8) OR EXISTS (SELECT 1 FROM dbo.COURSE_REQUIREMENT WHERE CourseID = 8)
    THROW 59999, N''Rows of course 8 are still there.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Delete passes: owner 6 deletes course 9001 with its quiz, question and options',
    @Sql = N'EXEC dbo.usp_Course_Delete 9001, 6;
IF EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = 9001) OR EXISTS (SELECT 1 FROM dbo.MODULE WHERE CourseID = 9001)
   OR EXISTS (SELECT 1 FROM dbo.LESSON WHERE CourseID = 9001) OR EXISTS (SELECT 1 FROM dbo.QUIZ WHERE QuizID = 9001)
   OR EXISTS (SELECT 1 FROM dbo.QUIZ_QUESTION WHERE QuizID = 9001) OR EXISTS (SELECT 1 FROM dbo.ANSWER_OPTION WHERE QuizID = 9001)
   OR EXISTS (SELECT 1 FROM dbo.TEACHES WHERE CourseID = 9001) OR EXISTS (SELECT 1 FROM dbo.TAGGED_WITH WHERE CourseID = 9001)
   OR EXISTS (SELECT 1 FROM dbo.COURSE_LEARNING_OUTCOME WHERE CourseID = 9001) OR EXISTS (SELECT 1 FROM dbo.COURSE_REQUIREMENT WHERE CourseID = 9001)
    THROW 59999, N''Rows of course 9001 are still there.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Delete passes: other courses keep their rows when course 9001 is deleted',
    @Sql = N'DECLARE @lessons INT = (SELECT COUNT(*) FROM dbo.LESSON WHERE CourseID <> 9001), @options INT = (SELECT COUNT(*) FROM dbo.ANSWER_OPTION WHERE QuizID <> 9001);
EXEC dbo.usp_Course_Delete 9001, 6;
IF (SELECT COUNT(*) FROM dbo.LESSON) <> @lessons OR (SELECT COUNT(*) FROM dbo.ANSWER_OPTION) <> @options
    THROW 59999, N''The delete touched rows of another course.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Delete passes: an instructor creates a course and deletes it again',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Created by mistake'', NULL, NULL, NULL, N''English'', 5, 7, @id OUTPUT;
EXEC dbo.usp_Course_Delete @id, 7;
IF EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = @id) OR EXISTS (SELECT 1 FROM dbo.TEACHES WHERE CourseID = @id)
    THROW 59999, N''The new course was not deleted.'', 1;';

-- Review of section 2.1 by role B (B30 step 2, issue 13, 6 Dec 2026). Each case below covers an
-- input boundary, NULL value, status transition or trigger error path not tried above.

-- usp_Course_Insert: trim boundaries, NULL/blank language, nonexistent/Deactivated owner, exact max lengths.
EXEC test.ExpectError
    @Case = N'2.1 Insert review blocked: title with spaces around 4 characters fails 51002 after trim',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''   abcd   '', NULL, NULL, NULL, N''English'', 5, 6, @id OUTPUT;',
    @ErrorNumber = 51002, @MessageContains = N'(got 4)';
EXEC test.ExpectError
    @Case = N'2.1 Insert review blocked: language is NULL',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Valid title'', NULL, NULL, NULL, NULL, 5, 6, @id OUTPUT;',
    @ErrorNumber = 51005, @MessageContains = N'Course language is required.';
EXEC test.ExpectError
    @Case = N'2.1 Insert review blocked: language is only spaces',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Valid title'', NULL, NULL, NULL, N''     '', 5, 6, @id OUTPUT;',
    @ErrorNumber = 51005, @MessageContains = N'Course language is required.';
EXEC test.ExpectError
    @Case = N'2.1 Insert review blocked: nonexistent user 999 cannot own a course',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Valid title'', NULL, NULL, NULL, N''English'', 5, 999, @id OUTPUT;',
    @ErrorNumber = 51010, @MessageContains = N'User 999 is not an instructor.';
EXEC test.ExpectError
    @Case = N'2.1 Insert review blocked: Deactivated instructor 6 cannot create a course',
    @Sql = N'UPDATE dbo.USER_ACCOUNT SET Status = ''Deactivated'' WHERE UserID = 6;
DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''Valid title'', NULL, NULL, NULL, N''English'', 5, 6, @id OUTPUT;',
    @ErrorNumber = 51011, @MessageContains = N'Instructor 6 cannot create courses while the account is Deactivated.';
EXEC test.ExpectError
    @Case = N'2.1 Insert review blocked: duplicate title with spaces around it is caught by 51008 after trim',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''   existing title   '', NULL, NULL, NULL, N''English'', 5, 6, @id OUTPUT;',
    @ErrorNumber = 51008, @MessageContains = N'Instructor 6 already owns a course titled ''existing title''.';
EXEC test.ExpectOk
    @Case = N'2.1 Insert review passes: subtitle of 160 characters, language of 40 characters and canonical Level spelling',
    @Sql = N'DECLARE @s NVARCHAR(4000) = REPLICATE(N''s'', 160), @l NVARCHAR(4000) = REPLICATE(N''l'', 40), @id INT;
EXEC dbo.usp_Course_Insert N''Boundary test course'', @s, NULL, ''intermediate'', @l, 5, 6, @id OUTPUT;
IF NOT EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = @id AND LEN(Subtitle) = 160 AND LEN(Language) = 40 AND Level = ''Intermediate'' COLLATE Latin1_General_BIN2)
    THROW 59999, N''Boundary lengths or canonical Level spelling did not match.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Insert review passes: title with spaces around 5 characters is accepted and stored trimmed',
    @Sql = N'DECLARE @id INT;
EXEC dbo.usp_Course_Insert N''  Abcde  '', NULL, NULL, NULL, N''  English  '', 5, 6, @id OUTPUT;
IF NOT EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = @id AND Title = N''Abcde'' AND Language = N''English'')
    THROW 59999, N''Trimmed title or language was not stored as expected.'', 1;';

-- usp_Course_Update: trim/length/NULL checks, Needs Fixes transition, trigger R20 and R06 propagation, hidden co-teacher, Unpublished edit.
EXEC test.ExpectError
    @Case = N'2.1 Update review blocked: title has 4 characters after trim',
    @Sql = N'EXEC dbo.usp_Course_Update 9001, 6, N''  abcd  '', NULL, NULL, NULL, N''English'', 5, ''Draft'';',
    @ErrorNumber = 51002, @MessageContains = N'(got 4)';
EXEC test.ExpectError
    @Case = N'2.1 Update review blocked: language has 41 characters',
    @Sql = N'DECLARE @l NVARCHAR(4000) = REPLICATE(N''x'', 41);
EXEC dbo.usp_Course_Update 9001, 6, N''Valid title'', NULL, NULL, NULL, @l, 5, ''Draft'';',
    @ErrorNumber = 51005, @MessageContains = N'(got 41)';
EXEC test.ExpectError
    @Case = N'2.1 Update review blocked: category is NULL',
    @Sql = N'EXEC dbo.usp_Course_Update 9001, 6, N''Valid title'', NULL, NULL, NULL, N''English'', NULL, ''Draft'';',
    @ErrorNumber = 51006, @MessageContains = N'Course category is required. Choose a subcategory.';
EXEC test.ExpectError
    @Case = N'2.1 Update review blocked: Needs Fixes cannot move straight to Live',
    @Sql = N'EXEC dbo.usp_Course_Update 7, 8, N''Mobile Apps with Flutter'', NULL, NULL, NULL, N''English'', 6, ''Live'';',
    @ErrorNumber = 51023, @MessageContains = N'Course 7 cannot move from Needs Fixes to Live. Allowed: Needs Fixes, In Review.';
EXEC test.ExpectError
    @Case = N'2.1 Update review blocked: Unpublished course 5 with a newer Needs Fixes review cannot go Live (R20 propagates)',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-20 09:00:00'', ''Needs Fixes'', ''2026-10-21 09:00:00'', 5, 1);
EXEC dbo.usp_Course_Update 5, 7, N''Node.js REST APIs'', NULL, NULL, NULL, N''English'', 3, ''Live'';',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 5';
EXEC test.ExpectError
    @Case = N'2.1 Update review blocked: Unpublished course 5 that drops to 3 outcomes cannot go Live (R06 propagates)',
    @Sql = N'DELETE TOP (1) FROM dbo.COURSE_LEARNING_OUTCOME WHERE CourseID = 5;
EXEC dbo.usp_Course_Update 5, 7, N''Node.js REST APIs'', NULL, NULL, NULL, N''English'', 3, ''Live'';',
    @ErrorNumber = 50006, @MessageContains = N'R06: Course 5';
EXEC test.ExpectOk
    @Case = N'2.1 Update review passes: hidden co-teacher 9 (IsVisible = 0) edits content of Live course 2 while keeping status',
    @Sql = N'EXEC dbo.usp_Course_Update 2, 9, N''Python Data Analysis'', N''Updated by hidden co-teacher'', NULL, ''Intermediate'', N''English'', 4, ''Live'';
IF NOT EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = 2 AND Subtitle = N''Updated by hidden co-teacher'' AND Status = ''Live'')
    THROW 59999, N''Hidden co-teacher edit did not persist.'', 1;';
EXEC test.ExpectOk
    @Case = N'2.1 Update review passes: owner 7 edits Unpublished course 5 while keeping status and PublishedAt',
    @Sql = N'DECLARE @before DATETIME2(0) = (SELECT PublishedAt FROM dbo.COURSE WHERE CourseID = 5);
EXEC dbo.usp_Course_Update 5, 7, N''Node.js REST APIs'', N''Revised subtitle'', NULL, ''Intermediate'', N''English'', 3, ''Unpublished'';
IF NOT EXISTS (SELECT 1 FROM dbo.COURSE WHERE CourseID = 5 AND Subtitle = N''Revised subtitle'' AND Status = ''Unpublished'' AND PublishedAt = @before)
    THROW 59999, N''Unpublished edit did not keep status and PublishedAt.'', 1;';

-- usp_Course_Delete: nonexistent actor and error priority on Unpublished course with enrollments and reviews.
EXEC test.ExpectError
    @Case = N'2.1 Delete review blocked: nonexistent instructor 999 cannot delete course 8',
    @Sql = N'EXEC dbo.usp_Course_Delete 8, 999;',
    @ErrorNumber = 51034, @MessageContains = N'Only the owner of course 8 can delete it.';
EXEC test.ExpectError
    @Case = N'2.1 Delete review blocked: owner 7 deleting Unpublished course 5 gets enrollment error 51032 before 51033 and 51031',
    @Sql = N'EXEC dbo.usp_Course_Delete 5, 7;',
    @ErrorNumber = 51032, @MessageContains = N'Course 5 has 2 enrollments.';
GO
