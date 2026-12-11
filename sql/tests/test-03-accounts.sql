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

-- Review of the Accounts cluster by role B (B30 step 1, issue 11, 6 Dec 2026). Each case below
-- covers a statement the existing cases did not try: declared rules R01, R02 and R17 on UPDATE and
-- multi-row paths, R07 for an owner or hidden co-instructor and on DELETE, and R16 for reverting
-- to Pending, deleting or rejecting all approved applications at once, and atomic status swaps.

-- R01, declared side: UPDATE of DeciderID or ApplicantID and multi-row UPDATE.
EXEC test.ExpectError
    @Case = N'R01 review blocked: administrator 5 decides their own pending application by UPDATE',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, ApplicantID) VALUES (''2026-10-20 09:00:00'', ''Pending'', 5);
UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Approved'', DecisionAt = ''2026-10-21 09:00:00'', DeciderID = 5 WHERE ApplicationID = SCOPE_IDENTITY();',
    @ErrorNumber = 547, @MessageContains = N'CK_INSTRUCTOR_APPLICATION_R01_NotSelfDecided';
EXEC test.ExpectError
    @Case = N'R01 review blocked: applicant of decided application 7 is changed to its decider 4',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET ApplicantID = 4 WHERE ApplicationID = 7;',
    @ErrorNumber = 547, @MessageContains = N'CK_INSTRUCTOR_APPLICATION_R01_NotSelfDecided';
EXEC test.ExpectError
    @Case = N'R01 review blocked: one UPDATE gives two pending applications to administrator 5, one is their own',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, ApplicantID) VALUES (''2026-10-20 09:00:00'', ''Pending'', 5), (''2026-10-20 09:05:00'', ''Pending'', 13);
UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Rejected'', DecisionAt = ''2026-10-21 09:00:00'', DeciderID = 5 WHERE ApplicantID IN (5, 13) AND Status = ''Pending'';',
    @ErrorNumber = 547, @MessageContains = N'CK_INSTRUCTOR_APPLICATION_R01_NotSelfDecided';
EXEC test.ExpectOk
    @Case = N'R01 review passes: administrator 1 decides the pending application of administrator 5 by UPDATE',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, ApplicantID) VALUES (''2026-10-20 09:00:00'', ''Pending'', 5);
UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Rejected'', DecisionAt = ''2026-10-21 09:00:00'', DeciderID = 1 WHERE ApplicationID = SCOPE_IDENTITY();';

-- R02, declared side: reverting to Pending, moving Pending to an account that has one, multi-row INSERT.
EXEC test.ExpectError
    @Case = N'R02 review blocked: rejected application of user 12 is reverted to Pending while application 9 is still Pending',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, DecisionAt, ApplicantID, DeciderID) VALUES (''2026-10-01 09:00:00'', ''Rejected'', ''2026-10-02 09:00:00'', 12, 1);
UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Pending'', DecisionAt = NULL, DeciderID = NULL WHERE ApplicationID = SCOPE_IDENTITY();',
    @ErrorNumber = 2601, @MessageContains = N'UX_INSTRUCTOR_APPLICATION_R02_OnePending';
EXEC test.ExpectError
    @Case = N'R02 review blocked: pending application of user 13 is moved to user 12, who already has pending application 9',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, ApplicantID) VALUES (''2026-10-20 09:00:00'', ''Pending'', 13);
UPDATE dbo.INSTRUCTOR_APPLICATION SET ApplicantID = 12 WHERE ApplicationID = SCOPE_IDENTITY();',
    @ErrorNumber = 2601, @MessageContains = N'UX_INSTRUCTOR_APPLICATION_R02_OnePending';
EXEC test.ExpectError
    @Case = N'R02 review blocked: one INSERT submits two pending applications for user 13',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, ApplicantID) VALUES (''2026-10-20 09:00:00'', ''Pending'', 13), (''2026-10-20 09:05:00'', ''Pending'', 13);',
    @ErrorNumber = 2601, @MessageContains = N'UX_INSTRUCTOR_APPLICATION_R02_OnePending';
EXEC test.ExpectOk
    @Case = N'R02 review passes: user 12 has pending application 9 rejected, then submits a new pending application',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Rejected'', DecisionAt = ''2026-10-29 10:00:00'', DeciderID = 1 WHERE ApplicationID = 9;
INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, ApplicantID) VALUES (''2026-10-30 10:00:00'', ''Pending'', 12);';
EXEC test.ExpectOk
    @Case = N'R02 review passes: user 10 with rejected application 7 submits a new pending application and another rejected one',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, DecisionAt, ApplicantID, DeciderID) VALUES (''2026-10-01 09:00:00'', ''Rejected'', ''2026-10-02 09:00:00'', 10, 1);
INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, ApplicantID) VALUES (''2026-10-29 10:00:00'', ''Pending'', 10);';

-- R17, declared side: Pending with DecisionAt, Approved missing fields, UPDATE SubmittedAt, 1-second edge.
EXEC test.ExpectError
    @Case = N'R17 review blocked: pending application 9 gets a DecisionAt without a decider',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET DecisionAt = ''2026-10-29 10:00:00'' WHERE ApplicationID = 9;',
    @ErrorNumber = 547, @MessageContains = N'CK_INSTRUCTOR_APPLICATION_R17_Decision';
EXEC test.ExpectError
    @Case = N'R17 review blocked: pending application 9 becomes Approved without a decider',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Approved'', DecisionAt = ''2026-10-29 10:00:00'' WHERE ApplicationID = 9;',
    @ErrorNumber = 547, @MessageContains = N'CK_INSTRUCTOR_APPLICATION_R17_Decision';
EXEC test.ExpectError
    @Case = N'R17 review blocked: pending application 9 becomes Approved without DecisionAt',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Approved'', DeciderID = 1 WHERE ApplicationID = 9;',
    @ErrorNumber = 547, @MessageContains = N'CK_INSTRUCTOR_APPLICATION_R17_Decision';
EXEC test.ExpectError
    @Case = N'R17 review blocked: SubmittedAt of decided application 7 is moved to equal DecisionAt',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET SubmittedAt = DecisionAt WHERE ApplicationID = 7;',
    @ErrorNumber = 547, @MessageContains = N'CK_INSTRUCTOR_APPLICATION_R17_Decision';
EXEC test.ExpectOk
    @Case = N'R17 review passes: application approved exactly one second after SubmittedAt',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, DecisionAt, ApplicantID, DeciderID) VALUES (''2026-10-29 10:00:00'', ''Approved'', ''2026-10-29 10:00:01'', 13, 1);';

-- R07: hidden co-instructor, course owner, multi-row INSERT/UPDATE, and DELETE clearing conflict.
EXEC test.ExpectError
    @Case = N'R07 review blocked: hidden co-instructor 5 (IsVisible = 0) of course 9001 decides review 9001',
    @Sql = N'UPDATE dbo.TEACHES SET IsVisible = 0 WHERE InstructorID = 5 AND CourseID = 9001;
UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Approved'', ReviewedAt = ''2026-10-03 09:00:00'', ReviewerID = 5 WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 50007, @MessageContains = N'R07: ';
EXEC test.ExpectError
    @Case = N'R07 review blocked: administrator 5 becomes owner of course 9001 and decides review 9001',
    @Sql = N'UPDATE dbo.TEACHES SET IsOwner = CASE WHEN InstructorID = 5 THEN 1 ELSE 0 END WHERE CourseID = 9001 AND InstructorID IN (5, 6);
UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Approved'', ReviewedAt = ''2026-10-03 09:00:00'', ReviewerID = 5 WHERE PublicationReviewID = 9001;',
    @ErrorNumber = 50007, @MessageContains = N'R07: ';
EXEC test.ExpectError
    @Case = N'R07 review blocked: one INSERT adds processed reviews of courses 9002 and 9001 by administrator 5, only 9001 breaks the rule',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, Decision, ReviewedAt, CourseID, ReviewerID) VALUES
(''2026-10-05 09:00:00'', ''Approved'', ''2026-10-05 10:00:00'', 9002, 5),
(''2026-10-05 09:00:00'', ''Approved'', ''2026-10-05 10:00:00'', 9001, 5);',
    @ErrorNumber = 50007, @MessageContains = N'course 9001';
EXEC test.ExpectError
    @Case = N'R07 review blocked: one UPDATE moves co-instructors 8 and 5 from course 9001 to course 9002, only 5 breaks the rule',
    @Sql = N'INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (8, 9001, ''2026-10-05 08:00:00'', 0, 1);
UPDATE dbo.TEACHES SET CourseID = 9002 WHERE CourseID = 9001 AND InstructorID IN (5, 8);',
    @ErrorNumber = 50007, @MessageContains = N'Administrator 5';
EXEC test.ExpectOk
    @Case = N'R07 review passes: pending review with ReviewerID NULL is inserted for course 9001 taught by administrator 5',
    @Sql = N'INSERT INTO dbo.PUBLICATION_REVIEW (SubmittedAt, CourseID) VALUES (''2026-10-05 09:00:00'', 9001);';
EXEC test.ExpectOk
    @Case = N'R07 review passes: administrator 5 leaves course 9001, then decides review 9001',
    @Sql = N'DELETE FROM dbo.TEACHES WHERE InstructorID = 5 AND CourseID = 9001;
UPDATE dbo.PUBLICATION_REVIEW SET Decision = ''Approved'', ReviewedAt = ''2026-10-03 09:00:00'', ReviewerID = 5 WHERE PublicationReviewID = 9001;';
EXEC test.ExpectOk
    @Case = N'R07 review passes: review 9002 by administrator 5 is deleted, then administrator 5 joins course 9002',
    @Sql = N'DELETE FROM dbo.PUBLICATION_REVIEW WHERE PublicationReviewID = 9002;
INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (5, 9002, ''2026-10-06 08:00:00'', 0, 1);';

-- R16: reverting to Pending, removing all approved applications at once, atomic status swap, DELETE INSTRUCTOR.
EXEC test.ExpectError
    @Case = N'R16 review blocked: the only approved application 3 of instructor 7 is reverted to Pending',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Pending'', DecisionAt = NULL, DeciderID = NULL WHERE ApplicationID = 3;',
    @ErrorNumber = 50016, @MessageContains = N'Instructor 7';
EXEC test.ExpectError
    @Case = N'R16 review blocked: one DELETE removes both approved applications of instructor 7',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, DecisionAt, ApplicantID, DeciderID) VALUES (''2026-10-10 09:00:00'', ''Approved'', ''2026-10-11 09:00:00'', 7, 1);
DELETE FROM dbo.INSTRUCTOR_APPLICATION WHERE ApplicantID = 7 AND Status = ''Approved'';',
    @ErrorNumber = 50016, @MessageContains = N'Instructor 7';
EXEC test.ExpectError
    @Case = N'R16 review blocked: one UPDATE rejects both approved applications of instructor 7',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, DecisionAt, ApplicantID, DeciderID) VALUES (''2026-10-10 09:00:00'', ''Approved'', ''2026-10-11 09:00:00'', 7, 1);
UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = ''Rejected'' WHERE ApplicantID = 7 AND Status = ''Approved'';',
    @ErrorNumber = 50016, @MessageContains = N'Instructor 7';
EXEC test.ExpectOk
    @Case = N'R16 review passes: one UPDATE swaps application 2 to Approved and application 6 to Rejected for instructor 6',
    @Sql = N'UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = CASE ApplicationID WHEN 2 THEN ''Approved'' ELSE ''Rejected'' END WHERE ApplicationID IN (2, 6);';
EXEC test.ExpectOk
    @Case = N'R16 review passes: fresh instructor 13 is deleted, then their only approved application is deleted',
    @Sql = N'INSERT INTO dbo.INSTRUCTOR_APPLICATION (SubmittedAt, Status, DecisionAt, ApplicantID, DeciderID) VALUES (''2026-10-10 09:00:00'', ''Approved'', ''2026-10-11 09:00:00'', 13, 1);
INSERT INTO dbo.INSTRUCTOR (UserID, Headline) VALUES (13, N''Temporary instructor'');
DELETE FROM dbo.INSTRUCTOR WHERE UserID = 13;
DELETE FROM dbo.INSTRUCTOR_APPLICATION WHERE ApplicantID = 13;';
GO
