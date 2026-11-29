# Mapping the EERD to the relational schema

The figure at the end of this part shows the relational schema mapped from the EERD in Part 2. Every table keeps the name of the entity type or relationship type it comes from, and every column keeps the name of the attribute it stores. Primary keys are underlined, and each arrow goes from a foreign key to the primary key it references. When a foreign key has more than one column, a bracket under its columns and a bracket over the referenced columns show that the columns form one key. A single arrow joins the two brackets.

A foreign key column takes the name of the key it references, unless that name would hide the role of the referenced row. These columns are named after their roles: ApplicantID, DeciderID, ReviewerID, AuthorID, LearnerID, InstructorID, ParentCategoryID and RelatedLessonID. The derived attributes Age, AverageRating, ProgressPercentage, Score and Passed are not stored, because they are computed from stored data; Assignment 2 will compute them in views. The composite attribute FullName is stored through its components FirstName and LastName.

## Counting the tables

The assignment restricts three kinds of tables. A table generated from a superclass or a subclass counts only when its entity type has its own attributes and its own relationships. All tables generated from multivalued attributes count as one, and a table split out from a 1:1 or 1:N relationship counts only with a justification. Every other table comes from an entity type or an N:M relationship type and counts.

The overlapping specialization of USER_ACCOUNT is mapped to one table for the superclass and one table for each subclass, whose key UserID is also a foreign key to USER_ACCOUNT. USER_ACCOUNT has its own attributes and takes part in SUBMITS and WRITES. Each subclass has two attributes of its own and takes part in relationships that its siblings do not: LEARNER in ENROLLS, INSTRUCTOR in TEACHES, and ADMINISTRATOR in DECIDES and EVALUATES. All four tables of the specialization therefore count. The four weak entity types have attributes of their own, so their tables count as well. Every 1:1 and 1:N relationship is kept as a foreign key, so no table was split out from one.

| Source of the tables | Tables | Counted |
| --- | --- | --- |
| Regular entity types | 12 | 12 |
| Subclasses of USER_ACCOUNT | 3 | 3 |
| Weak entity types | 4 | 4 |
| N:M relationship types | 4 | 4 |
| Multivalued attributes of COURSE | 2 | 1 |
| Total | 25 | 24 |

The schema therefore has 24 counted tables, above the minimum of 15 for a group of five students.

![Relational schema of the proposed system](export/schema-u0.svg)
