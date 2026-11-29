# Từ điển dữ liệu U0 (Data Dictionary)

**Phiên bản v1.3, ngày 18/10/2026 (v1.0 frozen ngày 5/10/2026).** Lập ngày 4/10/2026 từ thiết kế U0 mà nhóm đã duyệt; nhóm duyệt ở cổng G0 ngày 5/10/2026 và chấp nhận cả chín điểm trong bảng dưới. Bản v1.1 chỉ thêm mục 9 (ràng buộc ngữ nghĩa của 1.3 và cách cài ở BTL2), không đổi tên, thuộc tính hay quan hệ nào. Bản v1.2 bỏ luật đủ 18 tuổi và ghi rằng mục 9 chờ đồng bộ với bản 1.3 của nhóm phụ trách. Bản v1.3 chỉ sửa ghi chú của mục 9 theo các ràng buộc 8, 17, 18, 19 đã sửa trong báo cáo.

Từ G0, file này là nguồn duy nhất cho tên gọi, thuộc tính, quan hệ và ràng buộc tham gia. EERD, mục 1.2.2, mục 1.3 và lược đồ quan hệ đều phải khớp với nó. Muốn đổi bất cứ thứ gì thì sửa ở đây trước, tăng số phiên bản và ghi vào Changelog ở cuối file, rồi mới sửa hình và văn bản.

File này ghi "cái gì". Lý do của từng quyết định thiết kế nằm ở `thiet-ke-U0.md` và `dictionary-1.2-huong-B.md`. Cột định nghĩa viết bằng tiếng Anh để chép thẳng vào báo cáo. Kiểm tra bằng lệnh `python3 tools/kiem_tra_nhat_quan.py tu-dien`, lệnh này đối chiếu file với `thiet-ke-U0.md`.

## Các điểm đã chốt ở G0

U0 chưa ghi những điểm dưới đây, nên từ điển tự chọn một phương án cho mỗi điểm. Nhóm duyệt cả chín phương án ngày 5/10/2026.

| # | Điểm cần chốt | Phương án đã chốt | Lý do ngắn |
| --- | --- | --- | --- |
| 1 | Thuộc tính dẫn xuất khi mapping (Q3) | Không lưu thành cột; BTL2 tính bằng view | Một quy tắc chung cho cả năm thuộc tính, tránh lỗi xử lý không thống nhất của bài mẫu |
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

Hình được nhắc ở trên ứng với các file trong `docs/report/figures/`:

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
| PublishedAt | simple | Date and time the course first became Live | TIMESTAMP | Yes | |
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
| Score | derived | Integer of at least 0 | Computed in a view | not stored | Công thức ở mục 6 |
| Passed | derived | True or false, only for a Practice Test | Computed in a view | not stored | Công thức ở mục 6 |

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

Quy tắc mapping chung (Q3, chốt ở G0): không thuộc tính dẫn xuất nào được lưu thành cột; BTL2 tính chúng bằng view.

| Attribute | Formula | Mapping |
| --- | --- | --- |
| USER_ACCOUNT.Age | Whole years between DateOfBirth and the current date | View |
| COURSE.AverageRating | Mean of Rating over the Visible COURSE_REVIEWs of the course's enrollments, rounded to one decimal; empty when the course has no visible review | View |
| ENROLLMENT.ProgressPercentage | 100 × (LESSON_PROGRESS rows of the enrollment with CompletionStatus = Completed) ÷ (LESSONs in the modules of the enrolled course) | View |
| QUIZ_ATTEMPT.Score | Sum of Points of the quiz questions for which the options selected in the attempt are exactly the options with IsCorrect = true | View |
| QUIZ_ATTEMPT.Passed | For a Practice Test: 100 × Score ÷ (sum of Points of the quiz) ≥ PassingScore; empty for an ordinary quiz | View |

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

Mã chính thức của 1.3, chọn ở T4 từ các ứng viên ở mục 8 và trong `thiet-ke-U0.md`; bảng lọc và lý do chọn nằm ở `rang-buoc-ngu-nghia.md`. Cột Elements liệt kê mọi thực thể, quan hệ và thuộc tính mà đoạn văn của ràng buộc đó gọi tên. Cột Enforcement ghi trước cách cài ở BTL2, không đưa vào báo cáo; tên cột khóa ngoại theo cột Mapping ở mục 5.

Từ 15/10/2026 bản 1.3 đưa vào báo cáo là Google Doc 25 ràng buộc của nhóm phụ trách (id 1p6RyKjHunAtEe5DlZrhbGOLdb-3h7uMjZiQFL9trO8M), đánh số 1 đến 25. Bảng dưới là bản cũ, chờ đồng bộ khi nhóm chốt danh sách. Những điểm đã biết là khác: C01 (đủ 18 tuổi) bị bỏ; ngưỡng video của C05 là 15 phút; mỗi câu hỏi có tối đa 5 ANSWER_OPTION. Ngày 18/10/2026 báo cáo sửa ràng buộc 8 của nhóm về đúng C09 (Multiple Selection cần ít nhất hai đáp án đúng, như Udemy), và viết đủ hai chiều cho ràng buộc 17, 18, 19: đơn đã quyết định phải có DecisionAt và người duyệt, lần duyệt đã có Decision phải có ReviewedAt sau SubmittedAt và người duyệt, Practice Test phải có PassingScore từ 0 đến 100 và TimeLimitMinutes (như C08).

| Code | Candidate | Rule | Elements | Enforcement |
| --- | --- | --- | --- | --- |
| C01 | C01 | Chủ tài khoản đủ 18 tuổi lúc tạo tài khoản | USER_ACCOUNT.DateOfBirth, USER_ACCOUNT.CreatedAt | CHECK trên USER_ACCOUNT: DateOfBirth không muộn hơn CreatedAt lùi 18 năm |
| C02 | C02 | Tài khoản chỉ thuộc INSTRUCTOR khi có đơn đã duyệt | USER_ACCOUNT, INSTRUCTOR, INSTRUCTOR_APPLICATION.Status, SUBMITS | Trigger trước khi thêm dòng INSTRUCTOR: phải có INSTRUCTOR_APPLICATION cùng ApplicantID với Status Approved. Thủ tục duyệt đơn đổi Status và thêm INSTRUCTOR trong một giao dịch |
| C03 | C03 | Admin không quyết định đơn của chính mình | ADMINISTRATOR, DECIDES, INSTRUCTOR_APPLICATION, SUBMITS | CHECK trên INSTRUCTOR_APPLICATION: DeciderID khác ApplicantID |
| C04 | C06 | Mỗi khóa đúng một chủ | COURSE, TEACHES.IsOwner | Thủ tục tạo khóa thêm COURSE và dòng TEACHES có IsOwner đúng trong một giao dịch; trigger trên TEACHES chặn dòng chủ thứ hai, chặn xóa hoặc bỏ cờ của dòng chủ |
| C05 | C07, C08, C09 | Điều kiện tối thiểu khi gửi duyệt | PUBLICATION_REVIEW, COURSE, UNDERGOES, MODULE, LESSON, LESSON.ContentType, LESSON.DurationMinutes, COURSE.LearningOutcome | Trigger trước khi thêm PUBLICATION_REVIEW: đếm LESSON của các MODULE cùng CourseID, cộng DurationMinutes của bài Video, đếm dòng COURSE_LEARNING_OUTCOME |
| C06 | C24 | Khóa chỉ Live khi lần duyệt gần nhất là Approved | COURSE.Status, PUBLICATION_REVIEW.SubmittedAt, PUBLICATION_REVIEW.Decision, UNDERGOES | Trigger trước khi sửa COURSE.Status thành Live: dòng PUBLICATION_REVIEW có SubmittedAt lớn nhất của khóa phải có Decision Approved. Trigger trên PUBLICATION_REVIEW chặn thêm dòng mới hoặc sửa Decision nếu việc đó làm lần duyệt gần nhất của một khóa đang Live không còn là Approved |
| C07 | C23 | Admin không duyệt xuất bản khóa mình dạy | ADMINISTRATOR, EVALUATES, PUBLICATION_REVIEW, INSTRUCTOR, TEACHES, COURSE | Trigger trước khi thêm hoặc sửa ReviewerID của PUBLICATION_REVIEW: không có dòng TEACHES nào với InstructorID bằng ReviewerID và cùng CourseID. Trigger trên TEACHES chặn thêm giảng viên là admin đã duyệt một lần gửi của khóa đó |
| C08 | C10 | Trường của practice test | QUIZ.QuizType, QUIZ.PassingScore, QUIZ.TimeLimitMinutes | CHECK trên QUIZ: Practice Test thì PassingScore và TimeLimitMinutes khác rỗng, Quiz thì cả hai rỗng |
| C09 | C11 | Câu hỏi đã có lựa chọn thì số đáp án đúng theo loại câu hỏi | QUIZ_QUESTION, QUIZ_QUESTION.QuestionType, ANSWER_OPTION, ANSWER_OPTION.IsCorrect | Thủ tục lưu cả bộ lựa chọn của một câu hỏi trong một giao dịch rồi kiểm số dòng IsCorrect đúng; câu hỏi chưa có lựa chọn nào thì không bị kiểm, nên tham gia của QUIZ_QUESTION trong HAS_OPTION vẫn bán phần. Trigger trên ANSWER_OPTION và trên QUIZ_QUESTION (khi đổi QuestionType) chặn sửa hoặc xóa làm sai điều kiện |
| C10 | C14 | Lựa chọn được chọn thuộc quiz của lần làm | ANSWER_OPTION, QUIZ_ATTEMPT, SELECTS, QUIZ_QUESTION, QUIZ, ATTEMPT_OF | Trigger trước khi thêm SELECTS: QuizID của dòng bằng QuizID của QUIZ_ATTEMPT. Cách khác: UNIQUE (AttemptID, QuizID) trên QUIZ_ATTEMPT và khóa ngoại ghép (AttemptID, QuizID) từ SELECTS |
| C11 | C15 | Quiz của lần làm thuộc khóa đã ghi danh | QUIZ, QUIZ_ATTEMPT, ATTEMPT_OF, MODULE, COURSE, ENROLLMENT, TAKES | Trigger trước khi thêm QUIZ_ATTEMPT hoặc sửa QuizID, EnrollmentID của nó: CourseID của QUIZ bằng CourseID của ENROLLMENT |
| C12 | N1 | Chỉ ghi danh vào khóa Live | ENROLLMENT, COURSE, COURSE.Status | Trigger trước khi thêm ENROLLMENT: Status của COURSE là Live |
| C13 | C17 | Một học viên một lần ghi danh mỗi khóa | LEARNER, ENROLLMENT, COURSE, ENROLLMENT.Status | UNIQUE (LearnerID, CourseID) trên ENROLLMENT |
| C14 | C18 | Chỉ đánh giá sau khi bắt đầu học | COURSE_REVIEW, ENROLLMENT, LESSON_PROGRESS | Trigger trước khi thêm COURSE_REVIEW: có ít nhất một dòng LESSON_PROGRESS cùng EnrollmentID. Trigger trên LESSON_PROGRESS chặn xóa dòng tiến độ cuối cùng của một lần ghi danh đã có đánh giá |
| C15 | C27 | Lúc viết, người trả lời là học viên của khóa hoặc giảng viên hiển thị | USER_ACCOUNT, WRITES, QUESTION_REPLY, LEARNER, ENROLLMENT, COURSE, COURSE_QUESTION, INSTRUCTOR, TEACHES, TEACHES.IsVisible | Trigger trước khi thêm QUESTION_REPLY: AuthorID là LearnerID của một ENROLLMENT cùng CourseID với câu hỏi, hoặc là InstructorID của một dòng TEACHES cùng CourseID có IsVisible đúng. Chỉ kiểm lúc thêm: ẩn giảng viên hay gỡ khỏi TEACHES về sau không làm câu trả lời cũ thành sai |

## Changelog

| Phiên bản | Ngày | Thay đổi |
| --- | --- | --- |
| v1.0 nháp | 4/10/2026 | Lập từ U0 đã duyệt. Bổ sung kiểu dữ liệu, tập giá trị, ràng buộc tham gia hai phía, cách mapping, công thức dẫn xuất. Chín điểm chờ duyệt ở đầu file |
| v1.0 | 5/10/2026 | Nhóm duyệt G0, chấp nhận cả chín điểm. Đóng băng; từ đây mọi thay đổi theo Quy tắc thay đổi trong kế hoạch |
| v1.1 | 9/10/2026 | Thêm mục 9: 15 ràng buộc ngữ nghĩa C01 đến C15 của mục 1.3 kèm cách cài ở BTL2 (T4). Không đổi tên, thuộc tính, quan hệ hay ràng buộc tham gia nào nên EERD và 1.2 không phải sửa. Sau rà soát độc lập cùng ngày: C09 chỉ áp cho câu hỏi đã có lựa chọn (giữ tham gia bán phần của HAS_OPTION), C14 viết thành điều kiện thường trực, C15 chỉ kiểm lúc viết, cột Enforcement của C06, C07, C09, C11, C14, C15 phủ thêm các thao tác sửa và xóa |
| v1.2 | 15/10/2026 | Theo phản hồi của nhóm 1.3 và quyết định của anh: bỏ luật đủ 18 tuổi vì có khóa cho trẻ dưới 18, sửa ghi chú của DateOfBirth. Mục 9 ghi chú rằng bản 1.3 chính là Google Doc 25 ràng buộc của nhóm và liệt kê các điểm đã khác (bỏ C01, ngưỡng 15 phút, tối đa 5 ANSWER_OPTION, Multiple Selection ít nhất một đáp án đúng); bảng C01 đến C15 chờ đồng bộ. Không đổi tên, thuộc tính, quan hệ hay ràng buộc tham gia nào nên EERD, 1.2.2 và lược đồ không phải sửa |
| v1.3 | 18/10/2026 | Theo quyết định của anh sau lần rà cuối: ghi chú mục 9 bỏ điểm khác về Multiple Selection (ràng buộc 8 của báo cáo nay cần ít nhất hai đáp án đúng như C09) và ghi thêm chiều ngược lại của ràng buộc 17, 18, 19. Không đổi tên, thuộc tính, quan hệ hay ràng buộc tham gia nào nên EERD, 1.2.2 và lược đồ không phải sửa |
