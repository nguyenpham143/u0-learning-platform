# Module 5: Ánh xạ sang lược đồ quan hệ

File ra: `docs/on-tap/modules/05-anh-xa.html`, `<section class="module" id="module-5" style="background: var(--color-bg)">`, số module "05".

Tiêu đề: "Ánh xạ sang lược đồ quan hệ". Phụ đề: "Chín bước của Elmasri, áp vào từng góc của U0".

## Teaching arc

Ẩn dụ: chuyển nhà theo quy tắc đóng thùng. Mỗi loại đồ có một quy tắc đóng gói: đồ lớn mỗi món một thùng (thực thể thành bảng), đồ nhỏ đi kèm dán nhãn của món chính (thực thể yếu mang khóa của chủ), dây nối giữa hai món thì buộc vào món ở phía "nhiều" (1:N thành khóa ngoại phía N). Ai cũng đóng theo cùng quy tắc thì mở thùng ra là biết đồ của phòng nào.

Câu mở: "Mapping là 2.5 điểm, nhiều thứ hai sau EERD. Thầy sẽ hỏi kiểu: bảng này sinh từ đâu, bước mấy, khóa chính sao lại gồm ba cột?"

Ý chính: mỗi bảng và mỗi khóa ngoại trong lược đồ đều truy ngược được về đúng một thành phần trên EERD và một bước của thuật toán ánh xạ (giáo trình Elmasri chương 9, slide 3A). Không có bảng nào "tự nghĩ ra".

## Màn 1: Hình lược đồ thật (hero visual)

Nhúng `../mapping/export/schema-u0.svg` trong khung cuộn (`overflow:auto`, `max-height: 70vh`, nền trắng), link "Mở hình cỡ lớn". Cách đọc hình (lấy từ Part 3 của báo cáo): khóa chính gạch chân; mỗi mũi tên đi từ khóa ngoại tới khóa chính nó tham chiếu; khóa ngoại nhiều cột có ngoặc dưới các cột và ngoặc trên các cột được tham chiếu, nối bằng một mũi tên. Hình không đánh dấu UNIQUE, nên báo cáo nêu bằng chữ: Email là UNIQUE vì là khóa của USER_ACCOUNT trên EERD, và EnrollmentID trong COURSE_REVIEW là UNIQUE để RATES giữ 1:1.

## Màn 2: Chín bước, mỗi bước một ví dụ U0 (numbered step cards)

Chín card đánh số:

| Bước | Quy tắc | Trong U0 |
| --- | --- | --- |
| 1 | Mỗi thực thể thường thành một bảng; thuộc tính phức hợp lưu bằng các thành phần; thuộc tính dẫn xuất không lưu | 12 bảng, ví dụ USER_ACCOUNT có FirstName, LastName thay cho FullName; không có cột Age |
| 2 | Thực thể yếu thành bảng, khóa chính gồm khóa của chủ cộng partial key | MODULE (CourseID, ModuleNo); QUIZ_QUESTION (QuizID, QuestionNo); ANSWER_OPTION (QuizID, QuestionNo, OptionNo); QUESTION_REPLY (QuestionID, ReplyNo) |
| 3 | Quan hệ 1:1: cách khóa ngoại, đặt ở phía tham gia toàn phần | RATES: COURSE_REVIEW.EnrollmentID là khóa ngoại UNIQUE, NOT NULL |
| 4 | Quan hệ 1:N: khóa ngoại ở phía N | 16 quan hệ 1:N không định danh thành 16 khóa ngoại, ví dụ CategoryID trong COURSE, (CourseID, ModuleNo) trong LESSON |
| 5 | Quan hệ N:M: một bảng mới, khóa chính gồm khóa của hai phía | TAGGED_WITH, TEACHES, LESSON_PROGRESS, SELECTS (SELECTS có 4 cột khóa vì khóa của ANSWER_OPTION có 3 cột) |
| 6 | Thuộc tính đa trị: một bảng, khóa chính gồm khóa chủ cộng giá trị | COURSE_LEARNING_OUTCOME (CourseID, LearningOutcome); COURSE_REQUIREMENT (CourseID, Requirement) |
| 7 | Quan hệ bậc n | Không có |
| 8 | Chuyên biệt hóa: chọn 8A, 8B, 8C hoặc 8D | 8A: bảng USER_ACCOUNT và một bảng cho mỗi lớp con, khóa UserID vừa là khóa chính vừa là khóa ngoại |
| 9 | Union type (category) | Không có |

Đếm kiểm: 20 quan hệ 1:N gồm 4 quan hệ định danh (đã xử lý ở bước 2) và 16 quan hệ thường (bước 4). Tổng bảng: 12 + 3 + 4 + 4 + 2 = 25.

## Màn 3: Khóa chảy dọc chuỗi quiz (DATA FLOW ANIMATION, bắt buộc)

Flow 5 actor, id `flow-m5a1` đến `flow-m5a5`:

| id | Nhãn |
| --- | --- |
| flow-m5a1 | QUIZ (QuizID) |
| flow-m5a2 | QUIZ_QUESTION |
| flow-m5a3 | ANSWER_OPTION |
| flow-m5a4 | QUIZ_ATTEMPT (AttemptID) |
| flow-m5a5 | SELECTS |

Các bước:
1. highlight flow-m5a1: "QUIZ là thực thể mạnh, khóa một cột QuizID"
2. packet m5a1 sang m5a2, highlight flow-m5a2: "Bước 2: QUIZ_QUESTION là thực thể yếu, khóa là (QuizID, QuestionNo)"
3. packet m5a2 sang m5a3, highlight flow-m5a3: "Bước 2 lần nữa: chủ của ANSWER_OPTION cũng yếu, nên khóa là (QuizID, QuestionNo, OptionNo)"
4. highlight flow-m5a4: "QUIZ_ATTEMPT là thực thể mạnh với AttemptID, và có khóa ngoại QuizID qua ATTEMPT_OF"
5. packet m5a3 sang m5a5: "Bước 5: SELECTS là N:M, mang đủ ba cột khóa của ANSWER_OPTION"
6. packet m5a4 sang m5a5, highlight flow-m5a5: "và AttemptID của QUIZ_ATTEMPT. Khóa chính SELECTS có 4 cột"
7. highlight flow-m5a5: "QuizID của SELECTS và QuizID của QUIZ_ATTEMPT phải bằng nhau. Khóa ngoại không tự đảm bảo, nên có ràng buộc 23"

Khối dịch mã ngay sau flow (bắt buộc), nhãn "SQL", chép nguyên văn `docs/mapping/schema-check.sql` dòng 261 đến 272:

```sql
-- Step 5: SELECTS is N:M between QUIZ_ATTEMPT and ANSWER_OPTION; the foreign key to
-- ANSWER_OPTION has all three columns of its key.

CREATE TABLE SELECTS (
    AttemptID       INT          NOT NULL,
    QuizID          INT          NOT NULL,
    QuestionNo      SMALLINT     NOT NULL,
    OptionNo        SMALLINT     NOT NULL,
    PRIMARY KEY (AttemptID, QuizID, QuestionNo, OptionNo),
    FOREIGN KEY (AttemptID) REFERENCES QUIZ_ATTEMPT (AttemptID),
    FOREIGN KEY (QuizID, QuestionNo, OptionNo) REFERENCES ANSWER_OPTION (QuizID, QuestionNo, OptionNo)
);
```

Ý giải thích: hai dòng chú thích nói đây là bước 5 và khóa ngoại phải đủ ba cột; bốn cột đều NOT NULL vì đều nằm trong khóa chính (toàn vẹn thực thể); khóa chính bốn cột nghĩa là một lựa chọn chỉ được chọn một lần trong một lần làm; khóa ngoại về ANSWER_OPTION là MỘT khóa ngoại ba cột, không phải ba khóa ngoại lẻ (bài mẫu Shopee bị nghi trừ điểm vì trỏ khóa ngoại vào một phần khóa ghép).

## Màn 4: Vì sao chọn 8A (so sánh hai cột hoặc bốn card)

Bốn card cho bốn phương án:

| Phương án | Cách làm | Hợp với U0 không |
| --- | --- | --- |
| 8A | Bảng lớp cha cộng một bảng mỗi lớp con, lớp con mang khóa lớp cha | Có. Dùng được cho mọi chuyên biệt hóa, và mỗi lớp con có bảng riêng để khóa ngoại trỏ vào (TEACHES trỏ INSTRUCTOR, ENROLLMENT trỏ LEARNER, DECIDES và EVALUATES trỏ ADMINISTRATOR) |
| 8B | Chỉ bảng lớp con, mỗi bảng chép lại thuộc tính lớp cha | Không. Chỉ dùng được khi total, và với overlapping thì một người vừa học vừa dạy bị chép email, mật khẩu ở hai bảng; SUBMITS và WRITES cũng mất chỗ trỏ chung |
| 8C | Một bảng cộng một cột loại | Không. Chỉ hợp disjoint, một tài khoản chỉ có một loại |
| 8D | Một bảng cộng một cột cờ đúng sai cho mỗi lớp con | Có thể với overlapping, nhưng thuộc tính riêng của ba lớp con thành nhiều cột NULL, và khóa ngoại của TEACHES không trỏ riêng được vào "những tài khoản là giảng viên" |

Khối dịch mã thứ hai (bắt buộc), nhãn "SQL", chép nguyên văn `docs/mapping/schema-check.sql` dòng 304 đến 318 (COURSE_REVIEW, bước 3):

```sql
-- Step 3: RATES is 1:1 with total participation of COURSE_REVIEW, so the foreign key goes into
-- COURSE_REVIEW and is UNIQUE and NOT NULL.

CREATE TABLE COURSE_REVIEW (
    ReviewID        INT          NOT NULL,
    Rating          DECIMAL(2,1) NOT NULL CHECK (Rating IN (1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0)),
    Comment         TEXT,
    CreatedAt       TIMESTAMP    NOT NULL,
    UpdatedAt       TIMESTAMP,
    Status          VARCHAR(20)  NOT NULL CHECK (Status IN ('Visible', 'Hidden')),
    EnrollmentID    INT          NOT NULL,
    PRIMARY KEY (ReviewID),
    UNIQUE (EnrollmentID),
    FOREIGN KEY (EnrollmentID) REFERENCES ENROLLMENT (EnrollmentID)
);
```

Ý giải thích: khóa ngoại đặt bên COURSE_REVIEW vì phía này tham gia toàn phần (đánh giá nào cũng có lần ghi danh); Rating có CHECK theo tập giá trị nửa sao; Comment và UpdatedAt được trống; EnrollmentID NOT NULL nhờ tham gia toàn phần, UNIQUE để mỗi lần ghi danh tối đa một đánh giá, tức giữ đúng tỉ số 1:1.

Câu hỏi vặn kèm theo (card): "Sao không gộp COURSE_REVIEW vào ENROLLMENT (cách gộp bảng của bước 3)?" Trả lời: "Gộp bảng chỉ hợp khi cả hai phía tham gia toàn phần. ENROLLMENT tham gia bán phần, nhiều lần ghi danh chưa có đánh giá, gộp vào thì các cột Rating, Comment, CreatedAt, UpdatedAt, Status của đánh giá bị NULL ở mọi dòng chưa đánh giá. COURSE_REVIEW còn có Status riêng để admin ẩn."

Câu hỏi vặn thứ hai (card): "Bảng nào bảo đảm mọi tài khoản có ít nhất một vai?" Trả lời thật: "Khóa và khóa ngoại của 8A không ép được tính total; một dòng USER_ACCOUNT không có dòng lớp con nào vẫn chèn được. Ở BTL2 nhóm sẽ cài bằng thủ tục đăng ký: thêm USER_ACCOUNT và LEARNER trong cùng một giao dịch."

## Màn 5: Cột nào được NULL, khóa ngoại đặt tên ra sao

Bảng bốn lý do (chép nội dung từ mục Columns that allow NULL của Part 3): 29 cột được NULL, chia theo lý do:

| Lý do | Số cột | Ví dụ |
| --- | --- | --- |
| Khóa ngoại của quan hệ 1:N mà phía N tham gia bán phần | 5 | INSTRUCTOR_APPLICATION.DeciderID, CATEGORY.ParentCategoryID, PUBLICATION_REVIEW.ReviewerID, QUIZ_QUESTION.RelatedLessonID, COURSE_QUESTION.LessonID |
| Thời điểm hoặc kết quả chỉ có khi sự kiện xảy ra | 8 | DecisionAt, PublishedAt, Decision, ReviewedAt, ENROLLMENT.CompletedAt, LESSON_PROGRESS.CompletedAt, QUIZ_ATTEMPT.SubmittedAt, UpdatedAt |
| Chỉ practice test dùng | 2 | QUIZ.PassingScore, QUIZ.TimeLimitMinutes |
| Thông tin tùy chọn người dùng có thể bỏ trống | 14 | Biography, Subtitle, COURSE.Description, Comment... |

Mọi cột khác NOT NULL, kể cả mọi cột khóa chính (toàn vẹn thực thể). Không khóa ngoại nào được NULL nằm trong khóa chính.

Khối dịch mã thứ ba, nhãn "SQL", chép nguyên văn `docs/mapping/schema-check.sql` dòng 52 đến 65:

```sql
-- SUBMITS (1:N, total on the application side) and DECIDES (1:N, partial) become foreign keys.

CREATE TABLE INSTRUCTOR_APPLICATION (
    ApplicationID   INT          NOT NULL,
    SubmittedAt     TIMESTAMP    NOT NULL,
    Status          VARCHAR(20)  NOT NULL CHECK (Status IN ('Pending', 'Approved', 'Rejected')),
    DecisionAt      TIMESTAMP,
    Notes           TEXT,
    ApplicantID     INT          NOT NULL,
    DeciderID       INT,
    PRIMARY KEY (ApplicationID),
    FOREIGN KEY (ApplicantID) REFERENCES USER_ACCOUNT (UserID),
    FOREIGN KEY (DeciderID) REFERENCES ADMINISTRATOR (UserID)
);
```

Ý giải thích: SUBMITS toàn phần phía đơn nên ApplicantID NOT NULL; DECIDES bán phần nên DeciderID được NULL khi đơn còn Pending; tên cột theo vai trò (ApplicantID, DeciderID) vì cả hai đều là UserID, giữ tên gốc thì không biết ai là ai; ApplicantID trỏ USER_ACCOUNT (ai cũng nộp được) còn DeciderID trỏ ADMINISTRATOR (chỉ admin quyết định), đúng hai đầu của hai quan hệ trên EERD.

Tám khóa ngoại đặt theo vai trò: ApplicantID, DeciderID, ReviewerID, AuthorID, LearnerID, InstructorID, ParentCategoryID, RelatedLessonID.

Callout "aha" về thuộc tính dẫn xuất: một quy tắc cho cả năm thuộc tính (Age, AverageRating, ProgressPercentage, Score, Passed): không lưu thành cột, BTL2 tính bằng view. Bài mẫu Shopee bỏ một số thuộc tính dẫn xuất nhưng giữ một số khác, sang BTL2 lại thêm vào, bị coi là xử lý không thống nhất.

## Màn 6: Bằng chứng lược đồ cài được

Một câu: lược đồ được viết thành CREATE TABLE và dựng thử trên SQLite (thứ tự bảng đặt sao cho chạy được cả trên MySQL 8 khi bật kiểm khóa ngoại), rồi nạp dữ liệu mẫu: phần dữ liệu đúng chèn được, còn 12 câu sai phải bị từ chối. Trình bày 6 trong 12 câu sai dưới dạng card "Câu này bị chặn bởi gì":

| Câu sai trong sample-data.sql | Bị chặn bởi |
| --- | --- |
| Chọn lựa chọn số 9 của câu hỏi (1, 1), lựa chọn không tồn tại | Khóa ngoại ba cột từ SELECTS sang ANSWER_OPTION |
| Bài giảng thuộc module 9 của khóa 1, module không tồn tại | Khóa ngoại hai cột (CourseID, ModuleNo) |
| Tài khoản chỉ là admin đi ghi danh | ENROLLMENT.LearnerID trỏ LEARNER |
| Tài khoản chỉ là learner được gán dạy | TEACHES.InstructorID trỏ INSTRUCTOR |
| Đánh giá thứ hai cho cùng một lần ghi danh | UNIQUE (EnrollmentID) của COURSE_REVIEW |
| Khóa học không có category | CategoryID NOT NULL (CLASSIFIES toàn phần) |

## Quiz cuối module (bắt buộc), id `quiz-m5`, 4 câu

Câu 1. Thầy: "Sao LESSON có khóa ngoại hai cột?" Đúng: vì LESSON trỏ tới MODULE, mà MODULE là thực thể yếu với khóa (CourseID, ModuleNo); khóa ngoại phải gồm đủ các cột của khóa được tham chiếu. Sai: "Vì LESSON là thực thể yếu"; "Vì một bài giảng thuộc hai khóa"; "Để tăng số bảng".

Câu 2. Thầy: "DeciderID sao không trỏ USER_ACCOUNT cho gọn?" Đúng: vì DECIDES nối ADMINISTRATOR với đơn; trỏ ADMINISTRATOR thì khóa ngoại tự chặn người không phải admin. Sai: "Trỏ đâu cũng như nhau"; "Vì USER_ACCOUNT không có khóa chính"; "Vì DeciderID được NULL".

Câu 3. Bạn trong nhóm đề nghị đổi khóa chính của COURSE_LEARNING_OUTCOME thành chỉ CourseID. Hệ quả? Đúng: mỗi khóa chỉ còn được một learning outcome, phá thuộc tính đa trị và luật ít nhất 4 outcome. Sai: "Không sao, CourseID vẫn duy nhất"; "Bảng thành thực thể yếu"; "Không còn được tính bảng".

Câu 4. Thầy: "Nếu em dùng 8C cho USER_ACCOUNT thì sao?" Đúng: 8C chỉ hợp chuyên biệt hóa rời nhau; U0 là overlapping nên một tài khoản vừa học vừa dạy không ghi được bằng một cột loại. Sai: "Được, chỉ thêm cột UserType"; "8C là bắt buộc cho total"; "Không ảnh hưởng gì vì cùng số bảng".

## Tooltip cần có

relational schema (lược đồ quan hệ), mapping algorithm (thuật toán ánh xạ), Elmasri, relation (quan hệ trong mô hình quan hệ, tức bảng), primary key, foreign key, composite key (khóa ghép), UNIQUE, NOT NULL, NULL, entity integrity (toàn vẹn thực thể), referential integrity (toàn vẹn tham chiếu), merged relation (gộp bảng), option 8A, 8B, 8C, 8D, view, SQLite, MySQL, transaction, role name.

## Đọc thêm

`docs/on-tap/briefs/00-chung.md` (đọc trước). Trong `/Users/nguyendinhdangkhoa0809/.claude/skills/codebase-to-course/references/`: `content-philosophy.md`, `gotchas.md`; `interactive-elements.md` các mục Code ↔ English Translation Blocks, Multiple-Choice Quizzes, Message Flow / Data Flow Animation, Callout Boxes, Pattern/Feature Cards, Numbered Step Cards, Glossary Tooltips; `design-system.md` mục Module Structure.

## Nối module

Trước: module 4 về ràng buộc ngữ nghĩa. Sau: module 6 "Đếm bảng và vấn đáp", ghép mọi thứ lại để luyện trả lời. Câu cuối: "Có 25 bảng. Câu hỏi tiếp theo của thầy chắc chắn là: bao nhiêu bảng được tính, và vì sao?"
