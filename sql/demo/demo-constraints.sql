-- Serves: Assignment 2, section 1.1, live demo of the semantic constraints of section 1.3 (spec 10).
-- Author: one section per cluster; Accounts by role A (B14); Courses, Quiz, Learning, Interaction by roles B to E (B15 to B18, written ahead by role A on 28 Nov 2026); names filled in after B01.
-- Run: python3 tools/chay_btl2.py demo demo-constraints.sql (on a database built by dung)
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
SET NOCOUNT ON;
GO
-- Every step runs in its own transaction and ends with ROLLBACK, so the file can run again and
-- again on the same data. A blocked step catches the error and prints its number and message;
-- if it is not blocked, it says so and still rolls back.

-- =====================================================================================
-- Accounts cluster (B14): R16, an instructor needs an approved application, then R07, an
-- administrator does not review a course they teach (administrator 5 co-teaches course 3, 7.3).
-- =====================================================================================
PRINT N'=== Accounts cluster: R16, every instructor has an approved application ===';
PRINT N'--- Before: applications of instructor 7 and of user 12 ---';
SELECT a.ApplicationID, a.ApplicantID, u.LastName + N' ' + u.FirstName AS Applicant, a.Status,
       CASE WHEN i.UserID IS NULL THEN 'No' ELSE 'Yes' END AS IsInstructor
FROM dbo.INSTRUCTOR_APPLICATION AS a
JOIN dbo.USER_ACCOUNT AS u ON u.UserID = a.ApplicantID
LEFT JOIN dbo.INSTRUCTOR AS i ON i.UserID = a.ApplicantID
WHERE a.ApplicantID IN (7, 12)
ORDER BY a.ApplicationID;
GO

PRINT N'--- Blocked 1: user 12, whose only application is still Pending, is made an instructor ---';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.INSTRUCTOR (UserID, Headline) VALUES (12, N'Web developer');
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Blocked 2: application 3, the only approved one of instructor 7, is changed to Rejected ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.INSTRUCTOR_APPLICATION SET Status = 'Rejected' WHERE ApplicationID = 3;
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Allowed: administrator 1 approves application 9 of user 12, then user 12 becomes an instructor ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.INSTRUCTOR_APPLICATION
    SET Status = 'Approved', DecisionAt = '2026-10-30 09:00:00', DeciderID = 1, Notes = N'Approved during the demo.'
    WHERE ApplicationID = 9;
    INSERT INTO dbo.INSTRUCTOR (UserID, Headline) VALUES (12, N'Web developer');
    PRINT N'After, inside the transaction:';
    SELECT i.UserID, u.LastName + N' ' + u.FirstName AS Instructor, i.Headline, a.ApplicationID, a.Status
    FROM dbo.INSTRUCTOR AS i
    JOIN dbo.USER_ACCOUNT AS u ON u.UserID = i.UserID
    JOIN dbo.INSTRUCTOR_APPLICATION AS a ON a.ApplicantID = i.UserID
    WHERE i.UserID = 12;
    ROLLBACK;
    PRINT N'Rolled back, so the demo can run again.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'=== Accounts cluster: R07, an administrator does not review a course they teach ===';
PRINT N'--- Before: administrator 5 teaches course 3 and reviewed course 4 ---';
SELECT 'Teaches' AS Link, t.CourseID, c.Title, NULL AS PublicationReviewID
FROM dbo.TEACHES AS t JOIN dbo.COURSE AS c ON c.CourseID = t.CourseID WHERE t.InstructorID = 5
UNION ALL
SELECT 'Reviewed', pr.CourseID, c.Title, pr.PublicationReviewID
FROM dbo.PUBLICATION_REVIEW AS pr JOIN dbo.COURSE AS c ON c.CourseID = pr.CourseID WHERE pr.ReviewerID = 5;
GO

PRINT N'--- Blocked 3: administrator 5 is recorded as the reviewer of review 5 of course 3 ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.PUBLICATION_REVIEW SET ReviewerID = 5 WHERE PublicationReviewID = 5;
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Blocked 4: administrator 5, who reviewed course 4, joins course 4 as a co-teacher ---';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (5, 4, '2026-10-30 09:00:00', 0, 1);
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Allowed: administrator 5 joins course 1, which they never reviewed ---';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES (5, 1, '2026-10-30 09:00:00', 0, 1);
    SELECT InstructorID, CourseID, IsOwner, IsVisible FROM dbo.TEACHES WHERE CourseID = 1 ORDER BY InstructorID;
    ROLLBACK;
    PRINT N'Rolled back, so the demo can run again.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

-- =====================================================================================
-- Courses cluster (B15): R03, every course keeps its owner; R05, topics are frozen once a course
-- has been Live; R20, a course is Live only on an approved latest review; R04, one primary topic.
-- =====================================================================================
PRINT N'=== Courses cluster: R03, R05, R20 and R04 ===';
PRINT N'--- Before: owner, topics and latest review of courses 1, 4, 6 and 8 ---';
SELECT c.CourseID, c.Status, c.PublishedAt,
       (SELECT t.InstructorID FROM dbo.TEACHES AS t WHERE t.CourseID = c.CourseID AND t.IsOwner = 1) AS OwnerID,
       (SELECT STRING_AGG(CONCAT(tw.TopicID, CASE WHEN tw.IsPrimary = 1 THEN N' (primary)' ELSE N'' END), N', ')
        FROM dbo.TAGGED_WITH AS tw WHERE tw.CourseID = c.CourseID) AS Topics,
       lr.PublicationReviewID AS LatestReview,
       CASE WHEN lr.PublicationReviewID IS NULL THEN N'no review' ELSE ISNULL(lr.Decision, N'not decided') END AS LatestDecision
FROM dbo.COURSE AS c
OUTER APPLY (SELECT TOP (1) pr.PublicationReviewID, pr.Decision FROM dbo.PUBLICATION_REVIEW AS pr
             WHERE pr.CourseID = c.CourseID ORDER BY pr.SubmittedAt DESC, pr.PublicationReviewID DESC) AS lr
WHERE c.CourseID IN (1, 4, 6, 8)
ORDER BY c.CourseID;
GO

PRINT N'--- Blocked 1: owner 6 of course 1 is removed from TEACHES ---';
BEGIN TRY
    BEGIN TRANSACTION;
    DELETE FROM dbo.TEACHES WHERE InstructorID = 6 AND CourseID = 1;
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Blocked 2: the Live course 4 gets a new topic 9 ---';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES (9, 4, 0);
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Blocked 3: course 6 is set Live while its latest review 10 is not decided ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.COURSE SET Status = 'Live', PublishedAt = '2026-10-30 09:00:00' WHERE CourseID = 6;
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Allowed: Draft course 8 moves its primary topic from 8 to 7 in a single UPDATE ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.TAGGED_WITH SET IsPrimary = CASE WHEN TopicID = 7 THEN 1 ELSE 0 END WHERE CourseID = 8;
    SELECT TopicID, CourseID, IsPrimary FROM dbo.TAGGED_WITH WHERE CourseID = 8 ORDER BY TopicID;
    ROLLBACK;
    PRINT N'Rolled back, so the demo can run again.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

-- =====================================================================================
-- Quiz cluster (B16): R08, correct options by question type; R09, one choice per Multiple Choice
-- question in an attempt; R15, lessons and quizzes never share a position; R24, related lessons.
-- =====================================================================================
PRINT N'=== Quiz cluster: R08, R09, R15 and R24 ===';
PRINT N'--- Before: question 1 of quiz 1 and what attempt 1 chose in quiz 3 ---';
SELECT q.QuizID, q.QuestionNo, q.QuestionType, q.RelatedLessonID,
       (SELECT STRING_AGG(CONCAT(o.OptionNo, CASE WHEN o.IsCorrect = 1 THEN N' (correct)' ELSE N'' END), N', ')
        FROM dbo.ANSWER_OPTION AS o WHERE o.QuizID = q.QuizID AND o.QuestionNo = q.QuestionNo) AS Options
FROM dbo.QUIZ_QUESTION AS q WHERE q.QuizID = 1 AND q.QuestionNo = 1;
SELECT s.AttemptID, s.QuizID, s.QuestionNo, q.QuestionType, s.OptionNo
FROM dbo.SELECTS AS s JOIN dbo.QUIZ_QUESTION AS q ON q.QuizID = s.QuizID AND q.QuestionNo = s.QuestionNo
WHERE s.AttemptID = 1 AND s.QuestionNo = 1;
PRINT N'Positions used in module 1 of course 1:';
SELECT 'Lesson' AS Item, LessonID AS ID, DisplayOrder FROM dbo.LESSON WHERE CourseID = 1 AND ModuleNo = 1
UNION ALL
SELECT 'Quiz', QuizID, DisplayOrder FROM dbo.QUIZ WHERE CourseID = 1 AND ModuleNo = 1
ORDER BY DisplayOrder;
GO

PRINT N'--- Blocked 1: Multiple Choice question 1 of quiz 1 gets a second correct option ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.ANSWER_OPTION SET IsCorrect = 1 WHERE QuizID = 1 AND QuestionNo = 1 AND OptionNo = 2;
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Blocked 2: attempt 1 also selects option 2 of Multiple Choice question 1 of quiz 3 ---';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.SELECTS (AttemptID, QuizID, QuestionNo, OptionNo) VALUES (1, 3, 1, 2);
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Blocked 3: lesson 3 moves to position 4 of module 1 of course 1, where quiz 1 is ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.LESSON SET DisplayOrder = 4 WHERE LessonID = 3;
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Blocked 4: question 1 of quiz 1 (course 1) now relates to lesson 8 of course 2 ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.QUIZ_QUESTION SET RelatedLessonID = 8 WHERE QuizID = 1 AND QuestionNo = 1;
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Allowed: the correct answer of question 1 of quiz 1 moves from option 1 to option 2 in a single UPDATE ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.ANSWER_OPTION SET IsCorrect = CASE WHEN OptionNo = 2 THEN 1 ELSE 0 END WHERE QuizID = 1 AND QuestionNo = 1;
    SELECT QuizID, QuestionNo, OptionNo, IsCorrect FROM dbo.ANSWER_OPTION WHERE QuizID = 1 AND QuestionNo = 1 ORDER BY OptionNo;
    ROLLBACK;
    PRINT N'Rolled back, so the demo can run again.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

-- =====================================================================================
-- Learning cluster (B17): R11, a review needs started lessons; R21, progress stays in the course
-- of the enrollment; keep triggers, an enrollment never changes course or learner (50099).
-- =====================================================================================
PRINT N'=== Learning cluster: R11, R21 and the keep triggers ===';
PRINT N'--- Before: enrollments 1, 11, 15 and 17 with their progress and review ---';
SELECT e.EnrollmentID, e.LearnerID, e.CourseID, e.Status,
       (SELECT COUNT(*) FROM dbo.LESSON_PROGRESS AS lp WHERE lp.EnrollmentID = e.EnrollmentID) AS ProgressRows,
       (SELECT r.ReviewID FROM dbo.COURSE_REVIEW AS r WHERE r.EnrollmentID = e.EnrollmentID) AS ReviewID
FROM dbo.ENROLLMENT AS e
WHERE e.EnrollmentID IN (1, 11, 15, 17)
ORDER BY e.EnrollmentID;
GO

PRINT N'--- Blocked 1: every progress row of enrollment 15, which has review 11, is deleted ---';
BEGIN TRY
    BEGIN TRANSACTION;
    DELETE FROM dbo.LESSON_PROGRESS WHERE EnrollmentID = 15;
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Blocked 2: enrollment 1 (course 1) records progress on lesson 8 of course 2 ---';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.LESSON_PROGRESS (EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt)
    VALUES (1, 8, 'In Progress', 30, NULL);
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Blocked 3: enrollment 17 of learner 13 is moved from course 5 to course 4 ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.ENROLLMENT SET CourseID = 4 WHERE EnrollmentID = 17;
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Allowed: learner 18, who started course 2 (enrollment 11), reviews it ---';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.COURSE_REVIEW (Rating, Comment, CreatedAt, Status, EnrollmentID)
    VALUES (4.0, N'Good start, clear explanations.', '2026-10-30 09:00:00', 'Visible', 11);
    SELECT EnrollmentID, Rating, Comment, Status FROM dbo.COURSE_REVIEW WHERE EnrollmentID = 11;
    ROLLBACK;
    PRINT N'Rolled back, so the demo can run again.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

-- =====================================================================================
-- Interaction cluster (B18): R13, who may reply; R14, only an instructor of the course marks the
-- top answer (the acting user comes from SESSION_CONTEXT, decision D5); R25, the lesson of a
-- question is in the course of the asker.
-- =====================================================================================
PRINT N'=== Interaction cluster: R13, R14 and R25 ===';
PRINT N'--- Before: questions 3, 4 and 6 with their course and replies ---';
SELECT q.QuestionID, e.CourseID, q.EnrollmentID, q.LessonID,
       (SELECT STRING_AGG(CONCAT(N'reply ', r.ReplyNo, N' by user ', r.AuthorID, CASE WHEN r.IsTopAnswer = 1 THEN N' (top)' ELSE N'' END), N', ')
        FROM dbo.QUESTION_REPLY AS r WHERE r.QuestionID = q.QuestionID) AS Replies
FROM dbo.COURSE_QUESTION AS q
JOIN dbo.ENROLLMENT AS e ON e.EnrollmentID = q.EnrollmentID
WHERE q.QuestionID IN (3, 4, 6)
ORDER BY q.QuestionID;
GO

PRINT N'--- Blocked 1: learner 13, not enrolled in course 2, replies to question 3 ---';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.QUESTION_REPLY (QuestionID, ReplyNo, Body, CreatedAt, IsTopAnswer, Status, AuthorID)
    VALUES (3, 3, N'I think the answer is in module 2.', '2026-10-30 09:00:00', 0, 'Visible', 13);
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Blocked 2: learner 14 is signed in and marks reply 2 of question 4 as the top answer ---';
EXEC sys.sp_set_session_context @key = N'UserID', @value = 14;
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.QUESTION_REPLY SET IsTopAnswer = 1 WHERE QuestionID = 4 AND ReplyNo = 2;
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
EXEC sys.sp_set_session_context @key = N'UserID', @value = NULL;
GO

PRINT N'--- Blocked 3: question 6 of enrollment 16 (course 5) is made to refer to lesson 1 of course 1 ---';
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.COURSE_QUESTION SET LessonID = 1 WHERE QuestionID = 6;
    ROLLBACK;
    PRINT N'Not blocked (unexpected). Rolled back.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Blocked with error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
GO

PRINT N'--- Allowed: instructor 7, owner of course 3, is signed in and marks reply 1 of question 4 as the top answer ---';
EXEC sys.sp_set_session_context @key = N'UserID', @value = 7;
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.QUESTION_REPLY SET IsTopAnswer = 1 WHERE QuestionID = 4 AND ReplyNo = 1;
    SELECT QuestionID, ReplyNo, AuthorID, IsTopAnswer FROM dbo.QUESTION_REPLY WHERE QuestionID = 4 ORDER BY ReplyNo;
    ROLLBACK;
    PRINT N'Rolled back, so the demo can run again.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT CONCAT(N'Unexpected error ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
EXEC sys.sp_set_session_context @key = N'UserID', @value = NULL;
GO
