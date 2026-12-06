# Part 4: Physical database design

The relational schema of Part 3 is implemented on Microsoft SQL Server 2022, Developer edition, in a database named `U0Learning`. The scripts are in `btl2/sql/`. They run in the order of their file names, so tables come first, then views and triggers, then procedures and functions, and the sample data comes last.

## 4.1 Database creation and data constraints

### 4.1.1 Creating tables

The script `01-tables.sql` creates the 25 tables of Part 3. Table names, column names and NULL rules are the same as in the relational schema. Only the data types change, as Table 4.1 shows.

Table 4.1: Data types used on SQL Server

| Type in Part 3 | SQL Server type | Columns | Reason |
| --- | --- | --- | --- |
| INT, surrogate key | `INT IDENTITY(1,1)` | The 12 surrogate keys, such as CourseID | The server assigns the next key |
| VARCHAR, text typed by people | `NVARCHAR(n)` | Titles, names, languages, option texts | Vietnamese names need Unicode |
| VARCHAR, fixed codes | `VARCHAR(n)` | Email, every Status, Level, ContentType, QuizType | These values use ASCII only |
| TEXT | `NVARCHAR(MAX)` | Description, Biography, Notes, Feedback, Body, Comment | TEXT is deprecated |
| TIMESTAMP | `DATETIME2(0)` | Every column whose name ends with At | TIMESTAMP is a row version on SQL Server |
| BOOLEAN | `BIT` | Every column whose name starts with Is | SQL Server has no BOOLEAN type |

The schema differs from Part 3 in two tables. QUIZ_ATTEMPT stores Score and Passed as columns, because Section 4.4.2 computes these two derived attributes with triggers. QUIZ_ATTEMPT also has a unique key on (AttemptID, QuizID). The foreign key of SELECTS references this pair instead of AttemptID alone, which enforces constraint 23.

Listing 4.1 shows two of the 25 tables. COURSE is the table that Sections 4.3 and 5.1 manage. TEACHES shows a cascading foreign key and a filtered unique index. The other tables follow the same pattern and are omitted to keep the report short.

Listing 4.1: The tables COURSE and TEACHES in `01-tables.sql`

```sql
CREATE TABLE dbo.COURSE (
    CourseID        INT IDENTITY(1,1) NOT NULL,
    Title           NVARCHAR(120) NOT NULL,
    Subtitle        NVARCHAR(160) NULL,
    Description     NVARCHAR(MAX) NULL,
    Level           VARCHAR(20)   NULL,
    Language        NVARCHAR(40)  NOT NULL,
    Status          VARCHAR(20)   NOT NULL,
    CreatedAt       DATETIME2(0)  NOT NULL,
    PublishedAt     DATETIME2(0)  NULL,
    CategoryID      INT           NOT NULL,
    CONSTRAINT PK_COURSE PRIMARY KEY (CourseID),
    CONSTRAINT FK_COURSE_CATEGORY FOREIGN KEY (CategoryID) REFERENCES dbo.CATEGORY (CategoryID),
    CONSTRAINT CK_COURSE_Level CHECK (Level IN ('Beginner', 'Intermediate', 'Expert', 'All Levels')),
    CONSTRAINT CK_COURSE_Status CHECK (Status IN ('Draft', 'In Review', 'Needs Fixes', 'Live', 'Unpublished')),
    CONSTRAINT CK_COURSE_TitleNotBlank CHECK (LEN(TRIM(Title)) > 0),
    CONSTRAINT CK_COURSE_PublishedAt CHECK (PublishedAt IS NULL OR PublishedAt >= CreatedAt),
    CONSTRAINT CK_COURSE_LivePublishedAt CHECK (
        (Status IN ('Live', 'Unpublished') AND PublishedAt IS NOT NULL)
        OR (Status NOT IN ('Live', 'Unpublished') AND PublishedAt IS NULL))
);

CREATE TABLE dbo.TEACHES (
    InstructorID    INT           NOT NULL,
    CourseID        INT           NOT NULL,
    AssignedAt      DATETIME2(0)  NOT NULL,
    IsOwner         BIT           NOT NULL,
    IsVisible       BIT           NOT NULL,
    CONSTRAINT PK_TEACHES PRIMARY KEY (InstructorID, CourseID),
    CONSTRAINT FK_TEACHES_INSTRUCTOR FOREIGN KEY (InstructorID) REFERENCES dbo.INSTRUCTOR (UserID),
    CONSTRAINT FK_TEACHES_COURSE FOREIGN KEY (CourseID) REFERENCES dbo.COURSE (CourseID) ON DELETE CASCADE,
    INDEX UX_TEACHES_R03_OneOwner UNIQUE NONCLUSTERED (CourseID) WHERE IsOwner = 1
);
```

### 4.1.2 Data constraints

The 25 tables declare 25 primary keys, 34 foreign keys, 40 CHECK constraints, 8 UNIQUE constraints and 4 filtered unique indexes. Every value set of Section 1.2.2 is a CHECK constraint on its column. Further CHECK constraints keep dates in order, numbers positive and the email format valid.

Foreign keys take no action on delete, so a row that other rows still reference cannot be deleted. Four foreign keys to COURSE cascade instead, because their rows have no meaning without the course. They belong to COURSE_LEARNING_OUTCOME, COURSE_REQUIREMENT, TAGGED_WITH and TEACHES.

### 4.1.3 Semantic constraints

All 25 semantic constraints of Section 1.3 are enforced in the database. A constraint is declared in the table definition whenever a CHECK constraint, a UNIQUE constraint, a filtered unique index or a foreign key can express it. A trigger is used only for the part that no declaration can express. Table 4.2 gives the result. Eight constraints are fully declared, six are split between a declaration and triggers, and eleven need triggers only.

Table 4.2: How each semantic constraint of Section 1.3 is enforced

| No. | Constraint | Declared in the table definition | Triggers |
| --- | --- | --- | --- |
| 1 | Application review independence | `CK_INSTRUCTOR_APPLICATION_R01_NotSelfDecided` | None |
| 2 | Pending application limit | `UX_INSTRUCTOR_APPLICATION_R02_OnePending`, a filtered unique index | None |
| 3 | Course ownership | `UX_TEACHES_R03_OneOwner` for at most one owner | `trg_TEACHES_R03_OwnerRequired` and `trg_COURSE_R03_OwnerBeforeSubmit` for at least one owner |
| 4 | Topic assignment | `UX_TAGGED_WITH_R04_OnePrimary` for at most one primary topic | `trg_TAGGED_WITH_R04_PrimaryRequired` for at least one |
| 5 | Topic preservation | `CK_COURSE_LivePublishedAt`, which keeps PublishedAt set exactly when the course is Live or Unpublished | `trg_TAGGED_WITH_R05_LockedAfterLive` for the topics, `trg_COURSE_R05_KeepPublishedAt` so that PublishedAt is never cleared |
| 6 | Publication requirements | None | The four triggers of Section 4.4.1 |
| 7 | Publication review independence | None | `trg_PUBLICATION_REVIEW_R07_ReviewerNotTeaching`, `trg_TEACHES_R07_NotReviewer` |
| 8 | Question option validity | `PK_ANSWER_OPTION` and `CK_ANSWER_OPTION_R08_MaxFive` for at most five options | `trg_ANSWER_OPTION_R08_OptionRules` and `trg_QUIZ_QUESTION_R08_TypeChange` for the number of correct options |
| 9 | Multiple choice selection limit | None | `trg_SELECTS_R09_SingleChoice`, `trg_QUIZ_QUESTION_R09_TypeChange` |
| 10 | Enrollment uniqueness | `UQ_ENROLLMENT_R10_LearnerCourse` | None |
| 11 | Course review eligibility | None | `trg_COURSE_REVIEW_R11_Started`, `trg_LESSON_PROGRESS_R11_KeepStarted` |
| 12 | Rating validity | `CK_COURSE_REVIEW_R12_Rating` | None |
| 13 | Reply author eligibility | None | `trg_QUESTION_REPLY_R13_AuthorEligible` |
| 14 | Top answer selection | `UX_QUESTION_REPLY_R14_OneTop` for at most one top answer | `trg_QUESTION_REPLY_R14_MarkedByInstructor` for who may choose it |
| 15 | Content ordering | `UQ_LESSON_R15_Order` and `UQ_QUIZ_R15_Order` inside each table | `trg_LESSON_R15_OrderVsQuiz` and `trg_QUIZ_R15_OrderVsLesson` between the two tables |
| 16 | Instructor qualification | None | `trg_INSTRUCTOR_R16_Approved`, `trg_INSTRUCTOR_APPLICATION_R16_KeepApproved` |
| 17 | Application decision consistency | `CK_INSTRUCTOR_APPLICATION_R17_Decision` | None |
| 18 | Publication review assignment | `CK_PUBLICATION_REVIEW_R18_Processed` | None |
| 19 | Practice test attribute consistency | `CK_QUIZ_R19_PracticeTestFields` | None |
| 20 | Publication approval consistency | None | `trg_COURSE_R20_LiveNeedsApproval`, `trg_PUBLICATION_REVIEW_R20_KeepApproval` |
| 21 | Lesson progress consistency | None | `trg_LESSON_PROGRESS_R21_SameCourse` |
| 22 | Quiz attempt consistency | None | `trg_QUIZ_ATTEMPT_R22_SameCourse` |
| 23 | Answer selection consistency | `UQ_QUIZ_ATTEMPT_R23_AttemptQuiz` and the composite foreign key `FK_SELECTS_QUIZ_ATTEMPT_R23` | None |
| 24 | Related lesson consistency | None | `trg_QUIZ_QUESTION_R24_RelatedLesson` |
| 25 | Course question consistency | None | `trg_COURSE_QUESTION_R25_SameCourse` |
| 21 to 25 | A lesson, quiz or enrollment keeps its course | None | `trg_LESSON_KeepCourse`, `trg_QUIZ_KeepCourse`, `trg_ENROLLMENT_KeepCourse` |
| 13, 14, 25 | A course question keeps its course | None | `trg_COURSE_QUESTION_KeepCourse` |

The last two rows close the other side of constraints 13, 14 and 21 to 25. Those constraints compare two paths to one course. Moving a lesson, a quiz, an enrollment or a course question to another course would break them without touching the checked table.

The filtered unique indexes enforce the "at most one" half of constraints 2, 3, 4 and 14 without a trigger. For example, `UX_TEACHES_R03_OneOwner` in Listing 4.1 is unique on CourseID only among the rows where IsOwner is 1.

Every trigger follows the same pattern. It is an AFTER trigger that runs once for the whole statement. It reads the `inserted` and `deleted` tables as sets and uses no cursor. It raises an error with THROW and never issues ROLLBACK itself. The error number is 50000 plus the constraint number, and the message names the first row that breaks the rule. The four triggers of the last two rows share error 50099. Listing 4.2 shows one of the 33 triggers that enforce constraints.

Listing 4.2: A trigger of constraint 3 in `03-triggers-courses.sql`

```sql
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
```

### 4.1.4 Execution results

Figure 4.1 shows the result of building the database from the scripts. The counts are read from the system catalog of `U0Learning`. Figure 4.2 shows part of the constraint demonstration, in which each statement that breaks a rule is blocked with its own error number and message.

![Figure 4.1: Building the database and counting its tables, constraints and rows](../hinh/B05-1-dung-dem-bang.png)

![Figure 4.2: Demonstration of constraints 3, 4, 5 and 20](../hinh/B15-2-demo-r03-r04-r05-r20.png)

The group also wrote test files for the table definitions and for every trigger script. Each of the 25 constraints has at least one test case that must be blocked and one that must pass.

## 4.2 Sample data

### 4.2.1 Commands for inserting values into tables

The six scripts `09-data-1-accounts.sql` to `09-data-6-interaction.sql` insert the sample data with INSERT statements. They run while every constraint and trigger is enabled. A script that loads without error therefore shows that the triggers accept valid business data.

The data follows the real life cycle of a course. Listing 4.3 shows course 1. It is inserted as a Draft, receives its owner and content, is sent for review, is approved by an administrator, and only then is set to Live. Inserting the course as Live in one step would break constraint 20.

Listing 4.3: Part of `09-data-2-courses.sql`, abridged to course 1; comments mark the omitted statements

```sql
SET IDENTITY_INSERT dbo.COURSE ON;
INSERT INTO dbo.COURSE (CourseID, Title, Subtitle, Description, Level, Language, Status, CreatedAt, PublishedAt, CategoryID) VALUES
    (1, N'SQL Server for Beginners', N'Write your first queries on a real database',
        N'Install SQL Server, create tables and answer business questions with SELECT, JOIN and GROUP BY.',
        'Beginner', N'English', 'Draft', '2026-09-05 08:00:00', NULL, 5);
    -- courses 2 to 8 omitted
SET IDENTITY_INSERT dbo.COURSE OFF;

-- omitted: the owner in TEACHES, the topics, learning outcomes, modules and lessons of the course

INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, CourseID) VALUES (1, '2026-09-06 09:00:00', 1);
UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 1;
UPDATE dbo.PUBLICATION_REVIEW SET Decision = 'Approved', Feedback = N'Clear and complete.', ReviewedAt = '2026-09-07 09:00:00', ReviewerID = 2 WHERE PublicationReviewID = 1;
UPDATE dbo.COURSE SET Status = 'Live', PublishedAt = '2026-09-07 10:00:00' WHERE CourseID = 1;
```

Apart from the dates of birth, all dates are fixed values between September and October 2026, so every rebuild gives the same data. Surrogate keys are inserted explicitly, so tests and demonstrations can refer to known rows.

### 4.2.2 Execution results

Every table has at least five rows, and the 25 tables hold 496 rows in total. Table 4.3 gives the number of rows of each table, which Figure 4.1 also shows.

Table 4.3: Number of rows in each table

| Script | Tables and number of rows |
| --- | --- |
| `09-data-1-accounts.sql` | USER_ACCOUNT 18, ADMINISTRATOR 5, INSTRUCTOR 5, LEARNER 10, INSTRUCTOR_APPLICATION 9 |
| `09-data-2-courses.sql` | CATEGORY 7, TOPIC 10, COURSE 8, COURSE_LEARNING_OUTCOME 31, COURSE_REQUIREMENT 8, TAGGED_WITH 15, TEACHES 10, PUBLICATION_REVIEW 10, MODULE 16, LESSON 43 |
| `09-data-3-quizzes.sql` | QUIZ 10, QUIZ_QUESTION 23, ANSWER_OPTION 93 |
| `09-data-4-learning.sql` | ENROLLMENT 17, LESSON_PROGRESS 65, COURSE_REVIEW 12 |
| `09-data-5-attempts.sql` | QUIZ_ATTEMPT 14, SELECTS 41 |
| `09-data-6-interaction.sql` | COURSE_QUESTION 6, QUESTION_REPLY 10 |

The eight courses cover all five values of Status, so each rule of the publication process has data to act on. Table 4.4 lists them.

Table 4.4: The eight sample courses

| CourseID | Title | Status | Lessons | Video minutes | Learning outcomes | Enrollments |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | SQL Server for Beginners | Live | 7 | 50 | 5 | 6 |
| 2 | Python Data Analysis | Live | 6 | 42 | 4 | 5 |
| 3 | React Web Apps | Live | 6 | 34 | 4 | 3 |
| 4 | Agile with Scrum | Live | 5 | 16 | 4 | 1 |
| 5 | Node.js REST APIs | Unpublished | 6 | 34 | 4 | 2 |
| 6 | Machine Learning Basics | In Review | 5 | 27 | 4 | 0 |
| 7 | Mobile Apps with Flutter | Needs Fixes | 5 | 21 | 4 | 0 |
| 8 | Intro to Project Management | Draft | 3 | 10 | 2 | 0 |

## 4.3 Data manipulation procedures

Three stored procedures insert, update and delete rows of COURSE, and the application writes to this table only through them. Each procedure checks its input in a fixed order and stops at the first problem. It raises that problem with THROW, using a separate error number and a message that names the missing parameter or states the offending value.

Text parameters are declared NVARCHAR(4000) although the columns are shorter. A parameter of 120 characters would silently cut a longer title, and the length check would never see it.

`usp_Course_Insert` creates a course in Draft. In the same transaction it adds the creating instructor to TEACHES as the owner, so a course never exists without an owner (constraint 3). `usp_Course_Update` overwrites the columns it receives. Any instructor who teaches the course may edit its content, but only the owner may change its status. The checks that both procedures share are kept in one helper procedure, `usp_Course_CheckFields`, so they always apply the same rules. Table 4.5 lists the checks of both procedures in the order they run.

Table 4.5: Checks of `usp_Course_Insert` and `usp_Course_Update`

| Error | Procedure | Condition | Message |
| --- | --- | --- | --- |
| 51020 | Update | No course is given; the course does not exist | `Course ID is required.`; `Course {id} does not exist.` |
| 51012 | Update | No acting instructor is given; the acting instructor does not teach the course | `An acting instructor is required to edit course {id}.`; `Instructor {id} does not teach course {id}.` |
| 51021 | Update | The course is In Review | `Course {id} is in review and cannot be edited until an administrator decides.` |
| 51001 | Both | The title is missing or blank | `Course title is required.` |
| 51002 | Both | The title has fewer than 5 or more than 120 characters | `Course title must be 5 to 120 characters (got {n}).` |
| 51003 | Both | The subtitle has more than 160 characters | `Course subtitle must be at most 160 characters (got {n}).` |
| 51004 | Both | The level is outside its value set | `Level '{v}' is not valid. Use Beginner, Intermediate, Expert or All Levels.` |
| 51005 | Both | The language is blank; the language is longer than 40 characters | `Course language is required.`; `Course language must be at most 40 characters (got {n}).` |
| 51006 | Both | No category is given; the category does not exist | `Course category is required. Choose a subcategory.`; `Category {id} does not exist.` |
| 51007 | Both | The category is a top-level category | `Category '{name}' is a top-level category. Choose one of its subcategories.` |
| 51010 | Insert | No owner is given; the owner is not an instructor | `Course owner is required.`; `User {id} is not an instructor.` |
| 51011 | Insert | The account of the owner is not Active | `Instructor {id} cannot create courses while the account is {status}.` |
| 51008 | Both | The owner already has a course with this title | `Instructor {id} already owns a course titled '{title}'.` |
| 51022 | Update | No status is given; the status is outside its value set | `Course status is required.`; `Status '{v}' is not valid. Use Draft, In Review, Needs Fixes, Live or Unpublished.` |
| 51013 | Update | A co-instructor tries to change the status | `Only the owner of course {id} can change its status.` |
| 51023 | Update | The status change is not an allowed move | `Course {id} cannot move from {old} to {new}. Allowed: {list}.` |

The allowed moves follow the publication process. A Draft or Needs Fixes course may go to In Review, a Live course may go to Unpublished, and an Unpublished course may go back to Live. Sending a course for review also adds an open PUBLICATION_REVIEW row. The triggers of constraints 6 and 20 then check the course, and their errors reach the caller with their own numbers.

`usp_Course_Delete` exists so that an instructor can clear a draft that was abandoned or created by mistake. Only the owner may delete, and only a Draft course that has no learner and no publication review. A course with enrollments carries the learning history, reviews and questions of other people. A course with publication reviews carries the record of what the administrators decided. Neither may be deleted, and an instructor who wants a Live course out of the catalogue unpublishes it instead. Table 4.6 lists the checks, and Listing 4.4 shows the procedure.

Table 4.6: Checks of `usp_Course_Delete`

| Error | Condition | Message |
| --- | --- | --- |
| 51030 | No course is given; the course does not exist | `Course ID is required.`; `Course {id} does not exist.` |
| 51034 | The acting instructor is not the owner | `Only the owner of course {id} can delete it.` |
| 51032 | The course has enrollments | `Course {id} has {n} enrollments. A course with learners cannot be deleted.` |
| 51033 | The course has publication reviews | `Course {id} has {n} publication reviews in its history and cannot be deleted.` |
| 51031 | The course is not Draft | `Course {id} is {status}. Only Draft courses can be deleted; unpublish a Live course instead.` |

Listing 4.4: The procedure `usp_Course_Delete` in `06-proc-2-1.sql`

```sql
CREATE OR ALTER PROCEDURE dbo.usp_Course_Delete @CourseID INT, @ActorInstructorID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @Msg NVARCHAR(2048), @Status VARCHAR(20), @Count INT;

    IF @CourseID IS NULL
    BEGIN
        ;THROW 51030, N'Course ID is required.', 1;
    END
    SELECT @Status = Status FROM dbo.COURSE WHERE CourseID = @CourseID;
    IF @Status IS NULL
    BEGIN
        SET @Msg = CONCAT(N'Course ', @CourseID, N' does not exist.');
        THROW 51030, @Msg, 1;
    END
    IF @ActorInstructorID IS NULL
       OR NOT EXISTS (SELECT 1 FROM dbo.TEACHES
                      WHERE CourseID = @CourseID AND InstructorID = @ActorInstructorID AND IsOwner = 1)
    BEGIN
        SET @Msg = CONCAT(N'Only the owner of course ', @CourseID, N' can delete it.');
        THROW 51034, @Msg, 1;
    END
    SELECT @Count = COUNT(*) FROM dbo.ENROLLMENT WHERE CourseID = @CourseID;
    IF @Count > 0
    BEGIN
        SET @Msg = CONCAT(N'Course ', @CourseID, N' has ', @Count, N' enrollments. A course with learners cannot be deleted.');
        THROW 51032, @Msg, 1;
    END
    SELECT @Count = COUNT(*) FROM dbo.PUBLICATION_REVIEW WHERE CourseID = @CourseID;
    IF @Count > 0
    BEGIN
        SET @Msg = CONCAT(N'Course ', @CourseID, N' has ', @Count, N' publication reviews in its history and cannot be deleted.');
        THROW 51033, @Msg, 1;
    END
    IF @Status <> 'Draft'
    BEGIN
        SET @Msg = CONCAT(N'Course ', @CourseID, N' is ', @Status, N'. Only Draft courses can be deleted; unpublish a Live course instead.');
        THROW 51031, @Msg, 1;
    END

    BEGIN TRY
        BEGIN TRANSACTION;
        DELETE o FROM dbo.ANSWER_OPTION AS o JOIN dbo.QUIZ AS q ON q.QuizID = o.QuizID WHERE q.CourseID = @CourseID;
        DELETE n FROM dbo.QUIZ_QUESTION AS n JOIN dbo.QUIZ AS q ON q.QuizID = n.QuizID WHERE q.CourseID = @CourseID;
        DELETE FROM dbo.QUIZ WHERE CourseID = @CourseID;
        DELETE FROM dbo.LESSON WHERE CourseID = @CourseID;
        DELETE FROM dbo.MODULE WHERE CourseID = @CourseID;
        DELETE FROM dbo.COURSE WHERE CourseID = @CourseID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
```

The script `demo-2-1.sql` calls the three procedures on the sample data, as in Listing 4.5. Figures 4.3 and 4.4 show the output. Each blocked call returns its own error number and message, and step 5 shows the error of the trigger for constraint 6 passing through the procedure.

Listing 4.5: Calls from `demo-2-1.sql`

```sql
EXEC dbo.usp_Course_Insert @Title = N'  Database Design in Practice  ', @Subtitle = N'From requirements to tables',
    @Level = 'Intermediate', @Language = N'English', @CategoryID = 5, @OwnerInstructorID = 6, @NewCourseID = @id OUTPUT;
EXEC dbo.usp_Course_Update 5, 7, N'Node.js REST APIs', N'Design and build an API with Express', NULL, 'Intermediate', N'English', 3, 'Live';
EXEC dbo.usp_Course_Delete 8, 9;
```

![Figure 4.3: Demonstration of the procedures, steps 1 to 5](../hinh/B21-2-demo-2-1-buoc-1-5.png)

![Figure 4.4: Demonstration of the procedures, steps 6 to 9](../hinh/B21-3-demo-2-1-buoc-6-9.png)

## 4.4 Triggers

### 4.4.1 Trigger for a business constraint: publication requirements

Constraint 6 needs triggers because it counts rows in other tables. A course that is submitted for publication review must have at least 5 lessons, at least 15 minutes of video lessons and at least 4 learning outcomes. A CHECK constraint sees only one row of one table, so it cannot count lessons or outcomes.

The group enforces the rule during the whole time a course is In Review or Live, not only at the moment of submission. Otherwise an instructor could submit a complete course and delete lessons right afterwards. Table 4.7 lists every DML statement that can break the rule and the trigger that checks it.

Table 4.7: Statements that can violate constraint 6

| Table | Statement | Why it can violate the constraint | Trigger |
| --- | --- | --- | --- |
| COURSE | UPDATE of Status to In Review or Live, or INSERT with that Status | A course that is not ready reaches a status that requires it | `trg_COURSE_R06_PublicationRequirements` |
| PUBLICATION_REVIEW | INSERT, or UPDATE of CourseID | A course that is not ready is submitted | `trg_PUBLICATION_REVIEW_R06_PublicationRequirements` |
| LESSON | DELETE | A course In Review or Live drops below 5 lessons or 15 video minutes | `trg_LESSON_R06_PublicationRequirements` |
| LESSON | UPDATE of DurationMinutes, ContentType, CourseID or ModuleNo | Video minutes decrease, a video becomes an article, or a lesson moves away | `trg_LESSON_R06_PublicationRequirements` |
| COURSE_LEARNING_OUTCOME | DELETE or UPDATE | A course In Review or Live drops below 4 outcomes | `trg_COURSE_LEARNING_OUTCOME_R06_PublicationRequirements` |

Three statements need no trigger. An INSERT on LESSON or COURSE_LEARNING_OUTCOME only increases the numbers. A DELETE on MODULE is blocked by a foreign key while the module still has lessons. An UPDATE of other COURSE columns does not change the three numbers.

The view in Listing 4.6 computes the three numbers once, and all four triggers read it. Listing 4.7 shows the trigger on COURSE. The other three triggers follow the same pattern and start from the rows of their own table. The trigger on PUBLICATION_REVIEW does not filter on Status, because a submission is checked whatever the status of its course.

Listing 4.6: The view `vw_CoursePublicationCheck` in `02-view-2-2-1.sql`

```sql
CREATE OR ALTER VIEW dbo.vw_CoursePublicationCheck AS
SELECT
    c.CourseID,
    COALESCE(l.LessonCount, 0)  AS LessonCount,
    COALESCE(l.VideoMinutes, 0) AS VideoMinutes,
    COALESCE(o.OutcomeCount, 0) AS OutcomeCount,
    CAST(CASE WHEN COALESCE(l.LessonCount, 0) >= 5
               AND COALESCE(l.VideoMinutes, 0) >= 15
               AND COALESCE(o.OutcomeCount, 0) >= 4
              THEN 1 ELSE 0 END AS BIT) AS MeetsRequirements
FROM dbo.COURSE AS c
LEFT JOIN (
    SELECT CourseID,
           COUNT(*) AS LessonCount,
           SUM(CASE WHEN ContentType = 'Video' THEN DurationMinutes ELSE 0 END) AS VideoMinutes
    FROM dbo.LESSON
    GROUP BY CourseID
) AS l ON l.CourseID = c.CourseID
LEFT JOIN (
    SELECT CourseID, COUNT(*) AS OutcomeCount
    FROM dbo.COURSE_LEARNING_OUTCOME
    GROUP BY CourseID
) AS o ON o.CourseID = c.CourseID;
```

Listing 4.7: The trigger on COURSE in `04-trigger-2-2-1.sql`

```sql
CREATE OR ALTER TRIGGER dbo.trg_COURSE_R06_PublicationRequirements
ON dbo.COURSE AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(Status) RETURN;
    DECLARE @CourseID INT, @Title NVARCHAR(120), @Lessons INT, @Minutes INT, @Outcomes INT;
    SELECT TOP (1) @CourseID = i.CourseID, @Title = i.Title,
           @Lessons = v.LessonCount, @Minutes = v.VideoMinutes, @Outcomes = v.OutcomeCount
    FROM inserted AS i
    JOIN dbo.vw_CoursePublicationCheck AS v ON v.CourseID = i.CourseID
    WHERE i.Status IN ('In Review', 'Live') AND v.MeetsRequirements = 0
    ORDER BY i.CourseID;
    IF @CourseID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R06: Course ', @CourseID, N' ''', @Title,
            N''' does not meet the publication requirements: ', @Lessons, N' lessons (minimum 5), ',
            @Minutes, N' video minutes (minimum 15), ', @Outcomes, N' learning outcomes (minimum 4).');
        THROW 50006, @Msg, 1;
    END
END;
```

The script `demo-2-2-1.sql` tests the triggers on the sample data in five steps. Each step runs in a transaction that is rolled back, so the demonstration can be repeated. Table 4.8 gives the steps and Figure 4.5 shows the output.

Table 4.8: Test scenario for the triggers of constraint 6

| Step | Statement | Result |
| --- | --- | --- |
| 1 | Course 8 (Draft, 3 lessons, 10 video minutes, 2 outcomes) is submitted | Blocked with error 50006, and the message gives the three numbers |
| 2 | Course 8 gets two lessons and two outcomes, then is submitted again | Allowed, and the course becomes In Review |
| 3 | Course 7 (Needs Fixes, now complete) is submitted again | Allowed, and the course becomes In Review |
| 4 | Lesson 24, an article of the Live course 4, is deleted | Blocked, because 4 lessons would remain |
| 5 | Lesson 23, a 5 minute video of the Live course 4, becomes an article | Blocked, because 11 video minutes would remain |

![Figure 4.5: Output of the demonstration for constraint 6](../hinh/B19-2-demo-2-2-1.png)

### 4.4.2 Trigger for a derived attribute: Score and Passed

QUIZ_ATTEMPT has two derived attributes that are stored as columns and computed by triggers. Score is the total Points of the questions that the attempt answered correctly. A question is answered correctly when the selected options are exactly its correct options. Passed applies only to a submitted attempt on a practice test. It is 1 when Score reaches the PassingScore percentage of the total points of the quiz, and 0 otherwise. It is NULL for a plain quiz, for an attempt that is not submitted and for a quiz without questions.

Passed depends on Score, so Score must be computed first. The structure of the triggers guarantees this order. The triggers on SELECTS, ANSWER_OPTION and QUIZ_QUESTION write only Score. That UPDATE fires the nested trigger `trg_QUIZ_ATTEMPT_ScorePassed`, which computes Score again from the view and only then computes Passed from the stored Score. Every INSERT and UPDATE on QUIZ_ATTEMPT passes through the same trigger. A Score or Passed written by hand is therefore replaced at once, and Passed is never computed from a false score.

Table 4.9 lists the DML statements that change the two values and the trigger that handles each one. A DELETE on QUIZ_ATTEMPT needs no trigger, because the row that held the values is gone.

Table 4.9: Statements that change Score or Passed

| Table | Statement | What changes | Trigger |
| --- | --- | --- | --- |
| SELECTS | INSERT, UPDATE, DELETE | Score of the attempt of the new row and of the old row | `trg_SELECTS_Score` |
| ANSWER_OPTION | INSERT, DELETE, UPDATE of IsCorrect or of a key column | Score of every attempt of the old quiz and of the new quiz | `trg_ANSWER_OPTION_Score` |
| QUIZ_QUESTION | INSERT, DELETE, UPDATE of Points or of a key column | Score and the total points of the old quiz and of the new quiz | `trg_QUIZ_QUESTION_Score` |
| QUIZ_ATTEMPT | INSERT, and every UPDATE | Score of the row itself, then Passed | `trg_QUIZ_ATTEMPT_ScorePassed` |
| QUIZ | UPDATE of PassingScore or QuizType | Passed of every attempt of the quiz | `trg_QUIZ_Passed` |

The triggers on ANSWER_OPTION, QUIZ_QUESTION and QUIZ_ATTEMPT run on every UPDATE and read both `inserted` and `deleted`. A change of a key column also changes the derived values. For example, an option moved to another question changes the correct options of both questions.

The view in Listing 4.8 decides for each attempt and question whether the answer is correct, so this rule is written in one place. Listing 4.9 shows the trigger on QUIZ_ATTEMPT with its two steps and the trigger on SELECTS. The triggers on ANSWER_OPTION and QUIZ_QUESTION have the same body as the one on SELECTS, but select the attempts by QuizID.

Listing 4.8: The view `vw_AttemptQuestionResult` in `02-view-2-2-2.sql`

```sql
CREATE OR ALTER VIEW dbo.vw_AttemptQuestionResult AS
SELECT
    a.AttemptID,
    a.QuizID,
    n.QuestionNo,
    n.Points,
    CAST(CASE WHEN EXISTS (SELECT 1 FROM dbo.SELECTS AS s
                           WHERE s.AttemptID = a.AttemptID AND s.QuizID = n.QuizID AND s.QuestionNo = n.QuestionNo)
               AND NOT EXISTS (SELECT 1 FROM dbo.ANSWER_OPTION AS o
                               WHERE o.QuizID = n.QuizID AND o.QuestionNo = n.QuestionNo AND o.IsCorrect = 1
                                 AND NOT EXISTS (SELECT 1 FROM dbo.SELECTS AS s
                                                 WHERE s.AttemptID = a.AttemptID AND s.QuizID = o.QuizID
                                                   AND s.QuestionNo = o.QuestionNo AND s.OptionNo = o.OptionNo))
               AND NOT EXISTS (SELECT 1 FROM dbo.SELECTS AS s
                               JOIN dbo.ANSWER_OPTION AS o
                                 ON o.QuizID = s.QuizID AND o.QuestionNo = s.QuestionNo AND o.OptionNo = s.OptionNo
                               WHERE s.AttemptID = a.AttemptID AND s.QuizID = n.QuizID AND s.QuestionNo = n.QuestionNo
                                 AND o.IsCorrect = 0)
              THEN 1 ELSE 0 END AS BIT) AS IsCorrectlyAnswered
FROM dbo.QUIZ_ATTEMPT AS a
JOIN dbo.QUIZ_QUESTION AS n ON n.QuizID = a.QuizID;
```

Listing 4.9: Two of the five triggers in `05-trigger-2-2-2.sql`

```sql
CREATE OR ALTER TRIGGER dbo.trg_QUIZ_ATTEMPT_ScorePassed
ON dbo.QUIZ_ATTEMPT AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;

    UPDATE a
    SET Score = (SELECT COALESCE(SUM(v.Points), 0)
                 FROM dbo.vw_AttemptQuestionResult AS v
                 WHERE v.AttemptID = a.AttemptID AND v.IsCorrectlyAnswered = 1)
    FROM dbo.QUIZ_ATTEMPT AS a
    WHERE a.AttemptID IN (SELECT AttemptID FROM inserted);

    UPDATE a
    SET Passed = CASE
                     WHEN q.QuizType = 'Practice Test' AND a.SubmittedAt IS NOT NULL AND t.TotalPoints > 0
                         THEN CASE WHEN 100 * a.Score >= q.PassingScore * t.TotalPoints THEN 1 ELSE 0 END
                     ELSE NULL
                 END
    FROM dbo.QUIZ_ATTEMPT AS a
    JOIN dbo.QUIZ AS q ON q.QuizID = a.QuizID
    CROSS APPLY (SELECT COALESCE(SUM(n.Points), 0) AS TotalPoints
                 FROM dbo.QUIZ_QUESTION AS n WHERE n.QuizID = a.QuizID) AS t
    WHERE a.AttemptID IN (SELECT AttemptID FROM inserted);
END;

CREATE OR ALTER TRIGGER dbo.trg_SELECTS_Score
ON dbo.SELECTS AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    UPDATE a
    SET Score = (SELECT COALESCE(SUM(v.Points), 0)
                 FROM dbo.vw_AttemptQuestionResult AS v
                 WHERE v.AttemptID = a.AttemptID AND v.IsCorrectlyAnswered = 1)
    FROM dbo.QUIZ_ATTEMPT AS a
    WHERE a.AttemptID IN (SELECT AttemptID FROM inserted UNION SELECT AttemptID FROM deleted);
END;
```

The script `demo-2-2-2.sql` tests the triggers on quiz 3 of the sample data. This practice test has a PassingScore of 70 and four questions worth 1, 1, 2 and 2 points. Its three attempts start with 6 points (passed), 4 points (failed) and 2 points (not submitted). Each step changes one thing and shows Score and Passed of the three attempts, then rolls back. Table 4.10 gives the steps, and Figures 4.6 and 4.7 show the output.

Table 4.10: Test scenario for the Score and Passed triggers

| Step | Statement | Result |
| --- | --- | --- |
| 1 | Attempt 2 selects the missing correct option of question 3 | Its Score goes from 4 to 6 and Passed from 0 to 1 |
| 2 | Option 3 of question 3 becomes correct too | Attempt 1 drops from 6 to 4 and no longer passes |
| 3 | PassingScore goes from 70 to 60 | Attempt 2 with 4 of 6 points now passes |
| 4 | Attempt 3 is submitted | Its Passed goes from NULL to 0 |
| 5 | Score = 100 is written by hand on attempt 2 | Score returns to 4 and Passed stays 0 |
| 6 | Passed = 1 is written by hand on attempt 2 | Passed returns to 0 |
| 7 | One UPDATE changes the answer to question 1 in all three attempts | Each attempt loses 1 point |
| 8 | Question 4 is worth 4 points instead of 2 | The total is 8, and the attempts have 8, 6 and 2 points |

![Figure 4.6: Demonstration of the Score and Passed triggers, steps 1 to 4](../hinh/B22-2-demo-2-2-2-buoc-1-4.png)

![Figure 4.7: Demonstration of the Score and Passed triggers, steps 5 to 8](../hinh/B22-3-demo-2-2-2-buoc-5-8.png)

## 4.5 Query procedures

Two stored procedures contain only queries. Each parameter is a value used in the WHERE or HAVING clause or selects the ORDER BY, and a parameter left NULL switches its condition off. The two procedures differ in kind: one returns a filtered list, and the other returns grouped statistics.

`usp_Course_Search` returns the course list of the application and reads COURSE, the table of Section 4.3. It joins COURSE with CATEGORY twice, for the category and its parent, and with TEACHES and USER_ACCOUNT for the owner. Its WHERE clause has four optional conditions. The keyword is searched in the title and subtitle, and the category matches the course category or its parent. The level and the status are compared directly. The wildcard characters of the keyword are escaped, so LIKE searches them as plain text. A keyword longer than 1000 characters cannot match a title or a subtitle, so the flag `@KeywordTooLong` makes the query return no rows. ORDER BY follows `@SortBy` and `@SortDir` through one CASE expression for each pair, without dynamic SQL.

Listing 4.10: The query of `usp_Course_Search` in `07-proc-2-3.sql`

```sql
CREATE OR ALTER PROCEDURE dbo.usp_Course_Search
    @Keyword NVARCHAR(4000) = NULL, @CategoryID INT = NULL, @Level VARCHAR(50) = NULL,
    @Status VARCHAR(50) = NULL, @SortBy VARCHAR(20) = 'CreatedAt', @SortDir VARCHAR(20) = 'DESC'
AS
BEGIN
    -- parameter checks, the escaping of @Keyword into @Pattern and the setting of
    -- @KeywordTooLong for a keyword longer than 1000 characters are omitted here
    SELECT c.CourseID, c.Title, c.Subtitle, c.Level, c.Language, c.Status, c.CategoryID,
           cat.Name AS CategoryName, parent.Name AS ParentCategoryName,
           t.InstructorID AS OwnerID, u.LastName + N' ' + u.FirstName AS OwnerName,
           c.CreatedAt, c.PublishedAt
    FROM dbo.COURSE AS c
    JOIN dbo.CATEGORY AS cat ON cat.CategoryID = c.CategoryID
    LEFT JOIN dbo.CATEGORY AS parent ON parent.CategoryID = cat.ParentCategoryID
    LEFT JOIN dbo.TEACHES AS t ON t.CourseID = c.CourseID AND t.IsOwner = 1
    LEFT JOIN dbo.USER_ACCOUNT AS u ON u.UserID = t.InstructorID
    WHERE @KeywordTooLong = 0
      AND (@Pattern IS NULL OR c.Title LIKE @Pattern ESCAPE N'\' OR c.Subtitle LIKE @Pattern ESCAPE N'\')
      AND (@CategoryID IS NULL OR c.CategoryID = @CategoryID OR cat.ParentCategoryID = @CategoryID)
      AND (@Level IS NULL OR c.Level = @Level)
      AND (@Status IS NULL OR c.Status = @Status)
    ORDER BY
        CASE WHEN @SortBy = 'Title'       AND @SortDir = 'ASC'  THEN c.Title       END ASC,
        CASE WHEN @SortBy = 'Title'       AND @SortDir = 'DESC' THEN c.Title       END DESC,
        CASE WHEN @SortBy = 'CreatedAt'   AND @SortDir = 'ASC'  THEN c.CreatedAt   END ASC,
        CASE WHEN @SortBy = 'CreatedAt'   AND @SortDir = 'DESC' THEN c.CreatedAt   END DESC,
        CASE WHEN @SortBy = 'PublishedAt' AND @SortDir = 'ASC'  THEN c.PublishedAt END ASC,
        CASE WHEN @SortBy = 'PublishedAt' AND @SortDir = 'DESC' THEN c.PublishedAt END DESC,
        CASE WHEN @SortBy = 'Level'       AND @SortDir = 'ASC'  THEN c.Level       END ASC,
        CASE WHEN @SortBy = 'Level'       AND @SortDir = 'DESC' THEN c.Level       END DESC,
        CASE WHEN @SortBy = 'Status'      AND @SortDir = 'ASC'  THEN c.Status      END ASC,
        CASE WHEN @SortBy = 'Status'      AND @SortDir = 'DESC' THEN c.Status      END DESC,
        c.CourseID;
END;
```

`usp_Course_Statistics` returns one row for each Live or Unpublished course that has enrollments. It joins COURSE, CATEGORY and ENROLLMENT, and adds the visible reviews with a LEFT JOIN. WHERE keeps the enrollments made between `@FromDate` and the end of `@ToDate`, and the courses of `@CategoryID`. GROUP BY computes the number of enrollments, the completed ones, the completion rate, the number of reviews and the average rating. HAVING keeps the courses that reach `@MinEnrollments` and, when it is given, `@MinAvgRating`. The average is compared with one decimal, as the column shows it, so a course shown at 4.8 passes a minimum of 4.8. ORDER BY puts the best average first, again as shown, so two courses shown at 4.8 are ordered by their number of enrollments.

Listing 4.11: The query of `usp_Course_Statistics` in `07-proc-2-3.sql`

```sql
CREATE OR ALTER PROCEDURE dbo.usp_Course_Statistics
    @CategoryID INT = NULL, @FromDate DATE = NULL, @ToDate DATE = NULL,
    @MinEnrollments INT = 1, @MinAvgRating DECIMAL(38,2) = NULL
AS
BEGIN
    -- parameter checks are omitted here
    SELECT c.CourseID, c.Title, cat.Name AS CategoryName, c.Status,
           COUNT(*) AS EnrollmentCount,
           SUM(CASE WHEN e.Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedCount,
           CAST(100.0 * SUM(CASE WHEN e.Status = 'Completed' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS CompletionRate,
           COUNT(r.ReviewID) AS ReviewCount,
           CAST(AVG(r.Rating) AS DECIMAL(2,1)) AS AverageRating
    FROM dbo.COURSE AS c
    JOIN dbo.CATEGORY AS cat ON cat.CategoryID = c.CategoryID
    JOIN dbo.ENROLLMENT AS e ON e.CourseID = c.CourseID
    LEFT JOIN dbo.COURSE_REVIEW AS r ON r.EnrollmentID = e.EnrollmentID AND r.Status = 'Visible'
    WHERE c.Status IN ('Live', 'Unpublished')
      AND (@FromDate IS NULL OR e.EnrolledAt >= @FromDate)
      AND (@ToDate IS NULL OR CAST(e.EnrolledAt AS DATE) <= @ToDate)
      AND (@CategoryID IS NULL OR c.CategoryID = @CategoryID OR cat.ParentCategoryID = @CategoryID)
    GROUP BY c.CourseID, c.Title, cat.Name, c.Status
    HAVING COUNT(*) >= @MinEnrollments
       AND (@MinAvgRating IS NULL OR CAST(AVG(r.Rating) AS DECIMAL(2,1)) >= @MinAvgRating)
    ORDER BY CASE WHEN AVG(r.Rating) IS NULL THEN 1 ELSE 0 END,
             CAST(AVG(r.Rating) AS DECIMAL(2,1)) DESC, COUNT(*) DESC, c.Title, c.CourseID;
END;
```

Both procedures check their parameters before the query runs, as Table 4.11 shows.

Table 4.11: Parameter checks of the two query procedures

| Error | Procedure | Condition | Message |
| --- | --- | --- | --- |
| 52001 | Search | `@SortBy` is not one of the five columns | `SortBy must be one of Title, CreatedAt, PublishedAt, Level, Status.` |
| 52002 | Search | `@SortDir` is not ASC or DESC | `SortDir must be ASC or DESC.` |
| 52003 | Search | `@Level` is outside its value set | `Level '{v}' is not valid. Use Beginner, Intermediate, Expert or All Levels.` |
| 52004 | Search | `@Status` is outside its value set | `Status '{v}' is not valid. Use Draft, In Review, Needs Fixes, Live or Unpublished.` |
| 52005 | Both | `@CategoryID` does not exist | `Category {id} does not exist.` |
| 52011 | Statistics | `@FromDate` is after `@ToDate` | `FromDate {from} is after ToDate {to}.` |
| 52012 | Statistics | `@MinEnrollments` is negative | `MinEnrollments cannot be negative.` |
| 52013 | Statistics | `@MinAvgRating` is outside 1.0 to 5.0 | `MinAvgRating must be between 1.0 and 5.0.` |

The script `demo-2-3.sql` calls each procedure with different parameters, so the effect of WHERE, HAVING and ORDER BY is visible. Listing 4.12 gives four of the calls, and Figures 4.8 and 4.9 show the output. In Figure 4.9, step 7 drops the courses that have fewer than 3 enrollments or an average below 4.0.

Listing 4.12: Calls from `demo-2-3.sql`

```sql
EXEC dbo.usp_Course_Search @CategoryID = 1, @SortBy = 'Title', @SortDir = 'ASC';
EXEC dbo.usp_Course_Search @Keyword = N'a', @Level = 'Intermediate', @Status = 'Live';
EXEC dbo.usp_Course_Statistics @MinEnrollments = 3, @MinAvgRating = 4.0;
EXEC dbo.usp_Course_Statistics @FromDate = '2026-10-01', @ToDate = '2026-10-20';
```

![Figure 4.8: Demonstration of `usp_Course_Search`](../hinh/B23-2-demo-2-3-search.png)

![Figure 4.9: Demonstration of `usp_Course_Statistics`](../hinh/B23-3-demo-2-3-statistics.png)

## 4.6 Functions

Two scalar functions compute values from stored data, and they answer two different questions. SQL Server does not allow THROW inside a function. Each function therefore checks its parameters first and reports a wrong one through its return value.

`fn_LearningStreakDays` returns the number of consecutive days, counted back from a given day, on which a learner completed at least one lesson. It returns -1 when the learner is missing or is not a learner, and -2 when the day is missing. A cursor reads the distinct days with a completed lesson, from the given day backwards. The first day must be the given day or the day before. Each following day must be exactly one day earlier than the previous one, and the loop stops at the first gap. A cursor is needed because every row is compared with the row read before it.

Listing 4.13: The function `fn_LearningStreakDays` in `08-func-2-4.sql`

```sql
CREATE OR ALTER FUNCTION dbo.fn_LearningStreakDays (@LearnerID INT, @AsOfDate DATE)
RETURNS INT
AS
BEGIN
    IF @LearnerID IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.LEARNER WHERE UserID = @LearnerID)
        RETURN -1;
    IF @AsOfDate IS NULL
        RETURN -2;

    DECLARE @Streak INT = 0, @Day DATE, @ExpectedDay DATE;
    DECLARE DayCursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT DISTINCT CAST(p.CompletedAt AS DATE) AS CompletedDay
        FROM dbo.LESSON_PROGRESS AS p
        JOIN dbo.ENROLLMENT AS e ON e.EnrollmentID = p.EnrollmentID
        WHERE e.LearnerID = @LearnerID
          AND p.CompletionStatus = 'Completed'
          AND CAST(p.CompletedAt AS DATE) <= @AsOfDate
        ORDER BY CompletedDay DESC;

    OPEN DayCursor;
    FETCH NEXT FROM DayCursor INTO @Day;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF @Streak = 0
        BEGIN
            -- The most recent day: older than yesterday means the streak is already broken.
            IF @Day < DATEADD(DAY, -1, @AsOfDate) BREAK;
        END
        ELSE IF @Day <> @ExpectedDay
            BREAK;
        SET @Streak = @Streak + 1;
        SET @ExpectedDay = DATEADD(DAY, -1, @Day);
        FETCH NEXT FROM DayCursor INTO @Day;
    END
    CLOSE DayCursor;
    DEALLOCATE DayCursor;
    RETURN @Streak;
END;
```

`fn_EnrollmentCompletionCheck` tells whether an enrollment can be marked Completed and, if not, what is missing in which module. Its result starts with `Invalid input:`, `Not eligible:` or `Eligible:`, and the application uses this prefix to choose a colour. A cursor reads the modules of the course in display order. For each module, the loop counts the lessons, the lessons this enrollment completed, the practice tests and the practice tests passed. An IF statement then decides whether the module is added to the text. The function reads the Passed column that the triggers of Section 4.4.2 maintain, so it does not repeat the scoring rule.

Listing 4.14: The function `fn_EnrollmentCompletionCheck` in `08-func-2-4.sql`

```sql
CREATE OR ALTER FUNCTION dbo.fn_EnrollmentCompletionCheck (@EnrollmentID INT)
RETURNS NVARCHAR(1000)
AS
BEGIN
    DECLARE @Status VARCHAR(20), @CourseID INT;
    IF @EnrollmentID IS NULL
        RETURN N'Invalid input: EnrollmentID is required.';
    SELECT @Status = Status, @CourseID = CourseID FROM dbo.ENROLLMENT WHERE EnrollmentID = @EnrollmentID;
    IF @CourseID IS NULL
        RETURN CONCAT(N'Invalid input: enrollment ', @EnrollmentID, N' does not exist.');
    IF @Status = 'Withdrawn'
        RETURN CONCAT(N'Not eligible: enrollment ', @EnrollmentID, N' is Withdrawn.');

    DECLARE @ModuleNo SMALLINT, @DisplayOrder SMALLINT, @Title NVARCHAR(120),
            @Lessons INT, @Done INT, @Tests INT, @Passed INT,
            @TotalLessons INT = 0, @TotalDone INT = 0, @TotalTests INT = 0, @TotalPassed INT = 0,
            @Missing NVARCHAR(MAX) = N'';
    DECLARE ModuleCursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT ModuleNo, DisplayOrder, Title
        FROM dbo.MODULE
        WHERE CourseID = @CourseID
        ORDER BY DisplayOrder;

    OPEN ModuleCursor;
    FETCH NEXT FROM ModuleCursor INTO @ModuleNo, @DisplayOrder, @Title;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SELECT @Lessons = COUNT(*), @Done = COUNT(p.LessonID)
        FROM dbo.LESSON AS l
        LEFT JOIN dbo.LESSON_PROGRESS AS p
               ON p.LessonID = l.LessonID AND p.EnrollmentID = @EnrollmentID AND p.CompletionStatus = 'Completed'
        WHERE l.CourseID = @CourseID AND l.ModuleNo = @ModuleNo;

        SELECT @Tests = COUNT(*)
        FROM dbo.QUIZ AS q
        WHERE q.CourseID = @CourseID AND q.ModuleNo = @ModuleNo AND q.QuizType = 'Practice Test';

        SELECT @Passed = COUNT(*)
        FROM dbo.QUIZ AS q
        WHERE q.CourseID = @CourseID AND q.ModuleNo = @ModuleNo AND q.QuizType = 'Practice Test'
          AND EXISTS (SELECT 1 FROM dbo.QUIZ_ATTEMPT AS a
                      WHERE a.QuizID = q.QuizID AND a.EnrollmentID = @EnrollmentID AND a.Passed = 1);

        IF @Done < @Lessons OR @Passed < @Tests
            SET @Missing = CONCAT(@Missing, N'Module ', @DisplayOrder, N' ''', @Title, N''': ', @Done, N'/', @Lessons,
                                  N' lessons, ', @Passed, N'/', @Tests, N' practice tests passed; ');

        SET @TotalLessons = @TotalLessons + @Lessons;
        SET @TotalDone = @TotalDone + @Done;
        SET @TotalTests = @TotalTests + @Tests;
        SET @TotalPassed = @TotalPassed + @Passed;
        FETCH NEXT FROM ModuleCursor INTO @ModuleNo, @DisplayOrder, @Title;
    END
    CLOSE ModuleCursor;
    DEALLOCATE ModuleCursor;

    IF @TotalLessons = 0
        RETURN CONCAT(N'Not eligible: course ', @CourseID, N' has no lessons.');
    IF @Missing <> N''
        RETURN LEFT(CONCAT(N'Not eligible: ', @Missing), 1000);
    RETURN CONCAT(N'Eligible: ', @TotalDone, N'/', @TotalLessons, N' lessons completed, ',
                  @TotalPassed, N'/', @TotalTests, N' practice tests passed.');
END;
```

The script `demo-2-4.sql` calls both functions on the sample data, as in Listing 4.15. Learner 10 completed lessons on 26, 27, 28 and 29 October 2026, and learner 11 on 20, 21 and 23 October. Figure 4.10 shows the streaks and the error values. Figure 4.11 shows the completion check of four enrollments, and its last step shows the result changing after the trigger of Section 4.4.2 updates Passed.

Listing 4.15: Calls of the two functions

```sql
SELECT dbo.fn_LearningStreakDays(10, '2026-10-30') AS StreakAsOf30Oct;
SELECT dbo.fn_LearningStreakDays(999, '2026-10-30') AS UnknownLearner;
SELECT dbo.fn_EnrollmentCompletionCheck(2) AS CompletionCheck;
```

![Figure 4.10: Demonstration of `fn_LearningStreakDays`](../hinh/B24-2-demo-2-4-streak.png)

![Figure 4.11: Demonstration of `fn_EnrollmentCompletionCheck`](../hinh/B24-3-demo-2-4-completion.png)
