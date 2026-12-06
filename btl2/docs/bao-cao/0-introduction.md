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

The table below lists the members of the group and their main tasks. One member implemented the database, the stored objects and the application. The other four each reviewed a group of constraints and one section against the assignment, added test cases and wrote an explanation page.

| No. | Full name | Student ID | Main tasks |
| --- | --- | --- | --- |
| 1 | Phạm Vũ Khôi Nguyên | 2412372 | Review of the account and course constraints, the procedures of Section 4.3 and the screen of Section 5.1 |
| 2 | Nguyễn Đình Đăng Khoa | 2411630 | Implementation of the database, the triggers, procedures and functions of Part 4, the application of Part 5, and this report |
| 3 | Kiều Gia Bảo | 2410236 | Review of the quiz constraints, the triggers of Section 4.4.2 and the course API |
| 4 | Lê Bảo Huy | 2452385 | Review of the learning constraints, the procedures of Section 4.5 and the screen of Section 5.2 |
| 5 | Nguyễn Hồng Huy Hoàng | 2452357 | Review of the interaction constraints, the functions of Section 4.6, the statistics API and the screen of Section 5.3 |
