# 1.3 Semantic constraints

**1. Application Review Independence:** An ADMINISTRATOR must not decide an INSTRUCTOR_APPLICATION submitted by the same account. The administrator associated through DECIDES and the applicant associated through SUBMITS must represent different USER_ACCOUNTs.

**2. Pending Application Limit:** Each USER_ACCOUNT must have at most one INSTRUCTOR_APPLICATION with Status equal to Pending at any time.

**3. Course Ownership:** Each COURSE must have exactly one associated INSTRUCTOR for whom IsOwner in TEACHES is true. All other instructors associated with the same course must have IsOwner equal to false.

**4. Topic Assignment:** If the course has any associated topics, exactly one of those associations must have IsPrimary equal to true.

**5. Topic Preservation:** The TOPICs associated with a COURSE must not be changed after the course becomes Live.

**6. Publication Requirements:** When a COURSE is submitted for publication review, it must contain at least five LESSONs across its MODULEs. The total DurationMinutes of its LESSONs with ContentType equal to Video must be at least 15 minutes, and the course must have at least four LearningOutcome values.

**7. Publication Review Independence:** An ADMINISTRATOR must not evaluate a PUBLICATION_REVIEW for a COURSE that the same account teaches as an INSTRUCTOR. This restriction applies to all instructors associated with the course through TEACHES, including its owner and co-instructors.

**8. Question Option Validity:** Each QUIZ_QUESTION must have no more than 5 ANSWER_OPTIONs. A question whose QuestionType is Multiple Choice must have exactly one option with IsCorrect equal to true. A question whose QuestionType is Multiple Selection must have at least two options with IsCorrect equal to true.

**9. Multiple Choice Selection Limit:** Within a single QUIZ_ATTEMPT, at most one ANSWER_OPTION may be selected through SELECTS for each QUIZ_QUESTION whose QuestionType is Multiple Choice.

**10. Enrollment Uniqueness:** A LEARNER must have at most one ENROLLMENT for the same COURSE, regardless of the enrollment's Status. Multiple ENROLLMENT instances must not represent the same pair of learner and course.

**11. Course Review Eligibility:** A COURSE_REVIEW may be created only if its associated ENROLLMENT already has at least one LESSON_PROGRESS association, indicating that the learner has started studying the course.

**12. Rating Validity:** The Rating of a COURSE_REVIEW must be one of the following values: 1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, or 5.0.

**13. Reply Author Eligibility:** A QUESTION_REPLY may be written only by a USER_ACCOUNT that is either a LEARNER with an ENROLLMENT for the course concerned or an INSTRUCTOR associated with that course through TEACHES with IsVisible equal to true.

**14. Top Answer Selection:** For each COURSE_QUESTION, at most one associated QUESTION_REPLY may have IsTopAnswer equal to true. Only an INSTRUCTOR associated through TEACHES with the course concerned may designate a reply as the top answer.

**15. Content Ordering:** DisplayOrder values must be unique across all LESSON and QUIZ instances within the same MODULE. Duplicate positions are prohibited both within each entity type and between the two entity types.

**16. Instructor Qualification:** Every INSTRUCTOR must have at least one INSTRUCTOR_APPLICATION submitted by the same USER_ACCOUNT with Status equal to Approved.

**17. Application Decision Consistency:** While an INSTRUCTOR_APPLICATION has Status equal to Pending, DecisionAt must be null and no ADMINISTRATOR may be associated through DECIDES. A non-null DecisionAt is permitted only when Status is Approved or Rejected, and its value must be later than SubmittedAt. When Status is Approved or Rejected, DecisionAt must not be null and an ADMINISTRATOR must be associated through DECIDES.

**18. Publication Review Assignment:** A PUBLICATION_REVIEW that has not yet been processed must not be associated with an ADMINISTRATOR through EVALUATES. A review counts as processed once its Decision is not null. A processed review must have a ReviewedAt later than its SubmittedAt and an ADMINISTRATOR associated through EVALUATES.

**19. Practice Test Attribute Consistency:** PassingScore and TimeLimitMinutes may contain values only when QUIZ.QuizType is Practice Test. When QuizType is Quiz, both attributes must be null. When QuizType is Practice Test, both attributes must not be null, and PassingScore must be between 0 and 100.

**20. Publication Approval Consistency:** A COURSE may have Status equal to Live only if its latest PUBLICATION_REVIEW has Decision equal to Approved.

**21. Lesson Progress Consistency:** Every LESSON associated with an ENROLLMENT through LESSON_PROGRESS must belong, through its MODULE, to the same COURSE as that enrollment.

**22. Quiz Attempt Consistency:** For every QUIZ_ATTEMPT, the QUIZ associated through ATTEMPT_OF must belong, through its MODULE, to the same COURSE as the ENROLLMENT associated through TAKES.

**23. Answer Selection Consistency:** Every ANSWER_OPTION selected through SELECTS must belong to a QUIZ_QUESTION contained in the same QUIZ as the corresponding QUIZ_ATTEMPT.

**24. Related Lesson Consistency:** If a QUIZ_QUESTION is associated with a LESSON through RELATES_TO, that lesson must belong to the same COURSE as the QUIZ containing the question.

**25. Course Question Consistency:** If a COURSE_QUESTION refers to a LESSON through CONCERNS, that lesson must belong to the same COURSE as the ENROLLMENT associated with the question through ASKS.
