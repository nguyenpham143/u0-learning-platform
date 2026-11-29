# 1.3 Semantic Constraints

The constraints below are business rules of the proposed system that the EERD cannot express. The diagram already shows the keys, the cardinality ratios, the participation constraints, the weak entity types and the overlapping, total specialization of USER_ACCOUNT, so none of these is repeated here. No constraint is stated in terms of a derived attribute, because derived values are computed from other data and cannot be violated on their own. Each constraint has a code from C01 to C15 so that it can be traced to the CHECK constraint, trigger or stored procedure that will enforce it in Assignment 2. The constraints follow the four parts of the diagram: accounts and roles (C01 to C03), the catalogue and course content (C04 to C07), quizzes (C08 to C11), and learning and interaction (C12 to C15). Numbers in square brackets refer to the sources of Section 1.1.

**C01.** The DateOfBirth of every USER_ACCOUNT must be at least 18 years before its CreatedAt, so that every account belongs to an adult at the moment it is opened. Udemy requires both learners and instructors to be at least 18 years old to hold an account [2], and the proposed system keeps this rule.

**C02.** A USER_ACCOUNT must not belong to the INSTRUCTOR subclass unless at least one INSTRUCTOR_APPLICATION that it SUBMITS has Status Approved. Screening every instructor before they can create courses is one of the three differences from Udemy described in Section 1.2.1.

**C03.** The ADMINISTRATOR who DECIDES an INSTRUCTOR_APPLICATION must not be the account that SUBMITS it, so that no staff member can approve their own request to teach.

**C04.** Every COURSE must have exactly one TEACHES link whose IsOwner is true. The instructor who creates a course becomes its owner and other instructors may join it later, and on Udemy the owner of a course always keeps the right to manage it and cannot be removed [4].

**C05.** A new PUBLICATION_REVIEW must not be added to a COURSE through UNDERGOES unless, at that moment, the MODULEs of the course contain at least five LESSONs, the LESSONs whose ContentType is Video have a total DurationMinutes of at least 30, and the course has at least four values of LearningOutcome. These are three of the minimum requirements that Udemy sets for a course before it can be published [6], [9].

**C06.** The Status of a COURSE must not be Live unless the PUBLICATION_REVIEW with the latest SubmittedAt among the reviews that the course UNDERGOES has Decision Approved. A course goes live only after it passes the quality review, and a course whose latest review asks for fixes must be resubmitted before it can go live [5].

**C07.** The ADMINISTRATOR who EVALUATES a PUBLICATION_REVIEW must not be an INSTRUCTOR who TEACHES the COURSE under review, so that no one approves the publication of a course they teach.

**C08.** A QUIZ whose QuizType is Practice Test must have a value for both PassingScore and TimeLimitMinutes, and a QUIZ whose QuizType is Quiz must have neither. On Udemy only practice tests have a time limit and a minimum passing score, while ordinary quizzes only help learners check their own understanding [15].

**C09.** A QUIZ_QUESTION that has any ANSWER_OPTION must have exactly one ANSWER_OPTION whose IsCorrect is true when its QuestionType is Multiple Choice, and at least two such options when its QuestionType is Multiple Selection. This follows the two question types of Udemy quizzes [14], while a question that is still being drafted may have no options yet.

**C10.** Every ANSWER_OPTION that a QUIZ_ATTEMPT SELECTS must belong to a QUIZ_QUESTION of the QUIZ that the attempt is linked to through ATTEMPT_OF, because a learner can only answer the questions of the quiz that they are taking.

**C11.** The QUIZ that a QUIZ_ATTEMPT is linked to through ATTEMPT_OF must belong to a MODULE of the COURSE of the ENROLLMENT that TAKES the attempt, so that a learner only takes the quizzes of a course in which they are enrolled.

**C12.** An ENROLLMENT must be created only for a COURSE whose Status is Live at that moment, since learners can only find and join published courses. The rule applies when the enrollment is created, so existing enrollments are not affected when a course is unpublished later.

**C13.** A LEARNER must not have more than one ENROLLMENT in the same COURSE. A learner who withdraws and later returns to a course reuses the same enrollment, whose Status changes from Withdrawn back to Active, so the progress, quiz attempts, questions and review of that learner in the course stay attached to a single enrollment.

**C14.** Every COURSE_REVIEW must belong to an ENROLLMENT that has at least one LESSON_PROGRESS record, because a learner may rate a course only after starting it [23].

**C15.** At the time a QUESTION_REPLY is written, the USER_ACCOUNT that WRITES it must be either a LEARNER who has an ENROLLMENT in the COURSE in which the COURSE_QUESTION was asked, or an INSTRUCTOR whose TEACHES link to that course has IsVisible true. In the proposed system only the visible instructors of a course answer in its question and answer area, a simplification of the course permissions of Udemy [4], and only the learners enrolled in the course take part in it [22].
