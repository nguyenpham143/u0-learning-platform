<div class="cover">
<p class="cover-uni">VIETNAM NATIONAL UNIVERSITY, HO CHI MINH CITY<br>HO CHI MINH CITY UNIVERSITY OF TECHNOLOGY<br>FACULTY OF COMPUTER SCIENCE AND ENGINEERING</p>
<p class="cover-course">Database Systems (<span class="todo">course code</span>)</p>
<p class="cover-title">Assignment 1</p>
<p class="cover-topic">Data Requirements, EERD and Relational Schema<br>of a Free Online Learning Platform</p>
<table class="cover-info">
<tr><td>Lecturer</td><td>Duong Huynh Anh Duc</td></tr>
<tr><td>Class and group</td><td><span class="todo">class</span>, Group 5</td></tr>
</table>
<table class="cover-members">
<tr><th>Student ID</th><th>Full name</th><th>Email address</th></tr>
<tr><td><span class="todo">ID</span></td><td>Nguyen Dinh Dang Khoa</td><td><span class="todo">email</span></td></tr>
<tr><td><span class="todo">ID</span></td><td><span class="todo">member 2</span></td><td><span class="todo">email</span></td></tr>
<tr><td><span class="todo">ID</span></td><td><span class="todo">member 3</span></td><td><span class="todo">email</span></td></tr>
<tr><td><span class="todo">ID</span></td><td><span class="todo">member 4</span></td><td><span class="todo">email</span></td></tr>
<tr><td><span class="todo">ID</span></td><td><span class="todo">member 5</span></td><td><span class="todo">email</span></td></tr>
</table>
<p class="cover-date">Ho Chi Minh City, October 2026</p>
</div>

# Introduction

## Rationale

Online learning platforms let anyone study a subject at their own pace, from short tutorials to complete programmes. Udemy, the platform studied in Section 1.1, shows how much data such a platform has to manage: accounts that can both study and teach, a catalogue of categories and topics, courses built from ordered sections, lessons and quizzes, a quality review before a course goes live, and the enrollments, progress, quiz attempts, questions and reviews of every learner. These records are closely linked to each other, and many business rules cross several of them, so the platform is a good subject for the full design process taught in this course.

The group chose to design a platform that offers every course for free and is funded by donations, in the way freeCodeCamp is. This keeps the structure of Udemy but leaves out prices, carts, orders, coupons, refunds and revenue sharing, so that the design can concentrate on the learning process itself: who may teach, how a course is built and published, and how learners study, take quizzes and interact. Section 1.2.1 describes the three ways in which the proposed system differs from Udemy and the features that are outside its scope.

## Objectives

The objective of this assignment is to analyse the data requirements of the proposed platform and to design its database at the conceptual and logical levels. Part 1 surveys the reference systems, describes the users and the main functions of the proposed system, describes its entity types, attributes and relationships in the style of the COMPANY example of the lecture slides, and states the semantic constraints that the EERD cannot express. Part 2 presents the EERD, which contains every component required by the assignment. Part 3 maps the EERD to a relational schema with the nine steps of the mapping algorithm and justifies the number of tables.

The design also has to be implementable without changes, because Assignment 2 builds an application on the same schema. For this reason every name is kept identical across Parts 1, 2 and 3, every table has explicit keys, and every semantic constraint of Section 1.3 is written so that it can be enforced by a CHECK constraint, a trigger or a stored procedure.

## Task Assignment

The table below lists the members of the group and their main tasks.

| No. | Full name | Student ID | Main tasks | Contribution |
| --- | --- | --- | --- | --- |
| 1 | Nguyen Dinh Dang Khoa | <span class="todo">ID</span> | Integration and review of all parts, Section 1.1, assembly and submission of the report | <span class="todo">%</span> |
| 2 | <span class="todo">member 2</span> | <span class="todo">ID</span> | <span class="todo">EERD (Part 2)</span> | <span class="todo">%</span> |
| 3 | <span class="todo">member 3</span> | <span class="todo">ID</span> | <span class="todo">Sections 1.2.1 and 1.2.2</span> | <span class="todo">%</span> |
| 4 | <span class="todo">member 4</span> | <span class="todo">ID</span> | <span class="todo">Section 1.3</span> | <span class="todo">%</span> |
| 5 | <span class="todo">member 5</span> | <span class="todo">ID</span> | <span class="todo">Mapping (Part 3)</span> | <span class="todo">%</span> |
