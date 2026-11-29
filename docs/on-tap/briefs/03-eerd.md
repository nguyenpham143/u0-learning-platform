# Module 3: Đọc EERD như thầy đọc

File ra: `docs/on-tap/modules/03-eerd.html`, `<section class="module" id="module-3" style="background: var(--color-bg)">`, số module "03".

Tiêu đề: "Đọc EERD như thầy đọc". Phụ đề: "Mỗi nét đôi, mỗi đường gạch chân là một câu trả lời đã viết sẵn".

## Teaching arc

Ẩn dụ: bảng chú giải của bản đồ. Người đọc bản đồ không đoán: nét đứt là đường mòn, hai nét là quốc lộ, vì bảng chú giải đã quy định. EERD cũng vậy, bảng chú giải là slide 2A trang 56 (bảng tổng hợp ký hiệu) và slide 2B (chuyên biệt hóa). Thầy chấm 4 điểm bằng cách đọc đúng bảng chú giải đó.

Câu mở: "EERD chiếm 4 trên 10 điểm, nhiều nhất trong rubric. Khi thầy chỉ vào một ký hiệu, bạn cần nói được nó nghĩa là gì, vì sao vẽ vậy, và khi mapping nó thành gì."

Ý chính: mỗi ký hiệu trên EERD là một quyết định nghiệp vụ. Đọc được ký hiệu là nói được nghiệp vụ, và ngược lại.

## Màn 1: Hình EERD thật (hero visual)

Nhúng hình thật `../eerd/export/eerd-u0.svg` trong khung cuộn được (`overflow:auto`, `max-height: 70vh`, nền trắng, viền nhẹ), kèm link "Mở hình cỡ lớn" (`target="_blank"`). Một câu: hình vẽ bằng draw.io theo đúng ký hiệu slide 2A, 2B và giáo trình Elmasri, nền trắng như bài mẫu, cả sơ đồ trên một trang. Gợi ý cách đọc: đi theo bốn cụm như module 2 (tài khoản, danh mục và khóa học, quiz, học tập và tương tác).

## Màn 2: Bảng chú giải (DRAG AND DROP, bắt buộc có một phần tử tương tác ở màn này)

Drag-and-drop matching: kéo "ký hiệu" vào "ý nghĩa". Dùng đúng pattern Drag-and-Drop Matching trong interactive-elements.md. Tám cặp:

| Ký hiệu (chip kéo) | Ý nghĩa (ô thả) | Ví dụ trong U0 |
| --- | --- | --- |
| Hình chữ nhật viền đôi | Thực thể yếu | MODULE, QUIZ_QUESTION, ANSWER_OPTION, QUESTION_REPLY |
| Hình thoi viền đôi | Quan hệ định danh | HAS_MODULE, HAS_QUESTION, HAS_OPTION, HAS_REPLY |
| Tên gạch chân nét đứt | Khóa riêng phần (partial key) | ModuleNo, QuestionNo, OptionNo, ReplyNo |
| Ellipse nét đứt | Thuộc tính dẫn xuất | Age, AverageRating, ProgressPercentage, Score, Passed |
| Ellipse viền đôi | Thuộc tính đa trị | LearningOutcome, Requirement |
| Ellipse nối với các ellipse con | Thuộc tính phức hợp | FullName gồm FirstName, LastName |
| Hai nét song song nối vào hình thoi | Tham gia toàn phần | COURSE trong CLASSIFIES |
| Vòng tròn chữ o | Chuyên biệt hóa giao nhau (overlapping) | USER_ACCOUNT với ba lớp con |

Sau khi kéo xong, một bảng nhỏ bổ sung ba ký hiệu ít gặp: tên gạch chân liền là khóa (Email cũng gạch chân liền vì là khóa thứ hai, như thực thể CAR có hai khóa ở slide 2A trang 27 và 29); nửa vòng tròn nằm trên cạnh từ vòng tròn tới lớp con là ký hiệu tập con, miệng mở về phía lớp cha (2B trang 8, 32, 36); ellipse nối thẳng vào hình thoi là thuộc tính của quan hệ (như Hours của WORKS_ON ở slide 2A trang 15).

## Màn 3: "Chỉ cho thầy..." (bảng tra nhanh thành phần bắt buộc)

Đề bắt EERD phải có đủ các thành phần sau. Trình bày như một bảng tra để học thuộc vị trí:

| Thành phần đề bắt | Ở đâu trong U0 |
| --- | --- |
| Thực thể thường | 12 thực thể mạnh, ví dụ COURSE, ENROLLMENT |
| Thực thể yếu | MODULE, QUIZ_QUESTION, ANSWER_OPTION, QUESTION_REPLY |
| Lớp cha, lớp con | USER_ACCOUNT; LEARNER, INSTRUCTOR, ADMINISTRATOR (giao nhau, toàn phần) |
| Thuộc tính đơn trị | Ví dụ COURSE.Title |
| Thuộc tính đa trị | COURSE.LearningOutcome, COURSE.Requirement |
| Thuộc tính dẫn xuất | USER_ACCOUNT.Age, COURSE.AverageRating, ENROLLMENT.ProgressPercentage, QUIZ_ATTEMPT.Score, QUIZ_ATTEMPT.Passed |
| Thuộc tính phức hợp | USER_ACCOUNT.FullName (FirstName, LastName) |
| Quan hệ 1:1 | RATES (ENROLLMENT với COURSE_REVIEW) |
| Quan hệ 1:N | 20 quan hệ, ví dụ CLASSIFIES, HAS_LESSON |
| Quan hệ N:M | TAGGED_WITH, TEACHES, LESSON_PROGRESS, SELECTS |
| Quan hệ định danh | HAS_MODULE, HAS_QUESTION, HAS_OPTION, HAS_REPLY |
| Quan hệ đệ quy | HAS_SUBCATEGORY, vai trò ParentCategory và Subcategory |
| Tùy chọn (union type, quan hệ bậc ba, thuộc tính phức tạp) | Không có; đề cho phép không có |

Callout: 25 quan hệ có 25 tên động từ khác nhau. Bài mẫu Shopee dùng tên "Has" cho tám quan hệ khác nhau, lúc thuyết trình không gọi tên được từng quan hệ.

## Màn 4: Quy tắc toàn phần hay bán phần

Quy tắc nhóm đã chốt ở cổng duyệt G0: "Phía nào bắt buộc ngay lúc tạo thì toàn phần, còn lại bán phần." Trình bày bằng các card ví dụ, mỗi card một câu hỏi thầy có thể hỏi:

| Chỗ trên hình | Toàn phần hay bán phần | Vì sao |
| --- | --- | --- |
| COURSE trong CLASSIFIES | Toàn phần | Tạo khóa là phải chọn category; khi mapping CategoryID NOT NULL |
| COURSE trong HAS_MODULE | Bán phần | Khóa ở trạng thái Draft có thể chưa có module nào |
| COURSE trong TEACHES | Toàn phần | Khóa tạo ra là có ngay giảng viên chủ |
| QUIZ_QUESTION trong HAS_OPTION | Bán phần | Câu hỏi mới tạo có thể chưa có lựa chọn |
| INSTRUCTOR_APPLICATION trong DECIDES | Bán phần | Đơn đang Pending chưa có admin quyết định; DeciderID được NULL |
| INSTRUCTOR_APPLICATION trong SUBMITS | Toàn phần | Đơn nào cũng có người nộp |
| ENROLLMENT trong RATES | Bán phần | Ghi danh chưa chắc có đánh giá; COURSE_REVIEW thì toàn phần |
| CATEGORY ở cả hai phía HAS_SUBCATEGORY | Bán phần | Category gốc không có cha, category lá không có con |

Khối dịch mã (bắt buộc), nhãn trái "TỪ ĐIỂN", nhãn phải "NÓI CHO DỄ HIỂU". Chép nguyên văn các dòng của bảng quan hệ trong `docs/design/data-dictionary.md`: dòng 338 (tiêu đề cột), 343, 346, 364. Mỗi dòng là một `code-line`, để xuống dòng tự nhiên (pre-wrap):

```text
| # | Relationship | Side A | Side B | Ratio | Participation A | Participation B | Identifying | Attributes | Mapping | Note |
| 4 | CLASSIFIES | CATEGORY | COURSE | 1:N | partial | total | no | | FK CategoryID in COURSE, NOT NULL | |
| 7 | HAS_MODULE | COURSE | MODULE | 1:N | partial | total | yes | | CourseID becomes part of the MODULE key (CourseID, ModuleNo) | Khóa Draft có thể chưa có module |
| 25 | RATES | ENROLLMENT | COURSE_REVIEW | 1:1 | partial | total | no | | FK EnrollmentID in COURSE_REVIEW, UNIQUE, NOT NULL | Mỗi lần ghi danh có tối đa một đánh giá |
```

Ý giải thích: dòng tiêu đề cho biết mỗi quan hệ được chốt đủ hai phía tham gia và cách mapping ngay từ từ điển; CLASSIFIES là 1:N, phía COURSE toàn phần nên khóa ngoại NOT NULL; HAS_MODULE là quan hệ định danh, phía COURSE bán phần vì khóa Draft chưa có module; RATES là 1:1 duy nhất, phía COURSE_REVIEW toàn phần nên khóa ngoại nằm bên COURSE_REVIEW và phải UNIQUE để giữ tỉ số 1:1.

## Màn 5: Ba chỗ thầy hay soi

Ba card lớn:

Card 1, quan hệ đệ quy HAS_SUBCATEGORY: một hình thoi, hai cạnh từ CATEGORY tới hai góc hình thoi, ghi tên vai trò ParentCategory (phía 1) và Subcategory (phía N), như SUPERVISION ở slide 2A trang 15. Bài mẫu Shopee thiếu tên vai trò ở quan hệ "Is parent category of", tài liệu ôn tập của môn ghi rõ quan hệ đệ quy phải có tên vai trò. Tên vai trò còn dùng để đặt tên khóa ngoại ParentCategoryID khi mapping.

Card 2, chuyên biệt hóa: vòng tròn chữ o (overlapping), hai nét từ USER_ACCOUNT tới vòng tròn (total), ký hiệu tập con trên ba cạnh tới LEARNER, INSTRUCTOR, ADMINISTRATOR. Câu phải nói: "Một tài khoản có thể vừa là learner vừa là instructor, và tài khoản nào cũng có ít nhất một vai."

Card 3, RATES là quan hệ 1:1 duy nhất: chữ 1 ở cả hai cạnh. Đề bắt có 1:1, và RATES có nghĩa nghiệp vụ thật (mỗi lần ghi danh tối đa một đánh giá), không phải 1:1 gượng ép.

Callout "aha" về thuộc tính của quan hệ: TAGGED_WITH mang IsPrimary; TEACHES mang AssignedAt, IsOwner, IsVisible; LESSON_PROGRESS mang CompletionStatus, LastPositionSeconds, CompletedAt. Đây là lý do ba quan hệ N:M đó không thể thay bằng khóa ngoại: thuộc tính thuộc về CẶP chứ không thuộc về một phía.

Một ghi chú về ký hiệu (min, max): slide 2A trang 63 và 64 có ký hiệu (min, max) cho số lần tham gia. U0 dùng ký hiệu tỉ số cộng tham gia, nhưng vì (min, max) tồn tại, các giới hạn số lượng như "tối đa 5 lựa chọn mỗi câu hỏi" bị coi là vẽ được trên EERD. Module 4 sẽ quay lại điểm này.

## Quiz cuối module (bắt buộc), id `quiz-m3`, 4 câu

Câu 1. Thầy chỉ vào hai nét giữa COURSE và CLASSIFIES: "Hai nét này đi vào lược đồ thành cái gì?" Đúng: cột CategoryID trong COURSE là khóa ngoại NOT NULL. Sai: "Một bảng CLASSIFIES riêng" (chỉ N:M mới sinh bảng); "CategoryID UNIQUE" (nhiều khóa chung một category); "Không thành gì, chỉ là ghi chú".

Câu 2. Thầy: "Sao phía COURSE trong HAS_MODULE chỉ một nét? Khóa học không có module thì học gì?" Đúng: khóa ở Draft có thể chưa có module; điều kiện tối thiểu chỉ kiểm khi gửi duyệt (ràng buộc 6 của 1.3: ít nhất 5 bài giảng, 15 phút video, 4 learning outcome). Sai: "Vẽ nhầm"; "Vì MODULE là thực thể yếu"; "Vì COURSE là lớp cha".

Câu 3. Thầy che tên vai trò ParentCategory và Subcategory rồi hỏi: "Bỏ hai chữ này thì sao?" Đúng: không phân biệt được nhánh nào là cha, nhánh nào là con, và mất căn cứ đặt tên khóa ngoại ParentCategoryID. Sai: "Không sao, tỉ số 1:N đủ rồi"; "Thành quan hệ N:M"; "CATEGORY thành thực thể yếu".

Câu 4. Một tài khoản tồn tại trong USER_ACCOUNT nhưng không thuộc lớp con nào. Theo EERD, trạng thái này hợp lệ không? Đúng: không hợp lệ, vì chuyên biệt hóa là total (hai nét). Sai: "Hợp lệ vì overlapping"; "Hợp lệ, đó là visitor"; "Hợp lệ vì user defined".

## Tooltip cần có

EERD, draw.io, legend (bảng chú giải), weak entity, identifying relationship, partial key, derived attribute, multivalued attribute, composite attribute, total participation, partial participation, cardinality ratio (tỉ số), recursive relationship (quan hệ đệ quy), role name (tên vai trò), specialization, overlapping, subset symbol, secondary key, (min, max) notation, Draft, Pending, cổng duyệt G0.

## Đọc thêm

`docs/on-tap/briefs/00-chung.md` (đọc trước). Trong `/Users/nguyendinhdangkhoa0809/.claude/skills/codebase-to-course/references/`: `content-philosophy.md`, `gotchas.md` (đọc hết); `interactive-elements.md` các mục Code ↔ English Translation Blocks, Multiple-Choice Quizzes, Drag-and-Drop Matching, Callout Boxes, Pattern/Feature Cards, Glossary Tooltips; `design-system.md` mục Module Structure.

## Nối module

Trước: module 2 giải thích từng thực thể. Sau: module 4 "Ràng buộc ngữ nghĩa", về những luật mà EERD KHÔNG vẽ được. Câu cuối: "Hình đã nói được rất nhiều. Phần tiếp theo là những gì nó không nói được."
