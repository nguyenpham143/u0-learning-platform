# Module 1: U0 trong một trang

File ra: `docs/on-tap/modules/01-tong-quan.html`, `<section class="module" id="module-1" style="background: var(--color-bg)">`, số module "01".

Tiêu đề module: "U0 trong một trang". Phụ đề: "Hệ thống của nhóm là gì, khác Udemy ở đâu, và điểm số nằm ở chỗ nào".

## Teaching arc

Ẩn dụ: một "lớp học tình thương" lên mạng. Lớp học tình thương không thu học phí, sống nhờ quyên góp, thầy cô là tình nguyện viên nhưng phải được ban điều hành nhận vào, và bài giảng phải được duyệt trước khi dạy. U0 giống hệt vậy: lấy khung của Udemy, bỏ toàn bộ phần tiền, thêm ba điểm khác có lý do.

Câu mở: "Câu đầu tiên thầy hỏi gần như chắc chắn là: hệ thống của em là gì, và khác Udemy chỗ nào? Trả lời trôi chảy câu này trong 30 giây là bạn đã giành lại thế chủ động cho cả buổi."

Ý chính: mọi lựa chọn thiết kế của U0 đều suy ra từ một quyết định gốc (nền tảng miễn phí theo mô hình từ thiện, bám cấu trúc Udemy). Khi bị hỏi "sao không có X", câu trả lời gần như luôn là "X nằm ngoài phạm vi đã khai báo ở 1.2.1, vì lý do Y".

## Màn 1: Câu trả lời 30 giây

Viết một khối "câu trả lời mẫu" nổi bật (callout hoặc card lớn), nội dung gần như sau, người học đọc to được:

"Nhóm em thiết kế CSDL cho một nền tảng học trực tuyến miễn phí, sống nhờ quyên góp, lấy cấu trúc của Udemy. Giảng viên dựng khóa học từ module, bài giảng và quiz; admin duyệt khóa trước khi đăng; học viên ghi danh, học, làm quiz, hỏi đáp và đánh giá. Thiết kế có 19 thực thể, 25 quan hệ và sau ánh xạ ra 25 bảng, trong đó 24 bảng được tính."

Sau đó ba card "ba điểm khác Udemy", mỗi card một dòng điều khác và một dòng lý do (lấy đúng từ mục 1.2.1 của báo cáo):

| Điểm khác | Udemy làm thế nào | Lý do của U0 |
| --- | --- | --- |
| Mọi khóa đều miễn phí | Udemy bán khóa có phí | Mô hình từ thiện; CSDL không có giá, đơn hàng hay thanh toán, tiền quyên góp xử lý ngoài CSDL |
| Khóa nào cũng có Q&A | Khóa miễn phí của Udemy không có Q&A, chứng chỉ hay nhắn tin [13] | Hỗ trợ người học là mục đích của nền tảng từ thiện |
| Mọi giảng viên phải được admin duyệt đơn | Udemy cho ai cũng đăng khóa miễn phí, chỉ duyệt người muốn bán khóa [2] | Nền tảng miễn phí không có doanh số để lộ khóa kém, nên phải lọc người dạy từ đầu |

## Màn 2: Những giới hạn U0 tự đặt

Bảng hoặc bốn card so sánh (số liệu Udemy lấy từ mục 1.1, có số nguồn trong báo cáo):

| Luật | Udemy | U0 | Lý do |
| --- | --- | --- | --- |
| Tuổi người dùng | Từ 18 tuổi trở lên [1] | Không giới hạn tuổi | Có khóa dành cho trẻ em. DateOfBirth vẫn được lưu, Age là thuộc tính dẫn xuất |
| Video tối thiểu để gửi duyệt | 30 phút [9] | 15 phút | Giảng viên tình nguyện làm được khóa ngắn |
| Số lựa chọn mỗi câu hỏi quiz | Tối đa 15 [6] | Tối đa 5 | Quiz gọn hơn |
| Số topic của một khóa | Tối đa 4 [4] | Không giới hạn | Không cần giới hạn khi không có thị trường |

Giữ nguyên như Udemy: khóa cần ít nhất 5 bài giảng [9] và ít nhất 4 learning outcome [5] mới được gửi duyệt; mỗi khóa có đúng một chủ (owner) và có thể có co-instructor [3]; đánh giá từ 1 đến 5 sao theo bước nửa sao, sửa được về sau [12].

Một card "Ngoài phạm vi" (viết thành một câu liền, không gạch đầu dòng): giá, giỏ hàng, wishlist, coupon, hoàn tiền, chia doanh thu, chứng chỉ, nhắn tin trực tiếp, gói thuê bao, assignment, coding exercise và thông báo. Callout "aha": bài mẫu Shopee 9 điểm cũng bỏ nhiều tính năng mà không khai báo vẫn được 9; U0 khai báo hẳn trong 1.2.1 nên an toàn hơn. Chỗ bị trừ là khi văn bản, hình và lược đồ MÂU THUẪN nhau, không phải khi làm tập con.

## Màn 3: Bốn loại người dùng

Bốn card (icon-label rows hoặc pattern cards):

| Người dùng | Có trong CSDL không | Làm gì |
| --- | --- | --- |
| Visitor | Không. Không có dữ liệu nào cần giữ về họ | Xem, tìm khóa đã đăng và xem bài preview (LESSON.IsPreview) mà không cần tài khoản |
| Learner | Lớp con LEARNER của USER_ACCOUNT | Ghi danh, học, làm quiz, hỏi và trả lời, đánh giá khóa |
| Instructor | Lớp con INSTRUCTOR, chỉ có khi INSTRUCTOR_APPLICATION được duyệt | Tạo khóa, dạy một mình hoặc cùng người khác, trả lời học viên |
| Administrator | Lớp con ADMINISTRATOR, tài khoản nhân viên | Duyệt đơn giảng viên, duyệt khóa, quản lý category và topic, ẩn câu hỏi, câu trả lời, đánh giá vi phạm |

Hai câu chốt: một tài khoản giữ ít nhất một vai và có thể giữ nhiều vai cùng lúc (đây chính là chuyên biệt hóa overlapping, total ở module 3). Ẩn nội dung chỉ là đổi Status từ Visible sang Hidden; admin không được quyết định đơn của chính mình và không được duyệt khóa mình dạy.

Đề yêu cầu tối thiểu 2 tác nhân, và CSDL phải quản lý tài khoản và phân quyền: U0 có ba vai lưu trong CSDL qua USER_ACCOUNT và ba lớp con.

## Màn 4: Hành trình dữ liệu của một học viên (DATA FLOW ANIMATION, bắt buộc)

Flow animation 6 actor, id `flow-m1a1` đến `flow-m1a6`:

| id | Nhãn actor | Icon (chữ hoặc emoji đơn giản) |
| --- | --- | --- |
| flow-m1a1 | USER_ACCOUNT + LEARNER | 👤 |
| flow-m1a2 | COURSE | 📚 |
| flow-m1a3 | ENROLLMENT | 🎫 |
| flow-m1a4 | LESSON_PROGRESS | ▶️ |
| flow-m1a5 | QUIZ_ATTEMPT | 📝 |
| flow-m1a6 | COURSE_REVIEW | ⭐ |

Các bước (label tiếng Việt, ngắn, không dấu nháy đơn):

1. highlight flow-m1a1: "An đăng ký: một dòng USER_ACCOUNT và một dòng LEARNER cùng UserID"
2. highlight flow-m1a2: "An mở một khóa đang Live. Chỉ khóa Live mới được ghi danh"
3. packet m1a1 sang m1a3, highlight flow-m1a3: "Ghi danh tạo một ENROLLMENT, nối An (ENROLLS) với khóa (GRANTS)"
4. packet m1a3 sang m1a4, highlight flow-m1a4: "Xem bài giảng: một dòng LESSON_PROGRESS lưu CompletionStatus và LastPositionSeconds"
5. packet m1a3 sang m1a5, highlight flow-m1a5: "Làm quiz: QUIZ_ATTEMPT gắn với ENROLLMENT (TAKES), các lựa chọn lưu ở SELECTS"
6. packet m1a3 sang m1a6, highlight flow-m1a6: "Đánh giá: COURSE_REVIEW gắn vào chính ENROLLMENT qua RATES (1:1)"
7. highlight flow-m1a3: "Mọi hoạt động học đều bám vào ENROLLMENT. Đó là trung tâm của cụm học tập"

Ngay dưới flow là một hàng "numbered step cards" cho hành trình của giảng viên (năm bước): nộp INSTRUCTOR_APPLICATION (SUBMITS) → admin duyệt (DECIDES), tài khoản có thêm dòng INSTRUCTOR → tạo COURSE, TEACHES ghi IsOwner đúng → thêm MODULE, LESSON, QUIZ → gửi PUBLICATION_REVIEW (UNDERGOES), admin chấm (EVALUATES), Approved thì khóa thành Live. Dùng mũi tên dạng ký tự "→" hoặc icon, không dùng em dash.

## Màn 5: Khối dịch mã (CODE ↔ LỜI GIẢI THÍCH, bắt buộc)

Nhãn trái "SQL", nhãn phải "NÓI CHO DỄ HIỂU". Đoạn mã chép nguyên văn từ `docs/mapping/schema-check.sql`, dòng 222 đến 232:

```sql
CREATE TABLE ENROLLMENT (
    EnrollmentID    INT          NOT NULL,
    EnrolledAt      TIMESTAMP    NOT NULL,
    Status          VARCHAR(20)  NOT NULL CHECK (Status IN ('Active', 'Completed', 'Withdrawn')),
    CompletedAt     TIMESTAMP,
    LearnerID       INT          NOT NULL,
    CourseID        INT          NOT NULL,
    PRIMARY KEY (EnrollmentID),
    FOREIGN KEY (LearnerID) REFERENCES LEARNER (UserID),
    FOREIGN KEY (CourseID) REFERENCES COURSE (CourseID)
);
```

Ý giải thích từng dòng: bảng ghi một lần một học viên tham gia một khóa; EnrollmentID là khóa thay thế do hệ thống sinh; Status chỉ nhận ba giá trị (CHECK là tập giá trị đã chốt ở từ điển); CompletedAt được để trống vì chỉ có khi học xong; LearnerID là khóa ngoại sinh từ ENROLLS, đặt theo tên vai trò, trỏ về LEARNER chứ không phải USER_ACCOUNT, nên tài khoản chỉ là admin không ghi danh được; CourseID sinh từ GRANTS; cả hai NOT NULL vì ENROLLMENT tham gia toàn phần ở hai quan hệ đó. Câu cuối: chú ý KHÔNG có UNIQUE (LearnerID, CourseID), luật "một học viên một lần ghi danh mỗi khóa" là ràng buộc 10 ở mục 1.3 (module 4 giải thích vì sao).

## Màn 6: Điểm nằm ở đâu

Một hình trực quan kiểu thanh hoặc lưới card thể hiện rubric 10 điểm: EERD 4.0, mapping 2.5, 1.2.2 1.5, 1.3 1.0, 1.1 0.5, 1.2.1 0.5. Câu chốt: EERD và mapping chiếm 6.5 điểm, nên các module 3, 5 và 6 là phần phải thuộc kỹ nhất.

Callout "aha": cả bài có MỘT nguồn tên gọi duy nhất là từ điển dữ liệu (`docs/design/data-dictionary.md`, v1.3). Văn xuôi 1.2.2, EERD, mục 1.3 và lược đồ dùng đúng một bộ tên. Bài mẫu Shopee mất điểm chủ yếu vì ba thứ này lệch nhau (văn bản nối Shipment với Order nhưng EERD nối với OrderItem). Nếu thầy hỏi "sao em chắc ba phần khớp nhau", trả lời: nhóm đối chiếu tự động tên, quan hệ và khóa giữa từ điển, EERD, văn bản và lược đồ SQL, và lược đồ được dựng thử trên SQLite với dữ liệu mẫu.

## Quiz cuối module (bắt buộc), id `quiz-m1`, 4 câu, dạng tình huống

Câu 1. Thầy hỏi: "Udemy bán khóa có phí, sao lược đồ của em không có bảng giá hay đơn hàng?" Đáp án đúng: "Nhóm chọn mô hình từ thiện, mọi khóa miễn phí, và đã khai báo giá, giỏ hàng, coupon, hoàn tiền là ngoài phạm vi ở 1.2.1." Phương án sai: "Vì đề không yêu cầu thanh toán" (sai: đề không cấm, đây là lựa chọn của nhóm và phải nói lý do); "Vì thanh toán sẽ làm vượt quá 15 bảng" (sai: vượt mức tối thiểu không bị phạt); "Udemy cũng không có giá" (sai sự thật). Giải thích đúng: thầy chấp nhận tập con khi có khai báo và lý do.

Câu 2. Thầy hỏi: "Visitor xem bài preview, CSDL lưu gì về visitor?" Đúng: không lưu gì về visitor; chỉ LESSON.IsPreview cho biết bài nào xem trước được. Sai: "Một lớp con VISITOR"; "Một dòng USER_ACCOUNT có Status Guest"; "Một bảng log lượt xem".

Câu 3. Thầy: "1.1 nói Udemy bắt người dùng đủ 18 tuổi, sao USER_ACCOUNT không có ràng buộc tuổi?" Đúng: đây là điểm khác Udemy có chủ ý, vì có khóa dành cho trẻ em; DateOfBirth vẫn lưu và Age là dẫn xuất. Sai: "Quên", "Vì Age là thuộc tính dẫn xuất nên không ràng buộc được" (nửa đúng nhưng không phải lý do), "Vì luật tuổi là phân quyền".

Câu 4. Một bạn trong nhóm muốn thêm WISHLIST trước buổi bảo vệ "cho nhiều bảng hơn". Bạn khuyên gì? Đúng: không thêm, vì 1.2.1 đã khai báo wishlist ngoài phạm vi, thêm vào là tự mâu thuẫn, và 24 bảng đã vượt xa mức 15. Sai: "Thêm vào EERD thôi, không cần sửa văn bản"; "Thêm vào lược đồ thôi"; "Thêm như thuộc tính đa trị của LEARNER".

## Tooltip cần có (lần đầu trong module)

CSDL, EERD, rubric, entity type (kiểu thực thể), subclass (lớp con), specialization (chuyên biệt hóa), primary key, foreign key, surrogate key (khóa thay thế: mã số do hệ thống sinh, không mang nghĩa nghiệp vụ), CHECK, mapping, Live, preview, co-instructor, learning outcome, Q&A, SQLite.

## Đọc thêm (đường dẫn tuyệt đối)

`/Users/nguyendinhdangkhoa0809/.claude/skills/codebase-to-course/references/content-philosophy.md` (đọc hết), `.../references/gotchas.md` (đọc hết), `.../references/interactive-elements.md` các mục: Code ↔ English Translation Blocks, Multiple-Choice Quizzes, Message Flow / Data Flow Animation, Callout Boxes, Pattern/Feature Cards, Numbered Step Cards, Glossary Tooltips, Icon-Label Rows. `.../references/design-system.md` mục Module Structure. Quy ước chung: `docs/on-tap/briefs/00-chung.md` (đọc trước tiên).

## Nối module

Module sau (2, "Mười chín thực thể") đi vào từng thực thể và lý do chọn mạnh, yếu, lớp con. Câu cuối module 1 dẫn sang: "Giờ mở hộp ra xem 19 thực thể, và vì sao MODULE là thực thể yếu còn LESSON thì không."
