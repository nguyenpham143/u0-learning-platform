# Mapping the EERD to the relational schema

The EERD is mapped to a relational schema with the nine steps of the ER and EER to relational mapping algorithm taught in the course. Every table keeps the name of the entity type or relationship type it comes from, and every column keeps the name of the attribute it stores. A foreign key column takes the name of the key it references, unless that name would hide the role that the referenced row plays. This is the case for every relationship that points to an account or to one of its roles, for the recursive relationship HAS_SUBCATEGORY and for the lesson related to a quiz question, so these columns are named after their roles: ApplicantID, DeciderID, ReviewerID, AuthorID, LearnerID, InstructorID, ParentCategoryID and RelatedLessonID.

Three general rules apply to all steps. First, derived attributes are not stored. Age, AverageRating, ProgressPercentage, Score and Passed are computed from stored data, so keeping them as columns would let them drift out of date; Assignment 2 will compute them in views. Second, the composite attribute FullName is stored through its simple components FirstName and LastName. Third, the secondary key Email of USER_ACCOUNT becomes a UNIQUE constraint, and every attribute with a fixed set of values, such as the Status attributes, QuizType and Rating, gets a CHECK constraint listing those values.

The result has 25 tables, of which 24 count towards the requirement of 15 tables. The schema is shown in the figures below: the first shows the whole schema, and the next two enlarge its upper and lower halves so that every column name can be read. Primary keys are underlined, and each arrow goes from a foreign key to the primary key it references. When a foreign key has more than one column, a bracket under its columns and a bracket over the referenced columns show that the columns form one key, and a single arrow joins the two brackets. The band of tables where the two halves meet appears in both of them, and an arrow that leaves the edge of one half continues in the other half and in the whole schema.

![Relational schema of the proposed system](export/schema-u0.svg)

![Upper half of the relational schema, enlarged](export/schema-u0-part1.png)

![Lower half of the relational schema, enlarged](export/schema-u0-part2.png)

## Step 1: Mapping of regular entity types

Each of the 12 regular entity types becomes a table with the same name whose primary key is the key of the entity type: USER_ACCOUNT(UserID), INSTRUCTOR_APPLICATION(ApplicationID), CATEGORY(CategoryID), TOPIC(TopicID), COURSE(CourseID), LESSON(LessonID), PUBLICATION_REVIEW(PublicationReviewID), QUIZ(QuizID), QUIZ_ATTEMPT(AttemptID), ENROLLMENT(EnrollmentID), COURSE_QUESTION(QuestionID) and COURSE_REVIEW(ReviewID). Each table holds the simple attributes of its entity type. The foreign keys that these tables also hold come from Steps 3 and 4, and the two multivalued attributes of COURSE are left to Step 6.

## Step 2: Mapping of weak entity types

Each of the four weak entity types becomes a table whose primary key is the primary key of its owner followed by its own partial key, and the owner's key is also a foreign key to the owner's table. MODULE has the key (CourseID, ModuleNo), QUIZ_QUESTION has (QuizID, QuestionNo) and QUESTION_REPLY has (QuestionID, ReplyNo). The owner of ANSWER_OPTION is QUIZ_QUESTION, which is itself weak, so ANSWER_OPTION takes the whole key of QUIZ_QUESTION and its key is (QuizID, QuestionNo, OptionNo). Its foreign key (QuizID, QuestionNo) references QUIZ_QUESTION as one composite key, not column by column. The four identifying relationships HAS_MODULE, HAS_QUESTION, HAS_OPTION and HAS_REPLY are represented by these foreign keys and need no table of their own.

## Step 3: Mapping of binary 1:1 relationship types

RATES is the only 1:1 relationship type. It is mapped with the foreign key approach, and the foreign key is placed in COURSE_REVIEW because COURSE_REVIEW participates totally: every review belongs to exactly one enrollment, while many enrollments have no review. COURSE_REVIEW therefore holds EnrollmentID as a foreign key that is NOT NULL and UNIQUE, and the UNIQUE constraint is what keeps the relationship one to one. The merged relation approach is not possible because the participation of ENROLLMENT is partial, and a cross reference table would only add a join.

## Step 4: Mapping of binary 1:N relationship types

Each of the 16 binary 1:N relationship types that are not identifying is mapped with the foreign key approach: the table on the N side receives the primary key of the table on the 1 side as a foreign key. The foreign key is NOT NULL when the N side participates totally and may be NULL when it participates partially. The table below lists the result. LESSON and QUIZ belong to a MODULE, whose key has two columns, so both of them hold the pair (CourseID, ModuleNo) as one foreign key.

| Relationship | 1 side | N side | Foreign key in the N side | NULL allowed |
| --- | --- | --- | --- | --- |
| SUBMITS | USER_ACCOUNT | INSTRUCTOR_APPLICATION | ApplicantID | No |
| DECIDES | ADMINISTRATOR | INSTRUCTOR_APPLICATION | DeciderID | Yes, while the application is Pending |
| HAS_SUBCATEGORY | CATEGORY (ParentCategory) | CATEGORY (Subcategory) | ParentCategoryID | Yes, for a category at the top level |
| CLASSIFIES | CATEGORY | COURSE | CategoryID | No |
| HAS_LESSON | MODULE | LESSON | (CourseID, ModuleNo) | No |
| HAS_QUIZ | MODULE | QUIZ | (CourseID, ModuleNo) | No |
| RELATES_TO | LESSON | QUIZ_QUESTION | RelatedLessonID | Yes, a question may have no related lesson |
| UNDERGOES | COURSE | PUBLICATION_REVIEW | CourseID | No |
| EVALUATES | ADMINISTRATOR | PUBLICATION_REVIEW | ReviewerID | Yes, while the submission is still waiting |
| ENROLLS | LEARNER | ENROLLMENT | LearnerID | No |
| GRANTS | COURSE | ENROLLMENT | CourseID | No |
| TAKES | ENROLLMENT | QUIZ_ATTEMPT | EnrollmentID | No |
| ATTEMPT_OF | QUIZ | QUIZ_ATTEMPT | QuizID | No |
| ASKS | ENROLLMENT | COURSE_QUESTION | EnrollmentID | No |
| CONCERNS | LESSON | COURSE_QUESTION | LessonID | Yes, a question may concern the whole course |
| WRITES | USER_ACCOUNT | QUESTION_REPLY | AuthorID | No |

The slides suggest the relationship relation approach when only a few rows take part in a relationship, to avoid excessive NULL values in the foreign key, and the foreign key approach when the N side is a mandatory or almost mandatory member. Every relationship here falls in the second case. Eleven of them are total on the N side, and the five partial ones are almost mandatory because most rows have a value: DeciderID and ReviewerID are empty only while an application or a submission waits for a decision, ParentCategoryID is empty only for the few categories at the top level, and RelatedLessonID and LessonID are filled whenever a question is about a particular lesson. A separate table would therefore save little space and would add one more join to every query.

## Step 5: Mapping of binary M:N relationship types

Each of the four N:M relationship types becomes a table whose primary key combines the primary keys of the two participating tables, each of which is also a foreign key, and whose other columns are the attributes of the relationship. TAGGED_WITH(TopicID, CourseID) also holds IsPrimary. TEACHES(InstructorID, CourseID) also holds AssignedAt, IsOwner and IsVisible, and InstructorID references INSTRUCTOR. LESSON_PROGRESS(EnrollmentID, LessonID) also holds CompletionStatus, LastPositionSeconds and CompletedAt. SELECTS has no attributes of its own; its key is (AttemptID, QuizID, QuestionNo, OptionNo) because an answer option is identified by three columns, and (QuizID, QuestionNo, OptionNo) is one foreign key to ANSWER_OPTION.

## Step 6: Mapping of multivalued attributes

COURSE has two multivalued attributes, and each becomes a table that holds the key of COURSE as a foreign key together with one value of the attribute, with both columns forming the primary key. LearningOutcome becomes COURSE_LEARNING_OUTCOME(CourseID, LearningOutcome) and Requirement becomes COURSE_REQUIREMENT(CourseID, Requirement).

## Step 7: Mapping of N-ary relationship types

The EERD has no relationship type of degree higher than two, so this step creates no table.

## Step 8: Options for mapping specialization or generalization

The specialization of USER_ACCOUNT into LEARNER, INSTRUCTOR and ADMINISTRATOR is overlapping and total, and it is mapped with Option 8A, multiple relations for the superclass and the subclasses. USER_ACCOUNT keeps all common attributes, and each subclass becomes a table whose primary key UserID is also a foreign key to USER_ACCOUNT. Option 8C works only for disjoint subclasses, and Option 8B would copy every attribute of USER_ACCOUNT into each subclass table, so an account that holds two roles would have its email and password stored twice. Option 8B would also leave no USER_ACCOUNT table for SUBMITS and WRITES to reference and no single table in which Email is kept unique. Option 8D would put all roles into one table full of empty columns, so Headline and EmployeeCode could not be declared NOT NULL. Option 8A also gives each role its own key to reference, so the foreign keys LearnerID, InstructorID, DeciderID and ReviewerID can only point to accounts that actually hold the role. Option 8A does not by itself force every account to hold at least one role; the total specialization is kept by the procedures that create accounts in Assignment 2, which always add the LEARNER row of a newly registered account and the ADMINISTRATOR row of a new staff account.

## Step 9: Mapping of union types (categories)

The EERD has no union type, so this step creates no table.

## Traceability

The table below traces every entity type, relationship type and special attribute of the EERD to the step that maps it and to the table or columns it produces.

| EERD element | Kind | Step | Result in the schema |
| --- | --- | --- | --- |
| USER_ACCOUNT | Regular entity type, superclass | 1, 8A | Table USER_ACCOUNT |
| LEARNER | Subclass | 8A | Table LEARNER, key UserID references USER_ACCOUNT |
| INSTRUCTOR | Subclass | 8A | Table INSTRUCTOR, key UserID references USER_ACCOUNT |
| ADMINISTRATOR | Subclass | 8A | Table ADMINISTRATOR, key UserID references USER_ACCOUNT |
| INSTRUCTOR_APPLICATION | Regular entity type | 1 | Table INSTRUCTOR_APPLICATION |
| CATEGORY | Regular entity type | 1 | Table CATEGORY |
| TOPIC | Regular entity type | 1 | Table TOPIC |
| COURSE | Regular entity type | 1 | Table COURSE |
| MODULE | Weak entity type | 2 | Table MODULE, key (CourseID, ModuleNo) |
| LESSON | Regular entity type | 1 | Table LESSON |
| PUBLICATION_REVIEW | Regular entity type | 1 | Table PUBLICATION_REVIEW |
| QUIZ | Regular entity type | 1 | Table QUIZ |
| QUIZ_QUESTION | Weak entity type | 2 | Table QUIZ_QUESTION, key (QuizID, QuestionNo) |
| ANSWER_OPTION | Weak entity type | 2 | Table ANSWER_OPTION, key (QuizID, QuestionNo, OptionNo) |
| QUIZ_ATTEMPT | Regular entity type | 1 | Table QUIZ_ATTEMPT |
| ENROLLMENT | Regular entity type | 1 | Table ENROLLMENT |
| COURSE_QUESTION | Regular entity type | 1 | Table COURSE_QUESTION |
| QUESTION_REPLY | Weak entity type | 2 | Table QUESTION_REPLY, key (QuestionID, ReplyNo) |
| COURSE_REVIEW | Regular entity type | 1 | Table COURSE_REVIEW |
| SUBMITS | 1:N | 4 | INSTRUCTOR_APPLICATION.ApplicantID |
| DECIDES | 1:N | 4 | INSTRUCTOR_APPLICATION.DeciderID |
| HAS_SUBCATEGORY | 1:N, recursive | 4 | CATEGORY.ParentCategoryID |
| CLASSIFIES | 1:N | 4 | COURSE.CategoryID |
| TAGGED_WITH | N:M | 5 | Table TAGGED_WITH |
| TEACHES | N:M | 5 | Table TEACHES |
| HAS_MODULE | 1:N, identifying | 2 | MODULE.CourseID, part of the key |
| HAS_LESSON | 1:N | 4 | LESSON.(CourseID, ModuleNo) |
| HAS_QUIZ | 1:N | 4 | QUIZ.(CourseID, ModuleNo) |
| HAS_QUESTION | 1:N, identifying | 2 | QUIZ_QUESTION.QuizID, part of the key |
| HAS_OPTION | 1:N, identifying | 2 | ANSWER_OPTION.(QuizID, QuestionNo), part of the key |
| RELATES_TO | 1:N | 4 | QUIZ_QUESTION.RelatedLessonID |
| UNDERGOES | 1:N | 4 | PUBLICATION_REVIEW.CourseID |
| EVALUATES | 1:N | 4 | PUBLICATION_REVIEW.ReviewerID |
| ENROLLS | 1:N | 4 | ENROLLMENT.LearnerID |
| GRANTS | 1:N | 4 | ENROLLMENT.CourseID |
| LESSON_PROGRESS | N:M | 5 | Table LESSON_PROGRESS |
| TAKES | 1:N | 4 | QUIZ_ATTEMPT.EnrollmentID |
| ATTEMPT_OF | 1:N | 4 | QUIZ_ATTEMPT.QuizID |
| SELECTS | N:M | 5 | Table SELECTS |
| ASKS | 1:N | 4 | COURSE_QUESTION.EnrollmentID |
| CONCERNS | 1:N | 4 | COURSE_QUESTION.LessonID |
| HAS_REPLY | 1:N, identifying | 2 | QUESTION_REPLY.QuestionID, part of the key |
| WRITES | 1:N | 4 | QUESTION_REPLY.AuthorID |
| RATES | 1:1 | 3 | COURSE_REVIEW.EnrollmentID, UNIQUE |
| COURSE.LearningOutcome | Multivalued attribute | 6 | Table COURSE_LEARNING_OUTCOME |
| COURSE.Requirement | Multivalued attribute | 6 | Table COURSE_REQUIREMENT |
| USER_ACCOUNT.FullName | Composite attribute | 1 | Columns FirstName and LastName |
| USER_ACCOUNT.Age, COURSE.AverageRating, ENROLLMENT.ProgressPercentage, QUIZ_ATTEMPT.Score, QUIZ_ATTEMPT.Passed | Derived attributes | General rule | Not stored, computed in views in Assignment 2 |

## Counting the tables

The assignment restricts three kinds of tables. A table generated from a superclass or a subclass counts only when its entity type has its own attributes and its own relationships, all tables generated from multivalued attributes count as one, and a table split out from a 1:1 or 1:N relationship counts only with a justification. Every other table comes from an entity type or an N:M relationship type and counts. USER_ACCOUNT has its own attributes and takes part in SUBMITS and WRITES. Each subclass has two attributes of its own and takes part in relationships that its siblings do not: LEARNER in ENROLLS, INSTRUCTOR in TEACHES, and ADMINISTRATOR in DECIDES and EVALUATES. All four tables of the specialization therefore count. The four weak entity types are entity types with attributes of their own, so their tables count as well, and no table was split out from a 1:1 or 1:N relationship.

| Source of the tables | Tables | Counted |
| --- | --- | --- |
| Regular entity types (Step 1) | 12 | 12 |
| Subclasses (Step 8, Option 8A) | 3 | 3 |
| Weak entity types (Step 2) | 4 | 4 |
| N:M relationship types (Step 5) | 4 | 4 |
| Multivalued attributes (Step 6) | 2 | 1 |
| Total | 25 | 24 |

The schema therefore has 24 counted tables, above the minimum of 15 for a group of five students.

## Checking the schema

The schema was also written as SQL CREATE TABLE statements with every primary key, foreign key, UNIQUE, NOT NULL and CHECK constraint described above, and loaded into SQLite with foreign key checking turned on. A chain of sample rows from USER_ACCOUNT to SELECTS that fills all 25 tables was accepted, while 12 rows that break a key, a foreign key, the one to one rule of RATES, a NOT NULL caused by total participation or a value set were all rejected. The same script will be the starting point of the physical database in Assignment 2, so the schema in this report can be implemented without adding tables or columns.
