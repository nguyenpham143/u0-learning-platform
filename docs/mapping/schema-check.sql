-- Relational schema of the U0 design (Online Learning Platform), result of mapping the EERD
-- with Steps 1 to 9 of slide 3A. Names follow docs/design/data-dictionary.md (v1.1).
--
-- Purpose: prove that the schema can be created as drawn. Tables are created in an order in
-- which every referenced table exists first, so the script also runs on MySQL 8 with foreign
-- key checks on. Derived attributes (Age, AverageRating, ProgressPercentage, Score, Passed)
-- are not stored; Assignment 2 computes them in views. The semantic constraints C01 to C15
-- of Section 1.3 are not enforced here; Assignment 2 adds them as CHECK constraints and
-- triggers.
--
-- Test: python3 tools/kiem_tra_nhat_quan.py luoc-do

-- Step 1: regular entity types. Step 8A: superclass USER_ACCOUNT and one relation per subclass.

CREATE TABLE USER_ACCOUNT (
    UserID          INT          NOT NULL,
    Email           VARCHAR(255) NOT NULL,
    PasswordHash    VARCHAR(255) NOT NULL,
    FirstName       VARCHAR(50)  NOT NULL,
    LastName        VARCHAR(50)  NOT NULL,
    DateOfBirth     DATE         NOT NULL,
    Status          VARCHAR(20)  NOT NULL CHECK (Status IN ('Active', 'Deactivated', 'Suspended')),
    CreatedAt       TIMESTAMP    NOT NULL,
    PRIMARY KEY (UserID),
    UNIQUE (Email)
);

CREATE TABLE LEARNER (
    UserID            INT          NOT NULL,
    PreferredLanguage VARCHAR(40),
    LearningGoal      VARCHAR(255),
    PRIMARY KEY (UserID),
    FOREIGN KEY (UserID) REFERENCES USER_ACCOUNT (UserID)
);

CREATE TABLE INSTRUCTOR (
    UserID          INT          NOT NULL,
    Headline        VARCHAR(60)  NOT NULL,
    Biography       TEXT,
    PRIMARY KEY (UserID),
    FOREIGN KEY (UserID) REFERENCES USER_ACCOUNT (UserID)
);

CREATE TABLE ADMINISTRATOR (
    UserID          INT          NOT NULL,
    EmployeeCode    VARCHAR(20)  NOT NULL,
    JobTitle        VARCHAR(60),
    PRIMARY KEY (UserID),
    FOREIGN KEY (UserID) REFERENCES USER_ACCOUNT (UserID)
);

-- SUBMITS (1:N, total on the application side) and DECIDES (1:N, partial) become foreign keys.

CREATE TABLE INSTRUCTOR_APPLICATION (
    ApplicationID   INT          NOT NULL,
    SubmittedAt     TIMESTAMP    NOT NULL,
    Status          VARCHAR(20)  NOT NULL CHECK (Status IN ('Pending', 'Approved', 'Rejected')),
    DecisionAt      TIMESTAMP,
    Notes           TEXT,
    ApplicantID     INT          NOT NULL,
    DeciderID       INT,
    PRIMARY KEY (ApplicationID),
    FOREIGN KEY (ApplicantID) REFERENCES USER_ACCOUNT (UserID),
    FOREIGN KEY (DeciderID) REFERENCES ADMINISTRATOR (UserID)
);

-- HAS_SUBCATEGORY is recursive: ParentCategoryID plays the role ParentCategory and is empty
-- for a top-level category.

CREATE TABLE CATEGORY (
    CategoryID       INT          NOT NULL,
    Name             VARCHAR(100) NOT NULL,
    Description      TEXT,
    ParentCategoryID INT,
    PRIMARY KEY (CategoryID),
    FOREIGN KEY (ParentCategoryID) REFERENCES CATEGORY (CategoryID)
);

CREATE TABLE TOPIC (
    TopicID         INT          NOT NULL,
    Name            VARCHAR(100) NOT NULL,
    PRIMARY KEY (TopicID)
);

CREATE TABLE COURSE (
    CourseID        INT          NOT NULL,
    Title           VARCHAR(120) NOT NULL,
    Subtitle        VARCHAR(160),
    Description     TEXT,
    Level           VARCHAR(20)  CHECK (Level IN ('Beginner', 'Intermediate', 'Expert', 'All Levels')),
    Language        VARCHAR(40)  NOT NULL,
    Status          VARCHAR(20)  NOT NULL CHECK (Status IN ('Draft', 'In Review', 'Needs Fixes', 'Live', 'Unpublished')),
    CreatedAt       TIMESTAMP    NOT NULL,
    PublishedAt     TIMESTAMP,
    CategoryID      INT          NOT NULL,
    PRIMARY KEY (CourseID),
    FOREIGN KEY (CategoryID) REFERENCES CATEGORY (CategoryID)
);

-- Step 6: one relation per multivalued attribute of COURSE.

CREATE TABLE COURSE_LEARNING_OUTCOME (
    CourseID        INT          NOT NULL,
    LearningOutcome VARCHAR(255) NOT NULL,
    PRIMARY KEY (CourseID, LearningOutcome),
    FOREIGN KEY (CourseID) REFERENCES COURSE (CourseID)
);

CREATE TABLE COURSE_REQUIREMENT (
    CourseID        INT          NOT NULL,
    Requirement     VARCHAR(255) NOT NULL,
    PRIMARY KEY (CourseID, Requirement),
    FOREIGN KEY (CourseID) REFERENCES COURSE (CourseID)
);

-- Step 5: TAGGED_WITH and TEACHES are N:M relationships with their own attributes.

CREATE TABLE TAGGED_WITH (
    TopicID         INT          NOT NULL,
    CourseID        INT          NOT NULL,
    IsPrimary       BOOLEAN      NOT NULL,
    PRIMARY KEY (TopicID, CourseID),
    FOREIGN KEY (TopicID) REFERENCES TOPIC (TopicID),
    FOREIGN KEY (CourseID) REFERENCES COURSE (CourseID)
);

CREATE TABLE TEACHES (
    InstructorID    INT          NOT NULL,
    CourseID        INT          NOT NULL,
    AssignedAt      TIMESTAMP    NOT NULL,
    IsOwner         BOOLEAN      NOT NULL,
    IsVisible       BOOLEAN      NOT NULL,
    PRIMARY KEY (InstructorID, CourseID),
    FOREIGN KEY (InstructorID) REFERENCES INSTRUCTOR (UserID),
    FOREIGN KEY (CourseID) REFERENCES COURSE (CourseID)
);

-- UNDERGOES (1:N, total on the review side) and EVALUATES (1:N, partial) become foreign keys.

CREATE TABLE PUBLICATION_REVIEW (
    PublicationReviewID INT       NOT NULL,
    SubmittedAt     TIMESTAMP    NOT NULL,
    Decision        VARCHAR(20)  CHECK (Decision IN ('Approved', 'Needs Fixes')),
    Feedback        TEXT,
    ReviewedAt      TIMESTAMP,
    CourseID        INT          NOT NULL,
    ReviewerID      INT,
    PRIMARY KEY (PublicationReviewID),
    FOREIGN KEY (CourseID) REFERENCES COURSE (CourseID),
    FOREIGN KEY (ReviewerID) REFERENCES ADMINISTRATOR (UserID)
);

-- Step 2: MODULE is a weak entity owned by COURSE through HAS_MODULE.

CREATE TABLE MODULE (
    CourseID        INT          NOT NULL,
    ModuleNo        SMALLINT     NOT NULL,
    Title           VARCHAR(120) NOT NULL,
    Description     TEXT,
    DisplayOrder    SMALLINT     NOT NULL,
    PRIMARY KEY (CourseID, ModuleNo),
    FOREIGN KEY (CourseID) REFERENCES COURSE (CourseID)
);

-- HAS_LESSON and HAS_QUIZ: the foreign key to MODULE has both columns of its key.

CREATE TABLE LESSON (
    LessonID        INT          NOT NULL,
    Title           VARCHAR(120) NOT NULL,
    ContentType     VARCHAR(10)  NOT NULL CHECK (ContentType IN ('Video', 'Article')),
    ResourceURL     VARCHAR(500) NOT NULL,
    DurationMinutes SMALLINT     NOT NULL,
    DisplayOrder    SMALLINT     NOT NULL,
    IsPreview       BOOLEAN      NOT NULL,
    CourseID        INT          NOT NULL,
    ModuleNo        SMALLINT     NOT NULL,
    PRIMARY KEY (LessonID),
    FOREIGN KEY (CourseID, ModuleNo) REFERENCES MODULE (CourseID, ModuleNo)
);

CREATE TABLE QUIZ (
    QuizID          INT          NOT NULL,
    Title           VARCHAR(120) NOT NULL,
    QuizType        VARCHAR(20)  NOT NULL CHECK (QuizType IN ('Quiz', 'Practice Test')),
    PassingScore    SMALLINT,
    TimeLimitMinutes SMALLINT,
    DisplayOrder    SMALLINT     NOT NULL,
    CourseID        INT          NOT NULL,
    ModuleNo        SMALLINT     NOT NULL,
    PRIMARY KEY (QuizID),
    FOREIGN KEY (CourseID, ModuleNo) REFERENCES MODULE (CourseID, ModuleNo)
);

-- Step 2: QUIZ_QUESTION is weak (owner QUIZ); ANSWER_OPTION is weak with a weak owner, so its
-- key holds the whole key of QUIZ_QUESTION. RELATES_TO (1:N, partial) is RelatedLessonID.

CREATE TABLE QUIZ_QUESTION (
    QuizID          INT          NOT NULL,
    QuestionNo      SMALLINT     NOT NULL,
    Prompt          TEXT         NOT NULL,
    QuestionType    VARCHAR(20)  NOT NULL CHECK (QuestionType IN ('Multiple Choice', 'Multiple Selection')),
    Points          SMALLINT     NOT NULL,
    Explanation     TEXT,
    RelatedLessonID INT,
    PRIMARY KEY (QuizID, QuestionNo),
    FOREIGN KEY (QuizID) REFERENCES QUIZ (QuizID),
    FOREIGN KEY (RelatedLessonID) REFERENCES LESSON (LessonID)
);

CREATE TABLE ANSWER_OPTION (
    QuizID          INT          NOT NULL,
    QuestionNo      SMALLINT     NOT NULL,
    OptionNo        SMALLINT     NOT NULL,
    OptionText      VARCHAR(500) NOT NULL,
    IsCorrect       BOOLEAN      NOT NULL,
    PRIMARY KEY (QuizID, QuestionNo, OptionNo),
    FOREIGN KEY (QuizID, QuestionNo) REFERENCES QUIZ_QUESTION (QuizID, QuestionNo)
);

-- ENROLLS and GRANTS (both 1:N, total on the enrollment side) become foreign keys.

CREATE TABLE ENROLLMENT (
    EnrollmentID    INT          NOT NULL,
    EnrolledAt      TIMESTAMP    NOT NULL,
    Status          VARCHAR(20)  NOT NULL CHECK (Status IN ('Active', 'Completed', 'Withdrawn')),
    CompletedAt     TIMESTAMP,
    LearnerID       INT          NOT NULL,
    CourseID        INT          NOT NULL,
    PRIMARY KEY (EnrollmentID),
    FOREIGN KEY (LearnerID) REFERENCES LEARNER (UserID),
    FOREIGN KEY (CourseID) REFERENCES COURSE (CourseID)
);

-- Step 5: LESSON_PROGRESS is an N:M relationship between ENROLLMENT and LESSON.

CREATE TABLE LESSON_PROGRESS (
    EnrollmentID    INT          NOT NULL,
    LessonID        INT          NOT NULL,
    CompletionStatus VARCHAR(20) NOT NULL CHECK (CompletionStatus IN ('In Progress', 'Completed')),
    LastPositionSeconds INT      NOT NULL,
    CompletedAt     TIMESTAMP,
    PRIMARY KEY (EnrollmentID, LessonID),
    FOREIGN KEY (EnrollmentID) REFERENCES ENROLLMENT (EnrollmentID),
    FOREIGN KEY (LessonID) REFERENCES LESSON (LessonID)
);

-- TAKES and ATTEMPT_OF (both 1:N, total on the attempt side) become foreign keys.

CREATE TABLE QUIZ_ATTEMPT (
    AttemptID       INT          NOT NULL,
    AttemptNo       SMALLINT     NOT NULL,
    StartedAt       TIMESTAMP    NOT NULL,
    SubmittedAt     TIMESTAMP,
    EnrollmentID    INT          NOT NULL,
    QuizID          INT          NOT NULL,
    PRIMARY KEY (AttemptID),
    FOREIGN KEY (EnrollmentID) REFERENCES ENROLLMENT (EnrollmentID),
    FOREIGN KEY (QuizID) REFERENCES QUIZ (QuizID)
);

-- Step 5: SELECTS is N:M between QUIZ_ATTEMPT and ANSWER_OPTION; the foreign key to
-- ANSWER_OPTION has all three columns of its key.

CREATE TABLE SELECTS (
    AttemptID       INT          NOT NULL,
    QuizID          INT          NOT NULL,
    QuestionNo      SMALLINT     NOT NULL,
    OptionNo        SMALLINT     NOT NULL,
    PRIMARY KEY (AttemptID, QuizID, QuestionNo, OptionNo),
    FOREIGN KEY (AttemptID) REFERENCES QUIZ_ATTEMPT (AttemptID),
    FOREIGN KEY (QuizID, QuestionNo, OptionNo) REFERENCES ANSWER_OPTION (QuizID, QuestionNo, OptionNo)
);

-- ASKS (1:N, total on the question side) and CONCERNS (1:N, partial) become foreign keys.

CREATE TABLE COURSE_QUESTION (
    QuestionID      INT          NOT NULL,
    Title           VARCHAR(255) NOT NULL,
    Body            TEXT,
    CreatedAt       TIMESTAMP    NOT NULL,
    Status          VARCHAR(20)  NOT NULL CHECK (Status IN ('Visible', 'Hidden')),
    EnrollmentID    INT          NOT NULL,
    LessonID        INT,
    PRIMARY KEY (QuestionID),
    FOREIGN KEY (EnrollmentID) REFERENCES ENROLLMENT (EnrollmentID),
    FOREIGN KEY (LessonID) REFERENCES LESSON (LessonID)
);

-- Step 2: QUESTION_REPLY is weak (owner COURSE_QUESTION). WRITES (1:N, total) is AuthorID.

CREATE TABLE QUESTION_REPLY (
    QuestionID      INT          NOT NULL,
    ReplyNo         SMALLINT     NOT NULL,
    Body            TEXT         NOT NULL,
    CreatedAt       TIMESTAMP    NOT NULL,
    IsTopAnswer     BOOLEAN      NOT NULL,
    Status          VARCHAR(20)  NOT NULL CHECK (Status IN ('Visible', 'Hidden')),
    AuthorID        INT          NOT NULL,
    PRIMARY KEY (QuestionID, ReplyNo),
    FOREIGN KEY (QuestionID) REFERENCES COURSE_QUESTION (QuestionID),
    FOREIGN KEY (AuthorID) REFERENCES USER_ACCOUNT (UserID)
);

-- Step 3: RATES is 1:1 with total participation of COURSE_REVIEW, so the foreign key goes into
-- COURSE_REVIEW and is UNIQUE and NOT NULL.

CREATE TABLE COURSE_REVIEW (
    ReviewID        INT          NOT NULL,
    Rating          DECIMAL(2,1) NOT NULL CHECK (Rating IN (1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0)),
    Comment         TEXT,
    CreatedAt       TIMESTAMP    NOT NULL,
    UpdatedAt       TIMESTAMP,
    Status          VARCHAR(20)  NOT NULL CHECK (Status IN ('Visible', 'Hidden')),
    EnrollmentID    INT          NOT NULL,
    PRIMARY KEY (ReviewID),
    UNIQUE (EnrollmentID),
    FOREIGN KEY (EnrollmentID) REFERENCES ENROLLMENT (EnrollmentID)
);
