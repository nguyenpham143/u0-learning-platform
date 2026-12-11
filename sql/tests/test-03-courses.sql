-- Serves: Assignment 2, section 1.1, tests of the Courses cluster triggers R03, R04, R05 and R20 (spec 6, 10).
-- Author: role B, task B15 (written ahead by role A on 28 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py test test-03-courses.sql
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Accounts come from 09-data-1-accounts.sql (instructors 5 to 9; administrator 1 teaches nothing)
-- and topics 1 to 10 from 09-data-2-courses.sql. Everything else is built here with keys from
-- 9001 up (spec 10). Courses 9002 to 9004 each meet R06 (five video lessons of 5 minutes and four
-- outcomes), so the R06 triggers of section 2.2.1 never interfere with the cases below.
--   Course 9001  Draft, owner 6, co-teacher 8. Topics 1 (primary) and 2. No content.
--   Course 9002  Draft, owner 7. Topic 3 (primary). Meets R06. No publication review yet.
--   Course 9003  Draft, no TEACHES row and no topic yet. Meets R06.
--   Course 9004  Live, owner 9. Topics 1 (primary) and 2. Meets R06. It went Live through the real
--                life cycle (spec 7.1): review 9001 was approved by administrator 1.
-- Several AFTER triggers sit on COURSE (R03, R06, R20) and on TAGGED_WITH (R04, R05), and SQL
-- Server does not promise their order, so every blocked case breaks exactly one rule. A course
-- inserted directly as Live has no content yet, so it always breaks R06 too; that one R20 case
-- disables the R06 trigger inside its own transaction, which the harness rolls back, and the next
-- case shows the R06 trigger is back.

SET IDENTITY_INSERT dbo.CATEGORY ON;
INSERT INTO dbo.CATEGORY (CategoryID, Name, Description, ParentCategoryID) VALUES
    (9001, N'Test parent category', NULL, NULL),
    (9002, N'Test child category', NULL, 9001);
SET IDENTITY_INSERT dbo.CATEGORY OFF;

SET IDENTITY_INSERT dbo.COURSE ON;
INSERT INTO dbo.COURSE (CourseID, Title, Language, Status, CreatedAt, CategoryID) VALUES
    (9001, N'Test course one',   N'English', 'Draft', '2026-10-01 08:00:00', 9002),
    (9002, N'Test course two',   N'English', 'Draft', '2026-10-01 09:00:00', 9002),
    (9003, N'Test course three', N'English', 'Draft', '2026-10-01 10:00:00', 9002),
    (9004, N'Test course four',  N'English', 'Draft', '2026-10-01 11:00:00', 9002);
SET IDENTITY_INSERT dbo.COURSE OFF;
GO

INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES
    (6, 9001, '2026-10-01 08:00:00', 1, 1),
    (8, 9001, '2026-10-01 08:30:00', 0, 1),
    (7, 9002, '2026-10-01 09:00:00', 1, 1),
    (9, 9004, '2026-10-01 11:00:00', 1, 1);

INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (1, 9001, 1), (2, 9001, 0);
INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (3, 9002, 1);
INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (1, 9004, 1), (2, 9004, 0);

INSERT INTO dbo.COURSE_LEARNING_OUTCOME (CourseID, LearningOutcome) VALUES
    (9002, N'Outcome 1'), (9002, N'Outcome 2'), (9002, N'Outcome 3'), (9002, N'Outcome 4'),
    (9003, N'Outcome 1'), (9003, N'Outcome 2'), (9003, N'Outcome 3'), (9003, N'Outcome 4'),
    (9004, N'Outcome 1'), (9004, N'Outcome 2'), (9004, N'Outcome 3'), (9004, N'Outcome 4');

INSERT INTO dbo.MODULE (CourseID, ModuleNo, Title, DisplayOrder) VALUES
    (9002, 1, N'Test module', 1),
    (9003, 1, N'Test module', 1),
    (9004, 1, N'Test module', 1);

SET IDENTITY_INSERT dbo.LESSON ON;
INSERT INTO dbo.LESSON (LessonID, Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES
    (9001, N'Lesson 1', 'Video', 'https://example.com/test/9001', 5, 1, 1, 9002, 1),
    (9002, N'Lesson 2', 'Video', 'https://example.com/test/9002', 5, 2, 0, 9002, 1),
    (9003, N'Lesson 3', 'Video', 'https://example.com/test/9003', 5, 3, 0, 9002, 1),
    (9004, N'Lesson 4', 'Video', 'https://example.com/test/9004', 5, 4, 0, 9002, 1),
    (9005, N'Lesson 5', 'Video', 'https://example.com/test/9005', 5, 5, 0, 9002, 1),
    (9006, N'Lesson 1', 'Video', 'https://example.com/test/9006', 5, 1, 1, 9003, 1),
    (9007, N'Lesson 2', 'Video', 'https://example.com/test/9007', 5, 2, 0, 9003, 1),
    (9008, N'Lesson 3', 'Video', 'https://example.com/test/9008', 5, 3, 0, 9003, 1),
    (9009, N'Lesson 4', 'Video', 'https://example.com/test/9009', 5, 4, 0, 9003, 1),
    (9010, N'Lesson 5', 'Video', 'https://example.com/test/9010', 5, 5, 0, 9003, 1),
    (9011, N'Lesson 1', 'Video', 'https://example.com/test/9011', 5, 1, 1, 9004, 1),
    (9012, N'Lesson 2', 'Video', 'https://example.com/test/9012', 5, 2, 0, 9004, 1),
    (9013, N'Lesson 3', 'Video', 'https://example.com/test/9013', 5, 3, 0, 9004, 1),
    (9014, N'Lesson 4', 'Video', 'https://example.com/test/9014', 5, 4, 0, 9004, 1),
    (9015, N'Lesson 5', 'Video', 'https://example.com/test/9015', 5, 5, 0, 9004, 1);
SET IDENTITY_INSERT dbo.LESSON OFF;
GO

-- Course 9004 goes Live through the real life cycle: sent for review, approved, then published.
UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 9004;
SET IDENTITY_INSERT dbo.PUBLICATION_REVIEW ON;
INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, Decision, Feedback, ReviewedAt, CourseID, ReviewerID) VALUES
    (9001, '2026-10-02 09:00:00', NULL, NULL, NULL, 9004, NULL);
SET IDENTITY_INSERT dbo.PUBLICATION_REVIEW OFF;
UPDATE dbo.PUBLICATION_REVIEW SET Decision = 'Approved', Feedback = N'Ready.', ReviewedAt = '2026-10-03 09:00:00', ReviewerID = 1
WHERE PublicationReviewID = 9001;
UPDATE dbo.COURSE SET Status = 'Live', PublishedAt = '2026-10-03 10:00:00' WHERE CourseID = 9004;
GO

-- R03 on TEACHES (trg_TEACHES_R03_OwnerRequired): an existing course must keep its owner.
EXEC test.ExpectError
    @Case = N'R03 blocked: the owner row of course 9001 is deleted, co-teacher 8 stays',
    @Sql = N'DELETE FROM dbo.TEACHES WHERE InstructorID = 6 AND CourseID = 9001;',
    @ErrorNumber = 50003, @MessageContains = N'R03: Course 9001';
EXEC test.ExpectError
    @Case = N'R03 blocked: owner 6 of course 9001 is turned into a co-teacher',
    @Sql = N'UPDATE dbo.TEACHES SET IsOwner = 0 WHERE InstructorID = 6 AND CourseID = 9001;',
    @ErrorNumber = 50003, @MessageContains = N'R03: Course 9001';
EXEC test.ExpectError
    @Case = N'R03 blocked: the owner row of course 9001 is moved to course 9003, which has no owner',
    @Sql = N'UPDATE dbo.TEACHES SET CourseID = 9003 WHERE InstructorID = 6 AND CourseID = 9001;',
    @ErrorNumber = 50003, @MessageContains = N'R03: Course 9001';
EXEC test.ExpectError
    @Case = N'R03 blocked: one DELETE removes co-teacher 8 of course 9001 and owner 7 of course 9002, only 9002 loses its owner',
    @Sql = N'DELETE FROM dbo.TEACHES WHERE (InstructorID = 8 AND CourseID = 9001) OR (InstructorID = 7 AND CourseID = 9002);',
    @ErrorNumber = 50003, @MessageContains = N'R03: Course 9002';
EXEC test.ExpectError
    @Case = N'R03 blocked: changing the owner in two statements fails at the first one (old owner cleared)',
    @Sql = N'UPDATE dbo.TEACHES SET IsOwner = 0 WHERE InstructorID = 6 AND CourseID = 9001;
UPDATE dbo.TEACHES SET IsOwner = 1 WHERE InstructorID = 8 AND CourseID = 9001;',
    @ErrorNumber = 50003, @MessageContains = N'R03: Course 9001';
EXEC test.ExpectOk
    @Case = N'R03 passes: co-teacher 8 leaves course 9001',
    @Sql = N'DELETE FROM dbo.TEACHES WHERE InstructorID = 8 AND CourseID = 9001;';
EXEC test.ExpectOk
    @Case = N'R03 passes: the owner of course 9001 changes from 6 to 8 in a single UPDATE (spec 6)',
    @Sql = N'UPDATE dbo.TEACHES SET IsOwner = CASE WHEN InstructorID = 8 THEN 1 ELSE 0 END WHERE CourseID = 9001 AND InstructorID IN (6, 8);';
EXEC test.ExpectOk
    @Case = N'R03 passes: Draft course 9001 is deleted, the cascade removes its TEACHES and TAGGED_WITH rows (D9)',
    @Sql = N'DELETE FROM dbo.COURSE WHERE CourseID = 9001;';
GO

-- R03 on COURSE (trg_COURSE_R03_OwnerBeforeSubmit): a course leaves Draft only with an owner.
EXEC test.ExpectError
    @Case = N'R03 blocked: course 9003, which has no owner, is sent to In Review',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9003;',
    @ErrorNumber = 50003, @MessageContains = N'R03: Course 9003';
EXEC test.ExpectError
    @Case = N'R03 blocked: course 9003, which has no owner, is set to Needs Fixes',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Needs Fixes'' WHERE CourseID = 9003;',
    @ErrorNumber = 50003, @MessageContains = N'R03: Course 9003';
EXEC test.ExpectError
    @Case = N'R03 blocked: one UPDATE sends courses 9002 and 9003 to In Review, only 9003 has no owner',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID IN (9002, 9003);',
    @ErrorNumber = 50003, @MessageContains = N'R03: Course 9003';
EXEC test.ExpectOk
    @Case = N'R03 passes: course 9002, owned by 7, is sent to In Review',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9002;';
EXEC test.ExpectOk
    @Case = N'R03 passes: course 9003 gets owner 6, then is sent to In Review',
    @Sql = N'INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (6, 9003, ''2026-10-05 08:00:00'', 1, 1);
UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9003;';
EXEC test.ExpectOk
    @Case = N'R03 passes: the title of course 9003 changes while it stays Draft without an owner',
    @Sql = N'UPDATE dbo.COURSE SET Title = N''Renamed test course'' WHERE CourseID = 9003;';
GO

-- R04 (trg_TAGGED_WITH_R04_PrimaryRequired): a course with topics has exactly one primary topic.
-- UX_TAGGED_WITH_R04_OnePrimary already stops a second primary topic; the trigger adds "at least one".
EXEC test.ExpectError
    @Case = N'R04 blocked: course 9003 gets its first topic, not primary',
    @Sql = N'INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (4, 9003, 0);',
    @ErrorNumber = 50004, @MessageContains = N'R04: Course 9003';
EXEC test.ExpectError
    @Case = N'R04 blocked: topic 1 of course 9001 stops being primary, topic 2 is left without a primary',
    @Sql = N'UPDATE dbo.TAGGED_WITH SET IsPrimary = 0 WHERE TopicID = 1 AND CourseID = 9001;',
    @ErrorNumber = 50004, @MessageContains = N'R04: Course 9001';
EXEC test.ExpectError
    @Case = N'R04 blocked: the primary topic 1 of course 9001 is deleted, topic 2 stays',
    @Sql = N'DELETE FROM dbo.TAGGED_WITH WHERE TopicID = 1 AND CourseID = 9001;',
    @ErrorNumber = 50004, @MessageContains = N'R04: Course 9001';
EXEC test.ExpectError
    @Case = N'R04 blocked: the primary topic row of course 9001 is moved to course 9003, course 9001 keeps only topic 2',
    @Sql = N'UPDATE dbo.TAGGED_WITH SET CourseID = 9003 WHERE TopicID = 1 AND CourseID = 9001;',
    @ErrorNumber = 50004, @MessageContains = N'R04: Course 9001';
EXEC test.ExpectError
    @Case = N'R04 blocked: one INSERT adds topic 4 to course 9002 (has a primary) and to course 9003 (has none), only 9003 breaks the rule',
    @Sql = N'INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (4, 9002, 0), (4, 9003, 0);',
    @ErrorNumber = 50004, @MessageContains = N'R04: Course 9003';
EXEC test.ExpectOk
    @Case = N'R04 passes: course 9003 gets topics 4 (primary) and 5 in one INSERT (spec 7.1)',
    @Sql = N'INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (4, 9003, 1), (5, 9003, 0);';
EXEC test.ExpectOk
    @Case = N'R04 passes: the primary topic of course 9001 moves from topic 1 to topic 2 in a single UPDATE',
    @Sql = N'UPDATE dbo.TAGGED_WITH SET IsPrimary = CASE WHEN TopicID = 2 THEN 1 ELSE 0 END WHERE CourseID = 9001;';
EXEC test.ExpectOk
    @Case = N'R04 passes: topic 2, not primary, is removed from course 9001',
    @Sql = N'DELETE FROM dbo.TAGGED_WITH WHERE TopicID = 2 AND CourseID = 9001;';
EXEC test.ExpectOk
    @Case = N'R04 passes: every topic of course 9001 is removed (a course may have no topic)',
    @Sql = N'DELETE FROM dbo.TAGGED_WITH WHERE CourseID = 9001;';
GO

-- R05 (trg_TAGGED_WITH_R05_LockedAfterLive): topics are frozen once the course has been Live.
-- Course 9004 keeps a primary topic in every case, so R04 never fires here.
EXEC test.ExpectError
    @Case = N'R05 blocked: the Live course 9004 gets a new topic 3',
    @Sql = N'INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (3, 9004, 0);',
    @ErrorNumber = 50005, @MessageContains = N'R05: Course 9004';
EXEC test.ExpectError
    @Case = N'R05 blocked: topic 2 is removed from the Live course 9004',
    @Sql = N'DELETE FROM dbo.TAGGED_WITH WHERE TopicID = 2 AND CourseID = 9004;',
    @ErrorNumber = 50005, @MessageContains = N'R05: Course 9004';
EXEC test.ExpectError
    @Case = N'R05 blocked: the primary topic of the Live course 9004 moves to topic 2 in a single UPDATE',
    @Sql = N'UPDATE dbo.TAGGED_WITH SET IsPrimary = CASE WHEN TopicID = 2 THEN 1 ELSE 0 END WHERE CourseID = 9004;',
    @ErrorNumber = 50005, @MessageContains = N'R05: Course 9004';
EXEC test.ExpectError
    @Case = N'R05 blocked: course 9004 is unpublished, then loses topic 2 (it has been Live, PublishedAt is set)',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Unpublished'' WHERE CourseID = 9004;
DELETE FROM dbo.TAGGED_WITH WHERE TopicID = 2 AND CourseID = 9004;',
    @ErrorNumber = 50005, @MessageContains = N'R05: Course 9004';
EXEC test.ExpectError
    @Case = N'R05 blocked: topic 5 of Draft course 9001 is moved to the Live course 9004',
    @Sql = N'INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (5, 9001, 0);
UPDATE dbo.TAGGED_WITH SET CourseID = 9004 WHERE TopicID = 5 AND CourseID = 9001;',
    @ErrorNumber = 50005, @MessageContains = N'R05: Course 9004';
EXEC test.ExpectError
    @Case = N'R05 blocked: one DELETE removes topic 2 of Draft course 9001 and of Live course 9004, only 9004 breaks the rule',
    @Sql = N'DELETE FROM dbo.TAGGED_WITH WHERE TopicID = 2 AND CourseID IN (9001, 9004);',
    @ErrorNumber = 50005, @MessageContains = N'R05: Course 9004';
EXEC test.ExpectOk
    @Case = N'R05 passes: Draft course 9001, never Live, gets topic 3',
    @Sql = N'INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (3, 9001, 0);';
EXEC test.ExpectOk
    @Case = N'R05 passes: the subtitle of the Live course 9004 changes, its topics stay',
    @Sql = N'UPDATE dbo.COURSE SET Subtitle = N''A new subtitle'' WHERE CourseID = 9004;';
GO

-- R20 on COURSE (trg_COURSE_R20_LiveNeedsApproval): Live only when the latest review is Approved.
-- The latest review is the one with the greatest SubmittedAt, then the greatest PublicationReviewID.
EXEC test.ExpectError
    @Case = N'R20 blocked: course 9002 is sent for review and set Live before the review is decided',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9002;
INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES (''2026-10-05 09:00:00'', 9002);
UPDATE dbo.COURSE SET Status = ''Live'', PublishedAt = ''2026-10-05 10:00:00'' WHERE CourseID = 9002;',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9002';
EXEC test.ExpectError
    @Case = N'R20 blocked: course 9002, whose only review asks for fixes, is set Live',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, Feedback, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-05 09:00:00'', ''Needs Fixes'', N''Add captions.'', ''2026-10-06 09:00:00'', 9002, 1);
UPDATE dbo.COURSE SET Status = ''Live'', PublishedAt = ''2026-10-06 10:00:00'' WHERE CourseID = 9002;',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9002';
EXEC test.ExpectError
    @Case = N'R20 blocked: course 9002 has no publication review at all and is set Live',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Live'', PublishedAt = ''2026-10-06 10:00:00'' WHERE CourseID = 9002;',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9002';
EXEC test.ExpectError
    @Case = N'R20 blocked: two reviews of course 9002 share SubmittedAt, the one with the greater ID asks for fixes',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-05 09:00:00'', ''Approved'', ''2026-10-06 09:00:00'', 9002, 1);
INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-05 09:00:00'', ''Needs Fixes'', ''2026-10-06 09:30:00'', 9002, 1);
UPDATE dbo.COURSE SET Status = ''Live'', PublishedAt = ''2026-10-06 10:00:00'' WHERE CourseID = 9002;',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9002';
EXEC test.ExpectError
    @Case = N'R20 blocked: an approved review of course 9002 with a greater ID but an older SubmittedAt does not count',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-07 09:00:00'', ''Needs Fixes'', ''2026-10-08 09:00:00'', 9002, 1);
INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-05 09:00:00'', ''Approved'', ''2026-10-06 09:00:00'', 9002, 1);
UPDATE dbo.COURSE SET Status = ''Live'', PublishedAt = ''2026-10-08 10:00:00'' WHERE CourseID = 9002;',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9002';
EXEC test.ExpectError
    @Case = N'R20 blocked: one UPDATE sets courses 9004 (unpublished, approved, keeps its PublishedAt) and 9002 (no review) Live, only 9002 breaks the rule',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Unpublished'' WHERE CourseID = 9004;
UPDATE dbo.COURSE SET Status = ''Live'', PublishedAt = COALESCE(PublishedAt, ''2026-10-06 10:00:00'') WHERE CourseID IN (9002, 9004);',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9002';
EXEC test.ExpectError
    @Case = N'R20 blocked: a new course is inserted directly as Live, with no review (R06 and R03 triggers on COURSE disabled in this case only)',
    @Sql = N'DISABLE TRIGGER dbo.trg_COURSE_R06_PublicationRequirements ON dbo.COURSE;
DISABLE TRIGGER dbo.trg_COURSE_R03_OwnerBeforeSubmit ON dbo.COURSE;
INSERT INTO dbo.COURSE (Title, Language, Status, CreatedAt, PublishedAt, CategoryID) VALUES (N''Instant course'', N''English'', ''Live'', ''2026-10-05 08:00:00'', ''2026-10-05 09:00:00'', 9002);',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course ';
EXEC test.ExpectError
    @Case = N'R06 blocked: a new course inserted as In Review with no content, so the R06 trigger on COURSE is enabled again (R03 trigger disabled in this case only)',
    @Sql = N'DISABLE TRIGGER dbo.trg_COURSE_R03_OwnerBeforeSubmit ON dbo.COURSE;
INSERT INTO dbo.COURSE (Title, Language, Status, CreatedAt, CategoryID) VALUES (N''Empty course'', N''English'', ''In Review'', ''2026-10-05 08:00:00'', 9002);',
    @ErrorNumber = 50006, @MessageContains = N'R06: ';
EXEC test.ExpectOk
    @Case = N'R20 passes: the review of course 9002 is approved by administrator 1, then the course goes Live',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9002;
INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES (''2026-10-05 09:00:00'', 9002);
UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Approved'', ReviewedAt = ''2026-10-06 09:00:00'', ReviewerID = 1 WHERE CourseID = 9002;
UPDATE dbo.COURSE SET Status = ''Live'', PublishedAt = ''2026-10-06 10:00:00'' WHERE CourseID = 9002;';
EXEC test.ExpectOk
    @Case = N'R20 passes: course 9004 is unpublished, then goes Live again on its approved review',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Unpublished'' WHERE CourseID = 9004;
UPDATE dbo.COURSE SET Status = ''Live'' WHERE CourseID = 9004;';
EXEC test.ExpectOk
    @Case = N'R20 passes: course 9002 without a review moves from Draft to Needs Fixes (not Live)',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Needs Fixes'' WHERE CourseID = 9002;';
GO

-- R20 on PUBLICATION_REVIEW (trg_PUBLICATION_REVIEW_R20_KeepApproval): a Live course keeps an
-- approved latest review. Course 9004 is Live with the single approved review 9001.
EXEC test.ExpectError
    @Case = N'R20 blocked: the Live course 9004 is sent for review again (the new pending review becomes the latest)',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES (''2026-10-10 09:00:00'', 9004);',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9004';
EXEC test.ExpectError
    @Case = N'R20 blocked: the approved review 9001 of the Live course 9004 is changed to Needs Fixes',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Needs Fixes'' WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9004';
EXEC test.ExpectError
    @Case = N'R20 blocked: the only review of the Live course 9004 is deleted',
    @Sql = N'DELETE FROM dbo.PUBLICATION_REVIEW WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9004';
EXEC test.ExpectError
    @Case = N'R20 blocked: the approved review of the Live course 9004 is moved to course 9002',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET CourseID = 9002 WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9004';
EXEC test.ExpectError
    @Case = N'R20 blocked: one INSERT submits Draft course 9002 and Live course 9004, only 9004 breaks the rule',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES (''2026-10-10 09:00:00'', 9002), (''2026-10-10 09:00:00'', 9004);',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9004';
EXEC test.ExpectOk
    @Case = N'R20 passes: Draft course 9002 is submitted for review',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES (''2026-10-10 09:00:00'', 9002);';
EXEC test.ExpectOk
    @Case = N'R20 passes: the feedback of the approved review 9001 of the Live course 9004 is reworded',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET Feedback = N''Ready to publish.'' WHERE PublicationReviewID = 9001;';
EXEC test.ExpectOk
    @Case = N'R20 passes: course 9004 is unpublished, then sent for review again',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Unpublished'' WHERE CourseID = 9004;
INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES (''2026-10-10 09:00:00'', 9004);';
-- R03 on COURSE, INSERT side (added 2 Dec 2026 after the project review). TEACHES refers to
-- COURSE, so a course has no owner at the moment it is inserted, and a course inserted with any
-- Status but Draft skips the Draft step that trg_COURSE_R03_OwnerBeforeSubmit guards. Needs Fixes
-- and Unpublished are used because no other trigger looks at them (R06 checks In Review and Live,
-- R20 checks Live).
EXEC test.ExpectError
    @Case = N'R03 blocked: a new course is inserted directly as Needs Fixes, with no owner',
    @Sql = N'INSERT INTO dbo.COURSE (Title, Language, Status, CreatedAt, CategoryID) VALUES (N''Course without owner'', N''English'', ''Needs Fixes'', ''2026-10-05 08:00:00'', 9002);',
    @ErrorNumber = 50003, @MessageContains = N'has no owner in TEACHES, so it cannot be inserted as Needs Fixes';
EXEC test.ExpectError
    @Case = N'R03 blocked: a new course is inserted directly as Unpublished with its PublishedAt, with no owner',
    @Sql = N'INSERT INTO dbo.COURSE (Title, Language, Status, CreatedAt, PublishedAt, CategoryID) VALUES (N''Course without owner'', N''English'', ''Unpublished'', ''2026-10-05 08:00:00'', ''2026-10-06 08:00:00'', 9002);',
    @ErrorNumber = 50003, @MessageContains = N'has no owner in TEACHES, so it cannot be inserted as Unpublished';
EXEC test.ExpectError
    @Case = N'R03 blocked: one INSERT adds a Draft course and a Needs Fixes course, only the second breaks the rule',
    @Sql = N'INSERT INTO dbo.COURSE (Title, Language, Status, CreatedAt, CategoryID) VALUES
    (N''Draft course'', N''English'', ''Draft'', ''2026-10-05 08:00:00'', 9002),
    (N''Course without owner'', N''English'', ''Needs Fixes'', ''2026-10-05 09:00:00'', 9002);',
    @ErrorNumber = 50003, @MessageContains = N'cannot be inserted as Needs Fixes';
EXEC test.ExpectOk
    @Case = N'R03 passes: a new course is inserted as Draft without an owner, as usp_Course_Insert does before it adds the owner',
    @Sql = N'INSERT INTO dbo.COURSE (Title, Language, Status, CreatedAt, CategoryID) VALUES (N''Draft course'', N''English'', ''Draft'', ''2026-10-05 08:00:00'', 9002);';
-- R05 on COURSE (trg_COURSE_R05_KeepPublishedAt, added 2 Dec 2026, data dictionary v1.10): once a
-- course has a PublishedAt it keeps it. Otherwise Live course 9004 could go back to Draft with
-- PublishedAt cleared (CK_COURSE_LivePublishedAt accepts that pair) and its topics would be free
-- again. Going back to Draft breaks no other rule (R03, R06 and R20 only look at other statuses).
EXEC test.ExpectError
    @Case = N'R05 blocked: Live course 9004 is set back to Draft with PublishedAt cleared',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Draft'', PublishedAt = NULL WHERE CourseID = 9004;',
    @ErrorNumber = 50005, @MessageContains = N'R05: Course 9004 has been Live since 2026-10-03 10:00, so its PublishedAt cannot be cleared or changed';
EXEC test.ExpectError
    @Case = N'R05 blocked: the PublishedAt of Live course 9004 is moved to another day',
    @Sql = N'UPDATE dbo.COURSE SET PublishedAt = ''2026-10-20 10:00:00'' WHERE CourseID = 9004;',
    @ErrorNumber = 50005, @MessageContains = N'R05: Course 9004 has been Live since 2026-10-03 10:00';
EXEC test.ExpectError
    @Case = N'R05 blocked: one UPDATE sets courses 9003 (Draft) and 9004 (Live) to Draft without PublishedAt, only 9004 breaks the rule',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Draft'', PublishedAt = NULL WHERE CourseID IN (9003, 9004);',
    @ErrorNumber = 50005, @MessageContains = N'R05: Course 9004';
EXEC test.ExpectOk
    @Case = N'R05 passes: Live course 9004 is unpublished and keeps its PublishedAt',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Unpublished'' WHERE CourseID = 9004;';
EXEC test.ExpectOk
    @Case = N'R05 passes: an UPDATE writes the same PublishedAt back into course 9004',
    @Sql = N'UPDATE dbo.COURSE SET PublishedAt = ''2026-10-03 10:00:00'', Title = N''Test course four, edited'' WHERE CourseID = 9004;';

-- Review of the Courses cluster by role B (B30 step 1, issue 12, 6 Dec 2026). Each case below
-- covers a statement or boundary not tried above: declared halves of R03, R04 and R18, S4 checks
-- on Unpublished courses, moving topics out of a Live course, R20 timestamp manipulation and
-- tie-break on Approved, and multi-row updates.

-- R03: declared unique index on UPDATE and multi-row INSERT, S4 check on Unpublished, multi-row UPDATE, direct owner reassignment.
EXEC test.ExpectError
    @Case = N'R03 review blocked: co-teacher 8 of course 9001 becomes a second owner by UPDATE',
    @Sql = N'UPDATE dbo.TEACHES SET IsOwner = 1 WHERE InstructorID = 8 AND CourseID = 9001;',
    @ErrorNumber = 2601, @MessageContains = N'UX_TEACHES_R03_OneOwner';
EXEC test.ExpectError
    @Case = N'R03 review blocked: one INSERT adds two owners to ownerless course 9003',
    @Sql = N'INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (6, 9003, ''2026-10-05 08:00:00'', 1, 1), (7, 9003, ''2026-10-05 08:05:00'', 1, 1);',
    @ErrorNumber = 2601, @MessageContains = N'UX_TEACHES_R03_OneOwner';
EXEC test.ExpectError
    @Case = N'R03 review blocked: ownerless Draft course 9003 is updated to Unpublished with PublishedAt',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Unpublished'', PublishedAt = ''2026-10-05 09:00:00'' WHERE CourseID = 9003;',
    @ErrorNumber = 50003, @MessageContains = N'R03: Course 9003';
EXEC test.ExpectError
    @Case = N'R03 review blocked: one UPDATE hides co-teacher 8 on course 9001 and clears owner 7 on course 9002',
    @Sql = N'UPDATE dbo.TEACHES
SET IsVisible = CASE WHEN CourseID = 9001 THEN 0 ELSE IsVisible END,
    IsOwner = CASE WHEN CourseID = 9002 THEN 0 ELSE IsOwner END
WHERE (InstructorID = 8 AND CourseID = 9001) OR (InstructorID = 7 AND CourseID = 9002);',
    @ErrorNumber = 50003, @MessageContains = N'R03: Course 9002';
EXEC test.ExpectOk
    @Case = N'R03 review passes: owner of course 9002 is reassigned directly from instructor 7 to instructor 8 in one UPDATE',
    @Sql = N'UPDATE dbo.TEACHES SET InstructorID = 8 WHERE InstructorID = 7 AND CourseID = 9002;';

-- R04: declared unique index on INSERT, moving a non-primary topic into an empty course, multi-row DELETE and UPDATE, replacing TopicID.
EXEC test.ExpectError
    @Case = N'R04 review blocked: inserting a second primary topic into course 9002',
    @Sql = N'INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (4, 9002, 1);',
    @ErrorNumber = 2601, @MessageContains = N'UX_TAGGED_WITH_R04_OnePrimary';
EXEC test.ExpectError
    @Case = N'R04 review blocked: one INSERT adds two primary topics to empty course 9003',
    @Sql = N'INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (4, 9003, 1), (5, 9003, 1);',
    @ErrorNumber = 2601, @MessageContains = N'UX_TAGGED_WITH_R04_OnePrimary';
EXEC test.ExpectError
    @Case = N'R04 review blocked: non-primary topic 2 of course 9001 moves to empty course 9003, leaving 9003 without a primary',
    @Sql = N'UPDATE dbo.TAGGED_WITH SET CourseID = 9003 WHERE TopicID = 2 AND CourseID = 9001;',
    @ErrorNumber = 50004, @MessageContains = N'R04: Course 9003';
EXEC test.ExpectError
    @Case = N'R04 review blocked: one DELETE clears all topics of course 9002 (allowed) and only the primary topic of course 9001',
    @Sql = N'DELETE FROM dbo.TAGGED_WITH WHERE CourseID = 9002 OR (CourseID = 9001 AND TopicID = 1);',
    @ErrorNumber = 50004, @MessageContains = N'R04: Course 9001';
EXEC test.ExpectError
    @Case = N'R04 review blocked: one UPDATE swaps primary on course 9001 and clears primary on course 9002',
    @Sql = N'UPDATE dbo.TAGGED_WITH SET IsPrimary = CASE WHEN CourseID = 9001 AND TopicID = 2 THEN 1 ELSE 0 END WHERE CourseID IN (9001, 9002);',
    @ErrorNumber = 50004, @MessageContains = N'R04: Course 9002';
EXEC test.ExpectOk
    @Case = N'R04 review passes: primary topic 1 of course 9001 is replaced by topic 4 in one UPDATE',
    @Sql = N'UPDATE dbo.TAGGED_WITH SET TopicID = 4 WHERE TopicID = 1 AND CourseID = 9001;';

-- R05: moving a topic out of a Live course, swapping TopicID on a Live course, Unpublished checks, In Review course still editable.
EXEC test.ExpectError
    @Case = N'R05 review blocked: non-primary topic 2 of Live course 9004 moves out to Draft course 9002',
    @Sql = N'UPDATE dbo.TAGGED_WITH SET CourseID = 9002 WHERE TopicID = 2 AND CourseID = 9004;',
    @ErrorNumber = 50005, @MessageContains = N'R05: Course 9004';
EXEC test.ExpectError
    @Case = N'R05 review blocked: TopicID of non-primary topic 2 on Live course 9004 is changed to topic 5',
    @Sql = N'UPDATE dbo.TAGGED_WITH SET TopicID = 5 WHERE TopicID = 2 AND CourseID = 9004;',
    @ErrorNumber = 50005, @MessageContains = N'R05: Course 9004';
EXEC test.ExpectError
    @Case = N'R05 review blocked: Unpublished course 9004 moves back to Needs Fixes with PublishedAt cleared',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Unpublished'' WHERE CourseID = 9004;
UPDATE dbo.COURSE SET Status = ''Needs Fixes'', PublishedAt = NULL WHERE CourseID = 9004;',
    @ErrorNumber = 50005, @MessageContains = N'R05: Course 9004';
EXEC test.ExpectError
    @Case = N'R05 review blocked: Unpublished course 9004 gets a new topic 4',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Unpublished'' WHERE CourseID = 9004;
INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (4, 9004, 0);',
    @ErrorNumber = 50005, @MessageContains = N'R05: Course 9004';
EXEC test.ExpectOk
    @Case = N'R05 review passes: course 9002 while In Review (never Live, PublishedAt NULL) still gets topic 4',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''In Review'' WHERE CourseID = 9002;
INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (4, 9002, 0);';

-- R20: reverting approved review to NULL, pushing older Needs Fixes review past latest, deleting latest review, tie-break on Approved.
EXEC test.ExpectError
    @Case = N'R20 review blocked: approved review 9001 of Live course 9004 is reverted to unprocessed (Decision NULL)',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET Decision = NULL, ReviewedAt = NULL, ReviewerID = NULL WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9004';
EXEC test.ExpectError
    @Case = N'R20 review blocked: an older Needs Fixes review of Live course 9004 has SubmittedAt pushed past review 9001',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-01 09:00:00'', ''Needs Fixes'', ''2026-10-01 10:00:00'', 9004, 1);
UPDATE dbo.PUBLICATION_REVIEW SET SubmittedAt = ''2026-10-04 09:00:00'', ReviewedAt = ''2026-10-04 10:00:00'' WHERE PublicationReviewID = SCOPE_IDENTITY();',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9004';
EXEC test.ExpectError
    @Case = N'R20 review blocked: Unpublished course 9004 gets a new Needs Fixes review, then tries to go Live again',
    @Sql = N'UPDATE dbo.COURSE SET Status = ''Unpublished'' WHERE CourseID = 9004;
INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-10 09:00:00'', ''Needs Fixes'', ''2026-10-11 09:00:00'', 9004, 1);
UPDATE dbo.COURSE SET Status = ''Live'' WHERE CourseID = 9004;',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9004';
EXEC test.ExpectError
    @Case = N'R20 review blocked: deleting newer approved review 9001 of Live course 9004 exposes an older Needs Fixes review',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-01 09:00:00'', ''Needs Fixes'', ''2026-10-01 10:00:00'', 9004, 1);
DELETE FROM dbo.PUBLICATION_REVIEW WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 50020, @MessageContains = N'R20: Course 9004';
EXEC test.ExpectOk
    @Case = N'R20 review passes: two reviews of course 9002 share SubmittedAt, the greater ID is Approved, so course 9002 goes Live',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-05 09:00:00'', ''Needs Fixes'', ''2026-10-06 09:00:00'', 9002, 1);
INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-05 09:00:00'', ''Approved'', ''2026-10-06 09:30:00'', 9002, 1);
UPDATE dbo.COURSE SET Status = ''Live'', PublishedAt = ''2026-10-06 10:00:00'' WHERE CourseID = 9002;';
EXEC test.ExpectOk
    @Case = N'R20 review passes: an older Needs Fixes review on Live course 9004 is inserted and then deleted while review 9001 stays latest Approved',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-01 09:00:00'', ''Needs Fixes'', ''2026-10-01 10:00:00'', 9004, 1);
DELETE FROM dbo.PUBLICATION_REVIEW WHERE PublicationReviewID = SCOPE_IDENTITY();';

-- R18, declared side: unprocessed with ReviewedAt or ReviewerID on INSERT, ReviewedAt equal to SubmittedAt, Needs Fixes missing ReviewerID, UPDATE SubmittedAt, 1-second edge.
EXEC test.ExpectError
    @Case = N'R18 review blocked: unprocessed review inserted with ReviewedAt set and no Decision or ReviewerID',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, ReviewedAt, CourseID) VALUES (''2026-10-05 09:00:00'', ''2026-10-06 09:00:00'', 9002);',
    @ErrorNumber = 547, @MessageContains = N'CK_PUBLICATION_REVIEW_R18_Processed';
EXEC test.ExpectError
    @Case = N'R18 review blocked: unprocessed review inserted with ReviewerID set',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID, ReviewerID) VALUES (''2026-10-05 09:00:00'', 9002, 1);',
    @ErrorNumber = 547, @MessageContains = N'CK_PUBLICATION_REVIEW_R18_Processed';
EXEC test.ExpectError
    @Case = N'R18 review blocked: ReviewedAt equals SubmittedAt at the exact same second',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-05 09:00:00'', ''Needs Fixes'', ''2026-10-05 09:00:00'', 9002, 1);',
    @ErrorNumber = 547, @MessageContains = N'CK_PUBLICATION_REVIEW_R18_Processed';
EXEC test.ExpectError
    @Case = N'R18 review blocked: Needs Fixes review inserted without ReviewerID',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID) VALUES (''2026-10-05 09:00:00'', ''Needs Fixes'', ''2026-10-06 09:00:00'', 9002);',
    @ErrorNumber = 547, @MessageContains = N'CK_PUBLICATION_REVIEW_R18_Processed';
EXEC test.ExpectError
    @Case = N'R18 review blocked: SubmittedAt of processed review 9001 is moved to equal ReviewedAt',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET SubmittedAt = ReviewedAt WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 547, @MessageContains = N'CK_PUBLICATION_REVIEW_R18_Processed';
EXEC test.ExpectOk
    @Case = N'R18 review passes: Needs Fixes review inserted with ReviewedAt exactly one second after SubmittedAt',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-05 09:00:00'', ''Needs Fixes'', ''2026-10-05 09:00:01'', 9002, 1);';
GO
