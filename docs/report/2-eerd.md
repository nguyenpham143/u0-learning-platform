# Part 2. EERD Design

The EERD of the proposed system contains the 19 entity types, the 25 relationship types and the specialization described in Section 1.2.2. It was drawn in draw.io with the notation of the lecture slides, which follows Elmasri and Navathe, and every entity type, relationship type, attribute and role name on it is written exactly as in Sections 1.2.2 and 1.3 and in the relational schema of Part 3. The names, cardinality ratios and participation constraints on the diagram were also checked automatically against the data dictionary from which Section 1.2.2 and Part 3 were written, so the three parts describe the same database.

## 2.1 Layout and Notation

The diagram follows the four groups of Section 1.2.2. Accounts and roles take the left third of the diagram: USER_ACCOUNT with its specialization into LEARNER, INSTRUCTOR and ADMINISTRATOR, and INSTRUCTOR_APPLICATION above it. The catalogue and the course content run along the top and down the right side, with CATEGORY, TOPIC and PUBLICATION_REVIEW around COURSE at the top, and MODULE and LESSON on the right edge. The quiz entity types sit in the middle, between COURSE, MODULE, LESSON and ENROLLMENT, because QUIZ belongs to a MODULE, QUIZ_QUESTION may refer to a LESSON and QUIZ_ATTEMPT is taken through an ENROLLMENT. Learning and interaction take the lower part of the diagram, around ENROLLMENT, COURSE_REVIEW, COURSE_QUESTION and QUESTION_REPLY.

The symbols are those of the lecture slides. The table below lists them with an example of each from the diagram. Entity types and relationship types are drawn without fill so that the diagram stays clear when printed in black and white.

| Element | Symbol | Example in the diagram |
| --- | --- | --- |
| Entity type | Rectangle | COURSE |
| Weak entity type | Double rectangle | MODULE |
| Relationship type | Diamond | CLASSIFIES |
| Identifying relationship type | Double diamond | HAS_MODULE |
| Attribute | Ellipse | Title of COURSE |
| Key attribute | Ellipse with the name underlined | CourseID; Email is a second key of USER_ACCOUNT and is underlined in the same way |
| Partial key | Ellipse with the name underlined by a dashed line | ModuleNo |
| Multivalued attribute | Double ellipse | LearningOutcome |
| Derived attribute | Dashed ellipse | AverageRating |
| Composite attribute | Ellipse joined to the ellipses of its components | FullName with FirstName and LastName |
| Attribute of a relationship type | Ellipse joined to the diamond | IsOwner of TEACHES |
| Cardinality ratio | 1, N or M written next to the diamond on each side | 1 and N on CLASSIFIES |
| Partial participation | Single line | COURSE in HAS_MODULE |
| Total participation | Double line | MODULE in HAS_MODULE |
| Role names | Written beside the two lines of a recursive relationship type | ParentCategory and Subcategory on HAS_SUBCATEGORY |
| Overlapping specialization | Circle with the letter o | Specialization of USER_ACCOUNT |
| Total specialization | Double line from the superclass to the circle | USER_ACCOUNT to the circle |
| Subclass | Line from the circle to the subclass with the subset symbol on it | LEARNER, INSTRUCTOR, ADMINISTRATOR |

Role names are written only on the recursive relationship type HAS_SUBCATEGORY, where both sides are CATEGORY and the diagram cannot be read without them. In the other relationship types each side is a different entity type, so the role of each side is clear from the diagram, and Part 3 uses the roles only to name foreign keys such as ApplicantID and ReviewerID.

## 2.2 Required Components

The assignment requires the EERD to contain every component taught in the course. The table below shows where each of them appears.

| Required component | Elements in the EERD | Number |
| --- | --- | --- |
| Entity types | USER_ACCOUNT, INSTRUCTOR_APPLICATION, CATEGORY, TOPIC, COURSE, LESSON, PUBLICATION_REVIEW, QUIZ, QUIZ_ATTEMPT, ENROLLMENT, COURSE_QUESTION, COURSE_REVIEW | 12 |
| Weak entity types | MODULE, QUIZ_QUESTION, ANSWER_OPTION, QUESTION_REPLY | 4 |
| Superclass and subclasses | USER_ACCOUNT, specialized into LEARNER, INSTRUCTOR and ADMINISTRATOR (overlapping, total) | 1 and 3 |
| Single valued attributes | Every attribute except the two multivalued attributes, for example Title of COURSE, including the key, derived and composite attributes and the attributes of relationship types | 100 |
| Multivalued attributes | LearningOutcome and Requirement of COURSE | 2 |
| Derived attributes | Age of USER_ACCOUNT, AverageRating of COURSE, ProgressPercentage of ENROLLMENT, Score and Passed of QUIZ_ATTEMPT | 5 |
| Composite attributes | FullName of USER_ACCOUNT, composed of FirstName and LastName | 1 |
| 1:1 relationship types | RATES | 1 |
| 1:N relationship types | SUBMITS, DECIDES, HAS_SUBCATEGORY, CLASSIFIES, HAS_MODULE, HAS_LESSON, HAS_QUIZ, UNDERGOES, EVALUATES, HAS_QUESTION, HAS_OPTION, RELATES_TO, ATTEMPT_OF, ENROLLS, GRANTS, TAKES, ASKS, CONCERNS, HAS_REPLY, WRITES | 20 |
| N:M relationship types | TAGGED_WITH, TEACHES, LESSON_PROGRESS, SELECTS | 4 |
| Identifying relationship types | HAS_MODULE, HAS_QUESTION, HAS_OPTION, HAS_REPLY | 4 |
| Recursive relationship types | HAS_SUBCATEGORY, with the roles ParentCategory and Subcategory | 1 |
| Union types, ternary relationship types, complex attributes (optional) | Not used | 0 |

The four identifying relationship types are also counted among the 20 relationship types of ratio 1:N, so the diagram has 25 relationship types in total.

## 2.3 The Diagram

The whole diagram does not fit on one A4 page with text that can be read at normal zoom, so it is given twice. The first figure shows the whole diagram on one landscape page. It is a vector graphic, so it stays sharp when it is zoomed in the PDF. The next four figures enlarge its upper left, upper right, lower left and lower right quarters. Neighbouring quarters overlap by a narrow band, so every label appears whole in at least one of them, and a line that leaves the edge of one quarter continues in the neighbouring quarter.

![EERD of the proposed online learning platform](../eerd/export/eerd-u0.svg)

![Upper left quarter of the EERD, enlarged](../eerd/export/eerd-u0-part1.png)

![Upper right quarter of the EERD, enlarged](../eerd/export/eerd-u0-part2.png)

![Lower left quarter of the EERD, enlarged](../eerd/export/eerd-u0-part3.png)

![Lower right quarter of the EERD, enlarged](../eerd/export/eerd-u0-part4.png)
