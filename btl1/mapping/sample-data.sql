-- Sample data for schema-check.sql: one chain of rows from USER_ACCOUNT to SELECTS that puts
-- at least one row in every table, loaded with foreign key checks on. After the marker line,
-- every statement breaks a key, a foreign key, a UNIQUE, a NOT NULL or a CHECK constraint of
-- the schema and must be rejected.
--
-- Test: python3 tools/kiem_tra_nhat_quan.py luoc-do

INSERT INTO USER_ACCOUNT VALUES
    (1, 'linh.tran@learnfree.org', 'hash-1', 'Linh', 'Tran', '1988-04-12', 'Active', '2026-08-01 09:00:00'),
    (2, 'minh.nguyen@example.com', 'hash-2', 'Minh', 'Nguyen', '1992-11-03', 'Active', '2026-08-15 20:10:00'),
    (3, 'an.le@example.com', 'hash-3', 'An', 'Le', '2004-06-30', 'Active', '2026-09-11 18:45:00');

-- Account 1 is an administrator. Account 2 is both a learner and an instructor (overlapping
-- specialization). Account 3 is a learner only.
INSERT INTO ADMINISTRATOR VALUES (1, 'ADM-001', 'Content Reviewer');
INSERT INTO LEARNER VALUES (2, 'English', NULL), (3, 'Vietnamese', 'Pass the database course');
INSERT INTO INSTRUCTOR VALUES (2, 'Database engineer and teacher', 'Ten years of building data systems.');

INSERT INTO INSTRUCTOR_APPLICATION VALUES
    (1, '2026-08-20 10:00:00', 'Approved', '2026-08-21 09:30:00', 'Clear teaching sample.', 2, 1);

INSERT INTO CATEGORY VALUES
    (1, 'Development', 'Software development courses.', NULL),
    (2, 'Database Design and Development', NULL, 1);
INSERT INTO TOPIC VALUES (1, 'SQL'), (2, 'Database Design');

INSERT INTO COURSE VALUES
    (1, 'Relational Databases from Scratch', 'Design, map and query a relational database',
     'A free course that takes learners from ER modelling to SQL queries.', 'Beginner', 'English',
     'Live', '2026-08-22 08:00:00', '2026-09-05 12:00:00', 2);
INSERT INTO COURSE_LEARNING_OUTCOME VALUES
    (1, 'Draw an EERD for a business case'),
    (1, 'Map an EERD to a relational schema'),
    (1, 'Write SQL queries with joins and grouping'),
    (1, 'Explain keys and referential integrity');
INSERT INTO COURSE_REQUIREMENT VALUES (1, 'Basic computer skills');
INSERT INTO TAGGED_WITH VALUES (1, 1, TRUE), (2, 1, FALSE);
INSERT INTO TEACHES VALUES (2, 1, '2026-08-22 08:00:00', TRUE, TRUE);

INSERT INTO PUBLICATION_REVIEW VALUES
    (1, '2026-09-01 09:00:00', 'Needs Fixes', 'Two lessons have no audio.', '2026-09-02 15:00:00', 1, 1),
    (2, '2026-09-04 10:00:00', 'Approved', NULL, '2026-09-05 11:00:00', 1, 1);

INSERT INTO MODULE VALUES
    (1, 1, 'The relational model', NULL, 1),
    (1, 2, 'From EERD to tables', NULL, 2);
INSERT INTO LESSON VALUES
    (1, 'What is a database', 'Video', 'https://cdn.learnfree.org/v/1.mp4', 8, 1, TRUE, 1, 1),
    (2, 'Keys and superkeys', 'Video', 'https://cdn.learnfree.org/v/2.mp4', 9, 2, FALSE, 1, 1),
    (3, 'Reading an EERD', 'Article', 'https://learnfree.org/a/3', 4, 4, FALSE, 1, 1),
    (4, 'Mapping weak entities', 'Video', 'https://cdn.learnfree.org/v/4.mp4', 7, 1, FALSE, 1, 2),
    (5, 'Mapping specialization', 'Video', 'https://cdn.learnfree.org/v/5.mp4', 9, 2, FALSE, 1, 2);
INSERT INTO QUIZ VALUES
    (1, 'Keys check', 'Quiz', NULL, NULL, 3, 1, 1),
    (2, 'Mapping practice test', 'Practice Test', 70, 20, 3, 1, 2);
INSERT INTO QUIZ_QUESTION VALUES
    (1, 1, 'Which key identifies a row of a table?', 'Multiple Choice', 1, 'A primary key is unique and not null.', 2),
    (2, 1, 'Which steps create new tables?', 'Multiple Selection', 2, NULL, 4);
INSERT INTO ANSWER_OPTION VALUES
    (1, 1, 1, 'Primary key', TRUE),
    (1, 1, 2, 'Foreign key', FALSE),
    (2, 1, 1, 'Step 2, weak entity types', TRUE),
    (2, 1, 2, 'Step 4, 1:N relationship types', FALSE),
    (2, 1, 3, 'Step 5, N:M relationship types', TRUE);

INSERT INTO ENROLLMENT VALUES
    (1, '2026-09-12 19:00:00', 'Active', NULL, 3, 1),
    (2, '2026-09-20 21:00:00', 'Active', NULL, 2, 1);
INSERT INTO LESSON_PROGRESS VALUES
    (1, 1, 'Completed', 480, '2026-09-12 19:20:00'),
    (1, 2, 'In Progress', 125, NULL);
INSERT INTO QUIZ_ATTEMPT VALUES
    (1, 1, '2026-09-13 20:00:00', '2026-09-13 20:04:00', 1, 1),
    (2, 1, '2026-09-14 20:00:00', NULL, 1, 2);
INSERT INTO SELECTS VALUES (1, 1, 1, 1), (2, 2, 1, 1), (2, 2, 1, 3);

INSERT INTO COURSE_QUESTION VALUES
    (1, 'Why is ModuleNo only a partial key?', 'Two courses can both have a module 1.', '2026-09-14 08:00:00', 'Visible', 1, 2);
INSERT INTO QUESTION_REPLY VALUES
    (1, 1, 'Because ModuleNo is unique only inside one course, so the key also needs CourseID.', '2026-09-14 10:00:00', TRUE, 'Visible', 2),
    (1, 2, 'Thanks, that makes sense.', '2026-09-14 11:00:00', FALSE, 'Visible', 3);
INSERT INTO COURSE_REVIEW VALUES
    (1, 4.5, 'Clear and practical.', '2026-09-15 09:00:00', NULL, 'Visible', 1);

-- CÁC CÂU DƯỚI ĐÂY PHẢI BỊ TỪ CHỐI

-- Foreign key to the full key of ANSWER_OPTION: option 9 of question (1, 1) does not exist.
INSERT INTO SELECTS VALUES (1, 1, 1, 9);
-- Foreign key with both columns of the MODULE key: module 9 of course 1 does not exist.
INSERT INTO LESSON VALUES (6, 'Orphan lesson', 'Video', 'https://cdn.learnfree.org/v/6.mp4', 5, 9, FALSE, 1, 9);
-- ENROLLS starts from LEARNER: account 1 is an administrator only.
INSERT INTO ENROLLMENT VALUES (3, '2026-09-21 08:00:00', 'Active', NULL, 1, 1);
-- TEACHES starts from INSTRUCTOR: account 3 is a learner only.
INSERT INTO TEACHES VALUES (3, 1, '2026-09-21 08:00:00', FALSE, TRUE);
-- RATES is 1:1: enrollment 1 already has a review.
INSERT INTO COURSE_REVIEW VALUES (2, 3.0, NULL, '2026-09-21 09:00:00', NULL, 'Visible', 1);
-- Email is a secondary key.
INSERT INTO USER_ACCOUNT VALUES (4, 'an.le@example.com', 'hash-4', 'An', 'Pham', '2000-01-01', 'Active', '2026-09-21 10:00:00');
-- CLASSIFIES is total on the COURSE side: a course needs a category.
INSERT INTO COURSE VALUES (2, 'No category', NULL, NULL, NULL, 'English', 'Draft', '2026-09-21 10:00:00', NULL, NULL);
-- Value set of COURSE.Status.
INSERT INTO COURSE VALUES (3, 'Wrong status', NULL, NULL, NULL, 'English', 'Published', '2026-09-21 10:00:00', NULL, 2);
-- Value set of COURSE_REVIEW.Rating: half stars only.
INSERT INTO COURSE_REVIEW VALUES (3, 4.2, NULL, '2026-09-21 09:00:00', NULL, 'Visible', 2);
-- Key of the weak entity MODULE: course 1 already has module 1.
INSERT INTO MODULE VALUES (1, 1, 'Duplicate module', NULL, 3);
-- Owner of the weak entity QUESTION_REPLY: question 9 does not exist.
INSERT INTO QUESTION_REPLY VALUES (9, 1, 'Reply to nothing', '2026-09-21 10:00:00', FALSE, 'Visible', 3);
-- HAS_SUBCATEGORY: the parent category 99 does not exist.
INSERT INTO CATEGORY VALUES (3, 'Orphan subcategory', NULL, 99);
