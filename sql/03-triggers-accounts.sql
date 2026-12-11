-- Serves: Assignment 2, section 1.1, triggers of the Accounts cluster: R07, R16 (spec 6).
-- Author: role A, task B14 (name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Which statements can break each rule, and the trigger that checks them (spec 6, 5.5).
--
-- | Rule | Table                  | Statement that can break it                         | Trigger                                       |
-- | R07  | PUBLICATION_REVIEW     | INSERT; UPDATE of ReviewerID or CourseID            | trg_PUBLICATION_REVIEW_R07_ReviewerNotTeaching |
-- | R07  | TEACHES                | INSERT; UPDATE of InstructorID or CourseID          | trg_TEACHES_R07_NotReviewer                   |
-- | R16  | INSTRUCTOR             | INSERT; UPDATE of UserID                            | trg_INSTRUCTOR_R16_Approved                   |
-- | R16  | INSTRUCTOR_APPLICATION | UPDATE of Status or ApplicantID; DELETE              | trg_INSTRUCTOR_APPLICATION_R16_KeepApproved   |
--
-- Not checked because they cannot break the rule: DELETE on PUBLICATION_REVIEW or TEACHES (fewer
-- pairs to compare), DELETE on INSTRUCTOR (the rule only speaks about existing instructors) and
-- INSERT on INSTRUCTOR_APPLICATION (a new row only adds applications).
-- Every trigger follows spec 5.5: AFTER, set based, no cursor, THROW without ROLLBACK, and the
-- message names the first row that breaks the rule. Each trigger checks every row the statement
-- touched, so a statement that changes several rows is stopped when any one of them is wrong.
GO

-- R07: an administrator must not evaluate a publication review of a course they teach.
-- PUBLICATION_REVIEW side: the reviewer of a written row must have no TEACHES row of its course.
CREATE OR ALTER TRIGGER dbo.trg_PUBLICATION_REVIEW_R07_ReviewerNotTeaching
ON dbo.PUBLICATION_REVIEW AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ReviewID INT, @ReviewerID INT, @CourseID INT;
    SELECT TOP (1) @ReviewID = i.PublicationReviewID, @ReviewerID = i.ReviewerID, @CourseID = i.CourseID
    FROM inserted AS i
    WHERE i.ReviewerID IS NOT NULL
      AND EXISTS (SELECT 1 FROM dbo.TEACHES AS t WHERE t.InstructorID = i.ReviewerID AND t.CourseID = i.CourseID)
    ORDER BY i.PublicationReviewID;
    IF @ReviewID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R07: Administrator ', @ReviewerID, N' teaches course ', @CourseID,
            N', so they cannot evaluate publication review ', @ReviewID, N' of that course.');
        THROW 50007, @Msg, 1;
    END
END;
GO

-- R07, TEACHES side: an administrator who already evaluated a review of a course cannot start
-- teaching it later, otherwise the rule would break through the back door.
CREATE OR ALTER TRIGGER dbo.trg_TEACHES_R07_NotReviewer
ON dbo.TEACHES AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @InstructorID INT, @CourseID INT, @ReviewID INT;
    SELECT TOP (1) @InstructorID = i.InstructorID, @CourseID = i.CourseID, @ReviewID = pr.PublicationReviewID
    FROM inserted AS i
    JOIN dbo.PUBLICATION_REVIEW AS pr ON pr.ReviewerID = i.InstructorID AND pr.CourseID = i.CourseID
    ORDER BY i.CourseID, i.InstructorID, pr.PublicationReviewID;
    IF @InstructorID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R07: Administrator ', @InstructorID, N' evaluated publication review ', @ReviewID,
            N' of course ', @CourseID, N', so they cannot teach that course.');
        THROW 50007, @Msg, 1;
    END
END;
GO

-- R16: every instructor has at least one approved application of the same account.
-- INSTRUCTOR side: a new instructor row needs an approved application already in place, which is
-- why 09-data-1-accounts.sql inserts applications before instructors (spec 7.1).
CREATE OR ALTER TRIGGER dbo.trg_INSTRUCTOR_R16_Approved
ON dbo.INSTRUCTOR AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @UserID INT;
    SELECT TOP (1) @UserID = i.UserID
    FROM inserted AS i
    WHERE NOT EXISTS (SELECT 1 FROM dbo.INSTRUCTOR_APPLICATION AS a
                      WHERE a.ApplicantID = i.UserID AND a.Status = 'Approved')
    ORDER BY i.UserID;
    IF @UserID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R16: User ', @UserID,
            N' has no approved instructor application, so the account cannot become an instructor.');
        THROW 50016, @Msg, 1;
    END
END;
GO

-- R16, INSTRUCTOR_APPLICATION side: an approved application that is rejected, deleted or moved to
-- another account must not take away the last approved application of an instructor. Only rows
-- that were Approved before the statement matter, and they all appear in deleted.
CREATE OR ALTER TRIGGER dbo.trg_INSTRUCTOR_APPLICATION_R16_KeepApproved
ON dbo.INSTRUCTOR_APPLICATION AFTER UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @UserID INT, @ApplicationID INT;
    SELECT TOP (1) @UserID = d.ApplicantID, @ApplicationID = d.ApplicationID
    FROM deleted AS d
    WHERE d.Status = 'Approved'
      AND EXISTS (SELECT 1 FROM dbo.INSTRUCTOR AS ins WHERE ins.UserID = d.ApplicantID)
      AND NOT EXISTS (SELECT 1 FROM dbo.INSTRUCTOR_APPLICATION AS a
                      WHERE a.ApplicantID = d.ApplicantID AND a.Status = 'Approved')
    ORDER BY d.ApplicantID, d.ApplicationID;
    IF @UserID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R16: Instructor ', @UserID, N' would have no approved instructor application left after this change to application ',
            @ApplicationID, N'.');
        THROW 50016, @Msg, 1;
    END
END;
GO
