-- Serves: Assignment 2, section 1.1, tests of the Accounts cluster triggers R07 and R16 (spec 6, 10).
-- Author: role A, task B14 (name filled in after B01).
-- Run: python3 tools/chay_btl2.py test test-03-accounts.sql
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Accounts come from 09-data-1-accounts.sql. User 5 is both an administrator and an instructor;
-- users 6 to 9 are instructors, each with one approved application (user 6 also has rejected
-- application 2, user 7 has only approved application 3); user 10 has only a rejected application,
-- user 12 only a pending one, users 13 and 14 none.
--
-- Fixture with keys from 9001 up (spec 10). Courses 9001 and 9002 each meet R06 (five video
-- lessons of 5 minutes, four outcomes), so the publication reviews below stay valid once the
-- trigger of section 2.2.1 exists.
--   Course 9001: owner 6, co-teacher 5 (the administrator). Review 9001 is pending.
--   Course 9002: owner 7. Review 9002 was processed by administrator 5, who does not teach it.
--                Review 9003 is the pending resubmission.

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
    (5, 9001, '2026-10-01 08:30:00', 0, 1),
    (7, 9002, '2026-10-01 09:00:00', 1, 1);

INSERT INTO dbo.COURSE_LEARNING_OUTCOME (CourseID, LearningOutcome) VALUES
    (9001, N'Outcome 1'), (9001, N'Outcome 2'), (9001, N'Outcome 3'), (9001, N'Outcome 4'),
    (9002, N'Outcome 1'), (9002, N'Outcome 2'), (9002, N'Outcome 3'), (9002, N'Outcome 4');

INSERT INTO dbo.MODULE (CourseID, ModuleNo, Title, DisplayOrder) VALUES
    (9001, 1, N'Test module', 1),
    (9002, 1, N'Test module', 1);

SET IDENTITY_INSERT dbo.LESSON ON;
INSERT INTO dbo.LESSON (LessonID, Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES
    (9001, N'Lesson 1', 'Video', 'https://example.com/test/9001', 5, 1, 1, 9001, 1),
    (9002, N'Lesson 2', 'Video', 'https://example.com/test/9002', 5, 2, 0, 9001, 1),
    (9003, N'Lesson 3', 'Video', 'https://example.com/test/9003', 5, 3, 0, 9001, 1),
    (9004, N'Lesson 4', 'Video', 'https://example.com/test/9004', 5, 4, 0, 9001, 1),
    (9005, N'Lesson 5', 'Video', 'https://example.com/test/9005', 5, 5, 0, 9001, 1),
    (9006, N'Lesson 1', 'Video', 'https://example.com/test/9006', 5, 1, 1, 9002, 1),
    (9007, N'Lesson 2', 'Video', 'https://example.com/test/9007', 5, 2, 0, 9002, 1),
    (9008, N'Lesson 3', 'Video', 'https://example.com/test/9008', 5, 3, 0, 9002, 1),
    (9009, N'Lesson 4', 'Video', 'https://example.com/test/9009', 5, 4, 0, 9002, 1),
    (9010, N'Lesson 5', 'Video', 'https://example.com/test/9010', 5, 5, 0, 9002, 1);
SET IDENTITY_INSERT dbo.LESSON OFF;

SET IDENTITY_INSERT dbo.PUBLICATION_REVIEW ON;
INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, Decision, Feedback, ReviewedAt, CourseID, ReviewerID) VALUES
    (9001, '2026-10-02 09:00:00', NULL, NULL, NULL, 9001, NULL),
    (9002, '2026-10-02 10:00:00', 'Needs Fixes', N'Add captions.', '2026-10-03 09:00:00', 9002, 5),
    (9003, '2026-10-04 09:00:00', NULL, NULL, NULL, 9002, NULL);
SET IDENTITY_INSERT dbo.PUBLICATION_REVIEW OFF;
GO

-- R07 on PUBLICATION_REVIEW (trg_PUBLICATION_REVIEW_R07_ReviewerNotTeaching).
EXEC test.ExpectError
    @Case = N'R07 blocked: administrator 5 inserts a processed review of course 9001, which they teach',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-05 09:00:00'', ''Needs Fixes'', ''2026-10-05 10:00:00'', 9001, 5);',
    @ErrorNumber = 50007, @MessageContains = N'R07: ';
EXEC test.ExpectError
    @Case = N'R07 blocked: administrator 5 decides pending review 9001 of course 9001',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Approved'', ReviewedAt = ''2026-10-03 09:00:00'', ReviewerID = 5 WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 50007, @MessageContains = N'R07: ';
EXEC test.ExpectError
    @Case = N'R07 blocked: review 9002 by administrator 5 is moved to course 9001',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET CourseID = 9001 WHERE PublicationReviewID = 9002;',
    @ErrorNumber = 50007, @MessageContains = N'R07: ';
EXEC test.ExpectError
    @Case = N'R07 blocked: one UPDATE gives reviews 9001 and 9003 to administrator 5, only 9001 breaks the rule',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Approved'', ReviewedAt = ''2026-10-05 09:00:00'', ReviewerID = 5 WHERE PublicationReviewID IN (9001, 9003);',
    @ErrorNumber = 50007, @MessageContains = N'course 9001';
EXEC test.ExpectOk
    @Case = N'R07 passes: administrator 1, who teaches nothing, decides review 9001',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Approved'', ReviewedAt = ''2026-10-03 09:00:00'', ReviewerID = 1 WHERE PublicationReviewID = 9001;';
EXEC test.ExpectOk
    @Case = N'R07 passes: administrator 1 inserts a processed review of course 9001',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES (''2026-10-05 09:00:00'', ''Needs Fixes'', ''2026-10-05 10:00:00'', 9001, 1);';
EXEC test.ExpectOk
    @Case = N'R07 passes: administrator 5 decides review 9003 of course 9002, which they do not teach',
    @Sql = N'UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Approved'', ReviewedAt = ''2026-10-05 09:00:00'', ReviewerID = 5 WHERE PublicationReviewID = 9003;';
GO

-- R07 on TEACHES (trg_TEACHES_R07_NotReviewer). Administrator 5 reviewed course 9002 (review 9002).
EXEC test.ExpectError
    @Case = N'R07 blocked: administrator 5 starts teaching course 9002, which they reviewed',
    @Sql = N'INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (5, 9002, ''2026-10-06 08:00:00'', 0, 1);',
    @ErrorNumber = 50007, @MessageContains = N'R07: ';
EXEC test.ExpectError
    @Case = N'R07 blocked: the teaching row of administrator 5 moves from course 9001 to course 9002',
    @Sql = N'UPDATE dbo.TEACHES SET CourseID = 9002 WHERE InstructorID = 5 AND CourseID = 9001;',
    @ErrorNumber = 50007, @MessageContains = N'R07: ';
EXEC test.ExpectError
    @Case = N'R07 blocked: the teaching row of owner 7 on course 9002 is handed to administrator 5',
    @Sql = N'UPDATE dbo.TEACHES SET InstructorID = 5 WHERE InstructorID = 7 AND CourseID = 9002;',
    @ErrorNumber = 50007, @MessageContains = N'R07: ';
EXEC test.ExpectError
    @Case = N'R07 blocked: one INSERT adds instructors 8 and 5 to course 9002, only 5 breaks the rule',
    @Sql = N'INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (8, 9002, ''2026-10-06 08:00:00'', 0, 1), (5, 9002, ''2026-10-06 08:00:00'', 0, 1);',
    @ErrorNumber = 50007, @MessageContains = N'Administrator 5';
EXEC test.ExpectOk
    @Case = N'R07 passes: instructor 8, who reviewed nothing, starts teaching course 9002',
    @Sql = N'INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (8, 9002, ''2026-10-06 08:00:00'', 0, 1);';
EXEC test.ExpectOk
    @Case = N'R07 passes: administrator 5 hides their teaching row of course 9001, never reviewed by them',
    @Sql = N'UPDATE dbo.TEACHES SET IsVisible = 0 WHERE InstructorID = 5 AND CourseID = 9001;';
GO

-- R16 on INSTRUCTOR (trg_INSTRUCTOR_R16_Approved).
EXEC test.ExpectError
    @Case = N'R16 blocked: user 12 with only a pending application becomes an instructor',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR (UserID, Headline) VALUES (12, N''New instructor'');',
    @ErrorNumber = 50016, @MessageContains = N'User 12';
EXEC test.ExpectError
    @Case = N'R16 blocked: user 10 with only a rejected application becomes an instructor',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR (UserID, Headline) VALUES (10, N''New instructor'');',
    @ErrorNumber = 50016, @MessageContains = N'User 10';
EXEC test.ExpectError
    @Case = N'R16 blocked: user 13 with no application becomes an instructor',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR (UserID, Headline) VALUES (13, N''New instructor'');',
    @ErrorNumber = 50016, @MessageContains = N'User 13';
EXEC test.ExpectError
    @Case = N'R16 blocked: one INSERT makes users 13 and 14 instructors, only 13 has an approved application',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, DecisionAt, ApplicantID, DeciderID) VALUES (''2026-10-10 09:00:00'', ''Approved'', ''2026-10-11 09:00:00'', 13, 1);
INSERT INTO dbo.INSTRUCTOR (UserID, Headline) VALUES (13, N''New instructor''), (14, N''New instructor'');',
    @ErrorNumber = 50016, @MessageContains = N'User 14';
EXEC test.ExpectOk
    @Case = N'R16 passes: user 13 is approved, then becomes an instructor',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, DecisionAt, ApplicantID, DeciderID) VALUES (''2026-10-10 09:00:00'', ''Approved'', ''2026-10-11 09:00:00'', 13, 1);
INSERT INTO dbo.INSTRUCTOR (UserID, Headline) VALUES (13, N''New instructor'');';
-- UPDATE of UserID: built inside the case on a fresh instructor 13 without TEACHES rows, so no
-- foreign key fires before the trigger.
EXEC test.ExpectError
    @Case = N'R16 blocked: instructor row 13 is renumbered to user 14, who has no approved application',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, DecisionAt, ApplicantID, DeciderID) VALUES (''2026-10-10 09:00:00'', ''Approved'', ''2026-10-11 09:00:00'', 13, 1);
INSERT INTO dbo.INSTRUCTOR (UserID, Headline) VALUES (13, N''New instructor'');
UPDATE dbo.INSTRUCTOR SET UserID = 14 WHERE UserID = 13;',
    @ErrorNumber = 50016, @MessageContains = N'User 14';
EXEC test.ExpectOk
    @Case = N'R16 passes: instructor row 13 is renumbered to user 14, who is approved too',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, DecisionAt, ApplicantID, DeciderID) VALUES (''2026-10-10 09:00:00'', ''Approved'', ''2026-10-11 09:00:00'', 13, 1), (''2026-10-10 10:00:00'', ''Approved'', ''2026-10-11 10:00:00'', 14, 1);
INSERT INTO dbo.INSTRUCTOR (UserID, Headline) VALUES (13, N''New instructor'');
UPDATE dbo.INSTRUCTOR SET UserID = 14 WHERE UserID = 13;';
GO

-- R16 on INSTRUCTOR_APPLICATION (trg_INSTRUCTOR_APPLICATION_R16_KeepApproved).
-- Application 3 is the only approved application of instructor 7.
EXEC test.ExpectError
    @Case = N'R16 blocked: the only approved application of instructor 7 becomes Rejected',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Rejected'' WHERE ApplicationID = 3;',
    @ErrorNumber = 50016, @MessageContains = N'Instructor 7';
EXEC test.ExpectError
    @Case = N'R16 blocked: the only approved application of instructor 7 is deleted',
    @Sql = N'DELETE FROM dbo.INSTRUCTOR_APPLICATION WHERE ApplicationID = 3;',
    @ErrorNumber = 50016, @MessageContains = N'Instructor 7';
EXEC test.ExpectError
    @Case = N'R16 blocked: the only approved application of instructor 7 moves to user 13',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET ApplicantID = 13 WHERE ApplicationID = 3;',
    @ErrorNumber = 50016, @MessageContains = N'Instructor 7';
EXEC test.ExpectError
    @Case = N'R16 blocked: one DELETE removes applications 2 and 3, only 3 is the last approved one',
    @Sql = N'DELETE FROM dbo.INSTRUCTOR_APPLICATION WHERE ApplicationID IN (2, 3);',
    @ErrorNumber = 50016, @MessageContains = N'Instructor 7';
EXEC test.ExpectOk
    @Case = N'R16 passes: an approved application of user 13, who is not an instructor, becomes Rejected',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, DecisionAt, ApplicantID, DeciderID) VALUES (''2026-10-10 09:00:00'', ''Approved'', ''2026-10-11 09:00:00'', 13, 1);
UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Rejected'' WHERE ApplicantID = 13;';
EXEC test.ExpectOk
    @Case = N'R16 passes: the rejected application 2 of instructor 6 moves to user 13',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET ApplicantID = 13 WHERE ApplicationID = 2;';
EXEC test.ExpectOk
    @Case = N'R16 passes: the rejected application 2 of instructor 6 is deleted',
    @Sql = N'DELETE FROM dbo.INSTRUCTOR_APPLICATION WHERE ApplicationID = 2;';
EXEC test.ExpectOk
    @Case = N'R16 passes: instructor 7 gets a second approved application, then application 3 is deleted',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, DecisionAt, ApplicantID, DeciderID) VALUES (''2026-10-10 09:00:00'', ''Approved'', ''2026-10-11 09:00:00'', 7, 1);
DELETE FROM dbo.INSTRUCTOR_APPLICATION WHERE ApplicationID = 3;';
GO
