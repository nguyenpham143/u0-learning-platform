-- Serves: Assignment 2, section 1.2, sample data of the Courses cluster (spec 7).
-- Author: role B, task B08 (written ahead by role A on 27 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- The eight courses of spec 7.3, with keys reserved in spec 7.2.
--
-- | Course | Title                        | Status      | Owner | Co-teacher       | Category            | Lessons | Video min | Outcomes |
-- | 1      | SQL Server for Beginners     | Live        | 6     |                  | 5 Databases         | 7       | 50        | 5        |
-- | 2      | Python Data Analysis         | Live        | 8     | 9 (not visible)  | 4 Data Science      | 6       | 42        | 4        |
-- | 3      | React Web Apps               | Live        | 7     | 5 (admin)        | 3 Web Development   | 6       | 34        | 4        |
-- | 4      | Agile with Scrum             | Live        | 9     |                  | 7 Project Management| 5       | 16        | 4        |
-- | 5      | Node.js REST APIs            | Unpublished | 7     |                  | 3 Web Development   | 6       | 34        | 4        |
-- | 6      | Machine Learning Basics      | In Review   | 8     |                  | 4 Data Science      | 5       | 27        | 4        |
-- | 7      | Mobile Apps with Flutter     | Needs Fixes | 8     |                  | 6 Mobile Development| 5       | 21        | 4        |
-- | 8      | Intro to Project Management  | Draft       | 9     |                  | 7 Project Management| 3       | 10        | 2        |
--
-- Rows used by demos and tests (spec 7.3, 8.1.4, 8.2):
--   2.1: course 8 is the only Draft course with no review, so its owner 9 can delete it and anyone
--   else gets 51034. Course 1 has enrollments (09-data-4), so deleting it gives 51032. Courses 6 and
--   7 have publication reviews, so deleting them gives 51033. Instructor 7 does not teach course 1,
--   so updating course 1 as instructor 7 gives 51012. Course 6 is In Review, so updating it gives 51021.
--   Course 5 is Unpublished and its latest review (6) is Approved, so it may go Live again (R20).
--   2.2.1: course 8 has 3 lessons, 10 video minutes and 2 outcomes, so sending it is blocked. Course
--   7 is Needs Fixes but now meets R06, so sending it again works. Course 4 has exactly 5 lessons and
--   16 video minutes: deleting lesson 24 (an article) is blocked, and turning lesson 23 (a 5 minute
--   video) into an article is blocked with 11 minutes left. Nothing may reference lesson 24: no
--   LESSON_PROGRESS row (09-data-4), no QUIZ_QUESTION.RelatedLessonID (09-data-3) and no
--   COURSE_QUESTION.LessonID (09-data-6), or a foreign key answers 547 before R06 answers 50006.
--   R07: administrator 5 co-teaches course 3, so they cannot review it; their only review is of
--   course 4. Course 3 also shows the Needs Fixes then Approved history (reviews 3 and 5).
--   R13: co-teacher 9 of course 2 is not visible, so they are not a visible instructor of course 2.
-- Notes for the other data files:
--   09-data-3: lesson DisplayOrder starts at 1 in every module with no gaps; a quiz takes the next
--   free order of its module (R15). The practice test of course 1 fits module (1, 3) at order 2.
--   09-data-4: enroll only in courses 1 to 5 (Live or once Live, all published by 12 Sep 2026).
--   Instructor 9 is also a learner; they teach courses 2, 4 and 8, so do not enroll them there.
-- Insert order follows the triggers (spec 7.1): courses start as Draft; owners (R03), topics in one
-- INSERT with one primary each (R04, before any course has PublishedAt, R05), content and outcomes
-- come first; then each submission walks the real life cycle in date order: a pending review, the
-- course In Review (R06 checks the content), the decision, then Live with PublishedAt or Needs Fixes
-- (R20 needs the latest review Approved). All dates lie between 1 Sep and 31 Oct 2026.

SET IDENTITY_INSERT dbo.CATEGORY ON;
INSERT INTO dbo.CATEGORY (CategoryID, Name, Description, ParentCategoryID) VALUES
    (1, N'Development',         N'Programming, data and software engineering.', NULL),
    (2, N'Business',            N'Management and teamwork skills.', NULL),
    (3, N'Web Development',     N'Front end and back end web technologies.', 1),
    (4, N'Data Science',        N'Data analysis and machine learning.', 1),
    (5, N'Databases',           N'Relational databases and SQL.', 1),
    (6, N'Mobile Development',  N'Apps for Android and iOS.', 1),
    (7, N'Project Management',  N'Planning and running projects.', 2);
SET IDENTITY_INSERT dbo.CATEGORY OFF;

SET IDENTITY_INSERT dbo.TOPIC ON;
INSERT INTO dbo.TOPIC (TopicID, Name) VALUES
    (1, N'SQL'), (2, N'Python'), (3, N'pandas'), (4, N'React'), (5, N'JavaScript'),
    (6, N'Node.js'), (7, N'Scrum'), (8, N'Project Planning'), (9, N'Machine Learning'), (10, N'Flutter');
SET IDENTITY_INSERT dbo.TOPIC OFF;
GO

-- Every course starts as a Draft. Status and PublishedAt change later through the life cycle.
SET IDENTITY_INSERT dbo.COURSE ON;
INSERT INTO dbo.COURSE (CourseID, Title, Subtitle, Description, Level, Language, Status, CreatedAt, PublishedAt, CategoryID) VALUES
    (1, N'SQL Server for Beginners', N'Write your first queries on a real database',
        N'Install SQL Server, create tables and answer business questions with SELECT, JOIN and GROUP BY.',
        'Beginner', N'English', 'Draft', '2026-09-05 08:00:00', NULL, 5),
    (2, N'Python Data Analysis', N'Clean, explore and chart data with pandas',
        N'Load real data sets, fix messy values and turn them into clear charts.',
        'Intermediate', N'English', 'Draft', '2026-09-05 09:00:00', NULL, 4),
    (3, N'React Web Apps', N'Build interactive pages with components and hooks',
        N'Create a small shop front with React components, state, hooks and data from an API.',
        'Intermediate', N'English', 'Draft', '2026-09-06 08:00:00', NULL, 3),
    (4, N'Agile with Scrum', N'Run sprints that deliver',
        N'Roles, events and artifacts of Scrum, with templates you can use in your next sprint.',
        'All Levels', N'Vietnamese', 'Draft', '2026-09-07 08:00:00', NULL, 7),
    (5, N'Node.js REST APIs', N'Design and build an API with Express',
        N'Plan resources, write routes, validate input and connect the API to a database.',
        'Intermediate', N'English', 'Draft', '2026-09-08 08:00:00', NULL, 3),
    (6, N'Machine Learning Basics', N'From linear regression to decision trees',
        N'Train and evaluate your first models with scikit-learn on small, friendly data sets.',
        'Beginner', N'English', 'Draft', '2026-09-14 08:00:00', NULL, 4),
    (7, N'Mobile Apps with Flutter', N'One code base for Android and iOS',
        N'Build and ship a to-do app with Flutter widgets, navigation and local storage.',
        'Beginner', N'English', 'Draft', '2026-09-15 08:00:00', NULL, 6),
    (8, N'Intro to Project Management', NULL,
        N'Scope, schedule and risk for small projects. Still being written.',
        NULL, N'Vietnamese', 'Draft', '2026-10-20 08:00:00', NULL, 7);
SET IDENTITY_INSERT dbo.COURSE OFF;
GO

-- Owners and co-teachers. Instructor approvals end on 4 Sep 2026 (09-data-1), before any course.
INSERT INTO dbo.TEACHES (InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) VALUES
    (6, 1, '2026-09-05 08:00:00', 1, 1),
    (8, 2, '2026-09-05 09:00:00', 1, 1),
    (9, 2, '2026-09-06 10:00:00', 0, 0),
    (7, 3, '2026-09-06 08:00:00', 1, 1),
    (5, 3, '2026-09-07 09:00:00', 0, 1),
    (9, 4, '2026-09-07 08:00:00', 1, 1),
    (7, 5, '2026-09-08 08:00:00', 1, 1),
    (8, 6, '2026-09-14 08:00:00', 1, 1),
    (8, 7, '2026-09-15 08:00:00', 1, 1),
    (9, 8, '2026-10-20 08:00:00', 1, 1);

-- All topics in one INSERT, exactly one primary topic per course (R04).
INSERT INTO dbo.TAGGED_WITH (TopicID, CourseID, IsPrimary) VALUES
    (1, 1, 1),
    (2, 2, 1), (3, 2, 0),
    (4, 3, 1), (5, 3, 0),
    (7, 4, 1), (8, 4, 0),
    (6, 5, 1), (5, 5, 0),
    (9, 6, 1), (2, 6, 0), (3, 6, 0),
    (10, 7, 1),
    (8, 8, 1), (7, 8, 0);

INSERT INTO dbo.COURSE_LEARNING_OUTCOME (CourseID, LearningOutcome) VALUES
    (1, N'Install SQL Server and connect to it'),
    (1, N'Create tables with keys and constraints'),
    (1, N'Filter and sort rows with SELECT and WHERE'),
    (1, N'Combine tables with JOIN'),
    (1, N'Summarise data with GROUP BY and HAVING'),
    (2, N'Load CSV and Excel files into pandas'),
    (2, N'Clean missing and duplicate values'),
    (2, N'Group and aggregate data'),
    (2, N'Draw clear charts with matplotlib'),
    (3, N'Split a page into reusable components'),
    (3, N'Manage state with hooks'),
    (3, N'Fetch data from a REST API'),
    (3, N'Deploy a React app'),
    (4, N'Explain the three Scrum roles'),
    (4, N'Plan a sprint with a clear goal'),
    (4, N'Run a useful daily scrum'),
    (4, N'Hold a retrospective that leads to change'),
    (5, N'Design REST resources and routes'),
    (5, N'Build an API with Express'),
    (5, N'Validate input and return clear errors'),
    (5, N'Connect an API to a database'),
    (6, N'Prepare data for training'),
    (6, N'Train a linear regression model'),
    (6, N'Train a decision tree'),
    (6, N'Measure model accuracy'),
    (7, N'Lay out screens with Flutter widgets'),
    (7, N'Move between screens'),
    (7, N'Store data on the device'),
    (7, N'Publish a test build'),
    (8, N'Write a project scope statement'),
    (8, N'Build a simple schedule');

INSERT INTO dbo.COURSE_REQUIREMENT (CourseID, Requirement) VALUES
    (1, N'A Windows, macOS or Linux computer'),
    (2, N'Basic Python syntax'),
    (3, N'HTML, CSS and basic JavaScript'),
    (4, N'No experience needed'),
    (5, N'Basic JavaScript'),
    (6, N'Python and high school algebra'),
    (7, N'Any programming language'),
    (8, N'No experience needed');

INSERT INTO dbo.MODULE (CourseID, ModuleNo, Title, Description, DisplayOrder) VALUES
    (1, 1, N'Getting started', NULL, 1),
    (1, 2, N'Querying data', NULL, 2),
    (1, 3, N'Summarising data', NULL, 3),
    (2, 1, N'pandas basics', NULL, 1),
    (2, 2, N'Cleaning and charts', NULL, 2),
    (3, 1, N'Components', NULL, 1),
    (3, 2, N'Hooks and data', NULL, 2),
    (4, 1, N'Scrum foundations', NULL, 1),
    (4, 2, N'Running a sprint', NULL, 2),
    (5, 1, N'API design', NULL, 1),
    (5, 2, N'Building with Express', NULL, 2),
    (6, 1, N'Data and models', NULL, 1),
    (6, 2, N'Evaluation', NULL, 2),
    (7, 1, N'Widgets and layout', NULL, 1),
    (7, 2, N'Navigation and storage', NULL, 2),
    (8, 1, N'Project basics', NULL, 1);
GO

SET IDENTITY_INSERT dbo.LESSON ON;
INSERT INTO dbo.LESSON (LessonID, Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview, CourseID, ModuleNo) VALUES
    (1,  N'Install SQL Server',             'Video',   'https://example.com/courses/1/lessons/1',   8, 1, 1, 1, 1),
    (2,  N'Databases and tables',           'Video',   'https://example.com/courses/1/lessons/2',  10, 2, 0, 1, 1),
    (3,  N'Data types cheat sheet',         'Article', 'https://example.com/courses/1/lessons/3',   5, 3, 0, 1, 1),
    (4,  N'SELECT and WHERE',               'Video',   'https://example.com/courses/1/lessons/4',  12, 1, 0, 1, 2),
    (5,  N'Joining tables',                 'Video',   'https://example.com/courses/1/lessons/5',   9, 2, 0, 1, 2),
    (6,  N'Practice queries',               'Article', 'https://example.com/courses/1/lessons/6',   6, 3, 0, 1, 2),
    (7,  N'GROUP BY and HAVING',            'Video',   'https://example.com/courses/1/lessons/7',  11, 1, 0, 1, 3),
    (8,  N'Setting up Python',              'Video',   'https://example.com/courses/2/lessons/8',   9, 1, 1, 2, 1),
    (9,  N'pandas DataFrames',              'Video',   'https://example.com/courses/2/lessons/9',  12, 2, 0, 2, 1),
    (10, N'Reading files',                  'Article', 'https://example.com/courses/2/lessons/10',  6, 3, 0, 2, 1),
    (11, N'Cleaning messy data',            'Video',   'https://example.com/courses/2/lessons/11', 10, 1, 0, 2, 2),
    (12, N'Charts with matplotlib',         'Video',   'https://example.com/courses/2/lessons/12', 11, 2, 0, 2, 2),
    (13, N'Chart checklist',                'Article', 'https://example.com/courses/2/lessons/13',  5, 3, 0, 2, 2),
    (14, N'Your first component',           'Video',   'https://example.com/courses/3/lessons/14',  7, 1, 1, 3, 1),
    (15, N'Props and state',                'Video',   'https://example.com/courses/3/lessons/15',  9, 2, 0, 3, 1),
    (16, N'JSX rules',                      'Article', 'https://example.com/courses/3/lessons/16',  4, 3, 0, 3, 1),
    (17, N'useState and useEffect',         'Video',   'https://example.com/courses/3/lessons/17', 10, 1, 0, 3, 2),
    (18, N'Fetching data',                  'Video',   'https://example.com/courses/3/lessons/18',  8, 2, 0, 3, 2),
    (19, N'Deploying the app',              'Article', 'https://example.com/courses/3/lessons/19',  5, 3, 0, 3, 2),
    (20, N'What is Scrum',                  'Video',   'https://example.com/courses/4/lessons/20',  5, 1, 1, 4, 1),
    (21, N'The three roles',                'Video',   'https://example.com/courses/4/lessons/21',  6, 2, 0, 4, 1),
    (22, N'Scrum guide summary',            'Article', 'https://example.com/courses/4/lessons/22',  4, 3, 0, 4, 1),
    (23, N'Sprint planning',                'Video',   'https://example.com/courses/4/lessons/23',  5, 1, 0, 4, 2),
    (24, N'Retrospective checklist',        'Article', 'https://example.com/courses/4/lessons/24',  3, 2, 0, 4, 2),
    (25, N'What REST means',                'Video',   'https://example.com/courses/5/lessons/25',  8, 1, 1, 5, 1),
    (26, N'Designing routes',               'Video',   'https://example.com/courses/5/lessons/26', 10, 2, 0, 5, 1),
    (27, N'HTTP status codes',              'Article', 'https://example.com/courses/5/lessons/27',  4, 3, 0, 5, 1),
    (28, N'Express from scratch',           'Video',   'https://example.com/courses/5/lessons/28',  9, 1, 0, 5, 2),
    (29, N'Validating input',               'Video',   'https://example.com/courses/5/lessons/29',  7, 2, 0, 5, 2),
    (30, N'Connecting a database',          'Article', 'https://example.com/courses/5/lessons/30',  5, 3, 0, 5, 2),
    (31, N'What a model learns',            'Video',   'https://example.com/courses/6/lessons/31', 10, 1, 1, 6, 1),
    (32, N'Linear regression',              'Video',   'https://example.com/courses/6/lessons/32',  8, 2, 0, 6, 1),
    (33, N'Preparing data',                 'Article', 'https://example.com/courses/6/lessons/33',  6, 3, 0, 6, 1),
    (34, N'Decision trees',                 'Video',   'https://example.com/courses/6/lessons/34',  9, 1, 0, 6, 2),
    (35, N'Accuracy and overfitting',       'Article', 'https://example.com/courses/6/lessons/35',  5, 2, 0, 6, 2),
    (36, N'Installing Flutter',             'Video',   'https://example.com/courses/7/lessons/36',  6, 1, 1, 7, 1),
    (37, N'Widgets and layout',             'Video',   'https://example.com/courses/7/lessons/37',  7, 2, 0, 7, 1),
    (38, N'Widget cheat sheet',             'Article', 'https://example.com/courses/7/lessons/38',  4, 3, 0, 7, 1),
    (39, N'Navigation and storage',         'Video',   'https://example.com/courses/7/lessons/39',  8, 1, 0, 7, 2),
    (40, N'Publishing a test build',        'Article', 'https://example.com/courses/7/lessons/40',  3, 2, 0, 7, 2),
    (41, N'What a project is',              'Video',   'https://example.com/courses/8/lessons/41',  6, 1, 1, 8, 1),
    (42, N'Scope statement template',       'Article', 'https://example.com/courses/8/lessons/42',  5, 2, 0, 8, 1),
    (43, N'Simple schedules',               'Video',   'https://example.com/courses/8/lessons/43',  4, 3, 0, 8, 1);
SET IDENTITY_INSERT dbo.LESSON OFF;
GO

-- Life cycle in date order. Each submission: pending review, course In Review, decision, result.
SET IDENTITY_INSERT dbo.PUBLICATION_REVIEW ON;

-- Review 1: course 1 approved by administrator 2.
INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, CourseID) VALUES (1, '2026-09-06 09:00:00', 1);
UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 1;
UPDATE dbo.PUBLICATION_REVIEW SET Decision = 'Approved', Feedback = N'Clear and complete.', ReviewedAt = '2026-09-07 09:00:00', ReviewerID = 2 WHERE PublicationReviewID = 1;
UPDATE dbo.COURSE SET Status = 'Live', PublishedAt = '2026-09-07 10:00:00' WHERE CourseID = 1;

-- Review 2: course 2 approved by administrator 3.
INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, CourseID) VALUES (2, '2026-09-07 10:00:00', 2);
UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 2;
UPDATE dbo.PUBLICATION_REVIEW SET Decision = 'Approved', Feedback = N'Good data sets.', ReviewedAt = '2026-09-08 09:00:00', ReviewerID = 3 WHERE PublicationReviewID = 2;
UPDATE dbo.COURSE SET Status = 'Live', PublishedAt = '2026-09-08 10:00:00' WHERE CourseID = 2;

-- Review 3: course 3 sent back by administrator 2 (not administrator 5, who co-teaches it, R07).
INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, CourseID) VALUES (3, '2026-09-08 10:00:00', 3);
UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 3;
UPDATE dbo.PUBLICATION_REVIEW SET Decision = 'Needs Fixes', Feedback = N'Add captions to the videos and a short deployment guide.', ReviewedAt = '2026-09-09 09:00:00', ReviewerID = 2 WHERE PublicationReviewID = 3;
UPDATE dbo.COURSE SET Status = 'Needs Fixes' WHERE CourseID = 3;

-- Review 4: course 4 approved by administrator 5, who does not teach it.
INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, CourseID) VALUES (4, '2026-09-09 10:00:00', 4);
UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 4;
UPDATE dbo.PUBLICATION_REVIEW SET Decision = 'Approved', Feedback = N'Short and practical.', ReviewedAt = '2026-09-10 09:00:00', ReviewerID = 5 WHERE PublicationReviewID = 4;
UPDATE dbo.COURSE SET Status = 'Live', PublishedAt = '2026-09-10 10:00:00' WHERE CourseID = 4;

-- Review 5: course 3 sent again and approved by administrator 3.
INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, CourseID) VALUES (5, '2026-09-10 09:00:00', 3);
UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 3;
UPDATE dbo.PUBLICATION_REVIEW SET Decision = 'Approved', Feedback = N'Captions added. Ready.', ReviewedAt = '2026-09-11 09:00:00', ReviewerID = 3 WHERE PublicationReviewID = 5;
UPDATE dbo.COURSE SET Status = 'Live', PublishedAt = '2026-09-11 10:00:00' WHERE CourseID = 3;

-- Review 6: course 5 approved by administrator 1. It goes Unpublished at the end of this file.
INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, CourseID) VALUES (6, '2026-09-11 10:00:00', 5);
UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 5;
UPDATE dbo.PUBLICATION_REVIEW SET Decision = 'Approved', Feedback = N'Well structured.', ReviewedAt = '2026-09-12 09:00:00', ReviewerID = 1 WHERE PublicationReviewID = 6;
UPDATE dbo.COURSE SET Status = 'Live', PublishedAt = '2026-09-12 10:00:00' WHERE CourseID = 5;

-- Reviews 7 and 8: course 7 sent back twice; its content has met R06 since the first time.
INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, CourseID) VALUES (7, '2026-09-25 10:00:00', 7);
UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 7;
UPDATE dbo.PUBLICATION_REVIEW SET Decision = 'Needs Fixes', Feedback = N'Two videos have no sound.', ReviewedAt = '2026-09-26 09:00:00', ReviewerID = 4 WHERE PublicationReviewID = 7;
UPDATE dbo.COURSE SET Status = 'Needs Fixes' WHERE CourseID = 7;

INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, CourseID) VALUES (8, '2026-10-05 10:00:00', 7);
UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 7;
UPDATE dbo.PUBLICATION_REVIEW SET Decision = 'Needs Fixes', Feedback = N'Sound fixed. Please add a lesson on testing on a real phone.', ReviewedAt = '2026-10-07 09:00:00', ReviewerID = 2 WHERE PublicationReviewID = 8;
UPDATE dbo.COURSE SET Status = 'Needs Fixes' WHERE CourseID = 7;

-- Reviews 9 and 10: course 6 sent back once, sent again and still waiting.
INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, CourseID) VALUES (9, '2026-10-08 10:00:00', 6);
UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 6;
UPDATE dbo.PUBLICATION_REVIEW SET Decision = 'Needs Fixes', Feedback = N'Explain overfitting with an example.', ReviewedAt = '2026-10-10 09:00:00', ReviewerID = 1 WHERE PublicationReviewID = 9;
UPDATE dbo.COURSE SET Status = 'Needs Fixes' WHERE CourseID = 6;

INSERT INTO dbo.PUBLICATION_REVIEW (PublicationReviewID, SubmittedAt, CourseID) VALUES (10, '2026-10-25 10:00:00', 6);
UPDATE dbo.COURSE SET Status = 'In Review' WHERE CourseID = 6;

SET IDENTITY_INSERT dbo.PUBLICATION_REVIEW OFF;

-- Course 5 is taken off the catalog by its owner; PublishedAt keeps the first Live date.
UPDATE dbo.COURSE SET Status = 'Unpublished' WHERE CourseID = 5;
GO
