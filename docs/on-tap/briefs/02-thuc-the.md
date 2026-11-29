# Module 2: Mười chín thực thể

File ra: `docs/on-tap/modules/02-thuc-the.html`, `<section class="module" id="module-2" style="background: var(--color-bg-warm)">`, số module "02".

Tiêu đề: "Mười chín thực thể và lý do của chúng". Phụ đề: "Vì sao cái này mạnh, cái kia yếu, và vì sao ghi danh là một thực thể".

## Teaching arc

Ẩn dụ: tòa chung cư và số căn hộ. "Căn 05" chỉ có nghĩa khi biết tòa nào: tòa A có căn 05, tòa B cũng có căn 05. Địa chỉ đầy đủ là tòa cộng số căn. Thực thể yếu (weak entity) đúng như vậy: MODULE số 1 của khóa SQL khác MODULE số 1 của khóa Python, nên khóa đầy đủ là CourseID cộng ModuleNo. Ngược lại, một bài giảng Udemy có mã riêng trong đường dẫn, như một người có số căn cước: không cần biết họ ở tòa nào vẫn xác định được.

Câu mở: "Thầy sẽ chỉ vào một hình chữ nhật viền đôi và hỏi: sao cái này là thực thể yếu? Rồi chỉ sang hình bên cạnh: sao cái này lại không?"

Ý chính: thực thể yếu là thực thể KHÔNG có khóa của riêng mình, chứ không phải "thực thể phụ thuộc". Phụ thuộc tồn tại được vẽ bằng tham gia toàn phần (hai nét), không cần làm thực thể yếu.

## Màn 1: Bốn cụm, mười chín thực thể

Bốn card lớn (pattern cards), mỗi card một cụm, liệt kê tên thực thể dạng chip/badge:

| Cụm | Thực thể | Số |
| --- | --- | --- |
| Tài khoản và vai trò | USER_ACCOUNT (lớp cha), LEARNER, INSTRUCTOR, ADMINISTRATOR (lớp con), INSTRUCTOR_APPLICATION | 5 |
| Danh mục và khóa học | CATEGORY, TOPIC, COURSE, MODULE (yếu), LESSON, PUBLICATION_REVIEW | 6 |
| Quiz | QUIZ, QUIZ_QUESTION (yếu), ANSWER_OPTION (yếu), QUIZ_ATTEMPT | 4 |
| Học tập và tương tác | ENROLLMENT, COURSE_QUESTION, QUESTION_REPLY (yếu), COURSE_REVIEW | 4 |

Một dòng tổng: 12 thực thể mạnh, 3 lớp con, 4 thực thể yếu, cộng là 19. Đánh dấu màu khác cho thực thể yếu và lớp con.

Một bảng nhỏ "phân biệt dễ nhầm": CATEGORY là cây hai tầng, mỗi khóa thuộc đúng một category; TOPIC là nhãn chi tiết như Python hay SQL, một khóa gắn nhiều topic (TAGGED_WITH, N:M) và đúng một topic chính (IsPrimary). MODULE ứng với "section" của Udemy. PUBLICATION_REVIEW là MỘT lần gửi duyệt của khóa và kết quả của lần đó, nên một khóa có thể có nhiều dòng (gửi lại sau Needs Fixes).

## Màn 2: Bốn thực thể yếu (ẩn dụ tòa nhà)

Bảng hoặc bốn card:

| Thực thể yếu | Chủ (owner) | Quan hệ định danh | Partial key | Khóa đầy đủ sau mapping |
| --- | --- | --- | --- | --- |
| MODULE | COURSE | HAS_MODULE | ModuleNo | (CourseID, ModuleNo) |
| QUIZ_QUESTION | QUIZ | HAS_QUESTION | QuestionNo | (QuizID, QuestionNo) |
| ANSWER_OPTION | QUIZ_QUESTION | HAS_OPTION | OptionNo | (QuizID, QuestionNo, OptionNo) |
| QUESTION_REPLY | COURSE_QUESTION | HAS_REPLY | ReplyNo | (QuestionID, ReplyNo) |

Điểm đặc biệt: ANSWER_OPTION là thực thể yếu có chủ cũng là thực thể yếu, nên khóa của nó mang trọn khóa của QUIZ_QUESTION. Chi tiết nhỏ hay bị hỏi: MODULE có cả ModuleNo (cố định, dùng làm khóa) lẫn DisplayOrder (thứ tự hiển thị, đổi được khi kéo thả section). Không dùng DisplayOrder làm khóa vì đổi thứ tự thì không được làm đổi khóa.

Khối dịch mã (bắt buộc), nhãn "SQL" và "NÓI CHO DỄ HIỂU", chép nguyên văn `docs/mapping/schema-check.sql` dòng 153 đến 163:

```sql
-- Step 2: MODULE is a weak entity owned by COURSE through HAS_MODULE.

CREATE TABLE MODULE (
    CourseID        INT          NOT NULL,
    ModuleNo        SMALLINT     NOT NULL,
    Title           VARCHAR(120) NOT NULL,
    Description     TEXT,
    DisplayOrder    SMALLINT     NOT NULL,
    PRIMARY KEY (CourseID, ModuleNo),
    FOREIGN KEY (CourseID) REFERENCES COURSE (CourseID)
);
```

Ý giải thích: dòng chú thích nói đây là bước 2 của thuật toán ánh xạ; CourseID là khóa của chủ được mang sang; ModuleNo là partial key, chỉ duy nhất trong một khóa; Description được trống; khóa chính là CẶP (CourseID, ModuleNo), giống "tòa A, căn 05"; khóa ngoại về COURSE nói lên module không tồn tại nếu thiếu khóa học.

## Màn 3: Câu hỏi vặn số 1: "Sao LESSON là thực thể mạnh?"

Trình bày dạng hai cột so sánh (side by side): "Nếu LESSON là thực thể yếu của MODULE" và "LESSON là thực thể mạnh (cách U0 chọn)".

Cột trái: khóa của LESSON thành (CourseID, ModuleNo, LessonNo), ba cột. Mọi bảng trỏ tới LESSON phải mang ba cột đó: LESSON_PROGRESS, QUIZ_QUESTION (qua RELATES_TO), COURSE_QUESTION (qua CONCERNS). Dời một bài giảng sang module khác thì khóa của nó đổi, kéo theo mọi dòng tiến độ và câu hỏi.

Cột phải: LESSON có LessonID riêng, như mã bài giảng trong đường dẫn của Udemy. Sự phụ thuộc vào MODULE vẫn được giữ bằng tham gia toàn phần của LESSON trong HAS_LESSON (hai nét trên EERD) và khóa ngoại (CourseID, ModuleNo) NOT NULL khi mapping.

Câu trả lời mẫu (khối nổi bật): "Thực thể yếu là thực thể không có khóa riêng. LESSON thì có, vì Udemy cấp mã riêng cho từng bài giảng. Việc bài giảng không tồn tại ngoài module được nhóm vẽ bằng tham gia toàn phần trong HAS_LESSON. Nếu làm LESSON yếu thì nó là thực thể yếu của một thực thể yếu, khóa ba cột lan sang LESSON_PROGRESS, RELATES_TO và CONCERNS."

Callout "aha": thực thể yếu LUÔN tham gia toàn phần trong quan hệ định danh, nhưng tham gia toàn phần KHÔNG biến một thực thể thành yếu. Cùng lý lẽ áp cho QUIZ (có QuizID), QUIZ_ATTEMPT (có AttemptID; AttemptNo chỉ là thuộc tính đơn, không phải partial key) và PUBLICATION_REVIEW (có PublicationReviewID).

## Màn 4: Câu hỏi vặn số 2: "Sao ENROLLMENT là thực thể chứ không phải quan hệ N:M giữa LEARNER và COURSE?"

Ẩn dụ phụ chỉ dùng trong màn này: cuốn sổ liên lạc. Việc "An học khóa SQL" không chỉ là một đường nối; nó là một cuốn sổ mà tiến độ, bài quiz, câu hỏi và đánh giá đều ghi vào.

Hình: ENROLLMENT ở giữa, bốn mũi tên tỏa ra LESSON_PROGRESS, TAKES (QUIZ_ATTEMPT), ASKS (COURSE_QUESTION), RATES (COURSE_REVIEW), và hai mũi tên vào từ ENROLLS (LEARNER) và GRANTS (COURSE).

Lý do: trong mô hình ER của môn học, một quan hệ không tham gia vào quan hệ khác. Có bốn thứ cần bám vào "lần ghi danh", nên lần ghi danh phải là thực thể. Hệ quả cần nói luôn: vì ENROLLMENT có khóa thay thế EnrollmentID, cặp (học viên, khóa) không còn tự duy nhất, nên "một học viên chỉ ghi danh một khóa một lần" trở thành ràng buộc 10 của mục 1.3.

Hai lợi ích phụ hay được hỏi: COURSE_QUESTION đặt dưới một ENROLLMENT (ASKS) nên một khóa ngoại cho biết cả người hỏi lẫn khóa; COURSE_REVIEW gắn vào ENROLLMENT qua RATES (1:1) nên chỉ người đã ghi danh mới đánh giá được, và mỗi lần ghi danh tối đa một đánh giá.

## Màn 5: Một người, nhiều vai (chuyên biệt hóa)

Card USER_ACCOUNT ở trên, ba card lớp con ở dưới, mỗi card ghi thuộc tính riêng và quan hệ riêng:

| Lớp | Thuộc tính riêng | Quan hệ riêng |
| --- | --- | --- |
| USER_ACCOUNT (lớp cha) | UserID (khóa), Email (khóa thứ hai), PasswordHash, FullName {FirstName, LastName}, DateOfBirth, Age (dẫn xuất), Status, CreatedAt | SUBMITS (ai cũng nộp đơn giảng viên được), WRITES (người trả lời có thể là học viên hoặc giảng viên) |
| LEARNER | PreferredLanguage, LearningGoal | ENROLLS |
| INSTRUCTOR | Headline (tối đa 60 ký tự như Udemy), Biography | TEACHES |
| ADMINISTRATOR | EmployeeCode, JobTitle | DECIDES, EVALUATES |

Các điểm phải nói được: overlapping (o) vì một tài khoản vừa học vừa dạy được như Udemy; total vì mọi tài khoản giữ ít nhất một vai; user defined vì không có thuộc tính nào ở lớp cha quyết định vai (vai có khi đăng ký, khi đơn giảng viên được duyệt, hoặc khi nhân viên được tạo). Lớp con KHÔNG có khóa riêng, chúng thừa kế UserID (bài mẫu Shopee bị bắt lỗi vì cho lớp con khóa riêng Customer_ID, Seller_ID). WRITES gắn ở lớp cha vì cả học viên lẫn giảng viên đều trả lời; điều kiện ai được trả lời là ràng buộc 13 ở 1.3.

## Màn 6: Group chat (BẮT BUỘC), id `chat-m2`

Các nhân vật: LESSON (actor-1), MODULE (actor-2), ENROLLMENT (actor-3), COURSE_REVIEW (actor-4), USER_ACCOUNT (actor-5). Avatar là chữ viết tắt (LS, MD, EN, CR, UA). Khoảng 9 đến 11 tin, ví dụ:

LESSON: "MODULE ơi, sao cậu được viền đôi còn tớ thì không? Tớ cũng đâu sống được ngoài module."
MODULE: "Vì số của tớ chỉ có nghĩa trong một khóa. Module 1 của khóa SQL khác Module 1 của khóa Python. Không có CourseID thì không ai biết tớ là ai."
LESSON: "Còn tớ có LessonID riêng, như mã bài trong link Udemy."
MODULE: "Đúng. Việc cậu không sống ngoài module thì đã có hai nét ở HAS_LESSON lo rồi."
ENROLLMENT: "Tớ thì từng suýt làm một quan hệ N:M giữa LEARNER và COURSE."
COURSE_REVIEW: "Thế thì tớ biết bám vào đâu? Quan hệ không nối được với quan hệ."
ENROLLMENT: "Chính thế. Tiến độ, lần làm quiz, câu hỏi Q&A và cậu đều cần bám vào tớ, nên tớ phải là thực thể."
COURSE_REVIEW: "Và vì tớ bám vào cậu theo tỉ số 1:1, ai chưa ghi danh thì không viết được tớ, mỗi lần ghi danh chỉ một bài đánh giá."
USER_ACCOUNT: "Còn tớ chỉ có một khóa UserID. Ba đứa LEARNER, INSTRUCTOR, ADMINISTRATOR mượn lại khóa đó, không tự đặt khóa mới."
ENROLLMENT: "Cái giá phải trả: khóa của tớ là EnrollmentID, nên luật một học viên một lần mỗi khóa phải viết thành ràng buộc 10 ở 1.3."

Nút: "Tin tiếp", "Chạy hết", "Xem lại".

## Quiz cuối module (bắt buộc), id `quiz-m2`, 4 câu tình huống

Câu 1. Thầy đề nghị: "Cho LESSON thành thực thể yếu của MODULE cho đúng bản chất." Hệ quả lớn nhất là gì? Đúng: khóa LESSON thành ba cột (CourseID, ModuleNo, LessonNo) và lan sang LESSON_PROGRESS, RELATES_TO, CONCERNS. Sai: "Mất tham gia toàn phần" (ngược lại, thực thể yếu luôn toàn phần); "Số bảng được tính giảm" (vẫn một bảng, vẫn được tính); "Không còn ánh xạ được" (vẫn ánh xạ được, chỉ cồng kềnh).

Câu 2. Nếu bỏ thực thể ENROLLMENT và vẽ ENROLLS là N:M giữa LEARNER và COURSE, cái gì vỡ trước tiên? Đúng: LESSON_PROGRESS, QUIZ_ATTEMPT, COURSE_QUESTION và COURSE_REVIEW không còn chỗ bám, vì quan hệ không tham gia quan hệ khác. Sai: "Không còn biết ngày ghi danh" (N:M vẫn có thuộc tính được); "Vi phạm tối thiểu 15 bảng"; "Không vẽ được thuộc tính Status".

Câu 3. Thầy hỏi: "Lớp con INSTRUCTOR có khóa là gì?" Đúng: không có khóa riêng, thừa kế UserID của USER_ACCOUNT; khi mapping UserID vừa là khóa chính vừa là khóa ngoại. Sai: "InstructorID"; "Headline vì là duy nhất"; "Cặp (UserID, EmployeeCode)".

Câu 4. Một tài khoản admin muốn học một khóa. Thiết kế có cho không, và bằng cách nào? Đúng: có, vì chuyên biệt hóa là overlapping: thêm một dòng LEARNER cùng UserID, rồi ghi danh như mọi học viên. Sai: "Không, admin và learner là rời nhau"; "Có, ENROLLMENT trỏ thẳng USER_ACCOUNT"; "Phải tạo tài khoản thứ hai với email khác".

## Tooltip cần có

weak entity (thực thể yếu), strong entity, owner entity (thực thể chủ), identifying relationship (quan hệ định danh), partial key (khóa riêng phần), total participation, partial participation, existence dependency (phụ thuộc tồn tại), N:M, 1:1, surrogate key, superclass, subclass, overlapping, disjoint, user-defined specialization, inherit (thừa kế), composite attribute, derived attribute, secondary key, section (của Udemy).

## Đọc thêm

`docs/on-tap/briefs/00-chung.md` (đọc trước tiên). Trong `/Users/nguyendinhdangkhoa0809/.claude/skills/codebase-to-course/references/`: `content-philosophy.md`, `gotchas.md` (đọc hết); `interactive-elements.md` các mục Code ↔ English Translation Blocks, Multiple-Choice Quizzes, Group Chat Animation, Callout Boxes, Pattern/Feature Cards, Glossary Tooltips; `design-system.md` mục Module Structure.

## Nối module

Trước: module 1 đã nêu phạm vi, bốn loại người dùng và hành trình học viên. Sau: module 3 "Đọc EERD như thầy đọc" sẽ chỉ cách các quyết định này hiện lên bằng ký hiệu trên hình. Câu cuối dẫn sang: "Bạn đã biết cái gì là thực thể. Giờ xem chúng được vẽ ra sao, và mỗi nét đôi nói gì."
