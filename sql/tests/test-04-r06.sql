-- Serves: Assignment 2, section 2.2.1, tests of the R06 triggers and vw_CoursePublicationCheck (spec 8.2, 10).
-- Author: role A, task B19 (name filled in after B01).
-- Run: python3 tools/chay_btl2.py test test-04-r06.sql
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- R06: a course sent for review, and any course that is In Review or Live (decision D4), has at
-- least 5 lessons, 15 video minutes and 4 learning outcomes. Accounts come from
-- 09-data-1-accounts.sql; everything else is built here with keys from 9001 up (spec 10).
--   Course 9001 'Ready course'  Draft, owner 6. 5 lessons (videos of 5, 5, 5, 2 minutes and an
--                               article), 17 video minutes, 4 outcomes: meets R06.
--   Course 9002 'Short course'  Draft, owner 7. 3 lessons, 10 video minutes, 2 outcomes: does not.
--   Course 9003 'Live course'   Live, owner 8. Exactly 5 lessons (videos of 5, 5, 6 minutes and two
--                               articles), 16 video minutes, exactly 4 outcomes, so one step down
--                               breaks R06. It goes Live through the real life cycle (spec 7.1).

SET IDENTITY_INSERT dbo.CATEGORY ON;
INSERT INTO dbo.CATEGORY (CategoryID, Name, Description, ParentCategoryID) VALUES
    (9001, N'Test parent category', NULL, NULL),
    (9002, N'Test child category', NULL, 9001);
SET IDENTITY_INSERT dbo.CATEGORY OFF;

SET IDENTITY_INSERT dbo.COURSE ON;
INSERT INTO dbo.COURSE (CourseID, Title, Language, Status, CreatedAt, CategoryID) VALUES
    (9001, N'Ready course', N'English', 'Draft', '2026-10-01 08:00:00', 9002),
    (9002, N'Short course', N'English', 'Draft', '2026-10-01 09:00:00', 9002),
    (9003, N'Live course',  N'English', 'Draft', '2026-10-01 10:00:00', 9002);
SET IDENTITY_INSERT dbo.COURSE OFF;
GO

INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES
    (6, 9001, '2026-10-01 08:00:00', 1, 1),
    (7, 9002, '2026-10-01 09:00:00', 1, 1),
    (8, 9003, '2026-10-01 10:00:00', 1, 1);

INSERT INTO dbo.COURSE_LEARNING_OUTCOME (CourseID, LearningOutcome) VALUES
    (9001, N'Ready outcome 1'), (9001, N'Ready outcome 2'), (9001, N'Ready outcome 3'), (9001, N'Ready outcome 4'),
    (9002, N'Short outcome 1'), (9002, N'Short outcome 2'),
    (9003, N'Live outcome 1'), (9003, N'Live outcome 2'), (9003, N'Live outcome 3'), (9003, N'Live outcome 4');

INSERT INTO dbo.MODULE (CourseID, ModuleNo, Title, DisplayOrder) VALUES
    (9001, 1, N'Ready module', 1),
    (9002, 1, N'Short module', 1),
    (9003, 1, N'Live module one', 1),
    (9003, 2, N'Live module two', 2);

SET IDENTITY_INSERT dbo.LESSON ON;
INSERT INTO dbo.LESSON (LessonID, Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES
    (9001, N'Ready video 1',   'Video',   'https://example.com/test/9001', 5, 1, 1, 9001, 1),
    (9002, N'Ready video 2',   'Video',   'https://example.com/test/9002', 5, 2, 0, 9001, 1),
    (9003, N'Ready video 3',   'Video',   'https://example.com/test/9003', 5, 3, 0, 9001, 1),
    (9004, N'Ready article',   'Article', 'https://example.com/test/9004', 3, 4, 0, 9001, 1),
    (9005, N'Ready video 4',   'Video',   'https://example.com/test/9005', 2, 5, 0, 9001, 1),
    (9006, N'Short video 1',   'Video',   'https://example.com/test/9006', 5, 1, 1, 9002, 1),
    (9007, N'Short video 2',   'Video',   'https://example.com/test/9007', 5, 2, 0, 9002, 1),
    (9008, N'Short article',   'Article', 'https://example.com/test/9008', 3, 3, 0, 9002, 1),
    (9009, N'Live video 1',    'Video',   'https://example.com/test/9009', 5, 1, 1, 9003, 1),
    (9010, N'Live video 2',    'Video',   'https://example.com/test/9010', 5, 2, 0, 9003, 1),
    (9011, N'Live video 3',    'Video',   'https://example.com/test/9011', 6, 3, 0, 9003, 1),
    (9012, N'Live article 1',  'Article', 'https://example.com/test/9012', 4, 1, 0, 9003, 2),
    (9013, N'Live article 2',  'Article', 'https://example.com/test/9013', 4, 2, 0, 9003, 2);
SET IDENTITY_INSERT dbo.LESSON OFF;
GO

-- Course 9003 goes Live: submitted (review 9001), In Review, approved by administrator 1, Live.
SET IDENTITY_INSERT dbo.PUBLICATION_REVIEW ON;
INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, CourseID) VALUES (9001, '2026-10-02 09:00:00', 9003);
SET IDENTITY_INSERT dbo.PUBLICATION_REVIEW OFF;
UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 9003;
UPDATE dbo.PUBLICATION_REVIEW SET Decision = 'Approved', ReviewedAt = '2026-10-03 09:00:00', ReviewerID = 1 WHERE PublicationReviewID = 9001;
UPDATE dbo.COURSE SET Status = 'Live', PublishedAt = '2026-10-03 10:00:00' WHERE CourseID = 9003;
GO

-- Step 1 of B19: the view on the fixture.
SELECT CourseID, LessonCount, VideoMinutes, OutcomeCount, MeetsRequirements
FROM dbo.vw_CoursePublicationCheck WHERE CourseID BETWEEN 9001 AND 9003 ORDER BY CourseID;
EXEC test.ExpectOk
    @Case = N'View: 9001 meets R06 with 5, 17, 4; 9002 does not with 3, 10, 2; 9003 meets with 5, 16, 4',
    @Sql = N'IF NOT EXISTS (SELECT 1 FROM dbo.vw_CoursePublicationCheck WHERE CourseID = 9001 AND LessonCount = 5 AND VideoMinutes = 17 AND OutcomeCount = 4 AND MeetsRequirements = 1)
   OR NOT EXISTS (SELECT 1 FROM dbo.vw_CoursePublicationCheck WHERE CourseID = 9002 AND LessonCount = 3 AND VideoMinutes = 10 AND OutcomeCount = 2 AND MeetsRequirements = 0)
   OR NOT EXISTS (SELECT 1 FROM dbo.vw_CoursePublicationCheck WHERE CourseID = 9003 AND LessonCount = 5 AND VideoMinutes = 16 AND OutcomeCount = 4 AND MeetsRequirements = 1)
    THROW 59999, N''The view returned other numbers.'', 1;';
GO

-- Row 1 of the table in spec 8.2: COURSE, UPDATE of Status to In Review or Live, INSERT with that Status.
EXEC test.ExpectError
    @Case = N'R06 blocked: course 9002 is sent to In Review with 3 lessons, 10 video minutes, 2 outcomes',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9002;',
    @ErrorNumber = 50006,
    @MessageContains = N'R06: Course 9002 ''Short course'' does not meet the publication requirements: 3 lessons (minimum 5), 10 video minutes (minimum 15), 2 learning outcomes (minimum 4).';
EXEC test.ExpectError
    @Case = N'R06 blocked: a new course is inserted directly as In Review with no content (R03 trigger on COURSE disabled in this case only)',
    @Sql = N'DISABLE TRIGGER dbo.trg_COURSE_R03_OwnerBeforeSubmit ON dbo.COURSE;
INSERT INTO dbo.COURSE (Title, Language, Status, CreatedAt, CategoryID) VALUES (N''Empty course'', N''English'', ''In Review'', ''2026-10-05 08:00:00'', 9002);',
    @ErrorNumber = 50006, @MessageContains = N'0 lessons (minimum 5), 0 video minutes (minimum 15), 0 learning outcomes (minimum 4)';
EXEC test.ExpectError
    @Case = N'R06 blocked: one UPDATE sends courses 9001 and 9002 to In Review, only 9002 is short',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID IN (9001, 9002);',
    @ErrorNumber = 50006, @MessageContains = N'Course 9002';
EXEC test.ExpectError
    @Case = N'R06 blocked: course 9003 is unpublished, loses a video, then goes Live again (like course 5 of 7.3)',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Unpublished'' WHERE CourseID = 9003;
DELETE FROM dbo.LESSON WHERE LessonID = 9009;
UPDATE dbo.COURSE SET Status = ''Live'' WHERE CourseID = 9003;',
    @ErrorNumber = 50006, @MessageContains = N'Course 9003 ''Live course'' does not meet the publication requirements: 4 lessons';
EXEC test.ExpectOk
    @Case = N'R06 passes: course 9003 is unpublished, then loses a video (not checked outside In Review and Live)',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Unpublished'' WHERE CourseID = 9003;
DELETE FROM dbo.LESSON WHERE LessonID = 9009;';
EXEC test.ExpectOk
    @Case = N'R06 passes: course 9001 is sent to In Review',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9001;';
EXEC test.ExpectOk
    @Case = N'R06 passes: another column of the Live course 9003 changes',
    @Sql = N'UPDATE dbo.COURSE SET Subtitle = N''Now with captions'' WHERE CourseID = 9003;';
GO

-- Row 2: PUBLICATION_REVIEW, INSERT (a submission).
EXEC test.ExpectError
    @Case = N'R06 blocked: course 9002 is submitted for review',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES (''2026-10-05 09:00:00'', 9002);',
    @ErrorNumber = 50006, @MessageContains = N'Course 9002 ''Short course''';
EXEC test.ExpectError
    @Case = N'R06 blocked: one INSERT submits courses 9001 and 9002, only 9002 is short',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES (''2026-10-05 09:00:00'', 9001), (''2026-10-05 09:00:00'', 9002);',
    @ErrorNumber = 50006, @MessageContains = N'Course 9002';
EXEC test.ExpectError
    @Case = N'R06 blocked: a submission of course 9001 is moved to course 9002',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES (''2026-10-05 09:00:00'', 9001);
UPDATE dbo.PUBLICATION_REVIEW SET CourseID = 9002 WHERE PublicationReviewID = SCOPE_IDENTITY();',
    @ErrorNumber = 50006, @MessageContains = N'Course 9002';
EXEC test.ExpectOk
    @Case = N'R06 passes: course 9001 is submitted for review',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES (''2026-10-05 09:00:00'', 9001);';
GO

-- Row 3: LESSON, DELETE.
EXEC test.ExpectError
    @Case = N'R06 blocked: a 5 minute video of the Live course 9003 is deleted',
    @Sql = N'DELETE FROM dbo.LESSON WHERE LessonID = 9009;',
    @ErrorNumber = 50006,
    @MessageContains = N'R06: Course 9003 ''Live course'' does not meet the publication requirements: 4 lessons (minimum 5), 11 video minutes (minimum 15), 4 learning outcomes (minimum 4).';
EXEC test.ExpectError
    @Case = N'R06 blocked: course 9001 goes In Review, then one of its lessons is deleted (decision D4)',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9001;
DELETE FROM dbo.LESSON WHERE LessonID = 9004;',
    @ErrorNumber = 50006, @MessageContains = N'Course 9001';
EXEC test.ExpectError
    @Case = N'R06 blocked: one DELETE removes a lesson of Draft course 9002 and one of Live course 9003',
    @Sql = N'DELETE FROM dbo.LESSON WHERE LessonID IN (9008, 9013);',
    @ErrorNumber = 50006, @MessageContains = N'Course 9003';
EXEC test.ExpectOk
    @Case = N'R06 passes: a lesson of Draft course 9002 is deleted',
    @Sql = N'DELETE FROM dbo.LESSON WHERE LessonID = 9008;';
EXEC test.ExpectOk
    @Case = N'R06 passes: a lesson is inserted into the Live course 9003 (INSERT only adds)',
    @Sql = N'INSERT INTO dbo.LESSON (Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES (N''Live article 3'', ''Article'', ''https://example.com/test/x'', 2, 3, 0, 9003, 2);';
EXEC test.ExpectOk
    @Case = N'R06 passes: the Live course 9003 gets a new article, then loses an old one',
    @Sql = N'INSERT INTO dbo.LESSON (Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES (N''Live article 3'', ''Article'', ''https://example.com/test/x'', 2, 3, 0, 9003, 2);
DELETE FROM dbo.LESSON WHERE LessonID = 9012;';
GO

-- Row 4: LESSON, UPDATE of DurationMinutes, ContentType, CourseID, ModuleNo.
-- No case moves a lesson to another course: trg_LESSON_KeepCourse (B17) blocks that with 50099,
-- and which of the two triggers speaks first is not fixed. The R06 trigger still checks it.
EXEC test.ExpectError
    @Case = N'R06 blocked: the 6 minute video of course 9003 is cut to 4 minutes (14 video minutes left)',
    @Sql = N'UPDATE dbo.LESSON SET DurationMinutes = 4 WHERE LessonID = 9011;',
    @ErrorNumber = 50006, @MessageContains = N'5 lessons (minimum 5), 14 video minutes (minimum 15)';
EXEC test.ExpectError
    @Case = N'R06 blocked: a 5 minute video of course 9003 becomes an article (11 video minutes left)',
    @Sql = N'UPDATE dbo.LESSON SET ContentType = ''Article'' WHERE LessonID = 9009;',
    @ErrorNumber = 50006, @MessageContains = N'5 lessons (minimum 5), 11 video minutes (minimum 15)';
EXEC test.ExpectError
    @Case = N'R06 blocked: one UPDATE turns a video of course 9001 and one of course 9003 into articles',
    @Sql = N'UPDATE dbo.LESSON SET ContentType = ''Article'' WHERE LessonID IN (9005, 9010);',
    @ErrorNumber = 50006, @MessageContains = N'Course 9003';
EXEC test.ExpectOk
    @Case = N'R06 passes: the 6 minute video of course 9003 is cut to 5 minutes, exactly 15 video minutes',
    @Sql = N'UPDATE dbo.LESSON SET DurationMinutes = 5 WHERE LessonID = 9011;';
EXEC test.ExpectOk
    @Case = N'R06 passes: an article of course 9003 gets longer',
    @Sql = N'UPDATE dbo.LESSON SET DurationMinutes = 10 WHERE LessonID = 9012;';
EXEC test.ExpectOk
    @Case = N'R06 passes: an article of course 9003 moves to the other module of the same course',
    @Sql = N'UPDATE dbo.LESSON SET ModuleNo = 1, DisplayOrder = 4 WHERE LessonID = 9012;';
GO

-- Row 5: COURSE_LEARNING_OUTCOME, DELETE and UPDATE.
EXEC test.ExpectError
    @Case = N'R06 blocked: an outcome of the Live course 9003 is deleted (3 left)',
    @Sql = N'DELETE FROM dbo.COURSE_LEARNING_OUTCOME WHERE CourseID = 9003 AND LearningOutcome = N''Live outcome 1'';',
    @ErrorNumber = 50006, @MessageContains = N'16 video minutes (minimum 15), 3 learning outcomes (minimum 4)';
EXEC test.ExpectError
    @Case = N'R06 blocked: an outcome of the Live course 9003 is moved to course 9001',
    @Sql = N'UPDATE dbo.COURSE_LEARNING_OUTCOME SET CourseID = 9001 WHERE CourseID = 9003 AND LearningOutcome = N''Live outcome 1'';',
    @ErrorNumber = 50006, @MessageContains = N'Course 9003';
EXEC test.ExpectError
    @Case = N'R06 blocked: one DELETE removes the outcomes of Draft course 9002 and one of Live course 9003',
    @Sql = N'DELETE FROM dbo.COURSE_LEARNING_OUTCOME WHERE CourseID = 9002 OR (CourseID = 9003 AND LearningOutcome = N''Live outcome 4'');',
    @ErrorNumber = 50006, @MessageContains = N'Course 9003';
EXEC test.ExpectOk
    @Case = N'R06 passes: an outcome of Draft course 9002 is deleted',
    @Sql = N'DELETE FROM dbo.COURSE_LEARNING_OUTCOME WHERE CourseID = 9002 AND LearningOutcome = N''Short outcome 1'';';
EXEC test.ExpectOk
    @Case = N'R06 passes: an outcome of the Live course 9003 is reworded',
    @Sql = N'UPDATE dbo.COURSE_LEARNING_OUTCOME SET LearningOutcome = N''Live outcome 1, reworded'' WHERE CourseID = 9003 AND LearningOutcome = N''Live outcome 1'';';
EXEC test.ExpectOk
    @Case = N'R06 passes: the Live course 9003 gets a fifth outcome, then loses one',
    @Sql = N'INSERT INTO dbo.COURSE_LEARNING_OUTCOME (CourseID, LearningOutcome) VALUES (9003, N''Live outcome 5'');
DELETE FROM dbo.COURSE_LEARNING_OUTCOME WHERE CourseID = 9003 AND LearningOutcome = N''Live outcome 1'';';

-- Review of R06 (section 2.2.1) by role B (B30 step 1, issue 11, 6 Dec 2026). Each case below
-- checks a boundary or path not covered above: failing each of the three thresholds alone, the
-- exact 5/15/4 boundary, In Review updates on lessons and outcomes, deleting all lessons or all
-- outcomes (0 counts via COALESCE), article duration 0, cross-course lesson move, and MODULE FK.

-- Single-criterion threshold checks and exact 5/15/4 minimum.
EXEC test.ExpectError
    @Case = N'R06 review blocked: course 9001 with 5 lessons and 17 video minutes but only 3 outcomes goes In Review',
    @Sql = N'DELETE FROM dbo.COURSE_LEARNING_OUTCOME WHERE CourseID = 9001 AND LearningOutcome = N''Ready outcome 4'';
UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9001;',
    @ErrorNumber = 50006, @MessageContains = N'5 lessons (minimum 5), 17 video minutes (minimum 15), 3 learning outcomes (minimum 4)';
EXEC test.ExpectError
    @Case = N'R06 review blocked: course 9001 with 5 lessons and 4 outcomes but only 14 video minutes goes In Review',
    @Sql = N'UPDATE dbo.LESSON SET DurationMinutes = 2 WHERE LessonID = 9001;
UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9001;',
    @ErrorNumber = 50006, @MessageContains = N'5 lessons (minimum 5), 14 video minutes (minimum 15), 4 learning outcomes (minimum 4)';
EXEC test.ExpectError
    @Case = N'R06 review blocked: course 9001 with 4 lessons, 17 video minutes and 4 outcomes is submitted in PUBLICATION_REVIEW',
    @Sql = N'DELETE FROM dbo.LESSON WHERE LessonID = 9004;
INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES (''2026-10-05 09:00:00'', 9001);',
    @ErrorNumber = 50006, @MessageContains = N'4 lessons (minimum 5), 17 video minutes (minimum 15), 4 learning outcomes (minimum 4)';
EXEC test.ExpectOk
    @Case = N'R06 review passes: course 9001 at exact minimum 5 lessons, 15 video minutes and 4 outcomes is submitted and goes In Review',
    @Sql = N'UPDATE dbo.LESSON SET DurationMinutes = 3 WHERE LessonID = 9001;
INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES (''2026-10-05 09:00:00'', 9001);
UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9001;';

-- In Review course protection (decision D4) on LESSON UPDATE and COURSE_LEARNING_OUTCOME DELETE/UPDATE.
EXEC test.ExpectError
    @Case = N'R06 review blocked: video of In Review course 9001 turns into an article (12 video minutes left)',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9001;
UPDATE dbo.LESSON SET ContentType = ''Article'' WHERE LessonID = 9001;',
    @ErrorNumber = 50006, @MessageContains = N'5 lessons (minimum 5), 12 video minutes (minimum 15)';
EXEC test.ExpectError
    @Case = N'R06 review blocked: video of In Review course 9001 is shortened to 1 minute (13 video minutes left)',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9001;
UPDATE dbo.LESSON SET DurationMinutes = 1 WHERE LessonID = 9001;',
    @ErrorNumber = 50006, @MessageContains = N'5 lessons (minimum 5), 13 video minutes (minimum 15)';
EXEC test.ExpectError
    @Case = N'R06 review blocked: an outcome of In Review course 9001 is deleted (3 left)',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9001;
DELETE FROM dbo.COURSE_LEARNING_OUTCOME WHERE CourseID = 9001 AND LearningOutcome = N''Ready outcome 1'';',
    @ErrorNumber = 50006, @MessageContains = N'3 learning outcomes (minimum 4)';
EXEC test.ExpectError
    @Case = N'R06 review blocked: an outcome of In Review course 9001 is moved to course 9002',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9001;
UPDATE dbo.COURSE_LEARNING_OUTCOME SET CourseID = 9002 WHERE CourseID = 9001 AND LearningOutcome = N''Ready outcome 1'';',
    @ErrorNumber = 50006, @MessageContains = N'Course 9001';

-- Zero-row boundary (COALESCE in vw_CoursePublicationCheck) and Article duration or type changes.
EXEC test.ExpectError
    @Case = N'R06 review blocked: deleting all lessons of Live course 9003 leaves 0 lessons and 0 video minutes',
    @Sql = N'DELETE FROM dbo.LESSON WHERE CourseID = 9003;',
    @ErrorNumber = 50006, @MessageContains = N'0 lessons (minimum 5), 0 video minutes (minimum 15)';
EXEC test.ExpectError
    @Case = N'R06 review blocked: deleting all outcomes of Live course 9003 leaves 0 outcomes',
    @Sql = N'DELETE FROM dbo.COURSE_LEARNING_OUTCOME WHERE CourseID = 9003;',
    @ErrorNumber = 50006, @MessageContains = N'0 learning outcomes (minimum 4)';
EXEC test.ExpectOk
    @Case = N'R06 review passes: article duration of Live course 9003 drops to 0 minutes while video minutes stay 16',
    @Sql = N'UPDATE dbo.LESSON SET DurationMinutes = 0 WHERE LessonID = 9012;';
EXEC test.ExpectOk
    @Case = N'R06 review passes: article of Live course 9003 turns into a video (video minutes rise to 20)',
    @Sql = N'UPDATE dbo.LESSON SET ContentType = ''Video'' WHERE LessonID = 9012;';

-- LESSON cross-course move (isolated from trg_LESSON_KeepCourse) and MODULE parent protection.
EXEC test.ExpectError
    @Case = N'R06 review blocked: lesson 9009 of Live course 9003 moves to course 9002 (keep course trigger disabled in this case only)',
    @Sql = N'DISABLE TRIGGER dbo.trg_LESSON_KeepCourse ON dbo.LESSON;
UPDATE dbo.LESSON SET CourseID = 9002, ModuleNo = 1, DisplayOrder = 9 WHERE LessonID = 9009;',
    @ErrorNumber = 50006, @MessageContains = N'Course 9003';
EXEC test.ExpectError
    @Case = N'R06 review blocked: deleting non-empty module 2 of Live course 9003 is stopped by FK_LESSON_MODULE',
    @Sql = N'DELETE FROM dbo.MODULE WHERE CourseID = 9003 AND ModuleNo = 2;',
    @ErrorNumber = 547, @MessageContains = N'FK_LESSON_MODULE';
EXEC test.ExpectOk
    @Case = N'R06 review passes: deleting an empty module of Live course 9003 leaves lessons unchanged',
    @Sql = N'INSERT INTO dbo.MODULE (CourseID, ModuleNo, Title, DisplayOrder) VALUES (9003, 3, N''Empty module'', 3);
DELETE FROM dbo.MODULE WHERE CourseID = 9003 AND ModuleNo = 3;';

-- Needs Fixes status and multi-row PUBLICATION_REVIEW UPDATE.
EXEC test.ExpectOk
    @Case = N'R06 review passes: Needs Fixes course 9001 may drop below threshold while being reworked',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9001;
UPDATE dbo.COURSE SET Status = ''Needs Fixes'' WHERE CourseID = 9001;
DELETE FROM dbo.LESSON WHERE LessonID = 9004;';
EXEC test.ExpectError
    @Case = N'R06 review blocked: one UPDATE moves two submissions to courses 9001 and 9002, only 9002 fails R06',
    @Sql = N'SET IDENTITY_INSERT dbo.PUBLICATION_REVIEW ON;
INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, CourseID) VALUES (9010, ''2026-10-05 09:00:00'', 9001), (9011, ''2026-10-05 09:05:00'', 9001);
SET IDENTITY_INSERT dbo.PUBLICATION_REVIEW OFF;
UPDATE dbo.PUBLICATION_REVIEW SET CourseID = CASE PublicationReviewID WHEN 9011 THEN 9002 ELSE 9001 END WHERE PublicationReviewID IN (9010, 9011);',
    @ErrorNumber = 50006, @MessageContains = N'Course 9002';
GO
