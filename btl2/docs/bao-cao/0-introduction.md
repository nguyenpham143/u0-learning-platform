# Introduction

## Rationale

In Assignment 1 the group designed the database of a free online learning platform that is funded by donations. That report studied Udemy, described the proposed system, listed 25 semantic constraints, and gave the EERD and the relational schema. A design on paper cannot show whether its rules still hold when many users change the data. A foreign key, a CHECK constraint or a trigger proves its worth only when a real statement is rejected.

Assignment 2 therefore implements the same schema on a database management system and builds an application on top of it. The group kept the design of Assignment 1 as it was, so every table, column and constraint in this report can be traced back to that design. The two places where the implemented schema differs from the relational schema are stated in Section 4.1.1.

## Objectives

The first objective is to create the database on Microsoft SQL Server 2022. This covers the 25 tables with their keys and declared constraints, the triggers that enforce the remaining semantic constraints, and meaningful sample data for every table.

The second objective is to write the stored objects that the assignment asks for. They are three procedures that insert, update and delete a course, one trigger for a business constraint, a group of triggers that maintain a derived attribute, two query procedures and two functions.

The third objective is to build a web application that works on the real database through these objects. It has a screen for managing courses, a screen for listing and searching them, and a screen that demonstrates the statistics procedure and the two functions.

This report continues the numbering of the Assignment 1 report, which ended with Part 3. Part 4 presents the physical database design, with the code and the execution result of each object. Part 5 presents the application.

## Task assignment

The table below lists the members of the group and their main tasks. Each member implemented the sample data and the constraints of one group of tables, and one item of Part 4. Four members also implemented the matching part of the application. One member created the tables, integrated the work and wrote this report.

| No. | Full name | Student ID | Main tasks |
| --- | --- | --- | --- |
| 1 | Phạm Vũ Khôi Nguyên | 2412372 | Sample data and constraints of the course tables, the procedures of Section 4.3 and the screen of Section 5.1 |
| 2 | Nguyễn Đình Đăng Khoa | 2411630 | Creation of the tables, sample data and constraints of the account tables, the triggers of Section 4.4.1, integration of the application, and this report |
| 3 | Kiều Gia Bảo | 2410236 | Sample data and constraints of the quiz tables, the triggers of Section 4.4.2 and the course API |
| 4 | Lê Bảo Huy | 2452385 | Sample data and constraints of the learning tables, the procedures of Section 4.5 and the screen of Section 5.2 |
| 5 | Nguyễn Hồng Huy Hoàng | 2452357 | Sample data and constraints of the interaction tables, the functions of Section 4.6, and the screen of Section 5.3 with its API |
