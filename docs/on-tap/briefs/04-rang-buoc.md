# Module 4: Ràng buộc ngữ nghĩa

File ra: `docs/on-tap/modules/04-rang-buoc.html`, `<section class="module" id="module-4" style="background: var(--color-bg-warm)">`, số module "04".

Tiêu đề: "Ràng buộc ngữ nghĩa: điều hình không vẽ được". Phụ đề: "Cái nào được tính, 25 ràng buộc chia thành mấy loại, và chỗ nào dễ bị loại".

## Teaching arc

Ẩn dụ: luật cờ vua. Bàn cờ cho thấy quân nào đứng ở ô nào (giống EERD cho thấy thực thể, quan hệ, tỉ số). Nhưng luật "chỉ được nhập thành nếu vua và xe chưa đi nước nào" không vẽ lên bàn cờ được, vì nó nói về lịch sử, về điều kiện giữa nhiều quân. Ràng buộc ngữ nghĩa là các luật kiểu đó.

Câu mở: "Mục 1.3 chỉ 1 điểm, nhưng là chỗ bài mẫu Shopee mất điểm nặng nhất: 17 ràng buộc mà chỉ 8 cái đúng loại. Thầy sẽ chọn vài ràng buộc và hỏi: cái này EERD vẽ được chưa? Cài ở BTL2 bằng gì?"

Ý chính: một ràng buộc ở 1.3 chỉ được tính khi EERD không vẽ được nó, nó không dựa vào thuộc tính dẫn xuất, nó chỉ dùng thuộc tính có thật, và nó là điều kiện trên dữ liệu chứ không phải phân quyền hay hành động.

Lưu ý nguồn: bản 1.3 trong báo cáo là bản 25 ràng buộc do bạn phụ trách 1.3 viết, đánh số 1 đến 25, tiếng Anh, có tên in đậm. Khi trích dùng đúng số và tên tiếng Anh dưới đây.

## Màn 1: Bốn câu hỏi lọc

Bốn card đánh số (numbered step cards), mỗi card một câu hỏi, trả lời "có" là loại:

| # | Câu hỏi | Ví dụ bị loại |
| --- | --- | --- |
| 1 | EERD đã vẽ được chưa? (khóa, tỉ số, tham gia toàn phần, thực thể yếu, chuyên biệt hóa, và giới hạn số lượng vẽ được bằng ký hiệu (min, max) ở slide 2A trang 63, 64) | "Email phải duy nhất" (đã là khóa); "Mỗi khóa thuộc đúng một category" (tỉ số và hai nét) |
| 2 | Có dựa trên thuộc tính dẫn xuất không? | "AverageRating bằng trung bình các Rating" (đó là định nghĩa thuộc tính dẫn xuất); bài mẫu mất ràng buộc 15 vì lỗi này |
| 3 | Có dùng thuộc tính không có trong thiết kế không? | Bài mẫu nhắc số ShopeeCoins đã dùng mà ORDER không lưu |
| 4 | Có phải phân quyền thao tác hay một hành động không? | "Hệ thống trừ tồn kho khi đặt hàng" (hành động); "Chỉ admin được bấm nút X" (phân quyền) |

## Màn 2: Bản đồ 25 ràng buộc (hero visual)

Lưới card chia theo loại, mỗi card ghi số và tên tiếng Anh in đậm, một dòng tóm tắt tiếng Việt. Sáu nhóm:

| Loại | Ràng buộc |
| --- | --- |
| Tách bạch vai trò | 1 Application Review Independence (admin không quyết định đơn của chính mình); 7 Publication Review Independence (admin không duyệt khóa mình dạy, kể cả là co-instructor) |
| Đếm và duy nhất theo nhóm | 2 Pending Application Limit (tối đa một đơn Pending mỗi tài khoản); 3 Course Ownership (mỗi khóa đúng một IsOwner đúng); 4 Topic Assignment (nếu có topic thì đúng một IsPrimary đúng); 8 Question Option Validity (tối đa 5 lựa chọn, Multiple Choice đúng một đáp án đúng, Multiple Selection ít nhất hai); 9 Multiple Choice Selection Limit (mỗi lần làm chọn tối đa một lựa chọn cho câu Multiple Choice); 10 Enrollment Uniqueness (mỗi học viên tối đa một ENROLLMENT mỗi khóa); 14 Top Answer Selection (tối đa một câu trả lời hay nhất); 15 Content Ordering (DisplayOrder không trùng giữa LESSON và QUIZ trong một module) |
| Điều kiện trạng thái và tiền điều kiện | 6 Publication Requirements (lúc gửi duyệt: ít nhất 5 LESSON, 15 phút video, 4 LearningOutcome); 11 Course Review Eligibility (đánh giá khi đã có LESSON_PROGRESS); 13 Reply Author Eligibility (người trả lời là học viên đã ghi danh hoặc giảng viên IsVisible đúng); 16 Instructor Qualification (INSTRUCTOR phải có đơn Approved); 20 Publication Approval Consistency (Live chỉ khi lần duyệt gần nhất Approved) |
| Ràng buộc chuyển trạng thái | 5 Topic Preservation (khóa đã Live thì không đổi topic) |
| Nhất quán trong một bảng | 12 Rating Validity (Rating thuộc 1.0, 1.5 đến 5.0); 17 Application Decision Consistency (Pending thì DecisionAt và người duyệt trống; đã quyết định thì phải có, DecisionAt sau SubmittedAt); 18 Publication Review Assignment (chưa có Decision thì chưa gắn admin; đã có thì phải có ReviewedAt sau SubmittedAt và admin); 19 Practice Test Attribute Consistency (Practice Test phải có PassingScore 0 đến 100 và TimeLimitMinutes, Quiz thì cả hai trống) |
| Hai đường phải gặp nhau | 21 Lesson Progress Consistency; 22 Quiz Attempt Consistency; 23 Answer Selection Consistency; 24 Related Lesson Consistency; 25 Course Question Consistency |

Đếm lại: 2 + 8 + 5 + 1 + 4 + 5 = 25. Đề cần tối thiểu 10 (số sinh viên nhân 2). Thầy loại bớt vài cái vẫn còn dư xa.

## Màn 3: "Hai đường phải gặp nhau" (DATA FLOW ANIMATION, bắt buộc)

Minh họa ràng buộc 22 Quiz Attempt Consistency. Flow 5 actor, id `flow-m4a1` đến `flow-m4a5`:

| id | Nhãn |
| --- | --- |
| flow-m4a1 | QUIZ_ATTEMPT |
| flow-m4a2 | ENROLLMENT |
| flow-m4a3 | QUIZ |
| flow-m4a4 | MODULE |
| flow-m4a5 | COURSE |

Các bước:
1. highlight flow-m4a1: "Một lần làm quiz có hai khóa ngoại: EnrollmentID và QuizID"
2. packet m4a1 sang m4a2: "Đường thứ nhất: qua TAKES tới lần ghi danh"
3. packet m4a2 sang m4a5, highlight flow-m4a5: "Lần ghi danh trỏ tới khóa học qua GRANTS: khóa SQL"
4. packet m4a1 sang m4a3: "Đường thứ hai: qua ATTEMPT_OF tới quiz"
5. packet m4a3 sang m4a4: "Quiz nằm trong một module (HAS_QUIZ)"
6. packet m4a4 sang m4a5, highlight flow-m4a5: "Module thuộc một khóa học (HAS_MODULE): phải cũng là khóa SQL"
7. highlight flow-m4a5: "EERD vẽ được từng đường, nhưng không có ký hiệu nào nói hai đường phải về cùng một COURSE. Đó là ràng buộc 22"

Dưới flow, một câu: 21, 23, 24, 25 cùng dạng này. Riêng 23 có lý do sau mapping: bảng SELECTS chứa QuizID (từ khóa ba cột của ANSWER_OPTION), còn QUIZ_ATTEMPT cũng có QuizID, hai giá trị phải bằng nhau.

## Màn 4: Cài ở BTL2 bằng gì (CODE ↔ LỜI GIẢI THÍCH, bắt buộc)

Khối 1, nhãn "TỪ ĐIỂN". Chép nguyên văn ba dòng của `docs/design/data-dictionary.md` mục 9: dòng 432, 423, 429. Đây là bản ghi cách cài do nhóm chuẩn bị cho BTL2, theo mã cũ C01 đến C15:

```text
| C13 | C17 | Một học viên một lần ghi danh mỗi khóa | LEARNER, ENROLLMENT, COURSE, ENROLLMENT.Status | UNIQUE (LearnerID, CourseID) trên ENROLLMENT |
| C04 | C06 | Mỗi khóa đúng một chủ | COURSE, TEACHES.IsOwner | Thủ tục tạo khóa thêm COURSE và dòng TEACHES có IsOwner đúng trong một giao dịch; trigger trên TEACHES chặn dòng chủ thứ hai, chặn xóa hoặc bỏ cờ của dòng chủ |
| C10 | C14 | Lựa chọn được chọn thuộc quiz của lần làm | ANSWER_OPTION, QUIZ_ATTEMPT, SELECTS, QUIZ_QUESTION, QUIZ, ATTEMPT_OF | Trigger trước khi thêm SELECTS: QuizID của dòng bằng QuizID của QUIZ_ATTEMPT. Cách khác: UNIQUE (AttemptID, QuizID) trên QUIZ_ATTEMPT và khóa ngoại ghép (AttemptID, QuizID) từ SELECTS |
```

Ý giải thích: C13 cũ chính là ràng buộc 10 của báo cáo, cài bằng một UNIQUE trên cặp cột, rẻ nhất; C04 cũ là ràng buộc 3, không cài bằng CHECK được vì CHECK chỉ nhìn một dòng, mà "đúng một chủ" là điều kiện trên nhiều dòng, nên cần thủ tục trong một giao dịch cộng trigger; C10 cũ là ràng buộc 23, có hai cách: trigger, hoặc mẹo khóa ngoại ghép để chính khóa ngoại đảm bảo QuizID khớp.

Ngay dưới, bảng đối chiếu số báo cáo với mã cũ, để trả lời "cài thế nào" cho những cái hay bị hỏi:

| Ràng buộc trong báo cáo | Mã cũ ở từ điển | Cách cài ở BTL2 |
| --- | --- | --- |
| 1 Application Review Independence | C03 | CHECK trên INSTRUCTOR_APPLICATION: DeciderID khác ApplicantID |
| 3 Course Ownership | C04 | Thủ tục tạo khóa trong một giao dịch, trigger trên TEACHES |
| 6 Publication Requirements | C05 | Trigger trước khi thêm PUBLICATION_REVIEW: đếm LESSON, cộng DurationMinutes của bài Video, đếm COURSE_LEARNING_OUTCOME |
| 7 Publication Review Independence | C07 | Trigger khi thêm hoặc sửa ReviewerID: không có dòng TEACHES cùng CourseID với InstructorID bằng ReviewerID |
| 8 Question Option Validity | C09 | Thủ tục lưu cả bộ lựa chọn trong một giao dịch rồi đếm IsCorrect |
| 10 Enrollment Uniqueness | C13 | UNIQUE (LearnerID, CourseID) |
| 11 Course Review Eligibility | C14 | Trigger trước khi thêm COURSE_REVIEW: phải có LESSON_PROGRESS cùng EnrollmentID |
| 13 Reply Author Eligibility | C15 | Trigger trước khi thêm QUESTION_REPLY |
| 16 Instructor Qualification | C02 | Trigger trước khi thêm INSTRUCTOR: phải có đơn Approved; thủ tục duyệt đơn đổi Status và thêm INSTRUCTOR trong một giao dịch |
| 19 Practice Test Attribute Consistency | C08 | CHECK trên QUIZ |
| 20 Publication Approval Consistency | C06 | Trigger trước khi đổi COURSE.Status thành Live |
| 22 Quiz Attempt Consistency | C11 | Trigger: CourseID của QUIZ (qua MODULE) bằng CourseID của ENROLLMENT |
| 23 Answer Selection Consistency | C10 | Trigger, hoặc khóa ngoại ghép (AttemptID, QuizID) |

Callout "aha": quy tắc ngón tay cái. Điều kiện trên một dòng thì CHECK. Điều kiện "không trùng" thì UNIQUE. Điều kiện trên nhiều dòng hoặc nhiều bảng thì trigger hoặc thủ tục trong giao dịch.

## Màn 5: Chỗ dễ bị loại và cách trả lời thật

Đây là màn quan trọng nhất của module. Trình bày bằng các card "Thầy có thể nói / Bạn trả lời". Phải trung thực: nhóm đã tự lọc ứng viên bằng bốn câu hỏi ở màn 1, và bản 1.3 cuối cùng của nhóm phụ trách có vài câu chưa qua bộ lọc đó.

Card A, ràng buộc 12 Rating Validity. Thầy: "Cái này chỉ là miền giá trị, 1.2.2 đã ghi, lược đồ đã có CHECK, đâu phải ràng buộc ngữ nghĩa." Trả lời: "Dạ đúng, đây là ràng buộc miền giá trị, mỏng nhất trong 25 cái. EERD không thể hiện miền giá trị nên nhóm vẫn ghi, nhưng nếu thầy không tính thì còn 24 cái, vẫn trên mức 10." (Chi tiết: lược đồ SQL đã có `CHECK (Rating IN (1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0))` ở dòng 309 của schema-check.sql.)

Card B, ràng buộc 8, vế "no more than 5 ANSWER_OPTIONs". Thầy: "Giới hạn 5 vẽ được bằng (min, max) mà." Trả lời: "Dạ vế đó vẽ được bằng (1, 5) trên HAS_OPTION theo ký hiệu (min, max) của slide 2A. Hai vế còn lại thì không: Multiple Choice đúng một đáp án đúng, Multiple Selection ít nhất hai, vì chúng phụ thuộc giá trị QuestionType và IsCorrect."

Card C, ràng buộc 14, vế "Only an INSTRUCTOR ... may designate a reply as the top answer". Thầy: "Ai được bấm chọn là phân quyền, đâu phải điều kiện dữ liệu." Trả lời: "Dạ đúng, thiết kế không lưu ai đã chọn câu trả lời hay nhất, nên vế này là phân quyền ở tầng ứng dụng. Vế thứ nhất, mỗi câu hỏi tối đa một IsTopAnswer đúng, là điều kiện dữ liệu và cài được bằng trigger."

Card D, ràng buộc 11 viết "may be created only if". Thầy: "Đây là điều kiện của thao tác tạo." Trả lời: "Có thể đọc thành điều kiện thường trực: mọi COURSE_REVIEW phải thuộc một ENROLLMENT đã có ít nhất một LESSON_PROGRESS. Cài bằng trigger trước khi thêm đánh giá, cộng trigger chặn xóa dòng tiến độ cuối cùng của một lần ghi danh đã có đánh giá."

Card E, ràng buộc 5 và 6 nói về thời điểm. Ràng buộc 5 là ràng buộc chuyển trạng thái (dynamic constraint), vẫn hợp lệ vì là điều kiện trên dữ liệu qua thời gian. Ràng buộc 6 chỉ kiểm tại lúc gửi duyệt (lúc thêm PUBLICATION_REVIEW), không bắt khóa luôn luôn có 5 bài.

Card F, "Sao không có Email duy nhất hay mỗi khóa thuộc một category trong 1.3?" Trả lời: "Vì EERD đã vẽ: Email gạch chân là khóa, còn tỉ số 1:N với hai nét ở CLASSIFIES đã nói mỗi khóa đúng một category. Đưa vào 1.3 là lỗi bài mẫu đã mắc."

## Quiz cuối module (bắt buộc), id `quiz-m4`, 4 câu, dạng "cái này có được tính không"

Câu 1. Ứng viên: "Each COURSE_REVIEW must belong to exactly one ENROLLMENT." Có đưa vào 1.3 được không? Đúng: không, EERD đã vẽ (RATES 1:1, phía COURSE_REVIEW toàn phần). Sai: "Được, vì nói về hai thực thể"; "Được, vì dùng chữ must"; "Được, vì cài bằng UNIQUE".

Câu 2. Ứng viên: "ProgressPercentage must be 100 when Status is Completed." Đúng: loại, vì dựa trên thuộc tính dẫn xuất ProgressPercentage. Gợi ý trong giải thích: nếu muốn giữ ý này thì viết lại bằng thuộc tính lưu thật (số dòng LESSON_PROGRESS Completed bằng số LESSON của khóa). Sai: "Được tính vì liên quan hai thuộc tính"; "Loại vì EERD đã vẽ"; "Loại vì là phân quyền".

Câu 3. Thầy hỏi cài ràng buộc 3 Course Ownership bằng một CHECK trên bảng TEACHES được không. Đúng: không, CHECK chỉ nhìn từng dòng, còn "đúng một chủ mỗi khóa" là điều kiện trên nhiều dòng; cần thủ tục trong giao dịch và trigger. Sai: "Được, CHECK (IsOwner = TRUE)"; "Được, UNIQUE (CourseID)" (chặn luôn co-instructor); "Không cần cài, EERD đã vẽ".

Câu 4. Một lần làm quiz ghi EnrollmentID của khóa SQL nhưng QuizID của một quiz trong khóa Python. Khóa ngoại có chặn không? Đúng: không, cả hai khóa ngoại đều trỏ tới dòng có thật; phải có ràng buộc 22 và trigger. Sai: "Có, khóa ngoại QuizID chặn"; "Có, vì QUIZ_ATTEMPT là thực thể yếu"; "Có, vì CHECK trên Status".

## Tooltip cần có

semantic constraint (ràng buộc ngữ nghĩa), domain constraint (ràng buộc miền giá trị), (min, max) notation, derived attribute, CHECK constraint, UNIQUE constraint, trigger, stored procedure (thủ tục), transaction (giao dịch), dynamic constraint (ràng buộc chuyển trạng thái), Practice Test, Multiple Choice, Multiple Selection, top answer, BTL2, co-instructor.

## Đọc thêm

`docs/on-tap/briefs/00-chung.md` (đọc trước). Trong `/Users/nguyendinhdangkhoa0809/.claude/skills/codebase-to-course/references/`: `content-philosophy.md`, `gotchas.md`; `interactive-elements.md` các mục Code ↔ English Translation Blocks, Multiple-Choice Quizzes, Message Flow / Data Flow Animation, Callout Boxes, Pattern/Feature Cards, Numbered Step Cards, Glossary Tooltips; `design-system.md` mục Module Structure.

## Nối module

Trước: module 3 về ký hiệu EERD. Sau: module 5 "Ánh xạ sang lược đồ", nơi mỗi ký hiệu thành bảng, cột và khóa. Câu cuối: "Ràng buộc là phần BTL2 phải cài. Muốn cài được thì trước hết phải có lược đồ đúng."
