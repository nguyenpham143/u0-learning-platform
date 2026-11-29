<div class="cover">
<p class="cover-uni">VIETNAM NATIONAL UNIVERSITY, HO CHI MINH CITY<br>HO CHI MINH CITY UNIVERSITY OF TECHNOLOGY<br>FACULTY OF COMPUTER SCIENCE AND ENGINEERING</p>
<p class="cover-course">Database Systems (CO2014)</p>
<p class="cover-title">Assignment 1</p>
<p class="cover-topic">Data Requirements, EERD and Relational Schema<br>of a Free Online Learning Platform</p>
<table class="cover-info">
<tr><td>Lecturer</td><td>Duong Huynh Anh Duc</td></tr>
<tr><td>Class and group</td><td>CC06, Group 5</td></tr>
</table>
<table class="cover-members">
<tr><th>Student ID</th><th>Full name</th><th>Email address</th></tr>
<tr><td>2412372</td><td>Phạm Vũ Khôi Nguyên</td><td><span class="todo">email</span></td></tr>
<tr><td>2411630</td><td>Nguyễn Đình Đăng Khoa</td><td><span class="todo">email</span></td></tr>
<tr><td>2410236</td><td>Kiều Gia Bảo</td><td><span class="todo">email</span></td></tr>
<tr><td>2452385</td><td>Lê Bảo Huy</td><td><span class="todo">email</span></td></tr>
<tr><td>2452357</td><td>Nguyễn Hồng Huy Hoàng</td><td><span class="todo">email</span></td></tr>
</table>
<p class="cover-date">Ho Chi Minh City, October 2026</p>
</div>

# Introduction

## Rationale

Online learning platforms let anyone study a subject at their own pace, from short tutorials to complete programmes. Udemy, the platform studied in Section 1.1, shows how much data such a platform has to manage. It keeps accounts that can both study and teach, a catalogue of categories and topics, and courses built from ordered sections, lessons and quizzes. It also reviews each course before it goes live and records the enrollments, progress, quiz attempts, questions and reviews of every learner. These records are closely linked, and many business rules cross several of them, so the platform suits the full design process taught in this course.

The group chose to design a platform that offers every course for free and is funded by donations, in the way freeCodeCamp is. This keeps the structure of Udemy but leaves out prices, carts, orders, coupons, refunds and revenue sharing. The design can therefore concentrate on the learning process itself: who may teach, how a course is built and published, and how learners study, take quizzes and interact. Section 1.2.1 describes how the proposed system differs from Udemy and which features are outside its scope.

## Objectives

The objective of this assignment is to analyse the data requirements of the proposed platform and to design its database at the conceptual and logical levels. Part 1 surveys the reference systems and describes the users and the main functions of the proposed system. It then describes the entity types, attributes and relationships in the style of the COMPANY example of the lecture slides, and states the semantic constraints that the EERD cannot express. Part 2 presents the EERD, which contains every component required by the assignment. Part 3 maps the EERD to a relational schema with the nine steps of the mapping algorithm and justifies the number of tables.

The design also has to be implementable without changes, because Assignment 2 builds an application on the same schema. For this reason every name is kept identical across Parts 1, 2 and 3, and every table has explicit keys. Every semantic constraint of Section 1.3 can also be enforced by a CHECK constraint, a trigger or a stored procedure.

## Task assignment

The table below lists the members of the group and their main tasks.

| No. | Full name | Student ID | Main tasks | Contribution |
| --- | --- | --- | --- | --- |
| 1 | Phạm Vũ Khôi Nguyên | 2412372 |  |  |
| 2 | Nguyễn Đình Đăng Khoa | 2411630 |  |  |
| 3 | Kiều Gia Bảo | 2410236 |  |  |
| 4 | Lê Bảo Huy | 2452385 |  |  |
| 5 | Nguyễn Hồng Huy Hoàng | 2452357 |  |  |
