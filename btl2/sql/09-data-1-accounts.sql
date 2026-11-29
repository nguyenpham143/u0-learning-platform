-- Serves: Assignment 2, section 1.2, sample data of the Accounts cluster (spec 7).
-- Author: role A, task B07 (moved from role E on 7 Nov 2026; name filled in after B01).
-- Run: python3 tools/chay_btl2.py dung
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
-- Who is who (keys reserved in spec 7.2):
--   Users 1 to 5 are administrators. User 5 is also an instructor (overlapping specialization).
--   Users 5 to 9 are instructors. User 9 is also a learner.
--   Users 9 to 18 are learners. Users 10 and 11 had their instructor applications rejected,
--   user 12 has one pending application.
-- Rows used by demos and tests (spec 7.3):
--   User 5 (admin and instructor) is the R07 case: B08 makes user 5 a co-teacher of course 3,
--   so user 5 may not review course 3.
--   Application 1 is user 5's own application. It was decided by administrator 1, never by
--   user 5 (R01).
--   User 6 has a rejected application (2) and a later approved one (6), so the R16 trigger
--   must accept any approved application, not only the first one.
--   User 12 has a pending application (9): a second pending one is the R02 test case, and
--   inserting user 12 into INSTRUCTOR is the R16 test case.
--   Learners 10 and 11 carry the learning streak demos of section 2.4 (data in 09-data-4).
-- Insert order follows the triggers, not the row order of spec 7.2: ADMINISTRATOR comes before
-- INSTRUCTOR_APPLICATION because DeciderID references it, and every instructor gets an approved
-- application before its INSTRUCTOR row because of R16 (spec 7.1).
-- FirstName holds the given name and LastName the family and middle names, the usual split for
-- Vietnamese names. PasswordHash values are fake bcrypt strings, not real passwords.
-- All dates lie between 1 Sep 2026 and 31 Oct 2026 (spec 7.1).

SET IDENTITY_INSERT dbo.USER_ACCOUNT ON;
INSERT INTO dbo.USER_ACCOUNT (UserID, Email, PasswordHash, FirstName, LastName, DateOfBirth, Status, CreatedAt) VALUES
    (1,  'linh.tran@example.com',     '$2b$12$CfkQTiwcgJS5CSYD8RBE3h6CC6cTveRhyP4ciLgKPmI8TIHBDjaho', N'Linh',  N'Trần Thị',    '1986-03-14', 'Active', '2026-09-01 08:00:00'),
    (2,  'quan.le@example.com',       '$2b$12$2ed/JmM86jU0beKKnDiDHVFaHgxjE6FhgQvwkGk5CzKTmTsR52732', N'Quân',  N'Lê Minh',     '1990-07-22', 'Active', '2026-09-01 08:30:00'),
    (3,  'ha.pham@example.com',       '$2b$12$luPB9Vidb5JJRG6QghLbs3ln1AVKZbPDROQIG45ToirS.QFC2A0h0', N'Hà',    N'Phạm Thu',    '1992-11-05', 'Active', '2026-09-01 09:00:00'),
    (4,  'thinh.vo@example.com',      '$2b$12$17ahGx7D5.YcxtlANFJ73uXQIMM/LSvF906Oaxe9/JXcfHVXDVgcu', N'Thịnh', N'Võ Đức',      '1994-01-30', 'Active', '2026-09-01 09:30:00'),
    (5,  'nam.nguyen@example.com',    '$2b$12$W6LcxXxwQqhMH6c0596UBeKwBGcvJI2C0EjWpCLg3ydO0TNnaojSV', N'Nam',   N'Nguyễn Hoàng', '1988-09-18', 'Active', '2026-09-01 10:00:00'),
    (6,  'bao.dang@example.com',      '$2b$12$C9zlbTjLnNXkHrFUQOUNimG3OLMHWpjX7o1Ogz6bi/oTYGdHcgr1A', N'Bảo',   N'Đặng Quốc',   '1985-05-09', 'Active', '2026-09-01 14:20:00'),
    (7,  'tam.bui@example.com',       '$2b$12$s7mKuVYa/QHRoGIH5Q1O.afUQKMsvCuscPvU3158iN/xLDQSE8LO9', N'Tâm',   N'Bùi Thanh',   '1991-12-02', 'Active', '2026-09-02 09:15:00'),
    (8,  'diep.ho@example.com',       '$2b$12$g4s7dWCFKtOJ7BrUFnQJvG5Sj4s3o86OPC4rCslHJudXVYHhV.14Z', N'Diệp',  N'Hồ Ngọc',     '1993-04-27', 'Active', '2026-09-02 11:40:00'),
    (9,  'huy.huynh@example.com',     '$2b$12$DQ.eC0c9m7valZPNyQbIl7W3jJONecEQaYmFmF6.eDK3VclirvaEk', N'Huy',   N'Huỳnh Gia',   '1996-08-11', 'Active', '2026-09-02 16:05:00'),
    (10, 'anh.nguyen@example.com',    '$2b$12$E50TioHeZ0IHQ1x7aZoo7ueh.bOgUAAxZzYXqimrzFcpMX32bMFAJ', N'Ánh',   N'Nguyễn Văn',  '2003-02-19', 'Active', '2026-09-03 19:30:00'),
    (11, 'mylinh.truong@example.com', '$2b$12$Q9om7InjLZDz3ke.fu4mKWBNpTqLG/yYdOCtDrkKRg1jg6.zX5McU', N'Linh',  N'Trương Mỹ',   '2001-10-08', 'Active', '2026-09-03 21:10:00'),
    (12, 'khoi.phan@example.com',     '$2b$12$qF/rwekikholcWiaN05N6qlmq20YfRANkRCUCPLEWLlW301iE80IE', N'Khôi',  N'Phan Minh',   '1999-06-15', 'Active', '2026-09-04 08:45:00'),
    (13, 'vy.do@example.com',         '$2b$12$yuL8UPWII3NQTWgdiRVgEgpic2C3nTzrgaPBnSIauEOz2RsKr9BLc', N'Vy',    N'Đỗ Thảo',     '2005-03-03', 'Active', '2026-09-04 20:00:00'),
    (14, 'dang.ly@example.com',       '$2b$12$NDVglSbNyRrgsIKISpEmSfglIEDu1sEiwtBHug7mfQ7zi19bkcH/I', N'Đăng',  N'Lý Hải',      '2002-12-24', 'Active', '2026-09-05 10:25:00'),
    (15, 'thao.mai@example.com',      '$2b$12$Pv1PQltwucY/fYlZpDA8SUcVlKkDJcz4p48dumKCrNi1Z0b0QGKxY', N'Thảo',  N'Mai Phương',  '1998-07-01', 'Active', '2026-09-05 22:15:00'),
    (16, 'kiet.chau@example.com',     '$2b$12$2k31Wr3YERC8TV84K214SH/mFll/BNdYVDIXcfMWOqy.y0V6A6w43', N'Kiệt',  N'Châu Tuấn',   '2004-09-12', 'Active', '2026-09-06 13:50:00'),
    (17, 'ngoc.to@example.com',       '$2b$12$/O3DayTPH4W8/jW1FjvmjqFJiwrNFYVbpq16aDTbDrVCvYgHkGjyE', N'Ngọc',  N'Tô Bảo',      '2006-01-20', 'Active', '2026-09-07 07:35:00'),
    (18, 'han.luong@example.com',     '$2b$12$iVXwNhLe40EKvS94YlWaGNKUf69B3lnc5luxkL.8Xwmal8Ts1N8AD', N'Hân',   N'Lương Gia',   '2007-05-29', 'Active', '2026-09-08 18:20:00');
SET IDENTITY_INSERT dbo.USER_ACCOUNT OFF;
GO

INSERT INTO dbo.ADMINISTRATOR (UserID, EmployeeCode, JobTitle) VALUES
    (1, 'ADM-001', N'Platform Manager'),
    (2, 'ADM-002', N'Content Reviewer'),
    (3, 'ADM-003', N'Content Reviewer'),
    (4, 'ADM-004', N'Community Moderator'),
    (5, 'ADM-005', N'Quality Lead');
GO

INSERT INTO dbo.LEARNER (UserID, PreferredLanguage, LearningGoal) VALUES
    (9,  N'English',    N'Learn React to build better course demos'),
    (10, N'Vietnamese', N'Become a database developer'),
    (11, N'Vietnamese', N'Analyse sales data with Python'),
    (12, N'English',    N'Prepare for a web developer job'),
    (13, N'Vietnamese', NULL),
    (14, N'English',    N'Build my first mobile app'),
    (15, N'Vietnamese', N'Run software projects with Scrum'),
    (16, NULL,          NULL),
    (17, N'English',    N'Understand machine learning basics'),
    (18, N'Vietnamese', N'Pass the database course at university');
GO

-- IDs follow SubmittedAt, so the earlier rejected application of user 6 has a smaller ID than
-- the approved one. Every decision comes after its submission (R17) and is made by an
-- administrator other than the applicant (R01).
SET IDENTITY_INSERT dbo.INSTRUCTOR_APPLICATION ON;
INSERT INTO dbo.INSTRUCTOR_APPLICATION (ApplicationID, SubmittedAt, Status, DecisionAt, Notes, ApplicantID, DeciderID) VALUES
    (1, '2026-09-01 11:00:00', 'Approved', '2026-09-02 09:00:00', N'Staff member applying to co-teach front-end courses. Decided by another administrator.', 5, 1),
    (2, '2026-09-01 15:00:00', 'Rejected', '2026-09-02 10:30:00', N'Teaching sample was too short. The applicant may apply again.', 6, 2),
    (3, '2026-09-02 10:00:00', 'Approved', '2026-09-03 09:00:00', N'Strong web development portfolio and a clear sample lesson.', 7, 2),
    (4, '2026-09-02 13:00:00', 'Approved', '2026-09-03 10:00:00', N'Good data science sample with working notebooks.', 8, 3),
    (5, '2026-09-02 17:00:00', 'Approved', '2026-09-03 14:00:00', N'Certified Scrum Master with classroom training experience.', 9, 3),
    (6, '2026-09-03 08:00:00', 'Approved', '2026-09-04 09:00:00', N'Second application with a full SQL Server sample lesson.', 6, 1),
    (7, '2026-09-15 20:00:00', 'Rejected', '2026-09-17 09:00:00', N'No teaching sample was attached.', 10, 4),
    (8, '2026-09-16 21:30:00', 'Rejected', '2026-09-18 10:00:00', N'The proposed course repeats an existing free course.', 11, 5),
    (9, '2026-10-28 19:45:00', 'Pending',  NULL,                  NULL, 12, NULL);
SET IDENTITY_INSERT dbo.INSTRUCTOR_APPLICATION OFF;
GO

INSERT INTO dbo.INSTRUCTOR (UserID, Headline, Biography) VALUES
    (5, N'Front-end engineer and course quality lead', N'Reviews courses for the platform and co-teaches front-end topics.'),
    (6, N'Database engineer and SQL Server trainer', N'Ten years of building and tuning relational databases for retail systems.'),
    (7, N'Full-stack developer teaching React and Node.js', N'Builds web applications for start-ups and mentors junior developers.'),
    (8, N'Data scientist and mobile app developer', N'Works on recommendation models and ships Flutter apps on the side.'),
    (9, N'Agile coach and data analyst', N'Coaches Scrum teams and still learns new tools as a learner on the platform.');
GO
