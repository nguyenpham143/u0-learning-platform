# 1.1 Research related applications and systems

The group surveyed **Udemy** as the reference system and **freeCodeCamp** as a supporting example. Udemy has the structure that the proposed system needs. It is an open platform where independent instructors publish individual courses built from sections, lectures and quizzes, and where learners enroll, study, ask questions and review the courses. Udemy also publishes detailed rules for its accounts, courses, quizzes, reviews and quality review, which give the design concrete business rules to follow. freeCodeCamp is used only to show that a learning platform can offer every course for free and be funded by donations, which is the funding model of the proposed system.

Every observation comes from the public pages, help center articles and terms of the two platforms, accessed on 30 September and 1 October 2026. The paragraphs before the screenshots state which figures are public pages and which are articles of the official Udemy Help Center. Section 1.1.3 links every observation to the entity type, attribute, relationship type or semantic constraint that it supports. Section 1.1.4 states how the proposed system differs from Udemy and which of the features shown in the figures are outside its scope.

## 1.1.1 Udemy

**Name:** Udemy. **Link:** [https://www.udemy.com](https://www.udemy.com)

Udemy is a course marketplace that connects instructors with learners. Instructors publish courses, learners pay Udemy, and Udemy shares the net revenue with the instructor [1]. The instructor receives 97% when the learner buys through the instructor's coupon or referral link and 37% otherwise, so every sale must record how it was made [1].

Learners receive a lifetime license to view the content rather than ownership of it. Both learners and instructors must be at least 18 years old to hold an account [2].

### Accounts and roles

One account can both study and teach, and any visitor can start the instructor sign up from the public site (Figure 9). Anyone may publish free courses, but selling paid courses requires a free premium instructor application with a public profile and a payout method, which is usually approved within two business days [3].

A course has exactly one owner, who cannot be removed, plus optional co-instructors and teaching assistants with separate permissions. The revenue shares of all instructors on a course must total 100% [4] (Figure 10). Udemy's Quality Review team, not the instructor, decides whether a course goes live [5].

### Catalogue and course page

Each course belongs to one category and one subcategory and can carry up to four topics, which are locked after publication [7], [8] (Figure 4). Course pages are public, so visitors can search, filter by rating, level, language and price, and compare courses before signing up [10] (Figures 1 to 3).

A course page shows the title, subtitle, rating, numbers of ratings and students, instructors, language, level, last update date, "What you'll learn", "Requirements" and the full curriculum [10], [11] (Figures 4 to 8). The list of learning outcomes needs at least four entries [9]. The displayed rating is weighted by recency and volume rather than being a simple average over all ratings [10].

### Curriculum and publication

A course is divided into sections, and each section holds ordered curriculum items: lectures (video or article), quizzes, coding exercises, assignments and practice tests [12] (Figure 7). Instructors mark selected lectures as free previews, around ten minutes of video in total [13].

A quiz question is either Multiple Choice or Multiple Selection, with up to 15 answer options [14] (Figure 12). The quiz help page mentions no pass mark, attempt limit or time limit for ordinary quizzes. Only practice tests have a time limit and a minimum passing score, and learners may retake them without limit [15].

Before publication the instructor submits the course for review. It needs at least five lectures and 30 minutes of video, and a free course must stay under two hours of video [6]. Review statuses include Submitted for Review, In Review, Needs Fixes and Live, and a course that needs fixes must be resubmitted [5] (Figure 11).

### Purchasing, coupons and refunds

Learners buy a single course with Buy Now or several at once through a cart holding up to 50 courses, so one transaction can contain many courses [16], [19]. Instructors may create up to three coupons per course per month. A coupon cannot be edited or deleted after creation, only switched on or off [17] (Figure 13). The table below summarizes the four coupon types.

| Coupon type | Price effect | Expiry or limit |
| --- | --- | --- |
| Best current price | Lowest price currently allowed | 5 days after activation |
| Custom price | Price chosen by the instructor within a range | 31 days after activation |
| Free: Open | Course becomes free | 10 redemptions or 5 days, whichever comes first |
| Free: Targeted | Course becomes free | 100 redemptions or 31 days, whichever comes first |

Refunds are requested per course, within 30 days of purchase [18], [19] (Figure 14). Udemy may refuse a refund when a large part of the content was watched or downloaded, or when refunds are requested repeatedly [18].

### Free and paid courses

A free course is a course without a price. Udemy describes it as a simplified learning experience: a free course does not offer a certificate of completion, and the Q&A and direct messaging features are not included in free course enrollments [20]. Learners who enroll in a paid course through a promotional coupon keep access to all course features, including the certificate [20] (Figure 15).

### Learning, Q&A and reviews

A lecture is marked complete automatically when it is watched to the end, and learners can also tick or untick it themselves [21]. Items do not have to be completed in order [24].

A Q&A question has a title and details. Instructors answer it, can mark one reply as the top answer and can feature useful questions [22].

A learner may rate a course after starting it, from 1 to 5 stars in steps of half a star, and may edit or delete the rating later [23]. The instructor may reply publicly, and that reply is removed if the learner edits the rating [23].

### Certificates

Only paid courses issue a certificate of completion, and only after every curriculum item is marked complete [24] (Figure 16). The certificate keeps the date of first completion and has its own shareable URL. Udemy states that it is not an accredited qualification [24], [25].

### Udemy screenshots

Figures 1 to 16 were captured from Udemy on 1 October 2026 without signing in. Figures 1 to 9 follow a visitor from the home page to a course page [11] and to the instructor sign up page, and Figures 10 to 16 come from the official Udemy Help Center. Prices appear in Vietnamese dong because the pages were opened from Vietnam. Where a figure joins several parts of one article, a grey dashed band marks the omitted text.

![Udemy home page](figures/udemy-home.png)

*Figure 1. Udemy home page while signed out: search bar, Explore menu, Teach on Udemy, cart, Log in and Sign up. Visitors browse the catalogue without an account.*

![Web Development subcategory listing](figures/udemy-category-listing.png)

*Figure 2. Web Development subcategory listing: filters for rating, video duration, topic, level, language and price (paid or free), and course cards with instructor, rating, hours, lectures, level and price. Two parts of the page are joined.*

![Search results for sql](figures/udemy-search-results.png)

*Figure 3. Search results for "sql" with the full filter drawer (ratings, language, level, video duration, topic, price). The results and the filter drawer are joined into one figure.*

![Udemy course page header](figures/udemy-course-header.png)

*Figure 4. Course page header [11]: category and subcategory breadcrumb, title, instructor, last update, language, rating (4.7 from 475,051 ratings) and 1,592,217 learners. Numbers use Vietnamese formatting because of the capture locale.*

![What you'll learn box](figures/udemy-course-outcomes.png)

*Figure 5. "What you'll learn" list of eight learning outcomes [11], the source of the multivalued attribute LearningOutcome of COURSE.*

![Requirements list](figures/udemy-course-requirements.png)

*Figure 6. "Requirements" list [11]. Requirements are free text, not links to other courses.*

![Course content with first section expanded](figures/udemy-course-content.png)

*Figure 7. Course content [11]: 45 sections, 374 lectures and 61h 53m in total. The first section lists ordered lectures with durations, three of them marked Preview.*

![Instructor block](figures/udemy-course-instructor.png)

*Figure 8. Instructor block [11] with headline, instructor rating, number of students and number of courses.*

![Teach on Udemy page](figures/udemy-teach.png)

*Figure 9. Teach on Udemy page: any visitor can start the instructor sign up from the public site.*

![Co-instructor revenue share](figures/udemy-help-coinstructor-share.png)

*Figure 10. Revenue shares of co-instructors [4]: the shares of all instructors on a course must add up to 100%. Parts of the article are joined.*

![Quality review statuses](figures/udemy-help-review-process.png)

*Figure 11. Quality review [5]: about two business days, with the statuses Live, In Review, Submitted for Review and Needs Fixes. Parts of the article are joined.*

![Quiz question types](figures/udemy-help-quiz.png)

*Figure 12. Quiz questions [14]: Multiple Choice or Multiple Selection, with up to 15 choices. Parts of the article are joined.*

![Coupon types](figures/udemy-help-coupons.png)

*Figure 13. Instructor coupons [17]: up to three per course per month and four types with their expiry and redemption limits. Parts of the article are joined.*

![Refund policy](figures/udemy-help-refund.png)

*Figure 14. Refund policy [18]: eligible courses can be refunded within 30 days of purchase.*

![Free course experience](figures/udemy-help-free-course.png)

*Figure 15. The free course experience [20]: free courses have no certificate of completion, Q&A or direct messaging, while paid courses joined through a coupon keep every feature.*

![Certificate FAQ](figures/udemy-help-certificate.png)

*Figure 16. Certificates of completion [24]: only paid, approved courses issue one, after every lecture and item is marked complete. Parts of the article are joined.*

## 1.1.2 freeCodeCamp

**Name:** freeCodeCamp. **Link:** [https://www.freecodecamp.org](https://www.freecodecamp.org)

freeCodeCamp is a learning platform run by a charity that is supported by donors, and all of its courses, projects and certifications are free [27], [28]. Learners pay nothing, and they sign in only to save their progress [26] (Figure 17). Donors become Supporters and receive a badge and a few small benefits, such as no donation prompts. Every course stays free for everyone, so the platform has no prices, purchases or refunds [27] (Figure 18). The proposed system follows this funding model, while its course structure follows Udemy. Figures 17 and 18 were captured from freeCodeCamp on 1 October 2026 without signing in.

![freeCodeCamp learn page](figures/fcc-learn-home.png)

*Figure 17. freeCodeCamp learn page [26]: the whole curriculum is free, and signing in is only needed to save progress.*

![Donate page](figures/fcc-donate.png)

*Figure 18. Donate page [27]: monthly donation amounts, the benefits of becoming a Supporter, what the donations fund and the charity status of freeCodeCamp. Two parts of the page are joined.*

## 1.1.3 From observations to data requirements

The table below traces each observation to the part of the proposed system that it supports. The Status column shows whether the observation is modeled as it is on Udemy, modeled with a change described in Section 1.1.4, or left out of scope. Constraint codes refer to Section 1.3.

| # | Observation | Evidence | Element in the proposed system | Status |
| --- | --- | --- | --- | --- |
| 1 | One account can both study and teach | [2], Fig. 9 | USER_ACCOUNT specialized into LEARNER, INSTRUCTOR and ADMINISTRATOR (overlapping, total) | Modeled |
| 2 | Account holders must be at least 18 years old | [2] | USER_ACCOUNT.DateOfBirth, derived USER_ACCOUNT.Age, constraint C01 | Modeled |
| 3 | Instructors of paid courses are approved after an application | [3] | INSTRUCTOR_APPLICATION.Status, SUBMITS, DECIDES, constraint C02 | Changed: every instructor applies |
| 4 | A course has one owner and optional co-instructors | [4], Fig. 10 | TEACHES.IsOwner, TEACHES.IsVisible, constraint C04 | Modeled |
| 5 | A quality review decides whether a course goes live | [5], [6], Fig. 11 | PUBLICATION_REVIEW.Decision, PUBLICATION_REVIEW.Feedback, COURSE.Status, constraints C05 and C06 | Modeled |
| 6 | A course has a category, a subcategory and up to four topics | [7], [8], Fig. 4 | CATEGORY with HAS_SUBCATEGORY, CLASSIFIES, TOPIC, TAGGED_WITH.IsPrimary | Modeled |
| 7 | A course page shows the title, subtitle, language, level and rating | [10], [11], Fig. 4 | COURSE.Title, COURSE.Subtitle, COURSE.Language, COURSE.Level, derived COURSE.AverageRating | Modeled, rating simplified to a plain average |
| 8 | "What you'll learn" lists at least four outcomes | [9], [11], Fig. 5 | Multivalued COURSE.LearningOutcome, constraint C05 | Modeled |
| 9 | "Requirements" is a list of free text | [11], Fig. 6 | Multivalued COURSE.Requirement | Modeled |
| 10 | Sections hold ordered lectures (video or article) and quizzes | [12], Fig. 7 | MODULE.DisplayOrder, LESSON.ContentType, LESSON.DisplayOrder, QUIZ.DisplayOrder | Modeled |
| 11 | Selected lectures are free previews | [13], Fig. 7 | LESSON.IsPreview | Modeled |
| 12 | The instructor block shows a headline | [11], Fig. 8 | INSTRUCTOR.Headline, INSTRUCTOR.Biography | Modeled |
| 13 | Questions are Multiple Choice or Multiple Selection | [14], Fig. 12 | QUIZ_QUESTION.QuestionType, ANSWER_OPTION.IsCorrect, constraint C09 | Modeled |
| 14 | Practice tests have a time limit and a passing score and can be retaken | [15] | QUIZ.QuizType, QUIZ.PassingScore, QUIZ.TimeLimitMinutes, QUIZ_ATTEMPT.AttemptNo, constraint C08 | Modeled |
| 15 | Lectures are completed automatically or by hand, in any order | [21], [24] | LESSON_PROGRESS.CompletionStatus, LESSON_PROGRESS.LastPositionSeconds, LESSON_PROGRESS.CompletedAt | Modeled |
| 16 | Q&A questions have replies and one top answer | [22] | COURSE_QUESTION.Title, COURSE_QUESTION.Body, QUESTION_REPLY.IsTopAnswer, CONCERNS | Modeled |
| 17 | Ratings go from 1 to 5 in half star steps, after starting the course, and can be edited | [23] | COURSE_REVIEW.Rating, COURSE_REVIEW.UpdatedAt, RATES, constraint C14 | Modeled |
| 18 | Free courses have no Q&A | [20], Fig. 15 | COURSE_QUESTION and QUESTION_REPLY in every course | Changed: Q&A in every course |
| 19 | A free platform can be funded by donations | [26], [27], [28], Figs. 17 and 18 | No price, order or payment data | Changed: every course is free |
| 20 | Prices, cart, Buy Now and transactions with many courses | [16], [19], Figs. 1 to 3 | Not modeled | Out of scope |
| 21 | Coupons with types and redemption limits | [17], Fig. 13 | Not modeled | Out of scope |
| 22 | Refunds within 30 days | [18], [19], Fig. 14 | Not modeled | Out of scope |
| 23 | Revenue shares and payouts | [1], Figs. 9 and 10 | Not modeled | Out of scope |
| 24 | Certificates of completion | [24], [25], Figs. 15 and 16 | Not modeled | Out of scope |
| 25 | Coding exercises and assignments | [12] | Not modeled | Out of scope |
| 26 | Teaching assistants, featured questions and public replies of instructors to ratings | [4], [22], [23] | Not modeled | Out of scope |

## 1.1.4 Differences from Udemy and scope

The proposed system keeps the structure of Udemy observed above and differs from it in three ways, which Section 1.2.1 explains. First, every course is free and the platform is funded by donations, as freeCodeCamp is, so the database keeps no prices, orders or payments. Second, every course has a Q&A area, whereas Udemy leaves Q&A out of free courses [20]. Third, every instructor must be approved by an administrator before creating courses, whereas Udemy screens only the instructors who want to sell paid courses [3].

Because nothing is sold, every feature in the figures that depends on payment is outside the scope of the proposed system. Figure 1 shows a sale banner, the cart, the Udemy Business link and the Personal Plan subscription, which Figure 4 also advertises. Figures 2 and 3 show price filters, and the course cards in Figure 2 carry prices, Premium and Bestseller labels and a money back guarantee. The remaining payment features are the earnings promised to instructors in Figure 9, the revenue shares in Figure 10, the coupons in Figure 13 and the refunds in Figure 14. Certificates of completion, shown in Figures 15 and 16, are also left out, as are the certifications of freeCodeCamp listed in Figure 17. Donations, shown in Figure 18, fund the platform but are processed outside the database. Several smaller features described in Section 1.1.1 are not modeled either: coding exercises and assignments, direct messaging, teaching assistants, featured questions, and public replies of instructors to ratings.
