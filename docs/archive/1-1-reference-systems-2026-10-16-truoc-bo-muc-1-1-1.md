# 1.1 Research related applications and systems

The group surveyed **Udemy** as the reference system. Udemy gives the proposed system its structure: independent instructors publish courses built from sections, lectures and quizzes, and learners enroll, study, ask questions and review the courses. The observations come from the public pages, help center articles and terms of Udemy, accessed on 30 September and 1 October 2026.

## 1.1.1 Udemy

**Name:** Udemy. **Link:** [https://www.udemy.com](https://www.udemy.com)

Udemy is a course marketplace that connects independent instructors with learners. One account can both study and teach, and every account holder must be at least 18 years old [1]. Anyone may publish free courses, but selling courses requires a premium instructor application that Udemy approves [2]. A course has exactly one owner, who cannot be removed, and may add co-instructors with separate permissions [3].

Visitors browse the catalogue and open course pages without an account (Figure 1). Each course belongs to one category and one subcategory and can carry up to four topics [4]. A course page shows the title, subtitle, rating, numbers of ratings and learners, instructors, language, level, a list of learning outcomes, a list of requirements and the curriculum (Figures 2 to 4). The list of learning outcomes needs at least four entries [5].

The curriculum is divided into sections, and each section holds ordered lectures, which are videos or articles, and quizzes (Figure 4). Instructors mark selected lectures as free previews. A quiz question is either Multiple Choice or Multiple Selection, with up to 15 answer options [6] (Figure 5). Only practice tests have a time limit and a passing score, and learners may retake them without limit [7].

Before a course goes live, the instructor submits it to the quality review of Udemy. The course needs at least five lectures and 30 minutes of video [8]. The review statuses include Submitted for Review, In Review, Needs Fixes and Live, and a course that needs fixes must be submitted again [9] (Figure 6).

In the Q&A area of a course, a learner asks a question with a title and details, and instructors reply and can mark one reply as the top answer [10]. A learner may rate a course after starting it, from 1 to 5 stars in steps of half a star, and may edit the rating later [11]. Free courses on Udemy are a simplified experience without a certificate of completion, Q&A or direct messaging [12] (Figure 7). Udemy also sells courses, and Figure 1 shows its cart and a sale banner. Prices, carts, coupons, refunds, revenue sharing and certificates are outside the scope of the proposed system, as Section 1.2.1 explains.

Sections 1.2 and 1.3 turn these observations into the entity types, attributes, relationships and semantic constraints of the proposed system.

Figures 1 to 7 were captured on 1 October 2026 without signing in. Figures 2 to 4 come from the public page of one course, and Figures 5 to 7 from the official Udemy Help Center. Where a figure joins parts of one page, a grey dashed band marks the omitted text.

![Udemy home page](figures/udemy-home.png)

*Figure 1. Udemy home page while signed out, with search, the Explore menu, Teach on Udemy, the cart, Log in and Sign up.*

![Udemy course page header](figures/udemy-course-header.png)

*Figure 2. Course page header: category and subcategory, title, instructor, last update, language, rating and number of learners.*

![What you'll learn box](figures/udemy-course-outcomes.png)

*Figure 3. "What you'll learn" list of a course, the source of the multivalued attribute LearningOutcome.*

![Course content with first section expanded](figures/udemy-course-content.png)

*Figure 4. Course content: sections hold ordered lectures with durations, and some lectures are marked Preview.*

![Quiz question types](figures/udemy-help-quiz.png)

*Figure 5. Quiz questions are Multiple Choice or Multiple Selection, with up to 15 choices [6].*

![Quality review statuses](figures/udemy-help-review-process.png)

*Figure 6. Statuses of a course in the quality review [9].*

![Free course experience](figures/udemy-help-free-course.png)

*Figure 7. Free courses have no certificate of completion, Q&A or direct messaging [12].*
