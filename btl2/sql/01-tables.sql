-- Serves: Assignment 2, section 1.1, the 25 tables with keys, CHECK, UNIQUE and filtered unique indexes (spec 5).
-- Author: role A, task B05 (name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Tables follow the order of btl1/mapping/schema-check.sql, so every referenced table exists first.
-- Names, NULL rules and value sets come from design/data-dictionary.md; types follow spec 5.1.
-- Changes from the BTL1 schema are those of spec 5.2: Score and Passed in QUIZ_ATTEMPT, and the
-- composite key (AttemptID, QuizID) that SELECTS references to enforce R23.
-- Foreign keys use NO ACTION on delete, except the four tables that depend only on COURSE
-- (COURSE_LEARNING_OUTCOME, COURSE_REQUIREMENT, TAGGED_WITH, TEACHES), which cascade (decision D9).
-- Semantic constraints R01 to R25 that can be declared are declared here (spec 6); the rest are
-- triggers in the 03 and 04 files.

-- Accounts cluster: superclass USER_ACCOUNT and one table per subclass (mapping step 8A).

CREATE TABLE dbo.USER_ACCOUNT (
    UserID          INT IDENTITY(1,1) NOT NULL,
    Email           VARCHAR(255)  NOT NULL,
    PasswordHash    VARCHAR(255)  NOT NULL,
    FirstName       NVARCHAR(50)  NOT NULL,
    LastName        NVARCHAR(50)  NOT NULL,
    DateOfBirth     DATE          NOT NULL,
    Status          VARCHAR(20)   NOT NULL,
    CreatedAt       DATETIME2(0)  NOT NULL,
    CONSTRAINT PK_USER_ACCOUNT PRIMARY KEY (UserID),
    CONSTRAINT UQ_USER_ACCOUNT_Email UNIQUE (Email),
    CONSTRAINT CK_USER_ACCOUNT_Status CHECK (Status IN ('Active', 'Deactivated', 'Suspended')),
    CONSTRAINT CK_USER_ACCOUNT_Email CHECK (Email LIKE '%_@_%._%' AND Email NOT LIKE '% %'),
    CONSTRAINT CK_USER_ACCOUNT_DateOfBirth CHECK (DateOfBirth < CAST(CreatedAt AS DATE))
);
GO

CREATE TABLE dbo.LEARNER (
    UserID            INT           NOT NULL,
    PreferredLanguage NVARCHAR(40)  NULL,
    LearningGoal      NVARCHAR(255) NULL,
    CONSTRAINT PK_LEARNER PRIMARY KEY (UserID),
    CONSTRAINT FK_LEARNER_USER_ACCOUNT FOREIGN KEY (UserID) REFERENCES dbo.USER_ACCOUNT (UserID)
);
GO

CREATE TABLE dbo.INSTRUCTOR (
    UserID          INT           NOT NULL,
    Headline        NVARCHAR(60)  NOT NULL,
    Biography       NVARCHAR(MAX) NULL,
    CONSTRAINT PK_INSTRUCTOR PRIMARY KEY (UserID),
    CONSTRAINT FK_INSTRUCTOR_USER_ACCOUNT FOREIGN KEY (UserID) REFERENCES dbo.USER_ACCOUNT (UserID)
);
GO

CREATE TABLE dbo.ADMINISTRATOR (
    UserID          INT           NOT NULL,
    EmployeeCode    VARCHAR(20)   NOT NULL,
    JobTitle        NVARCHAR(60)  NULL,
    CONSTRAINT PK_ADMINISTRATOR PRIMARY KEY (UserID),
    CONSTRAINT FK_ADMINISTRATOR_USER_ACCOUNT FOREIGN KEY (UserID) REFERENCES dbo.USER_ACCOUNT (UserID)
);
GO

-- SUBMITS gives ApplicantID, DECIDES gives DeciderID.
-- R01 and R17 are CHECK constraints, R02 is a filtered unique index.
CREATE TABLE dbo.INSTRUCTOR_APPLICATION (
    ApplicationID   INT IDENTITY(1,1) NOT NULL,
    SubmittedAt     DATETIME2(0)  NOT NULL,
    Status          VARCHAR(20)   NOT NULL,
    DecisionAt      DATETIME2(0)  NULL,
    Notes           NVARCHAR(MAX) NULL,
    ApplicantID     INT           NOT NULL,
    DeciderID       INT           NULL,
    CONSTRAINT PK_INSTRUCTOR_APPLICATION PRIMARY KEY (ApplicationID),
    CONSTRAINT FK_INSTRUCTOR_APPLICATION_USER_ACCOUNT_Applicant FOREIGN KEY (ApplicantID) REFERENCES dbo.USER_ACCOUNT (UserID),
    CONSTRAINT FK_INSTRUCTOR_APPLICATION_ADMINISTRATOR_Decider FOREIGN KEY (DeciderID) REFERENCES dbo.ADMINISTRATOR (UserID),
    CONSTRAINT CK_INSTRUCTOR_APPLICATION_Status CHECK (Status IN ('Pending', 'Approved', 'Rejected')),
    CONSTRAINT CK_INSTRUCTOR_APPLICATION_R01_NotSelfDecided CHECK (DeciderID IS NULL OR DeciderID <> ApplicantID),
    CONSTRAINT CK_INSTRUCTOR_APPLICATION_R17_Decision CHECK (
        (Status = 'Pending' AND DecisionAt IS NULL AND DeciderID IS NULL)
        OR (Status IN ('Approved', 'Rejected') AND DecisionAt IS NOT NULL AND DeciderID IS NOT NULL AND DecisionAt > SubmittedAt)),
    INDEX UX_INSTRUCTOR_APPLICATION_R02_OnePending UNIQUE NONCLUSTERED (ApplicantID) WHERE Status = 'Pending'
);
GO

-- Courses cluster. HAS_SUBCATEGORY is recursive: ParentCategoryID is NULL for a top level category.

CREATE TABLE dbo.CATEGORY (
    CategoryID       INT IDENTITY(1,1) NOT NULL,
    Name             NVARCHAR(100) NOT NULL,
    Description      NVARCHAR(MAX) NULL,
    ParentCategoryID INT           NULL,
    CONSTRAINT PK_CATEGORY PRIMARY KEY (CategoryID),
    CONSTRAINT FK_CATEGORY_CATEGORY_Parent FOREIGN KEY (ParentCategoryID) REFERENCES dbo.CATEGORY (CategoryID),
    CONSTRAINT CK_CATEGORY_NotOwnParent CHECK (ParentCategoryID IS NULL OR ParentCategoryID <> CategoryID)
);
GO

CREATE TABLE dbo.TOPIC (
    TopicID         INT IDENTITY(1,1) NOT NULL,
    Name            NVARCHAR(100) NOT NULL,
    CONSTRAINT PK_TOPIC PRIMARY KEY (TopicID)
);
GO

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
GO

-- Multivalued attributes of COURSE (mapping step 6). They cascade with the course (D9).

CREATE TABLE dbo.COURSE_LEARNING_OUTCOME (
    CourseID        INT           NOT NULL,
    LearningOutcome NVARCHAR(255) NOT NULL,
    CONSTRAINT PK_COURSE_LEARNING_OUTCOME PRIMARY KEY (CourseID, LearningOutcome),
    CONSTRAINT FK_COURSE_LEARNING_OUTCOME_COURSE FOREIGN KEY (CourseID) REFERENCES dbo.COURSE (CourseID) ON DELETE CASCADE
);
GO

CREATE TABLE dbo.COURSE_REQUIREMENT (
    CourseID        INT           NOT NULL,
    Requirement     NVARCHAR(255) NOT NULL,
    CONSTRAINT PK_COURSE_REQUIREMENT PRIMARY KEY (CourseID, Requirement),
    CONSTRAINT FK_COURSE_REQUIREMENT_COURSE FOREIGN KEY (CourseID) REFERENCES dbo.COURSE (CourseID) ON DELETE CASCADE
);
GO

-- N:M relationships with attributes (mapping step 5). The filtered unique indexes declare the
-- "at most one" half of R04 and R03; triggers in 03-triggers-courses.sql enforce "at least one".

CREATE TABLE dbo.TAGGED_WITH (
    TopicID         INT           NOT NULL,
    CourseID        INT           NOT NULL,
    IsPrimary       BIT           NOT NULL,
    CONSTRAINT PK_TAGGED_WITH PRIMARY KEY (TopicID, CourseID),
    CONSTRAINT FK_TAGGED_WITH_TOPIC FOREIGN KEY (TopicID) REFERENCES dbo.TOPIC (TopicID),
    CONSTRAINT FK_TAGGED_WITH_COURSE FOREIGN KEY (CourseID) REFERENCES dbo.COURSE (CourseID) ON DELETE CASCADE,
    INDEX UX_TAGGED_WITH_R04_OnePrimary UNIQUE NONCLUSTERED (CourseID) WHERE IsPrimary = 1
);
GO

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
GO

-- UNDERGOES gives CourseID, EVALUATES gives ReviewerID. R18 is a CHECK constraint.
CREATE TABLE dbo.PUBLICATION_REVIEW (
    PublicationReviewID INT IDENTITY(1,1) NOT NULL,
    SubmittedAt     DATETIME2(0)  NOT NULL,
    Decision        VARCHAR(20)   NULL,
    Feedback        NVARCHAR(MAX) NULL,
    ReviewedAt      DATETIME2(0)  NULL,
    CourseID        INT           NOT NULL,
    ReviewerID      INT           NULL,
    CONSTRAINT PK_PUBLICATION_REVIEW PRIMARY KEY (PublicationReviewID),
    CONSTRAINT FK_PUBLICATION_REVIEW_COURSE FOREIGN KEY (CourseID) REFERENCES dbo.COURSE (CourseID),
    CONSTRAINT FK_PUBLICATION_REVIEW_ADMINISTRATOR_Reviewer FOREIGN KEY (ReviewerID) REFERENCES dbo.ADMINISTRATOR (UserID),
    CONSTRAINT CK_PUBLICATION_REVIEW_Decision CHECK (Decision IN ('Approved', 'Needs Fixes')),
    CONSTRAINT CK_PUBLICATION_REVIEW_R18_Processed CHECK (
        (Decision IS NULL AND ReviewerID IS NULL AND ReviewedAt IS NULL)
        OR (Decision IS NOT NULL AND ReviewerID IS NOT NULL AND ReviewedAt IS NOT NULL AND ReviewedAt > SubmittedAt))
);
GO

-- MODULE is a weak entity owned by COURSE (mapping step 2). ModuleNo is numbered from 1 within
-- each course by the inserting statement, so it is not an IDENTITY column (D8).
CREATE TABLE dbo.MODULE (
    CourseID        INT           NOT NULL,
    ModuleNo        SMALLINT      NOT NULL,
    Title           NVARCHAR(120) NOT NULL,
    Description     NVARCHAR(MAX) NULL,
    DisplayOrder    SMALLINT      NOT NULL,
    CONSTRAINT PK_MODULE PRIMARY KEY (CourseID, ModuleNo),
    CONSTRAINT FK_MODULE_COURSE FOREIGN KEY (CourseID) REFERENCES dbo.COURSE (CourseID),
    CONSTRAINT UQ_MODULE_Order UNIQUE (CourseID, DisplayOrder),
    CONSTRAINT CK_MODULE_ModuleNo CHECK (ModuleNo > 0),
    CONSTRAINT CK_MODULE_DisplayOrder CHECK (DisplayOrder > 0)
);
GO

-- HAS_LESSON and HAS_QUIZ reference both key columns of MODULE. The UNIQUE constraints on
-- (CourseID, ModuleNo, DisplayOrder) declare R15 inside each table; a trigger pair in
-- 03-triggers-quizzes.sql checks the order between LESSON and QUIZ.

CREATE TABLE dbo.LESSON (
    LessonID        INT IDENTITY(1,1) NOT NULL,
    Title           NVARCHAR(120) NOT NULL,
    ContentType     VARCHAR(10)   NOT NULL,
    ResourceURL     VARCHAR(500)  NOT NULL,
    DurationMinutes SMALLINT      NOT NULL,
    DisplayOrder    SMALLINT      NOT NULL,
    IsPreview       BIT           NOT NULL,
    CourseID        INT           NOT NULL,
    ModuleNo        SMALLINT      NOT NULL,
    CONSTRAINT PK_LESSON PRIMARY KEY (LessonID),
    CONSTRAINT FK_LESSON_MODULE FOREIGN KEY (CourseID, ModuleNo) REFERENCES dbo.MODULE (CourseID, ModuleNo),
    CONSTRAINT UQ_LESSON_R15_Order UNIQUE (CourseID, ModuleNo, DisplayOrder),
    CONSTRAINT CK_LESSON_ContentType CHECK (ContentType IN ('Video', 'Article')),
    CONSTRAINT CK_LESSON_Duration CHECK (DurationMinutes >= 0),
    CONSTRAINT CK_LESSON_DisplayOrder CHECK (DisplayOrder > 0)
);
GO

-- R19 is a CHECK constraint on the practice test fields.
CREATE TABLE dbo.QUIZ (
    QuizID           INT IDENTITY(1,1) NOT NULL,
    Title            NVARCHAR(120) NOT NULL,
    QuizType         VARCHAR(20)   NOT NULL,
    PassingScore     SMALLINT      NULL,
    TimeLimitMinutes SMALLINT      NULL,
    DisplayOrder     SMALLINT      NOT NULL,
    CourseID         INT           NOT NULL,
    ModuleNo         SMALLINT      NOT NULL,
    CONSTRAINT PK_QUIZ PRIMARY KEY (QuizID),
    CONSTRAINT FK_QUIZ_MODULE FOREIGN KEY (CourseID, ModuleNo) REFERENCES dbo.MODULE (CourseID, ModuleNo),
    CONSTRAINT UQ_QUIZ_R15_Order UNIQUE (CourseID, ModuleNo, DisplayOrder),
    CONSTRAINT CK_QUIZ_QuizType CHECK (QuizType IN ('Quiz', 'Practice Test')),
    CONSTRAINT CK_QUIZ_DisplayOrder CHECK (DisplayOrder > 0),
    CONSTRAINT CK_QUIZ_R19_PracticeTestFields CHECK (
        (QuizType = 'Quiz' AND PassingScore IS NULL AND TimeLimitMinutes IS NULL)
        OR (QuizType = 'Practice Test' AND PassingScore IS NOT NULL AND TimeLimitMinutes IS NOT NULL AND PassingScore BETWEEN 0 AND 100 AND TimeLimitMinutes > 0))
);
GO

-- Quizzes cluster. QUIZ_QUESTION is weak (owner QUIZ); RELATES_TO gives RelatedLessonID.
CREATE TABLE dbo.QUIZ_QUESTION (
    QuizID          INT           NOT NULL,
    QuestionNo      SMALLINT      NOT NULL,
    Prompt          NVARCHAR(MAX) NOT NULL,
    QuestionType    VARCHAR(20)   NOT NULL,
    Points          SMALLINT      NOT NULL,
    Explanation     NVARCHAR(MAX) NULL,
    RelatedLessonID INT           NULL,
    CONSTRAINT PK_QUIZ_QUESTION PRIMARY KEY (QuizID, QuestionNo),
    CONSTRAINT FK_QUIZ_QUESTION_QUIZ FOREIGN KEY (QuizID) REFERENCES dbo.QUIZ (QuizID),
    CONSTRAINT FK_QUIZ_QUESTION_LESSON_Related FOREIGN KEY (RelatedLessonID) REFERENCES dbo.LESSON (LessonID),
    CONSTRAINT CK_QUIZ_QUESTION_QuestionType CHECK (QuestionType IN ('Multiple Choice', 'Multiple Selection')),
    CONSTRAINT CK_QUIZ_QUESTION_QuestionNo CHECK (QuestionNo > 0),
    CONSTRAINT CK_QUIZ_QUESTION_Points CHECK (Points > 0)
);
GO

-- ANSWER_OPTION is weak with a weak owner, so its key holds the whole key of QUIZ_QUESTION.
-- The key and CK_ANSWER_OPTION_R08_MaxFive declare the "at most five options" half of R08.
CREATE TABLE dbo.ANSWER_OPTION (
    QuizID          INT           NOT NULL,
    QuestionNo      SMALLINT      NOT NULL,
    OptionNo        SMALLINT      NOT NULL,
    OptionText      NVARCHAR(500) NOT NULL,
    IsCorrect       BIT           NOT NULL,
    CONSTRAINT PK_ANSWER_OPTION PRIMARY KEY (QuizID, QuestionNo, OptionNo),
    CONSTRAINT FK_ANSWER_OPTION_QUIZ_QUESTION FOREIGN KEY (QuizID, QuestionNo) REFERENCES dbo.QUIZ_QUESTION (QuizID, QuestionNo),
    CONSTRAINT CK_ANSWER_OPTION_R08_MaxFive CHECK (OptionNo BETWEEN 1 AND 5)
);
GO

-- Learning cluster. ENROLLS gives LearnerID, GRANTS gives CourseID. R10 is a UNIQUE constraint.
CREATE TABLE dbo.ENROLLMENT (
    EnrollmentID    INT IDENTITY(1,1) NOT NULL,
    EnrolledAt      DATETIME2(0)  NOT NULL,
    Status          VARCHAR(20)   NOT NULL,
    CompletedAt     DATETIME2(0)  NULL,
    LearnerID       INT           NOT NULL,
    CourseID        INT           NOT NULL,
    CONSTRAINT PK_ENROLLMENT PRIMARY KEY (EnrollmentID),
    CONSTRAINT FK_ENROLLMENT_LEARNER FOREIGN KEY (LearnerID) REFERENCES dbo.LEARNER (UserID),
    CONSTRAINT FK_ENROLLMENT_COURSE FOREIGN KEY (CourseID) REFERENCES dbo.COURSE (CourseID),
    CONSTRAINT UQ_ENROLLMENT_R10_LearnerCourse UNIQUE (LearnerID, CourseID),
    CONSTRAINT CK_ENROLLMENT_Status CHECK (Status IN ('Active', 'Completed', 'Withdrawn')),
    CONSTRAINT CK_ENROLLMENT_Completed CHECK (
        (Status = 'Completed' AND CompletedAt IS NOT NULL AND CompletedAt >= EnrolledAt)
        OR (Status <> 'Completed' AND CompletedAt IS NULL))
);
GO

-- LESSON_PROGRESS is N:M between ENROLLMENT and LESSON (mapping step 5).
CREATE TABLE dbo.LESSON_PROGRESS (
    EnrollmentID        INT          NOT NULL,
    LessonID            INT          NOT NULL,
    CompletionStatus    VARCHAR(20)  NOT NULL,
    LastPositionSeconds INT          NOT NULL,
    CompletedAt         DATETIME2(0) NULL,
    CONSTRAINT PK_LESSON_PROGRESS PRIMARY KEY (EnrollmentID, LessonID),
    CONSTRAINT FK_LESSON_PROGRESS_ENROLLMENT FOREIGN KEY (EnrollmentID) REFERENCES dbo.ENROLLMENT (EnrollmentID),
    CONSTRAINT FK_LESSON_PROGRESS_LESSON FOREIGN KEY (LessonID) REFERENCES dbo.LESSON (LessonID),
    CONSTRAINT CK_LESSON_PROGRESS_CompletionStatus CHECK (CompletionStatus IN ('In Progress', 'Completed')),
    CONSTRAINT CK_LESSON_PROGRESS_Completed CHECK (
        (CompletionStatus = 'Completed' AND CompletedAt IS NOT NULL)
        OR (CompletionStatus <> 'Completed' AND CompletedAt IS NULL)),
    CONSTRAINT CK_LESSON_PROGRESS_Position CHECK (LastPositionSeconds >= 0)
);
GO

-- TAKES gives EnrollmentID, ATTEMPT_OF gives QuizID. Score and Passed are stored columns kept by
-- the trigger of section 2.2.2 (D3); data files never insert them. UQ_QUIZ_ATTEMPT_R23_AttemptQuiz
-- exists so that SELECTS can reference (AttemptID, QuizID) and declare R23.
CREATE TABLE dbo.QUIZ_ATTEMPT (
    AttemptID       INT IDENTITY(1,1) NOT NULL,
    AttemptNo       SMALLINT      NOT NULL,
    StartedAt       DATETIME2(0)  NOT NULL,
    SubmittedAt     DATETIME2(0)  NULL,
    EnrollmentID    INT           NOT NULL,
    QuizID          INT           NOT NULL,
    Score           INT           NOT NULL CONSTRAINT DF_QUIZ_ATTEMPT_Score DEFAULT 0,
    Passed          BIT           NULL,
    CONSTRAINT PK_QUIZ_ATTEMPT PRIMARY KEY (AttemptID),
    CONSTRAINT FK_QUIZ_ATTEMPT_ENROLLMENT FOREIGN KEY (EnrollmentID) REFERENCES dbo.ENROLLMENT (EnrollmentID),
    CONSTRAINT FK_QUIZ_ATTEMPT_QUIZ FOREIGN KEY (QuizID) REFERENCES dbo.QUIZ (QuizID),
    CONSTRAINT UQ_QUIZ_ATTEMPT_R23_AttemptQuiz UNIQUE (AttemptID, QuizID),
    CONSTRAINT UQ_QUIZ_ATTEMPT_No UNIQUE (EnrollmentID, QuizID, AttemptNo),
    CONSTRAINT CK_QUIZ_ATTEMPT_AttemptNo CHECK (AttemptNo > 0),
    CONSTRAINT CK_QUIZ_ATTEMPT_Times CHECK (SubmittedAt IS NULL OR SubmittedAt >= StartedAt),
    CONSTRAINT CK_QUIZ_ATTEMPT_Score CHECK (Score >= 0)
);
GO

-- SELECTS is N:M between QUIZ_ATTEMPT and ANSWER_OPTION. Both foreign keys share QuizID, so the
-- chosen option always belongs to the quiz of the attempt (R23).
CREATE TABLE dbo.SELECTS (
    AttemptID       INT           NOT NULL,
    QuizID          INT           NOT NULL,
    QuestionNo      SMALLINT      NOT NULL,
    OptionNo        SMALLINT      NOT NULL,
    CONSTRAINT PK_SELECTS PRIMARY KEY (AttemptID, QuizID, QuestionNo, OptionNo),
    CONSTRAINT FK_SELECTS_QUIZ_ATTEMPT_R23 FOREIGN KEY (AttemptID, QuizID) REFERENCES dbo.QUIZ_ATTEMPT (AttemptID, QuizID),
    CONSTRAINT FK_SELECTS_ANSWER_OPTION FOREIGN KEY (QuizID, QuestionNo, OptionNo) REFERENCES dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo)
);
GO

-- Interaction cluster. ASKS gives EnrollmentID, CONCERNS gives LessonID.
CREATE TABLE dbo.COURSE_QUESTION (
    QuestionID      INT IDENTITY(1,1) NOT NULL,
    Title           NVARCHAR(255) NOT NULL,
    Body            NVARCHAR(MAX) NULL,
    CreatedAt       DATETIME2(0)  NOT NULL,
    Status          VARCHAR(20)   NOT NULL,
    EnrollmentID    INT           NOT NULL,
    LessonID        INT           NULL,
    CONSTRAINT PK_COURSE_QUESTION PRIMARY KEY (QuestionID),
    CONSTRAINT FK_COURSE_QUESTION_ENROLLMENT FOREIGN KEY (EnrollmentID) REFERENCES dbo.ENROLLMENT (EnrollmentID),
    CONSTRAINT FK_COURSE_QUESTION_LESSON FOREIGN KEY (LessonID) REFERENCES dbo.LESSON (LessonID),
    CONSTRAINT CK_COURSE_QUESTION_Status CHECK (Status IN ('Visible', 'Hidden'))
);
GO

-- QUESTION_REPLY is weak (owner COURSE_QUESTION); WRITES gives AuthorID. The filtered unique
-- index declares the "at most one top answer" half of R14.
CREATE TABLE dbo.QUESTION_REPLY (
    QuestionID      INT           NOT NULL,
    ReplyNo         SMALLINT      NOT NULL,
    Body            NVARCHAR(MAX) NOT NULL,
    CreatedAt       DATETIME2(0)  NOT NULL,
    IsTopAnswer     BIT           NOT NULL,
    Status          VARCHAR(20)   NOT NULL,
    AuthorID        INT           NOT NULL,
    CONSTRAINT PK_QUESTION_REPLY PRIMARY KEY (QuestionID, ReplyNo),
    CONSTRAINT FK_QUESTION_REPLY_COURSE_QUESTION FOREIGN KEY (QuestionID) REFERENCES dbo.COURSE_QUESTION (QuestionID),
    CONSTRAINT FK_QUESTION_REPLY_USER_ACCOUNT_Author FOREIGN KEY (AuthorID) REFERENCES dbo.USER_ACCOUNT (UserID),
    CONSTRAINT CK_QUESTION_REPLY_Status CHECK (Status IN ('Visible', 'Hidden')),
    CONSTRAINT CK_QUESTION_REPLY_ReplyNo CHECK (ReplyNo > 0),
    INDEX UX_QUESTION_REPLY_R14_OneTop UNIQUE NONCLUSTERED (QuestionID) WHERE IsTopAnswer = 1
);
GO

-- RATES is 1:1 with total participation of COURSE_REVIEW, so EnrollmentID is UNIQUE and NOT NULL
-- (mapping step 3). R12 is the CHECK on the nine rating levels.
CREATE TABLE dbo.COURSE_REVIEW (
    ReviewID        INT IDENTITY(1,1) NOT NULL,
    Rating          DECIMAL(2,1)  NOT NULL,
    Comment         NVARCHAR(MAX) NULL,
    CreatedAt       DATETIME2(0)  NOT NULL,
    UpdatedAt       DATETIME2(0)  NULL,
    Status          VARCHAR(20)   NOT NULL,
    EnrollmentID    INT           NOT NULL,
    CONSTRAINT PK_COURSE_REVIEW PRIMARY KEY (ReviewID),
    CONSTRAINT FK_COURSE_REVIEW_ENROLLMENT FOREIGN KEY (EnrollmentID) REFERENCES dbo.ENROLLMENT (EnrollmentID),
    CONSTRAINT UQ_COURSE_REVIEW_Enrollment UNIQUE (EnrollmentID),
    CONSTRAINT CK_COURSE_REVIEW_R12_Rating CHECK (Rating IN (1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0)),
    CONSTRAINT CK_COURSE_REVIEW_Status CHECK (Status IN ('Visible', 'Hidden')),
    CONSTRAINT CK_COURSE_REVIEW_UpdatedAt CHECK (UpdatedAt IS NULL OR UpdatedAt >= CreatedAt)
);
GO
