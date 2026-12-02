# Từ điển dữ liệu U0 (Data Dictionary)

**Phiên bản v1.10, ngày 2/12/2026 (v1.0 frozen ngày 5/10/2026).** Lập ngày 4/10/2026 từ thiết kế U0 mà nhóm đã duyệt; nhóm duyệt ở cổng G0 ngày 5/10/2026 và chấp nhận cả chín điểm trong bảng dưới. Bản v1.1 chỉ thêm mục 9 (ràng buộc ngữ nghĩa của 1.3 và cách cài ở BTL2), không đổi tên, thuộc tính hay quan hệ nào. Bản v1.2 bỏ luật đủ 18 tuổi và ghi rằng mục 9 chờ đồng bộ với bản 1.3 của nhóm phụ trách. Bản v1.3 chỉ sửa ghi chú của mục 9 theo các ràng buộc 8, 17, 18, 19 đã sửa trong báo cáo. Bản v1.4 phục vụ BTL2: Score và Passed của QUIZ_ATTEMPT lưu thành cột do trigger tính, và mục 9 thay bằng 25 ràng buộc R01 đến R25 của bản 1.3 đã nộp.

Từ G0, file này là nguồn duy nhất cho tên gọi, thuộc tính, quan hệ và ràng buộc tham gia. EERD, mục 1.2.2, mục 1.3 và lược đồ quan hệ đều phải khớp với nó. Muốn đổi bất cứ thứ gì thì sửa ở đây trước, tăng số phiên bản và ghi vào Changelog ở cuối file, rồi mới sửa hình và văn bản.

File này ghi "cái gì". Lý do của từng quyết định thiết kế nằm ở `thiet-ke-U0.md` và `dictionary-1.2-huong-B.md`. Cột định nghĩa viết bằng tiếng Anh để chép thẳng vào báo cáo. Kiểm tra bằng lệnh `python3 tools/kiem_tra_nhat_quan.py tu-dien`, lệnh này đối chiếu file với `thiet-ke-U0.md`.

## Các điểm đã chốt ở G0

U0 chưa ghi những điểm dưới đây, nên từ điển tự chọn một phương án cho mỗi điểm. Nhóm duyệt cả chín phương án ngày 5/10/2026.

| # | Điểm cần chốt | Phương án đã chốt | Lý do ngắn |
| --- | --- | --- | --- |
| 1 | Thuộc tính dẫn xuất khi mapping (Q3) | Không lưu thành cột; BTL2 tính bằng view. Ngoại lệ từ v1.4: BTL2 lưu QUIZ_ATTEMPT.Score và QUIZ_ATTEMPT.Passed thành cột do trigger tính (mục 6) | Một quy tắc chung cho cả năm thuộc tính, tránh lỗi xử lý không thống nhất của bài mẫu |
| 2 | Giá trị của COURSE.Status | Draft, In Review, Needs Fixes, Live, Unpublished | Thêm Needs Fixes so với đề xuất trong kế hoạch, vì đó là trạng thái thật của Udemy [5] |
| 3 | Giá trị của ENROLLMENT.Status | Active, Completed, Withdrawn | Đổi Archived trong kế hoạch thành Withdrawn: Archived giống thao tác sắp xếp trên giao diện hơn là trạng thái ghi danh, còn Withdrawn ghi lại việc học viên rời khóa |
| 4 | Giá trị của LESSON_PROGRESS.CompletionStatus | In Progress, Completed | Bỏ Not Started trong kế hoạch: chưa có dòng tiến độ nghĩa là chưa bắt đầu |
| 5 | Ràng buộc tham gia ở các phía U0 không ghi | Quy tắc: phía nào bắt buộc ngay lúc tạo thì toàn phần, còn lại bán phần (bảng ở mục 5) | Khóa ở Draft chưa cần module, quiz mới tạo chưa cần câu hỏi |
| 6 | ProgressPercentage tính trên gì | Chỉ đếm bài giảng, không đếm quiz | Đơn giản hóa, ghi rõ trong 1.2.2 |
| 7 | Đơn vị của điểm quiz | PassingScore là phần trăm (0 đến 100), Score là tổng điểm câu đúng, Passed so sánh theo phần trăm | Practice test của Udemy đặt điểm đạt theo phần trăm [15] |
| 8 | Tên vai trò trên EERD | Chỉ ghi cho quan hệ đệ quy HAS_SUBCATEGORY; các vai trò khác chỉ dùng để đặt tên khóa ngoại khi mapping | Tránh rối hình |
| 9 | EmployeeCode và TOPIC.Name có làm khóa không | Không | Giữ đúng U0; lớp con có khóa riêng dễ bị hiểu sai |

## 1. Quy ước đặt tên

| Thành phần | Quy ước | Ví dụ |
| --- | --- | --- |
| Thực thể | Danh từ số ít, viết hoa, nối bằng gạch dưới | COURSE_REVIEW |
| Quan hệ | Viết hoa, nối bằng gạch dưới, thường là động từ; tên không trùng nhau | HAS_MODULE, TAGGED_WITH |
| Thuộc tính | PascalCase; kiểu đúng sai bắt đầu bằng Is; mốc thời gian kết thúc bằng At | DisplayOrder, IsPreview, CreatedAt |
| Khóa | Tên thực thể rút gọn cộng ID | CourseID, AttemptID, ReviewID |
| Khóa riêng phần | Danh từ cộng No, chỉ duy nhất trong phạm vi thực thể chủ | ModuleNo, QuestionNo, OptionNo, ReplyNo |
| Khóa ngoại (khi mapping) | Lấy đúng tên khóa được trỏ tới; thêm tên vai trò khi trỏ tới lớp con hoặc khi tên gốc mơ hồ | CourseID, ParentCategoryID, LearnerID, InstructorID, ApplicantID, DeciderID, ReviewerID, AuthorID, RelatedLessonID |
| Bảng đa trị (khi mapping) | Tên thực thể chủ cộng tên thuộc tính | COURSE_LEARNING_OUTCOME, COURSE_REQUIREMENT |

LESSON_PROGRESS là ngoại lệ duy nhất của quy ước đặt tên quan hệ: nó là danh từ vì nhóm đã quen gọi như vậy từ DOC, và tên này cũng là tên bảng sau mapping.

## 2. Thực thể

"Fig. N" là Hình N trong bản nháp 1.1 (Hình 1 đến 16 là Udemy, giữ nguyên số khi bỏ phần Coursera). "[n]" là nguồn số n trong danh mục tham khảo của 1.1.

| # | Entity | Cluster | Type | Owner | Identifying relationship | Definition | Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | USER_ACCOUNT | Account | Strong, superclass | | | A registered account of a person who signs in to the platform. | [2], Fig. 1 |
| 2 | LEARNER | Account | Subclass | | | The learner role of an account, used to enroll in and study courses. | [2], Fig. 1 |
| 3 | INSTRUCTOR | Account | Subclass | | | The instructor role of an account, granted after an instructor application is approved. | Fig. 8, Fig. 9, [3] |
| 4 | ADMINISTRATOR | Account | Subclass | | | The staff role that decides instructor applications and publication reviews and hides inappropriate posts. | Fig. 11, [5] |
| 5 | INSTRUCTOR_APPLICATION | Account | Strong | | | A request by an account to become an instructor, together with the administrator's decision. | Fig. 9, [3] |
| 6 | CATEGORY | Catalogue and course | Strong | | | A subject group in the two-level course catalogue (category and subcategory). | Fig. 2, Fig. 4, [7] |
| 7 | TOPIC | Catalogue and course | Strong | | | A fine-grained subject label, such as Python or SQL, attached to courses. | Fig. 2, Fig. 3, [8] |
| 8 | COURSE | Catalogue and course | Strong | | | A course created by instructors and published after an administrator review. | Fig. 4 to Fig. 7, [10], [11] |
| 9 | MODULE | Catalogue and course | Weak | COURSE | HAS_MODULE | An ordered part of a course, called a section on Udemy. | Fig. 7, [12] |
| 10 | LESSON | Catalogue and course | Strong | | | A single video or article lecture inside a module. | Fig. 7, [12], [13] |
| 11 | PUBLICATION_REVIEW | Catalogue and course | Strong | | | One submission of a course for publication review and its outcome. | Fig. 11, [5], [6] |
| 12 | QUIZ | Quiz | Strong | | | An assessment inside a module, either an ordinary quiz or a practice test. | Fig. 12, [14], [15] |
| 13 | QUIZ_QUESTION | Quiz | Weak | QUIZ | HAS_QUESTION | A question of a quiz. | Fig. 12, [14] |
| 14 | ANSWER_OPTION | Quiz | Weak | QUIZ_QUESTION | HAS_OPTION | One answer choice of a quiz question. | Fig. 12, [14] |
| 15 | QUIZ_ATTEMPT | Quiz | Strong | | | One attempt by an enrolled learner at a quiz. | [15] |
| 16 | ENROLLMENT | Learning and interaction | Strong | | | The participation of one learner in one course. | Fig. 4, [21] |
| 17 | COURSE_QUESTION | Learning and interaction | Strong | | | A question posted in the Q&A of a course by an enrolled learner. | Fig. 15, [22] |
| 18 | QUESTION_REPLY | Learning and interaction | Weak | COURSE_QUESTION | HAS_REPLY | A reply to a course question. | [22] |
| 19 | COURSE_REVIEW | Learning and interaction | Strong | | | A star rating with an optional comment that a learner gives a course. | Fig. 4, [23] |

Hình được nhắc ở trên ứng với các file trong `btl1/report/figures/`:

| Hình | File |
| --- | --- |
| Fig. 1 | udemy-home.png |
| Fig. 2 | udemy-category-listing.png |
| Fig. 3 | udemy-search-results.png |
| Fig. 4 | udemy-course-header.png |
| Fig. 5 | udemy-course-outcomes.png |
| Fig. 6 | udemy-course-requirements.png |
| Fig. 7 | udemy-course-content.png |
| Fig. 8 | udemy-course-instructor.png |
| Fig. 9 | udemy-teach.png |
| Fig. 10 | udemy-help-coinstructor-share.png |
| Fig. 11 | udemy-help-review-process.png |
| Fig. 12 | udemy-help-quiz.png |
| Fig. 15 | udemy-help-free-course.png |

## 3. Thuộc tính

Cột Kind nhận một trong các giá trị: key, secondary key, partial key, simple, composite, component of FullName, multivalued, derived. Cột Null ghi No khi bắt buộc có giá trị, Yes khi được để trống, "not stored" với thuộc tính không thành cột. Kiểu SQL chỉ là đề xuất, chốt lại khi nhóm chọn hệ quản trị cho BTL2.

### Cụm 1: Tài khoản và vai trò

#### USER_ACCOUNT

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| UserID | key | Positive integer generated by the system | INT | No | |
| Email | secondary key | Valid email address, unique across accounts | VARCHAR(255) | No | Gạch chân trên EERD như một khóa |
| PasswordHash | simple | Hash of the password, never the plain text | VARCHAR(255) | No | |
| FullName | composite (FirstName, LastName) | First name and last name | Split into FirstName and LastName | not stored | |
| FirstName | component of FullName | Text | VARCHAR(50) | No | |
| LastName | component of FullName | Text | VARCHAR(50) | No | |
| DateOfBirth | simple | Calendar date | DATE | No | Lưu để tính Age; U0 không giới hạn tuổi vì có khóa cho trẻ dưới 18, khác Udemy [2] |
| Age | derived | Whole years, from DateOfBirth | Computed in a view | not stored | Công thức ở mục 6 |
| Status | simple | Value set in section 4 | VARCHAR(20) | No | |
| CreatedAt | simple | Date and time | TIMESTAMP | No | |

#### LEARNER

Khóa thừa kế UserID từ USER_ACCOUNT, không ghi thành thuộc tính riêng.

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| PreferredLanguage | simple | Language name, such as English or Vietnamese | VARCHAR(40) | Yes | |
| LearningGoal | simple | Short free text | VARCHAR(255) | Yes | |

#### INSTRUCTOR

Khóa thừa kế UserID từ USER_ACCOUNT.

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| Headline | simple | Text of at most 60 characters | VARCHAR(60) | No | Giới hạn 60 ký tự theo [3] |
| Biography | simple | Free text | TEXT | Yes | |

#### ADMINISTRATOR

Khóa thừa kế UserID từ USER_ACCOUNT.

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| EmployeeCode | simple | Staff code issued by the platform operator | VARCHAR(20) | No | |
| JobTitle | simple | Text | VARCHAR(60) | Yes | |

#### INSTRUCTOR_APPLICATION

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| ApplicationID | key | Positive integer generated by the system | INT | No | |
| SubmittedAt | simple | Date and time | TIMESTAMP | No | |
| Status | simple | Value set in section 4 | VARCHAR(20) | No | |
| DecisionAt | simple | Date and time | TIMESTAMP | Yes | Trống khi đơn còn Pending |
| Notes | simple | Free text written by the administrator when deciding | TEXT | Yes | |

### Cụm 2: Danh mục và khóa học

#### CATEGORY

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| CategoryID | key | Positive integer generated by the system | INT | No | |
| Name | simple | Text | VARCHAR(100) | No | |
| Description | simple | Free text | TEXT | Yes | |

#### TOPIC

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| TopicID | key | Positive integer generated by the system | INT | No | |
| Name | simple | Text | VARCHAR(100) | No | |

#### COURSE

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| CourseID | key | Positive integer generated by the system | INT | No | |
| Title | simple | Text | VARCHAR(120) | No | |
| Subtitle | simple | Text | VARCHAR(160) | Yes | |
| Description | simple | Free text | TEXT | Yes | Khóa Draft có thể chưa có mô tả |
| Level | simple | Value set in section 4 | VARCHAR(20) | Yes | |
| Language | simple | Language name | VARCHAR(40) | No | |
| Status | simple | Value set in section 4 | VARCHAR(20) | No | |
| CreatedAt | simple | Date and time | TIMESTAMP | No | |
| PublishedAt | simple | Date and time the course first became Live | TIMESTAMP | Yes | Có giá trị khi và chỉ khi Status là Live hoặc Unpublished, vì khóa đã Live không quay về Draft, In Review hay Needs Fixes (v1.8) |
| LearningOutcome | multivalued | Each value is one sentence | VARCHAR(255) | No | Bảng COURSE_LEARNING_OUTCOME; Udemy yêu cầu ít nhất 4 mục [9], Fig. 5 |
| Requirement | multivalued | Each value is one sentence | VARCHAR(255) | No | Bảng COURSE_REQUIREMENT; văn bản tự do, không trỏ tới khóa khác, Fig. 6 |
| AverageRating | derived | Number from 1.0 to 5.0 with one decimal | Computed in a view | not stored | Trung bình đơn giản, Udemy dùng điểm có trọng số [10] |

#### MODULE

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| ModuleNo | partial key | Positive integer, unique within one course | SMALLINT | No | Khóa đầy đủ là CourseID cộng ModuleNo |
| Title | simple | Text | VARCHAR(120) | No | |
| Description | simple | Free text | TEXT | Yes | |
| DisplayOrder | simple | Positive integer | SMALLINT | No | Thứ tự hiển thị đổi được, còn ModuleNo thì cố định |

#### LESSON

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| LessonID | key | Positive integer generated by the system | INT | No | |
| Title | simple | Text | VARCHAR(120) | No | |
| ContentType | simple | Value set in section 4 | VARCHAR(10) | No | |
| ResourceURL | simple | URL of the video file or the article page | VARCHAR(500) | No | |
| DurationMinutes | simple | Integer of at least 0 | SMALLINT | No | Bài article tính 1 phút cho mỗi 240 từ như Udemy |
| DisplayOrder | simple | Positive integer, shared with quizzes of the same module | SMALLINT | No | |
| IsPreview | simple | True or false | BOOLEAN | No | Bài cho xem trước khi ghi danh [13] |

#### PUBLICATION_REVIEW

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| PublicationReviewID | key | Positive integer generated by the system | INT | No | |
| SubmittedAt | simple | Date and time | TIMESTAMP | No | |
| Decision | simple | Value set in section 4 | VARCHAR(20) | Yes | Trống khi chưa được xử lý |
| Feedback | simple | Free text from the administrator | TEXT | Yes | |
| ReviewedAt | simple | Date and time | TIMESTAMP | Yes | |

### Cụm 3: Quiz

#### QUIZ

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| QuizID | key | Positive integer generated by the system | INT | No | |
| Title | simple | Text | VARCHAR(120) | No | |
| QuizType | simple | Value set in section 4 | VARCHAR(20) | No | |
| PassingScore | simple | Percentage from 0 to 100 | SMALLINT | Yes | Chỉ dùng cho Practice Test [15] |
| TimeLimitMinutes | simple | Positive integer | SMALLINT | Yes | Chỉ dùng cho Practice Test [15] |
| DisplayOrder | simple | Positive integer, shared with lessons of the same module | SMALLINT | No | |

#### QUIZ_QUESTION

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| QuestionNo | partial key | Positive integer, unique within one quiz | SMALLINT | No | Khóa đầy đủ là QuizID cộng QuestionNo |
| Prompt | simple | Free text | TEXT | No | |
| QuestionType | simple | Value set in section 4 | VARCHAR(20) | No | |
| Points | simple | Positive integer | SMALLINT | No | |
| Explanation | simple | Free text shown after submission | TEXT | Yes | |

#### ANSWER_OPTION

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| OptionNo | partial key | Positive integer, unique within one question | SMALLINT | No | Khóa đầy đủ là QuizID, QuestionNo cộng OptionNo |
| OptionText | simple | Text | VARCHAR(500) | No | |
| IsCorrect | simple | True or false | BOOLEAN | No | |

#### QUIZ_ATTEMPT

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| AttemptID | key | Positive integer generated by the system | INT | No | |
| AttemptNo | simple | Positive integer, the order of this attempt for the same enrollment and quiz | SMALLINT | No | |
| StartedAt | simple | Date and time | TIMESTAMP | No | |
| SubmittedAt | simple | Date and time | TIMESTAMP | Yes | Trống khi đang làm |
| Score | derived | Integer of at least 0 | Computed in a view | not stored | Công thức ở mục 6. BTL2 lưu thành cột, trigger tính (mục 6) |
| Passed | derived | True or false, only for a Practice Test | Computed in a view | not stored | Công thức ở mục 6. BTL2 lưu thành cột, trigger tính (mục 6) |

### Cụm 4: Học tập và tương tác

#### ENROLLMENT

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| EnrollmentID | key | Positive integer generated by the system | INT | No | |
| EnrolledAt | simple | Date and time | TIMESTAMP | No | |
| Status | simple | Value set in section 4 | VARCHAR(20) | No | |
| CompletedAt | simple | Date and time the learner first completed every lesson | TIMESTAMP | Yes | |
| ProgressPercentage | derived | Number from 0 to 100 | Computed in a view | not stored | Công thức ở mục 6 |

#### COURSE_QUESTION

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| QuestionID | key | Positive integer generated by the system | INT | No | |
| Title | simple | Text | VARCHAR(255) | No | Udemy bắt buộc có tiêu đề hoặc tóm tắt [22] |
| Body | simple | Free text | TEXT | Yes | |
| CreatedAt | simple | Date and time | TIMESTAMP | No | |
| Status | simple | Value set in section 4 | VARCHAR(20) | No | |

#### QUESTION_REPLY

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| ReplyNo | partial key | Positive integer, unique within one question | SMALLINT | No | Khóa đầy đủ là QuestionID cộng ReplyNo |
| Body | simple | Free text | TEXT | No | |
| CreatedAt | simple | Date and time | TIMESTAMP | No | |
| IsTopAnswer | simple | True or false | BOOLEAN | No | Tên theo Udemy [22] |
| Status | simple | Value set in section 4 | VARCHAR(20) | No | |

#### COURSE_REVIEW

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| ReviewID | key | Positive integer generated by the system | INT | No | |
| Rating | simple | Value set in section 4 | DECIMAL(2,1) | No | |
| Comment | simple | Free text | TEXT | Yes | |
| CreatedAt | simple | Date and time | TIMESTAMP | No | |
| UpdatedAt | simple | Date and time | TIMESTAMP | Yes | |
| Status | simple | Value set in section 4 | VARCHAR(20) | No | |

### Thuộc tính của quan hệ

#### TAGGED_WITH (relationship)

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| IsPrimary | simple | True or false | BOOLEAN | No | Topic đại diện của khóa [8] |

#### TEACHES (relationship)

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| AssignedAt | simple | Date and time | TIMESTAMP | No | |
| IsOwner | simple | True or false | BOOLEAN | No | Chủ khóa, không gỡ được [4] |
| IsVisible | simple | True or false | BOOLEAN | No | Chỉ giảng viên hiển thị mới trả lời Q&A [4] |

#### LESSON_PROGRESS (relationship)

| Attribute | Kind | Domain | SQL type | Null | Note |
| --- | --- | --- | --- | --- | --- |
| CompletionStatus | simple | Value set in section 4 | VARCHAR(20) | No | |
| LastPositionSeconds | simple | Integer of at least 0 | INT | No | Vị trí xem dở của bài video |
| CompletedAt | simple | Date and time | TIMESTAMP | Yes | |

## 4. Tập giá trị

| Attribute | Values | Note |
| --- | --- | --- |
| USER_ACCOUNT.Status | Active, Deactivated, Suspended | Deactivated là chủ tài khoản tự đóng; Suspended là admin khóa |
| INSTRUCTOR_APPLICATION.Status | Pending, Approved, Rejected | |
| COURSE.Level | Beginner, Intermediate, Expert, All Levels | Như phần Basic info của Udemy |
| COURSE.Status | Draft, In Review, Needs Fixes, Live, Unpublished | [5], Fig. 11 |
| LESSON.ContentType | Video, Article | [12] |
| PUBLICATION_REVIEW.Decision | Approved, Needs Fixes | Trống khi chưa xử lý [5] |
| QUIZ.QuizType | Quiz, Practice Test | [15] |
| QUIZ_QUESTION.QuestionType | Multiple Choice, Multiple Selection | [14], Fig. 12 |
| ENROLLMENT.Status | Active, Completed, Withdrawn | |
| LESSON_PROGRESS.CompletionStatus | In Progress, Completed | Chưa có dòng tiến độ nghĩa là chưa bắt đầu |
| COURSE_QUESTION.Status | Visible, Hidden | Đăng ngay, admin ẩn sau nếu vi phạm |
| QUESTION_REPLY.Status | Visible, Hidden | Như trên |
| COURSE_REVIEW.Status | Visible, Hidden | Như trên |
| COURSE_REVIEW.Rating | 1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0 | Nửa sao chỉ có từ mức trên 1 sao [23] |

## 5. Quan hệ

Side A là phía 1 của quan hệ 1:N, giữ đúng thứ tự trong `thiet-ke-U0.md`. Tên vai trò chỉ ghi cho quan hệ đệ quy. Cột Mapping ghi trước cách ánh xạ để T5 làm theo.

| # | Relationship | Side A | Side B | Ratio | Participation A | Participation B | Identifying | Attributes | Mapping | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | SUBMITS | USER_ACCOUNT | INSTRUCTOR_APPLICATION | 1:N | partial | total | no | | FK ApplicantID in INSTRUCTOR_APPLICATION references USER_ACCOUNT, NOT NULL | Bị từ chối thì được nộp đơn mới |
| 2 | DECIDES | ADMINISTRATOR | INSTRUCTOR_APPLICATION | 1:N | partial | partial | no | | FK DeciderID in INSTRUCTOR_APPLICATION references ADMINISTRATOR, NULL while Pending | |
| 3 | HAS_SUBCATEGORY | CATEGORY (ParentCategory) | CATEGORY (Subcategory) | 1:N | partial | partial | no | | FK ParentCategoryID in CATEGORY references CATEGORY, NULL for a top-level category | Quan hệ đệ quy |
| 4 | CLASSIFIES | CATEGORY | COURSE | 1:N | partial | total | no | | FK CategoryID in COURSE, NOT NULL | |
| 5 | TAGGED_WITH | TOPIC | COURSE | N:M | partial | partial | no | IsPrimary | Table TAGGED_WITH(TopicID, CourseID, IsPrimary) | |
| 6 | TEACHES | INSTRUCTOR | COURSE | N:M | partial | total | no | AssignedAt, IsOwner, IsVisible | Table TEACHES(InstructorID, CourseID, AssignedAt, IsOwner, IsVisible) | |
| 7 | HAS_MODULE | COURSE | MODULE | 1:N | partial | total | yes | | CourseID becomes part of the MODULE key (CourseID, ModuleNo) | Khóa Draft có thể chưa có module |
| 8 | HAS_LESSON | MODULE | LESSON | 1:N | partial | total | no | | FK (CourseID, ModuleNo) in LESSON references MODULE, NOT NULL | |
| 9 | HAS_QUIZ | MODULE | QUIZ | 1:N | partial | total | no | | FK (CourseID, ModuleNo) in QUIZ references MODULE, NOT NULL | |
| 10 | HAS_QUESTION | QUIZ | QUIZ_QUESTION | 1:N | partial | total | yes | | QuizID becomes part of the QUIZ_QUESTION key (QuizID, QuestionNo) | Quiz mới tạo có thể chưa có câu hỏi |
| 11 | HAS_OPTION | QUIZ_QUESTION | ANSWER_OPTION | 1:N | partial | total | yes | | (QuizID, QuestionNo) becomes part of the ANSWER_OPTION key (QuizID, QuestionNo, OptionNo) | |
| 12 | RELATES_TO | LESSON | QUIZ_QUESTION | 1:N | partial | partial | no | | FK RelatedLessonID in QUIZ_QUESTION references LESSON, NULL allowed | Bài giảng liên quan hiện sau khi nộp bài [14] |
| 13 | UNDERGOES | COURSE | PUBLICATION_REVIEW | 1:N | partial | total | no | | FK CourseID in PUBLICATION_REVIEW, NOT NULL | |
| 14 | EVALUATES | ADMINISTRATOR | PUBLICATION_REVIEW | 1:N | partial | partial | no | | FK ReviewerID in PUBLICATION_REVIEW references ADMINISTRATOR, NULL while not yet reviewed | |
| 15 | ENROLLS | LEARNER | ENROLLMENT | 1:N | partial | total | no | | FK LearnerID in ENROLLMENT references LEARNER, NOT NULL | |
| 16 | GRANTS | COURSE | ENROLLMENT | 1:N | partial | total | no | | FK CourseID in ENROLLMENT, NOT NULL | |
| 17 | LESSON_PROGRESS | ENROLLMENT | LESSON | N:M | partial | partial | no | CompletionStatus, LastPositionSeconds, CompletedAt | Table LESSON_PROGRESS(EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt) | |
| 18 | TAKES | ENROLLMENT | QUIZ_ATTEMPT | 1:N | partial | total | no | | FK EnrollmentID in QUIZ_ATTEMPT, NOT NULL | |
| 19 | ATTEMPT_OF | QUIZ | QUIZ_ATTEMPT | 1:N | partial | total | no | | FK QuizID in QUIZ_ATTEMPT, NOT NULL | |
| 20 | SELECTS | QUIZ_ATTEMPT | ANSWER_OPTION | N:M | partial | partial | no | | Table SELECTS(AttemptID, QuizID, QuestionNo, OptionNo) | QuizID trong SELECTS phải trùng QuizID của lần làm |
| 21 | ASKS | ENROLLMENT | COURSE_QUESTION | 1:N | partial | total | no | | FK EnrollmentID in COURSE_QUESTION, NOT NULL | Lần ghi danh xác định người hỏi và khóa |
| 22 | CONCERNS | LESSON | COURSE_QUESTION | 1:N | partial | partial | no | | FK LessonID in COURSE_QUESTION, NULL allowed | |
| 23 | HAS_REPLY | COURSE_QUESTION | QUESTION_REPLY | 1:N | partial | total | yes | | QuestionID becomes part of the QUESTION_REPLY key (QuestionID, ReplyNo) | |
| 24 | WRITES | USER_ACCOUNT | QUESTION_REPLY | 1:N | partial | total | no | | FK AuthorID in QUESTION_REPLY references USER_ACCOUNT, NOT NULL | Người trả lời có thể là học viên hoặc giảng viên |
| 25 | RATES | ENROLLMENT | COURSE_REVIEW | 1:1 | partial | total | no | | FK EnrollmentID in COURSE_REVIEW, UNIQUE, NOT NULL | Mỗi lần ghi danh có tối đa một đánh giá |

Chuyên biệt hóa duy nhất của U0:

| Superclass | Subclasses | Disjointness | Completeness | Defined by | Mapping |
| --- | --- | --- | --- | --- | --- |
| USER_ACCOUNT | LEARNER, INSTRUCTOR, ADMINISTRATOR | overlapping (o) | total | User defined: an account gains a role when it registers, when its instructor application is approved, or when staff create it | Option 8A: tables USER_ACCOUNT, LEARNER, INSTRUCTOR, ADMINISTRATOR, each subclass keyed by UserID that also references USER_ACCOUNT |

## 6. Thuộc tính dẫn xuất

Quy tắc mapping chung (Q3, chốt ở G0): không thuộc tính dẫn xuất nào được lưu thành cột; BTL2 tính chúng bằng view. Ngoại lệ từ v1.4: BTL2 lưu Score và Passed của QUIZ_ATTEMPT thành cột do trigger tính, vì mục 2.2.2 của đề BTL2 đòi trigger tính một thuộc tính dẫn xuất (quyết định D3 của `btl2/docs/dac-ta-btl2.md`). Trên EERD hai thuộc tính này vẫn là dẫn xuất, và lược đồ BTL1 (`btl1/mapping/schema-check.sql`) vẫn không có hai cột này.

| Attribute | Formula | Mapping |
| --- | --- | --- |
| USER_ACCOUNT.Age | Whole years between DateOfBirth and the current date | View |
| COURSE.AverageRating | Mean of Rating over the Visible COURSE_REVIEWs of the course's enrollments, rounded to one decimal; empty when the course has no visible review | View |
| ENROLLMENT.ProgressPercentage | 100 × (LESSON_PROGRESS rows of the enrollment with CompletionStatus = Completed) ÷ (LESSONs in the modules of the enrolled course) | View |
| QUIZ_ATTEMPT.Score | Sum of Points of the quiz questions for which the options selected in the attempt are exactly the options with IsCorrect = true | Stored column, computed by triggers (BTL2, 2.2.2) |
| QUIZ_ATTEMPT.Passed | For a Practice Test: 100 × Score ÷ (sum of Points of the quiz) ≥ PassingScore; empty for an ordinary quiz | Stored column, computed by triggers (BTL2, 2.2.2) |

## 7. Thành phần bắt buộc của EERD

| Thành phần đề yêu cầu | Phần tử U0 |
| --- | --- |
| Thực thể (mạnh) | USER_ACCOUNT, INSTRUCTOR_APPLICATION, CATEGORY, TOPIC, COURSE, LESSON, PUBLICATION_REVIEW, QUIZ, QUIZ_ATTEMPT, ENROLLMENT, COURSE_QUESTION, COURSE_REVIEW |
| Thực thể yếu | MODULE, QUIZ_QUESTION, ANSWER_OPTION, QUESTION_REPLY |
| Lớp cha và lớp con | USER_ACCOUNT; LEARNER, INSTRUCTOR, ADMINISTRATOR (giao nhau, toàn phần) |
| Thuộc tính đơn trị | Mọi thuộc tính có Kind là simple, ví dụ COURSE.Title |
| Thuộc tính đa trị | COURSE.LearningOutcome, COURSE.Requirement |
| Thuộc tính dẫn xuất | USER_ACCOUNT.Age, COURSE.AverageRating, ENROLLMENT.ProgressPercentage, QUIZ_ATTEMPT.Score, QUIZ_ATTEMPT.Passed |
| Thuộc tính phức hợp | USER_ACCOUNT.FullName (FirstName, LastName) |
| Quan hệ 1:1 | RATES |
| Quan hệ 1:N | 20 quan hệ, ví dụ CLASSIFIES, HAS_LESSON |
| Quan hệ N:M | TAGGED_WITH, TEACHES, LESSON_PROGRESS, SELECTS |
| Quan hệ định danh | HAS_MODULE, HAS_QUESTION, HAS_OPTION, HAS_REPLY |
| Quan hệ đệ quy | HAS_SUBCATEGORY (ParentCategory, Subcategory) |
| Union type, quan hệ bậc ba, thuộc tính phức tạp (tùy chọn) | Không có |

## 8. Ứng viên ràng buộc phát sinh khi lập từ điển

Ba ứng viên mới này bổ sung vào danh sách 28 ứng viên trong `thiet-ke-U0.md` để T4 cân nhắc.

| Mã tạm | Ràng buộc | Nguồn |
| --- | --- | --- |
| C29 | Danh mục của một khóa phải là danh mục con, tức là có ParentCategory | [7] |
| C30 | CompletedAt của ENROLLMENT có giá trị khi và chỉ khi Status là Completed | Thiết kế |
| C31 | Mỗi khóa có tối đa 2 quiz có QuizType là Practice Test | [15] |

## 9. Ràng buộc ngữ nghĩa của mục 1.3

Từ v1.4, bảng dưới đồng bộ với bản 1.3 đã nộp là `btl1/report/1-3-semantic-constraints-group.md` (25 ràng buộc của nhóm phụ trách, đánh số 1 đến 25). Mã viết R01 đến R25 theo mục 5.4 của đặc tả BTL2, để khỏi lẫn với mã ứng viên. Cột Candidate ghi ứng viên tương ứng trong `thiet-ke-U0.md`; R18 do nhóm 1.3 thêm nên ghi Nhóm. Cột Elements liệt kê mọi thực thể, quan hệ và thuộc tính mà đoạn văn gọi tên, không tính tiêu đề in đậm; R04 không gọi tên thực thể nào nên chỉ có TAGGED_WITH.IsPrimary. Cột Enforcement là cách cài ở BTL2, lấy từ mục 6 của `btl2/docs/dac-ta-btl2.md`; tên ràng buộc khai báo khớp `btl2/sql/01-tables.sql`. Bảng C01 đến C15 cũ nằm ở `docs/archive/data-dictionary-2026-11-07-truoc-btl2.md`.

| Code | Candidate | Rule | Elements | Enforcement |
| --- | --- | --- | --- | --- |
| R01 | C03 | Admin không quyết định đơn của chính mình | ADMINISTRATOR, DECIDES, INSTRUCTOR_APPLICATION, SUBMITS, USER_ACCOUNT | CHECK CK_INSTRUCTOR_APPLICATION_R01_NotSelfDecided: `DeciderID IS NULL OR DeciderID <> ApplicantID` |
| R02 | C04 | Tối đa một đơn Pending mỗi tài khoản | INSTRUCTOR_APPLICATION, USER_ACCOUNT, INSTRUCTOR_APPLICATION.Status | Mục lọc duy nhất UX_INSTRUCTOR_APPLICATION_R02_OnePending trên (ApplicantID) với `WHERE Status = 'Pending'` |
| R03 | C06 | Mỗi khóa đúng một chủ | COURSE, INSTRUCTOR, TEACHES, TEACHES.IsOwner | Mục lọc duy nhất UX_TEACHES_R03_OneOwner trên (CourseID) với `WHERE IsOwner = 1` cho vế nhiều nhất một. Trigger trg_TEACHES_R03_OwnerRequired (UPDATE, DELETE trên TEACHES khi COURSE còn tồn tại) và trg_COURSE_R03_OwnerBeforeSubmit (COURSE được thêm với Status khác Draft, hoặc rời Draft, khi chưa có chủ) cho vế ít nhất một; usp_Course_Insert thêm COURSE và dòng TEACHES chủ trong một giao dịch |
| R04 | C20 | Có topic thì đúng một topic chính | TAGGED_WITH.IsPrimary | Mục lọc duy nhất UX_TAGGED_WITH_R04_OnePrimary trên (CourseID) với `WHERE IsPrimary = 1` cho vế nhiều nhất một; trigger trg_TAGGED_WITH_R04_PrimaryRequired (INSERT, UPDATE, DELETE trên TAGGED_WITH) cho vế ít nhất một khi khóa còn topic |
| R05 | C21 | Không đổi topic sau khi khóa đã Live | COURSE, TOPIC | Trigger trg_TAGGED_WITH_R05_LockedAfterLive chặn INSERT, UPDATE, DELETE trên TAGGED_WITH của khóa có PublishedAt khác NULL (đã từng Live). CHECK CK_COURSE_LivePublishedAt buộc PublishedAt có giá trị khi và chỉ khi Status là Live hoặc Unpublished, để dấu "đã từng Live" không thể thiếu (v1.8). Trigger trg_COURSE_R05_KeepPublishedAt chặn UPDATE làm PublishedAt đã có giá trị thành NULL hoặc đổi sang ngày khác, để dấu đó cũng không thể bị xóa (v1.10) |
| R06 | C07, C08, C09 | Điều kiện gửi duyệt, đúng suốt lúc khóa In Review hoặc Live | COURSE, LESSON, MODULE, COURSE.LearningOutcome, LESSON.ContentType, LESSON.DurationMinutes | Mục 2.2.1 của BTL2 (mục 8.2 của đặc tả): view vw_CoursePublicationCheck và bốn trigger trg_COURSE_R06_PublicationRequirements, trg_PUBLICATION_REVIEW_R06_PublicationRequirements, trg_LESSON_R06_PublicationRequirements, trg_COURSE_LEARNING_OUTCOME_R06_PublicationRequirements |
| R07 | C23 | Admin không duyệt khóa mình dạy | ADMINISTRATOR, COURSE, INSTRUCTOR, PUBLICATION_REVIEW, TEACHES | Trigger trg_PUBLICATION_REVIEW_R07_ReviewerNotTeaching (INSERT, UPDATE ReviewerID hoặc CourseID) và trg_TEACHES_R07_NotReviewer (INSERT, UPDATE trên TEACHES khi giảng viên đó đã duyệt một lần gửi của khóa) |
| R08 | C11, C12 | Tối đa 5 lựa chọn; Multiple Choice đúng một đáp án đúng; Multiple Selection ít nhất hai | ANSWER_OPTION, QUIZ_QUESTION, ANSWER_OPTION.IsCorrect, QUIZ_QUESTION.QuestionType | Khóa chính PK_ANSWER_OPTION (QuizID, QuestionNo, OptionNo) và CHECK CK_ANSWER_OPTION_R08_MaxFive `OptionNo BETWEEN 1 AND 5` cho vế tối đa 5. Trigger trg_ANSWER_OPTION_R08_OptionRules (INSERT, UPDATE IsCorrect hoặc cột khóa chuyển lựa chọn sang câu hỏi khác, DELETE) và trg_QUIZ_QUESTION_R08_TypeChange (UPDATE QuestionType) cho số đáp án đúng, chỉ kiểm câu hỏi đã có lựa chọn nên tham gia của QUIZ_QUESTION trong HAS_OPTION vẫn bán phần |
| R09 | C13 | Câu Multiple Choice chỉ chọn một lựa chọn trong một lần làm | ANSWER_OPTION, QUIZ_ATTEMPT, QUIZ_QUESTION, SELECTS, QUIZ_QUESTION.QuestionType | Trigger trg_SELECTS_R09_SingleChoice (INSERT, UPDATE trên SELECTS) và trg_QUIZ_QUESTION_R09_TypeChange (đổi QuestionType sang Multiple Choice khi đã có lần làm chọn nhiều) |
| R10 | C17 | Một học viên một lần ghi danh mỗi khóa | COURSE, ENROLLMENT, LEARNER, ENROLLMENT.Status | UNIQUE UQ_ENROLLMENT_R10_LearnerCourse (LearnerID, CourseID) |
| R11 | C18 | Chỉ đánh giá khi đã bắt đầu học | COURSE_REVIEW, ENROLLMENT, LESSON_PROGRESS | Trigger trg_COURSE_REVIEW_R11_Started (INSERT, UPDATE EnrollmentID) và trg_LESSON_PROGRESS_R11_KeepStarted (chặn xóa, hoặc UPDATE chuyển sang lần ghi danh khác, dòng tiến độ cuối cùng của lần ghi danh đã có đánh giá) |
| R12 | C19 | Rating thuộc chín mức | COURSE_REVIEW, COURSE_REVIEW.Rating | CHECK CK_COURSE_REVIEW_R12_Rating: `Rating IN (1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0)` |
| R13 | C27 | Lúc viết, người trả lời là học viên của khóa hoặc giảng viên hiển thị | ENROLLMENT, INSTRUCTOR, LEARNER, QUESTION_REPLY, TEACHES, USER_ACCOUNT, TEACHES.IsVisible | Trigger trg_QUESTION_REPLY_R13_AuthorEligible (INSERT, UPDATE AuthorID hoặc QuestionID; chuyển câu trả lời sang câu hỏi khác tính như viết lại ở câu hỏi đó). Chỉ kiểm lúc viết: ẩn giảng viên hay gỡ khỏi TEACHES về sau không làm câu trả lời cũ thành sai. Câu hỏi không đổi khóa học: trg_COURSE_QUESTION_KeepCourse chặn UPDATE EnrollmentID sang lần ghi danh của khóa khác (lỗi 50099, v1.10), nên câu trả lời không bị kéo sang khóa mà người viết không thuộc về |
| R14 | C28 | Mỗi câu hỏi tối đa một top answer; chỉ giảng viên của khóa được chọn | COURSE_QUESTION, INSTRUCTOR, QUESTION_REPLY, TEACHES, QUESTION_REPLY.IsTopAnswer | Mục lọc duy nhất UX_QUESTION_REPLY_R14_OneTop trên (QuestionID) với `WHERE IsTopAnswer = 1` cho vế đầu. Trigger trg_QUESTION_REPLY_R14_MarkedByInstructor cho vế sau: người thao tác lấy từ `SESSION_CONTEXT(N'UserID')` phải là InstructorID của một dòng TEACHES cùng khóa (quyết định D5 của đặc tả BTL2), khi đặt IsTopAnswer = 1 và khi UPDATE QuestionID chuyển một top answer sang câu hỏi khác. trg_COURSE_QUESTION_KeepCourse giữ câu hỏi ở khóa của nó, nên top answer không bị kéo sang khóa khác cùng câu hỏi (v1.10) |
| R15 | C25 | DisplayOrder không trùng giữa LESSON và QUIZ trong một module | LESSON, MODULE, QUIZ, LESSON.DisplayOrder, QUIZ.DisplayOrder | UNIQUE UQ_LESSON_R15_Order và UQ_QUIZ_R15_Order trên (CourseID, ModuleNo, DisplayOrder) trong từng bảng; trigger trg_LESSON_R15_OrderVsQuiz và trg_QUIZ_R15_OrderVsLesson giữa hai bảng |
| R16 | C02 | Giảng viên phải có đơn Approved | INSTRUCTOR, INSTRUCTOR_APPLICATION, USER_ACCOUNT, INSTRUCTOR_APPLICATION.Status | Trigger trg_INSTRUCTOR_R16_Approved (INSERT, UPDATE UserID trên INSTRUCTOR) và trg_INSTRUCTOR_APPLICATION_R16_KeepApproved (UPDATE Status, ApplicantID và DELETE làm giảng viên mất đơn Approved cuối cùng) |
| R17 | C05 | Trạng thái đơn khớp DecisionAt và người quyết định | ADMINISTRATOR, DECIDES, INSTRUCTOR_APPLICATION, INSTRUCTOR_APPLICATION.DecisionAt, INSTRUCTOR_APPLICATION.Status, INSTRUCTOR_APPLICATION.SubmittedAt | CHECK CK_INSTRUCTOR_APPLICATION_R17_Decision: `(Status = 'Pending' AND DecisionAt IS NULL AND DeciderID IS NULL) OR (Status IN ('Approved', 'Rejected') AND DecisionAt IS NOT NULL AND DeciderID IS NOT NULL AND DecisionAt > SubmittedAt)` |
| R18 | Nhóm | Lần duyệt chưa xử lý thì chưa có người duyệt | ADMINISTRATOR, EVALUATES, PUBLICATION_REVIEW, PUBLICATION_REVIEW.Decision, PUBLICATION_REVIEW.ReviewedAt, PUBLICATION_REVIEW.SubmittedAt | CHECK CK_PUBLICATION_REVIEW_R18_Processed: `(Decision IS NULL AND ReviewerID IS NULL AND ReviewedAt IS NULL) OR (Decision IS NOT NULL AND ReviewerID IS NOT NULL AND ReviewedAt IS NOT NULL AND ReviewedAt > SubmittedAt)` |
| R19 | C10 | Trường của practice test | QUIZ, QUIZ.PassingScore, QUIZ.QuizType, QUIZ.TimeLimitMinutes | CHECK CK_QUIZ_R19_PracticeTestFields: `(QuizType = 'Quiz' AND PassingScore IS NULL AND TimeLimitMinutes IS NULL) OR (QuizType = 'Practice Test' AND PassingScore IS NOT NULL AND TimeLimitMinutes IS NOT NULL AND PassingScore BETWEEN 0 AND 100 AND TimeLimitMinutes > 0)` |
| R20 | C24 | Khóa Live khi lần duyệt gần nhất là Approved | COURSE, PUBLICATION_REVIEW, COURSE.Status, PUBLICATION_REVIEW.Decision | Trigger trg_COURSE_R20_LiveNeedsApproval (INSERT hoặc UPDATE làm Status thành Live) và trg_PUBLICATION_REVIEW_R20_KeepApproval (INSERT, UPDATE, DELETE trên PUBLICATION_REVIEW của khóa đang Live). Lần gần nhất là SubmittedAt lớn nhất, hòa thì PublicationReviewID lớn nhất |
| R21 | C16 | Bài trong LESSON_PROGRESS thuộc khóa của lần ghi danh | COURSE, ENROLLMENT, LESSON, LESSON_PROGRESS, MODULE | Trigger trg_LESSON_PROGRESS_R21_SameCourse (INSERT, UPDATE). Phía LESSON và ENROLLMENT do trg_LESSON_KeepCourse và trg_ENROLLMENT_KeepCourse giữ (lỗi 50099) |
| R22 | C15 | Quiz của lần làm thuộc khóa đã ghi danh | ATTEMPT_OF, COURSE, ENROLLMENT, MODULE, QUIZ, QUIZ_ATTEMPT, TAKES | Trigger trg_QUIZ_ATTEMPT_R22_SameCourse (INSERT, UPDATE). Phía QUIZ và ENROLLMENT do trg_QUIZ_KeepCourse và trg_ENROLLMENT_KeepCourse giữ (lỗi 50099) |
| R23 | C14 | Lựa chọn được chọn thuộc quiz của lần làm | ANSWER_OPTION, QUIZ, QUIZ_ATTEMPT, QUIZ_QUESTION, SELECTS | Khóa ngoại ghép: UNIQUE UQ_QUIZ_ATTEMPT_R23_AttemptQuiz (AttemptID, QuizID) trên QUIZ_ATTEMPT và FK_SELECTS_QUIZ_ATTEMPT_R23 (AttemptID, QuizID) từ SELECTS; khóa ngoại tới ANSWER_OPTION dùng chung cột QuizID |
| R24 | C22 | Bài liên quan của câu hỏi quiz cùng khóa với quiz | COURSE, LESSON, QUIZ, QUIZ_QUESTION, RELATES_TO | Trigger trg_QUIZ_QUESTION_R24_RelatedLesson (INSERT, UPDATE RelatedLessonID, QuizID). Phía LESSON và QUIZ do trg_LESSON_KeepCourse và trg_QUIZ_KeepCourse giữ (lỗi 50099) |
| R25 | C26 | Bài mà câu hỏi Q&A nhắc tới cùng khóa với lần ghi danh | ASKS, CONCERNS, COURSE, COURSE_QUESTION, ENROLLMENT, LESSON | Trigger trg_COURSE_QUESTION_R25_SameCourse (INSERT, UPDATE LessonID, EnrollmentID). Phía LESSON và ENROLLMENT do trg_LESSON_KeepCourse và trg_ENROLLMENT_KeepCourse giữ (lỗi 50099). Phía COURSE_QUESTION đổi sang lần ghi danh của khóa khác do trg_COURSE_QUESTION_KeepCourse giữ (lỗi 50099, v1.10) |

## Changelog

| Phiên bản | Ngày | Thay đổi |
| --- | --- | --- |
| v1.0 nháp | 4/10/2026 | Lập từ U0 đã duyệt. Bổ sung kiểu dữ liệu, tập giá trị, ràng buộc tham gia hai phía, cách mapping, công thức dẫn xuất. Chín điểm chờ duyệt ở đầu file |
| v1.0 | 5/10/2026 | Nhóm duyệt G0, chấp nhận cả chín điểm. Đóng băng; từ đây mọi thay đổi theo Quy tắc thay đổi trong kế hoạch |
| v1.1 | 9/10/2026 | Thêm mục 9: 15 ràng buộc ngữ nghĩa C01 đến C15 của mục 1.3 kèm cách cài ở BTL2 (T4). Không đổi tên, thuộc tính, quan hệ hay ràng buộc tham gia nào nên EERD và 1.2 không phải sửa. Sau rà soát độc lập cùng ngày: C09 chỉ áp cho câu hỏi đã có lựa chọn (giữ tham gia bán phần của HAS_OPTION), C14 viết thành điều kiện thường trực, C15 chỉ kiểm lúc viết, cột Enforcement của C06, C07, C09, C11, C14, C15 phủ thêm các thao tác sửa và xóa |
| v1.2 | 15/10/2026 | Theo phản hồi của nhóm 1.3 và quyết định của anh: bỏ luật đủ 18 tuổi vì có khóa cho trẻ dưới 18, sửa ghi chú của DateOfBirth. Mục 9 ghi chú rằng bản 1.3 chính là Google Doc 25 ràng buộc của nhóm và liệt kê các điểm đã khác (bỏ C01, ngưỡng 15 phút, tối đa 5 ANSWER_OPTION, Multiple Selection ít nhất một đáp án đúng); bảng C01 đến C15 chờ đồng bộ. Không đổi tên, thuộc tính, quan hệ hay ràng buộc tham gia nào nên EERD, 1.2.2 và lược đồ không phải sửa |
| v1.3 | 18/10/2026 | Theo quyết định của anh sau lần rà cuối: ghi chú mục 9 bỏ điểm khác về Multiple Selection (ràng buộc 8 của báo cáo nay cần ít nhất hai đáp án đúng như C09) và ghi thêm chiều ngược lại của ràng buộc 17, 18, 19. Không đổi tên, thuộc tính, quan hệ hay ràng buộc tham gia nào nên EERD, 1.2.2 và lược đồ không phải sửa |
| v1.4 | 7/11/2026 | Phục vụ BTL2 (task B04). Mục 6 và điểm 1 của bảng G0: QUIZ_ATTEMPT.Score và Passed lưu thành cột do trigger tính (quyết định D3 của đặc tả BTL2, mục 2.2.2 của đề); ba thuộc tính dẫn xuất còn lại vẫn tính bằng view. Hai dòng thuộc tính của QUIZ_ATTEMPT ghi chú việc này nhưng giữ Kind derived, vì EERD và lược đồ BTL1 không đổi. Mục 9: thay bảng C01 đến C15 bằng bảng R01 đến R25 khớp bản 1.3 đã nộp, cột Enforcement theo mục 6 của đặc tả. Không đổi tên, thuộc tính, quan hệ hay ràng buộc tham gia nào nên EERD, 1.2.2 và `schema-check.sql` không phải sửa |
| v1.5 | 27/11/2026 | Phục vụ BTL2 (task B06). Mục 9, cột Enforcement của R18 và R19: thêm `ReviewedAt IS NOT NULL` vào vế đã xử lý của R18, thêm `PassingScore IS NOT NULL AND TimeLimitMinutes IS NOT NULL` vào vế practice test của R19. Thiếu hai điều kiện này thì cột NULL làm biểu thức thành UNKNOWN và CHECK cho qua, nên một lần duyệt có quyết định mà không có ReviewedAt, hay một practice test không có TimeLimitMinutes, vẫn chèn được; test của B06 bắt được cả hai. Sửa cùng lúc `btl2/sql/01-tables.sql` và mục 6 của đặc tả BTL2. Cùng ngày, theo B14: cột Enforcement của R07 thêm UPDATE CourseID trên PUBLICATION_REVIEW, của R16 thêm UPDATE UserID trên INSTRUCTOR, vì hai câu đó cũng làm vi phạm và trigger đã kiểm chúng. Không đổi tên, thuộc tính, quan hệ hay ràng buộc tham gia nào nên EERD, 1.2.2 và `schema-check.sql` không phải sửa |
| v1.6 | 28/11/2026 | Phục vụ BTL2 (task B16). Mục 9, cột Enforcement của R08: trigger trg_ANSWER_OPTION_R08_OptionRules kiểm cả câu UPDATE cột khóa (QuizID, QuestionNo, OptionNo), vì chuyển một lựa chọn sang câu hỏi khác làm đổi số đáp án đúng của cả hai câu; trước ghi chỉ UPDATE IsCorrect. Anh duyệt ngày 28/11. Sửa cùng lúc mục 6 của đặc tả BTL2. Không đổi tên, thuộc tính, quan hệ hay ràng buộc tham gia nào nên EERD, 1.2.2 và `schema-check.sql` không phải sửa |
| v1.7 | 29/11/2026 | Chỉ đổi đường dẫn sau khi tổ chức lại thư mục repo (quyết định của anh ngày 29/11): file này dời từ `docs/design/` lên `design/`, ba chỗ nhắc `docs/report/` nay ghi `btl1/report/`. Không đổi thực thể, thuộc tính, quan hệ hay ràng buộc nào. |
| v1.8 | 1/12/2026 | Phục vụ BTL2 (task B29, anh duyệt ngày 1/12). Ràng buộc 5 dựa vào PublishedAt khác NULL để biết khóa đã từng Live, nhưng không gì buộc PublishedAt có giá trị khi khóa Live, nên một câu UPDATE tay đưa khóa sang Live mà quên PublishedAt sẽ để topic sửa được. Thêm ghi chú cho COURSE.PublishedAt và cho cột Enforcement của R05: CHECK CK_COURSE_LivePublishedAt, PublishedAt có giá trị khi và chỉ khi Status là Live hoặc Unpublished (cùng dạng ứng viên C30). Không đổi tên, thuộc tính, quan hệ hay ràng buộc tham gia nào nên EERD, 1.2 và lược đồ BTL1 không phải sửa |
| v1.9 | 2/12/2026 | Phục vụ BTL2, theo lượt rà soát dự án ngày 1/12 (`btl2/docs/ra-soat-du-an-2026-12-01.md`). Cột Enforcement của bốn ràng buộc phủ thêm các câu lệnh trước đây lọt qua trigger: R03, câu INSERT một COURSE với Status khác Draft (khóa chưa thể có chủ vì TEACHES tham chiếu COURSE, nên khóa chỉ được thêm ở Draft); R11, câu UPDATE chuyển dòng LESSON_PROGRESS cuối cùng sang lần ghi danh khác cùng khóa; R13, câu UPDATE QuestionID chuyển câu trả lời sang câu hỏi của khóa khác; R14, cùng câu đó khi câu trả lời là top answer. Không thêm trigger nào, chỉ mở rộng thao tác mà trigger sẵn có kiểm. Không đổi tên, thuộc tính, quan hệ hay ràng buộc tham gia nào nên EERD, 1.2 và lược đồ BTL1 không phải sửa |
| v1.10 | 2/12/2026 | Phục vụ BTL2, anh duyệt ngày 2/12 sau lượt rà soát dự án. Thêm hai trigger giữ cho hai chỗ v1.9 còn để mở. trg_COURSE_R05_KeepPublishedAt (lỗi 50005): PublishedAt đã có giá trị thì không được thành NULL hay đổi ngày, nên không thể đưa khóa đã Live về Draft rồi sửa topic (cột Enforcement của R05; đặc tả BTL2 mục 8.1.3 vốn đã ghi PublishedAt giữ ngày Live đầu tiên). trg_COURSE_QUESTION_KeepCourse (lỗi 50099, như ba trigger giữ khóa của LESSON, QUIZ, ENROLLMENT): câu hỏi chỉ được đổi sang lần ghi danh cùng khóa, nên các câu trả lời con không bị kéo sang khóa khác (cột Enforcement của R13, R14, R25). Không đổi tên, thuộc tính, quan hệ hay ràng buộc tham gia nào nên EERD, 1.2 và lược đồ BTL1 không phải sửa |
