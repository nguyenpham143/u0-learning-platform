-- Serves: Assignment 2, section 1.2, sample data of quizzes and questions (spec 7).
-- Author: role C, task B09 (written ahead by role A on 27 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Ten quizzes, three of them practice tests (spec 7.2). Each quiz takes the next free DisplayOrder
-- of its module after the lessons of 09-data-2, so lessons and quizzes never share an order (R15).
--
-- | Quiz | Course | Module | Order | Type          | Pass | Minutes | Questions (points)                |
-- | 1    | 1      | 1      | 4     | Quiz          |      |         | 2 (1, 2)                          |
-- | 2    | 1      | 2      | 4     | Quiz          |      |         | 2 (1, 1)                          |
-- | 3    | 1      | 3      | 2     | Practice Test | 70   | 30      | 4 (1, 1, 2, 2), total 6           |
-- | 4    | 2      | 1      | 4     | Quiz          |      |         | 2 (1, 1)                          |
-- | 5    | 2      | 2      | 4     | Quiz          |      |         | 2 (2, 1)                          |
-- | 6    | 3      | 2      | 4     | Practice Test | 60   | 20      | 3 (1, 1, 2), total 4              |
-- | 7    | 4      | 1      | 4     | Quiz          |      |         | 2 (1, 1)                          |
-- | 8    | 5      | 1      | 4     | Quiz          |      |         | 2 (1, 2)                          |
-- | 9    | 6      | 2      | 3     | Practice Test | 80   | 25      | 2 (1, 1)                          |
-- | 10   | 7      | 2      | 3     | Quiz          |      |         | 2 (1, 1)                          |
--
-- Rows used by demos and tests (spec 7.3):
--   2.2.2: quiz 3 is the practice test of course 1, PassingScore 70, four questions with Points
--   1, 1, 2, 2. Question 3 is Multiple Selection with two correct options, so choosing only one of
--   them scores 0 for that question. 09-data-5 builds the three attempts (6, 4 and 2 points).
--   R08: every Multiple Choice question has exactly one correct option, every Multiple Selection
--   question at least two; question 1 of quiz 5 has five options, the maximum.
--   R24: every RelatedLessonID points to a lesson of the same course. No question points to lesson
--   24, which the 2.2.1 demo deletes.
-- Options of one question go in one INSERT (spec 7.1), so the R08 trigger sees the whole set.

SET IDENTITY_INSERT dbo.QUIZ ON;
INSERT INTO dbo.QUIZ (QuizID, Title, QuizType, PassingScore, TimeLimitMinutes, DisplayOrder, CourseID, ModuleNo) VALUES
    (1,  N'Database basics check',          'Quiz',          NULL, NULL, 4, 1, 1),
    (2,  N'Query practice quiz',            'Quiz',          NULL, NULL, 4, 1, 2),
    (3,  N'SQL Server practice test',       'Practice Test', 70,   30,   2, 1, 3),
    (4,  N'pandas basics quiz',             'Quiz',          NULL, NULL, 4, 2, 1),
    (5,  N'Cleaning and charts quiz',       'Quiz',          NULL, NULL, 4, 2, 2),
    (6,  N'React practice test',            'Practice Test', 60,   20,   4, 3, 2),
    (7,  N'Scrum roles quiz',               'Quiz',          NULL, NULL, 4, 4, 1),
    (8,  N'REST basics quiz',               'Quiz',          NULL, NULL, 4, 5, 1),
    (9,  N'Machine learning practice test', 'Practice Test', 80,   25,   3, 6, 2),
    (10, N'Flutter quiz',                   'Quiz',          NULL, NULL, 3, 7, 2);
SET IDENTITY_INSERT dbo.QUIZ OFF;
GO

INSERT INTO dbo.QUIZ_QUESTION (QuizID, QuestionNo, Prompt, QuestionType, Points, Explanation, RelatedLessonID) VALUES
    (1, 1, N'Which object stores rows in a relational database?', 'Multiple Choice', 1, N'Rows live in tables; a view only shows them.', 2),
    (1, 2, N'Which of these are SQL Server data types?', 'Multiple Selection', 2, N'STRING and BOOLEAN do not exist in SQL Server.', 3),
    (2, 1, N'Which clause filters rows before grouping?', 'Multiple Choice', 1, NULL, 4),
    (2, 2, N'Which join keeps every row of the left table?', 'Multiple Choice', 1, NULL, 5),
    (3, 1, N'Which statement adds new rows to a table?', 'Multiple Choice', 1, NULL, 2),
    (3, 2, N'Which keyword removes duplicate rows from a result?', 'Multiple Choice', 1, NULL, 4),
    (3, 3, N'Which of these are aggregate functions?', 'Multiple Selection', 2, N'Both COUNT and SUM must be chosen to get the points.', 7),
    (3, 4, N'Which clause filters groups after GROUP BY?', 'Multiple Choice', 2, NULL, 7),
    (4, 1, N'Which function reads a CSV file?', 'Multiple Choice', 1, NULL, 10),
    (4, 2, N'What does df.head() show?', 'Multiple Choice', 1, NULL, 9),
    (5, 1, N'Which methods help with missing values?', 'Multiple Selection', 2, NULL, 11),
    (5, 2, N'Which library draws the charts in this course?', 'Multiple Choice', 1, NULL, 12),
    (6, 1, N'Which hook stores state in a function component?', 'Multiple Choice', 1, NULL, 17),
    (6, 2, N'What should each item of a list have so React can track it?', 'Multiple Choice', 1, NULL, 15),
    (6, 3, N'When does useEffect run by default?', 'Multiple Selection', 2, NULL, 17),
    (7, 1, N'Who orders the product backlog?', 'Multiple Choice', 1, NULL, 21),
    (7, 2, N'How often is the daily scrum held?', 'Multiple Choice', 1, NULL, 20),
    (8, 1, N'Which status code means a resource was created?', 'Multiple Choice', 1, NULL, 27),
    (8, 2, N'Which methods are safe because they do not change data?', 'Multiple Selection', 2, NULL, 26),
    (9, 1, N'What does overfitting mean?', 'Multiple Choice', 1, NULL, 35),
    (9, 2, N'Which model predicts a number?', 'Multiple Choice', 1, NULL, 32),
    (10, 1, N'Everything on a Flutter screen is a...', 'Multiple Choice', 1, NULL, 37),
    (10, 2, N'Which widget moves to another screen?', 'Multiple Choice', 1, NULL, 39);
GO

INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (1, 1, 1, N'A table', 1), (1, 1, 2, N'A view', 0), (1, 1, 3, N'A stored procedure', 0), (1, 1, 4, N'A login', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (1, 2, 1, N'NVARCHAR', 1), (1, 2, 2, N'DATETIME2', 1), (1, 2, 3, N'STRING', 0), (1, 2, 4, N'BOOLEAN', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (2, 1, 1, N'WHERE', 1), (2, 1, 2, N'HAVING', 0), (2, 1, 3, N'ORDER BY', 0), (2, 1, 4, N'GROUP BY', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (2, 2, 1, N'INNER JOIN', 0), (2, 2, 2, N'LEFT JOIN', 1), (2, 2, 3, N'CROSS JOIN', 0), (2, 2, 4, N'RIGHT JOIN', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (3, 1, 1, N'INSERT', 1), (3, 1, 2, N'UPDATE', 0), (3, 1, 3, N'ALTER', 0), (3, 1, 4, N'SELECT', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (3, 2, 1, N'UNIQUE', 0), (3, 2, 2, N'DISTINCT', 1), (3, 2, 3, N'SINGLE', 0), (3, 2, 4, N'ONLY', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (3, 3, 1, N'COUNT', 1), (3, 3, 2, N'SUM', 1), (3, 3, 3, N'LEN', 0), (3, 3, 4, N'UPPER', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (3, 4, 1, N'WHERE', 0), (3, 4, 2, N'HAVING', 1), (3, 4, 3, N'ON', 0), (3, 4, 4, N'TOP', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (4, 1, 1, N'pd.read_csv', 1), (4, 1, 2, N'pd.open', 0), (4, 1, 3, N'pd.load_csv', 0), (4, 1, 4, N'pd.csv', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (4, 2, 1, N'The first rows', 1), (4, 2, 2, N'Only the column names', 0), (4, 2, 3, N'The last rows', 0), (4, 2, 4, N'A chart', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (5, 1, 1, N'dropna', 1), (5, 1, 2, N'fillna', 1), (5, 1, 3, N'plot', 0), (5, 1, 4, N'merge', 0), (5, 1, 5, N'sort_values', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (5, 2, 1, N'matplotlib', 1), (5, 2, 2, N'requests', 0), (5, 2, 3, N'flask', 0), (5, 2, 4, N'pytest', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (6, 1, 1, N'useState', 1), (6, 1, 2, N'useEffect', 0), (6, 1, 3, N'useMemo', 0), (6, 1, 4, N'useRef', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (6, 2, 1, N'A key', 1), (6, 2, 2, N'An id attribute', 0), (6, 2, 3, N'A class name', 0), (6, 2, 4, N'A ref', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (6, 3, 1, N'After the first render', 1), (6, 3, 2, N'After every update', 1), (6, 3, 3, N'Before the first render', 0), (6, 3, 4, N'Only when the page closes', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (7, 1, 1, N'The Product Owner', 1), (7, 1, 2, N'The Scrum Master', 0), (7, 1, 3, N'The Developers', 0), (7, 1, 4, N'The stakeholders', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (7, 2, 1, N'Every day', 1), (7, 2, 2, N'Every week', 0), (7, 2, 3, N'Once per sprint', 0), (7, 2, 4, N'Only when needed', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (8, 1, 1, N'201', 1), (8, 1, 2, N'200', 0), (8, 1, 3, N'204', 0), (8, 1, 4, N'404', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (8, 2, 1, N'GET', 1), (8, 2, 2, N'HEAD', 1), (8, 2, 3, N'POST', 0), (8, 2, 4, N'DELETE', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (9, 1, 1, N'The model learns the noise in its training data', 1), (9, 1, 2, N'The model is too small', 0), (9, 1, 3, N'The data has no labels', 0), (9, 1, 4, N'The model trains too fast', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (9, 2, 1, N'Linear regression', 1), (9, 2, 2, N'k-means clustering', 0), (9, 2, 3, N'A confusion matrix', 0), (9, 2, 4, N'Principal component analysis', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (10, 1, 1, N'Widget', 1), (10, 1, 2, N'Fragment', 0), (10, 1, 3, N'Activity', 0), (10, 1, 4, N'View controller', 0);
INSERT INTO dbo.ANSWER_OPTION (QuizID, QuestionNo, OptionNo, OptionText, IsCorrect) VALUES
    (10, 2, 1, N'Navigator', 1), (10, 2, 2, N'Scaffold', 0), (10, 2, 3, N'Container', 0), (10, 2, 4, N'Column', 0);
GO
