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
    CONSTRAINT CK_COURSE_PublishedAt CHECK (PublishedAt IS NULL OR PublishedAt >= CreatedAt)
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

The 25 tables declare 25 primary keys, 34 foreign keys, 36 CHECK constraints, 8 UNIQUE constraints and 4 filtered unique indexes. Every value set of Section 1.2.2 is a CHECK constraint on its column. Further CHECK constraints keep dates in order, numbers positive and the email format valid.

Foreign keys take no action on delete, so a row that other rows still reference cannot be deleted. Four tables depend only on COURSE and cascade instead. They are COURSE_LEARNING_OUTCOME, COURSE_REQUIREMENT, TAGGED_WITH and TEACHES.

### 4.1.3 Semantic constraints

All 25 semantic constraints of Section 1.3 are enforced in the database. A constraint is declared in the table definition whenever a CHECK constraint, a UNIQUE constraint, a filtered unique index or a foreign key can express it. A trigger is used only for the part that no declaration can express. Table 4.2 gives the result. Eight constraints are fully declared, five are split between a declaration and triggers, and twelve need triggers only.

Table 4.2: How each semantic constraint of Section 1.3 is enforced

| No. | Constraint | Declared in the table definition | Triggers |
| --- | --- | --- | --- |
| 1 | Application review independence | `CK_INSTRUCTOR_APPLICATION_R01_NotSelfDecided` | None |
| 2 | Pending application limit | `UX_INSTRUCTOR_APPLICATION_R02_OnePending`, a filtered unique index | None |
| 3 | Course ownership | `UX_TEACHES_R03_OneOwner` for at most one owner | `trg_TEACHES_R03_OwnerRequired` and `trg_COURSE_R03_OwnerBeforeSubmit` for at least one owner |
| 4 | Topic assignment | `UX_TAGGED_WITH_R04_OnePrimary` for at most one primary topic | `trg_TAGGED_WITH_R04_PrimaryRequired` for at least one |
| 5 | Topic preservation | None | `trg_TAGGED_WITH_R05_LockedAfterLive` |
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

The last row closes the other side of constraints 21 to 25. Those constraints compare two paths to one course, so moving a lesson, a quiz or an enrollment to another course would break them without touching the checked table.

The filtered unique indexes enforce the "at most one" half of constraints 2, 3, 4 and 14 without a trigger. For example, `UX_TEACHES_R03_OneOwner` in Listing 4.1 is unique on CourseID only among the rows where IsOwner is 1.

Every trigger follows the same pattern. It is an AFTER trigger that runs once for the whole statement. It reads the `inserted` and `deleted` tables as sets and uses no cursor. It raises an error with THROW and never issues ROLLBACK itself. The error number is 50000 plus the constraint number, and the message names the first row that breaks the rule. The three triggers of the last row share error 50099. Listing 4.2 shows one of the 31 triggers.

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

All dates are fixed values between September and October 2026, so every rebuild gives the same data. Surrogate keys are inserted explicitly, so tests and demonstrations can refer to known rows.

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

> TODO B21: vai A viết mục này sau khi `06-proc-2-1.sql` xong và ghép vào `main`. Nội dung phải có và ảnh cần có ghi ở dòng 2.1 của bảng "Nội dung từng mục còn chờ" trong `README.md`.

## 4.4 Triggers

### 4.4.1 Trigger for a business constraint: publication requirements

Constraint 6 needs triggers because it counts rows in other tables. A course that is submitted for publication review must have at least 5 lessons, at least 15 minutes of video lessons and at least 4 learning outcomes. A CHECK constraint sees only one row of one table, so it cannot count lessons or outcomes.

The group enforces the rule during the whole time a course is In Review or Live, not only at the moment of submission. Otherwise an instructor could submit a complete course and delete lessons right afterwards. Table 4.5 lists every DML statement that can break the rule and the trigger that checks it.

Table 4.5: Statements that can violate constraint 6

| Table | Statement | Why it can violate the constraint | Trigger |
| --- | --- | --- | --- |
| COURSE | UPDATE of Status to In Review or Live, or INSERT with that Status | A course that is not ready reaches a status that requires it | `trg_COURSE_R06_PublicationRequirements` |
| PUBLICATION_REVIEW | INSERT, or UPDATE of CourseID | A course that is not ready is submitted | `trg_PUBLICATION_REVIEW_R06_PublicationRequirements` |
| LESSON | DELETE | A course In Review or Live drops below 5 lessons or 15 video minutes | `trg_LESSON_R06_PublicationRequirements` |
| LESSON | UPDATE of DurationMinutes, ContentType, CourseID or ModuleNo | Video minutes decrease, a video becomes an article, or a lesson moves away | `trg_LESSON_R06_PublicationRequirements` |
| COURSE_LEARNING_OUTCOME | DELETE or UPDATE | A course In Review or Live drops below 4 outcomes | `trg_COURSE_LEARNING_OUTCOME_R06_PublicationRequirements` |

Three statements need no trigger. An INSERT on LESSON or COURSE_LEARNING_OUTCOME only increases the numbers. A DELETE on MODULE is blocked by a foreign key while the module still has lessons. An UPDATE of other COURSE columns does not change the three numbers.

The view in Listing 4.4 computes the three numbers once, and all four triggers read it. Listing 4.5 shows the trigger on COURSE. The other three triggers have the same body and differ only in the rows they start from.

Listing 4.4: The view `vw_CoursePublicationCheck` in `02-view-2-2-1.sql`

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

Listing 4.5: The trigger on COURSE in `04-trigger-2-2-1.sql`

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

The script `demo-2-2-1.sql` tests the triggers on the sample data in five steps. Each step runs in a transaction that is rolled back, so the demonstration can be repeated. Table 4.6 gives the steps and Figure 4.3 shows the output.

Table 4.6: Test scenario for the triggers of constraint 6

| Step | Statement | Result |
| --- | --- | --- |
| 1 | Course 8 (Draft, 3 lessons, 10 video minutes, 2 outcomes) is submitted | Blocked with error 50006, and the message gives the three numbers |
| 2 | Course 8 gets two lessons and two outcomes, then is submitted again | Allowed, and the course becomes In Review |
| 3 | Course 7 (Needs Fixes, now complete) is submitted again | Allowed, and the course becomes In Review |
| 4 | Lesson 24, an article of the Live course 4, is deleted | Blocked, because 4 lessons would remain |
| 5 | Lesson 23, a 5 minute video of the Live course 4, becomes an article | Blocked, because 11 video minutes would remain |

![Figure 4.3: Output of the demonstration for constraint 6](../hinh/B19-2-demo-2-2-1.png)

### 4.4.2 Trigger for a derived attribute: Score and Passed

> TODO B22: vai A viết mục này sau khi `05-trigger-2-2-2.sql` xong và ghép vào `main`. Nội dung phải có và ảnh cần có ghi ở dòng 2.2.2 của bảng "Nội dung từng mục còn chờ" trong `README.md`.

## 4.5 Query procedures

> TODO B23: vai A viết mục này sau khi `07-proc-2-3.sql` xong và ghép vào `main`. Nội dung phải có và ảnh cần có ghi ở dòng 2.3 của bảng "Nội dung từng mục còn chờ" trong `README.md`.

## 4.6 Functions

> TODO B24: vai A viết mục này sau khi `08-func-2-4.sql` xong và ghép vào `main`. Nội dung phải có và ảnh cần có ghi ở dòng 2.4 của bảng "Nội dung từng mục còn chờ" trong `README.md`.
