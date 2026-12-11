-- Serves: Assignment 2, section 1.1, triggers of the Courses cluster: R03, R04, R05, R20 (spec 6).
-- Author: role B, task B15 (written ahead by role A on 28 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Which statements can break each rule, and the trigger that checks them (spec 6, 5.5). The
-- declared halves live in 01-tables.sql: UX_TEACHES_R03_OneOwner (at most one owner) and
-- UX_TAGGED_WITH_R04_OnePrimary (at most one primary topic); the triggers add "at least one".
--
-- | Rule | Table              | Statement that can break it                                  | Trigger                                  |
-- | R03  | TEACHES            | UPDATE, DELETE while the course still exists                  | trg_TEACHES_R03_OwnerRequired            |
-- | R03  | COURSE             | INSERT or UPDATE of Status with anything but Draft            | trg_COURSE_R03_OwnerBeforeSubmit         |
-- | R04  | TAGGED_WITH        | INSERT, UPDATE, DELETE                                        | trg_TAGGED_WITH_R04_PrimaryRequired      |
-- | R05  | TAGGED_WITH        | INSERT, UPDATE, DELETE on a course with PublishedAt set       | trg_TAGGED_WITH_R05_LockedAfterLive      |
-- | R05  | COURSE             | UPDATE that clears or changes a PublishedAt already set       | trg_COURSE_R05_KeepPublishedAt           |
-- | R20  | COURSE             | INSERT or UPDATE that makes Status Live                       | trg_COURSE_R20_LiveNeedsApproval         |
-- | R20  | PUBLICATION_REVIEW | INSERT, UPDATE, DELETE on a course that is Live               | trg_PUBLICATION_REVIEW_R20_KeepApproval  |
--
-- Not checked because they cannot break the rule: INSERT on TEACHES (one more teacher never removes
-- the owner; a second owner is stopped by the unique index), UPDATE of other COURSE columns (owner,
-- topics and reviews stay the same). A course is inserted before any TEACHES row can refer to it,
-- so it has no owner at that moment: an INSERT is allowed only in Draft, which is what
-- usp_Course_Insert does before it adds the owner in the same transaction (data dictionary v1.9).
-- Deleting a Draft course cascades to TEACHES and TAGGED_WITH (decision D9); the R03, R04 and R05
-- triggers then find no COURSE row and let the cascade through, so usp_Course_Delete works.
-- To change the owner or the primary topic, set the new one and clear the old one in a single
-- UPDATE; two statements are blocked whichever comes first (spec 6).
-- Every trigger follows spec 5.5: AFTER, set based, no cursor, THROW without ROLLBACK, and the
-- message names the first row that breaks the rule.
GO

-- R03, TEACHES side: a course that still exists must keep one row with IsOwner = 1.
CREATE OR ALTER TRIGGER dbo.trg_TEACHES_R03_OwnerRequired
ON dbo.TEACHES AFTER UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @CourseID INT;
    SELECT TOP (1) @CourseID = d.CourseID
    FROM deleted AS d
    WHERE EXISTS (SELECT 1 FROM dbo.COURSE AS c WHERE c.CourseID = d.CourseID)
      AND NOT EXISTS (SELECT 1 FROM dbo.TEACHES AS t WHERE t.CourseID = d.CourseID AND t.IsOwner = 1)
    ORDER BY d.CourseID;
    IF @CourseID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R03: Course ', @CourseID,
            N' would have no owner. To change the owner, set the new owner and clear the old one in a single UPDATE.');
        THROW 50003, @Msg, 1;
    END
END;
GO

-- R03, COURSE side: a course without an owner stays in Draft, so every course that is sent for
-- review, published or unpublished has exactly one owner. An INSERT counts too, because a new
-- course has no owner yet and must therefore start in Draft.
CREATE OR ALTER TRIGGER dbo.trg_COURSE_R03_OwnerBeforeSubmit
ON dbo.COURSE AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(Status) RETURN;
    DECLARE @CourseID INT, @Status VARCHAR(20);
    SELECT TOP (1) @CourseID = i.CourseID, @Status = i.Status
    FROM inserted AS i
    WHERE i.Status <> 'Draft'
      AND NOT EXISTS (SELECT 1 FROM dbo.TEACHES AS t WHERE t.CourseID = i.CourseID AND t.IsOwner = 1)
    ORDER BY i.CourseID;
    IF @CourseID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CASE WHEN EXISTS (SELECT 1 FROM deleted)
            THEN CONCAT(N'R03: Course ', @CourseID, N' has no owner in TEACHES, so it cannot move from Draft to ',
                        @Status, N'. Add the owner first.')
            ELSE CONCAT(N'R03: Course ', @CourseID, N' has no owner in TEACHES, so it cannot be inserted as ',
                        @Status, N'. Insert it as Draft, add the owner, then change its status.') END;
        THROW 50003, @Msg, 1;
    END
END;
GO

-- R04: a course that has at least one topic has a primary one. Both inserted and deleted are read,
-- so moving the primary row to another course is caught on the course it leaves.
CREATE OR ALTER TRIGGER dbo.trg_TAGGED_WITH_R04_PrimaryRequired
ON dbo.TAGGED_WITH AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @CourseID INT, @TopicCount INT;
    SELECT TOP (1) @CourseID = x.CourseID, @TopicCount = n.TopicCount
    FROM (SELECT CourseID FROM inserted UNION SELECT CourseID FROM deleted) AS x
    CROSS APPLY (SELECT COUNT(*) AS TopicCount, SUM(CAST(tw.IsPrimary AS INT)) AS PrimaryCount
                 FROM dbo.TAGGED_WITH AS tw WHERE tw.CourseID = x.CourseID) AS n
    WHERE n.TopicCount > 0 AND n.PrimaryCount = 0
    ORDER BY x.CourseID;
    IF @CourseID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R04: Course ', @CourseID, N' has ', @TopicCount,
            N' topic(s) but no primary topic. Insert the topics of a course in one statement with exactly one primary, or change the primary in a single UPDATE.');
        THROW 50004, @Msg, 1;
    END
END;
GO

-- R05: once a course has been Live (PublishedAt is set, also after it is unpublished), its topics
-- are frozen. Rows on both sides of the statement count, so a topic row cannot be moved into or
-- out of such a course either.
CREATE OR ALTER TRIGGER dbo.trg_TAGGED_WITH_R05_LockedAfterLive
ON dbo.TAGGED_WITH AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @CourseID INT, @TopicID INT, @PublishedAt DATETIME2(0);
    SELECT TOP (1) @CourseID = c.CourseID, @TopicID = x.TopicID, @PublishedAt = c.PublishedAt
    FROM (SELECT TopicID, CourseID FROM inserted UNION ALL SELECT TopicID, CourseID FROM deleted) AS x
    JOIN dbo.COURSE AS c ON c.CourseID = x.CourseID
    WHERE c.PublishedAt IS NOT NULL
    ORDER BY c.CourseID, x.TopicID;
    IF @CourseID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R05: Course ', @CourseID, N' has been Live since ',
            CONVERT(NVARCHAR(16), @PublishedAt, 120), N', so its topics cannot change (topic ', @TopicID, N').');
        THROW 50005, @Msg, 1;
    END
END;
GO

-- R05, COURSE side: PublishedAt is the mark that a course has been Live, and the R05 trigger on
-- TAGGED_WITH relies on it. Once set it stays as it is (spec 8.1.3: PublishedAt keeps the day the
-- course first went Live), so a Live or Unpublished course cannot be set back to Draft with
-- PublishedAt cleared to free its topics (data dictionary v1.10). Setting it the first time, from
-- NULL, is how a course goes Live and stays allowed.
CREATE OR ALTER TRIGGER dbo.trg_COURSE_R05_KeepPublishedAt
ON dbo.COURSE AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(PublishedAt) RETURN;
    DECLARE @CourseID INT, @OldPublishedAt DATETIME2(0), @NewPublishedAt DATETIME2(0);
    SELECT TOP (1) @CourseID = i.CourseID, @OldPublishedAt = d.PublishedAt, @NewPublishedAt = i.PublishedAt
    FROM inserted AS i
    JOIN deleted AS d ON d.CourseID = i.CourseID
    WHERE d.PublishedAt IS NOT NULL AND (i.PublishedAt IS NULL OR i.PublishedAt <> d.PublishedAt)
    ORDER BY i.CourseID;
    IF @CourseID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R05: Course ', @CourseID, N' has been Live since ',
            CONVERT(NVARCHAR(16), @OldPublishedAt, 120), N', so its PublishedAt cannot be cleared or changed (new value ',
            COALESCE(CONVERT(NVARCHAR(16), @NewPublishedAt, 120), N'NULL'), N') and its topics stay frozen.');
        THROW 50005, @Msg, 1;
    END
END;
GO

-- R20, COURSE side: a course becomes Live only when its latest publication review is Approved.
-- The latest review has the greatest SubmittedAt, then the greatest PublicationReviewID (spec 6).
CREATE OR ALTER TRIGGER dbo.trg_COURSE_R20_LiveNeedsApproval
ON dbo.COURSE AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(Status) RETURN;
    DECLARE @CourseID INT, @ReviewID INT, @Decision VARCHAR(20);
    SELECT TOP (1) @CourseID = i.CourseID, @ReviewID = lr.PublicationReviewID, @Decision = lr.Decision
    FROM inserted AS i
    LEFT JOIN deleted AS d ON d.CourseID = i.CourseID
    OUTER APPLY (SELECT TOP (1) pr.PublicationReviewID, pr.Decision
                 FROM dbo.PUBLICATION_REVIEW AS pr
                 WHERE pr.CourseID = i.CourseID
                 ORDER BY pr.SubmittedAt DESC, pr.PublicationReviewID DESC) AS lr
    WHERE i.Status = 'Live'
      AND (d.CourseID IS NULL OR d.Status <> 'Live')
      AND (lr.Decision IS NULL OR lr.Decision <> 'Approved')
    ORDER BY i.CourseID;
    IF @CourseID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R20: Course ', @CourseID, N' cannot be Live: ',
            CASE WHEN @ReviewID IS NULL THEN N'it has no publication review.'
                 ELSE CONCAT(N'its latest publication review ', @ReviewID, N' is ',
                             CASE WHEN @Decision IS NULL THEN N'not decided yet' ELSE @Decision END, N', not Approved.') END);
        THROW 50020, @Msg, 1;
    END
END;
GO

-- R20, PUBLICATION_REVIEW side: while a course is Live, no new submission, change or deletion may
-- leave it with a latest review that is not Approved. Courses on both sides of the statement count.
CREATE OR ALTER TRIGGER dbo.trg_PUBLICATION_REVIEW_R20_KeepApproval
ON dbo.PUBLICATION_REVIEW AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @CourseID INT, @ReviewID INT, @Decision VARCHAR(20);
    SELECT TOP (1) @CourseID = c.CourseID, @ReviewID = lr.PublicationReviewID, @Decision = lr.Decision
    FROM (SELECT CourseID FROM inserted UNION SELECT CourseID FROM deleted) AS x
    JOIN dbo.COURSE AS c ON c.CourseID = x.CourseID AND c.Status = 'Live'
    OUTER APPLY (SELECT TOP (1) pr.PublicationReviewID, pr.Decision
                 FROM dbo.PUBLICATION_REVIEW AS pr
                 WHERE pr.CourseID = c.CourseID
                 ORDER BY pr.SubmittedAt DESC, pr.PublicationReviewID DESC) AS lr
    WHERE lr.Decision IS NULL OR lr.Decision <> 'Approved'
    ORDER BY c.CourseID;
    IF @CourseID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R20: Course ', @CourseID, N' is Live, so its latest publication review must stay Approved, but after this change ',
            CASE WHEN @ReviewID IS NULL THEN N'it would have no review.'
                 ELSE CONCAT(N'the latest is review ', @ReviewID, N', which is ',
                             CASE WHEN @Decision IS NULL THEN N'not decided yet' ELSE @Decision END, N'.') END,
            N' Unpublish the course before sending it for review again.');
        THROW 50020, @Msg, 1;
    END
END;
GO
