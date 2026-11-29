# Kế hoạch hoàn thành Bài tập lớn 1 (Nhóm 5, Online Learning Platform)

Lập ngày 4/10/2026. Hạn nộp PDF trên LMS là Chủ nhật 18/10/2026. Kế hoạch nhắm nộp sớm một ngày, Thứ Bảy 17/10, để còn một ngày dự phòng.

**Mục tiêu:** Một file PDF tiếng Anh đủ sáu mục của rubric (1.1, 1.2.1, 1.2.2, 1.3, EERD, mapping), nhắm 9.5 đến 10 điểm.

**Cách tiếp cận:** Không viết hết 1.1 đến 1.3 rồi mới vẽ, cũng không vẽ EERD ngay. Việc đầu tiên là chốt một từ điển dữ liệu tiếng Anh làm nguồn duy nhất. EERD và văn xuôi 1.2 được dựng song song từ từ điển đó; 1.3 và mapping làm sau khi EERD qua cổng duyệt; 1.1 chạy độc lập. Mỗi phần qua một cổng duyệt rồi phần phụ thuộc mới được bắt đầu.

**Công cụ:** draw.io desktop (vẽ và xuất hình bằng dòng lệnh), Python 3 (script đối chiếu), SQLite có sẵn trong Python (thử lược đồ), Google Docs hoặc pandoc với XeLaTeX (ghép PDF, chốt ở Q1).

**Nguồn thiết kế:** `docs/design/thiet-ke-U0.md` (bản làm việc tiếng Việt, có lý do từng quyết định) và `docs/archive/kien-truc-U0.docx` (bản nhóm đã duyệt, nay lưu trữ). D2 đến D6 theo phương án mặc định: bỏ Coursera ở 1.1, không tách PRACTICE_TEST, không thêm quan hệ bậc ba, giữ MODULE, LESSON là thực thể mạnh.

## Vì sao làm theo thứ tự này

Đề bắt EERD phải nhất quán với 1.1 và phần mô tả, và bài mẫu 9 điểm mất điểm chủ yếu vì văn bản, EERD và lược đồ lệch nhau. Nếu viết đủ 1.2.2 trước, mỗi chỉnh sửa phát sinh lúc vẽ EERD sẽ kéo theo sửa văn xuôi, mà văn xuôi là thứ tốn công sửa nhất.

Nếu vẽ EERD ngay, nhóm sẽ phải quyết định ngay trên hình những thứ U0 chưa ghi: ràng buộc tham gia ở cả hai phía của 25 quan hệ, tên vai trò, tập giá trị của các thuộc tính Status và Type, cách xử lý thuộc tính dẫn xuất khi mapping. Từ điển dữ liệu ghi những quyết định đó một lần. Sau đó EERD, 1.2.2, 1.3 và lược đồ chỉ còn là bốn cách trình bày của cùng một nội dung, và script đối chiếu được với nhau.

1.3 phải đợi EERD vì đề chỉ tính những ràng buộc không vẽ được trên EERD, có hình rồi mới loại chính xác. Mapping cũng đợi EERD vì mỗi bảng phải truy được về một phần tử trên hình.

## Ràng buộc chung

Mọi task đều phải tuân theo bảng này.

| Quy định | Giá trị | Nguồn |
| --- | --- | --- |
| Ngôn ngữ báo cáo | Toàn bộ tiếng Anh, kể cả mục lục, chú thích hình và bảng | thiet-ke-U0.md |
| Hình thức 1.2.1 và 1.2.2 | Văn xuôi kiểu COMPANY, không bảng, không bullet, không dòng nhãn kiểu "Key and attributes:" | Đề |
| Hình thức 1.3 | Mỗi ràng buộc là một đoạn văn bắt đầu bằng mã C01, C02 và tiếp theo, không bullet | Tiêu đề mục 1.3 trong DOC |
| Số ràng buộc ngữ nghĩa | Tối thiểu 10, kế hoạch viết 15 | Đề (nhóm 5 người) |
| Số bảng được tính | Tối thiểu 15. U0 có 25 bảng, 24 được tính | Đề, thiet-ke-U0.md |
| Quản lý tài khoản | Bắt buộc có USER_ACCOUNT và ba vai | Đề |
| EERD | Vẽ bằng draw.io theo ký hiệu slide 2B (style của `~/Downloads/lab2-eerd.drawio`), nhúng ảnh vào PDF, không nộp link | Đề |
| Thành phần bắt buộc trên EERD | Thực thể, thực thể yếu, lớp cha, lớp con; thuộc tính đơn trị, đa trị, dẫn xuất, phức hợp; quan hệ 1:1, 1:N, N:M, định danh, đệ quy | Đề |
| Nhất quán | Tên thực thể, thuộc tính, quan hệ giống hệt nhau ở từ điển, 1.2.2, EERD, 1.3 và lược đồ | Đề, bài mẫu |
| Văn phong | Không em dash hay en dash, không bullet, hạn chế dấu gạch chen giữa câu, áp dụng cả cho bản tiếng Anh | Quy tắc riêng của anh |
| Commit (nếu dùng git) | Không gắn dòng Co-Authored-By của Claude | Quy tắc riêng của anh |

## Điểm dễ hỏng cần chặn

| # | Tình huống | Kết quả đúng | Chặn ở |
| --- | --- | --- | --- |
| 1 | Một tên bị viết khác nhau giữa các phần, ví dụ IsTopAnswer trên EERD nhưng IsAccepted trong văn bản như DOC cũ | Script đối chiếu báo 0 tên lệch | T1 bước 7, T2 bước 5, T5 bước 9, T7 bước 2 |
| 2 | 1.2.1 hoặc 1.2.2 còn mang dạng danh sách của khuôn DOC | Không dòng nào bắt đầu bằng ký hiệu danh sách hay là một nhãn kết thúc bằng dấu hai chấm | T2 bước 6 |
| 3 | Khóa ngoại tới thực thể yếu thiếu cột, ví dụ SELECTS chỉ giữ OptionNo | SELECTS có đủ AttemptID, QuizID, QuestionNo, OptionNo; LESSON và QUIZ trỏ tới MODULE bằng cặp CourseID, ModuleNo | T5 bước 10 |
| 4 | Ràng buộc ở 1.3 là thứ EERD đã vẽ được, hoặc dựa trên thuộc tính dẫn xuất như Age | Mỗi ràng buộc qua bảng lọc có lý do và chỉ dùng thuộc tính được lưu thật | T4 bước 1 |
| 5 | EERD có 19 thực thể và khoảng 105 thuộc tính nên in A4 không đọc được | Xem PDF khổ A4 ở mức zoom 100% đọc được mọi tên thuộc tính | T1 bước 8 |
| 6 | Văn bản nhắc tới thứ không có trên EERD: Visitor, việc admin ẩn nội dung, các tính năng thấy trong ảnh ở 1.1 | 1.2.1 nói Visitor không được lưu và việc ẩn chỉ đổi Status; 1.1 có đoạn ngoài phạm vi | T2 bước 1, T3 bước 2 |

## Cấu trúc file

| File | Vai trò | Task |
| --- | --- | --- |
| `README.md` | Cấu trúc thư mục, quy tắc làm việc, lệnh chạy | có sẵn |
| `docs/design/data-dictionary.md` | Từ điển dữ liệu tiếng Anh, nguồn duy nhất sau cổng G0 | T0 |
| `docs/design/thiet-ke-U0.md` | Giữ làm hồ sơ lý do, không dùng để tra tên nữa; chế độ tu-dien của script vẫn đối chiếu với file này | có sẵn |
| `materials/` | Đề bài (`Assignment 1.docx`) và bài mẫu (`SAMPLE.pdf`), không sửa | có sẵn |
| `docs/archive/` | Bản cũ đã bị thay thế, có README ghi bản nào thay bản nào | có sẵn |
| `docs/eerd/eerd-u0.drawio` | Sơ đồ EERD, sinh bằng `tools/ve_eerd.py` | T1 |
| `docs/eerd/ky-hieu.md` | Bảng tra ký hiệu lấy từ lab2-eerd.drawio | T1 |
| `tools/ve_eerd.py` | Sinh file .drawio từ từ điển: tên, tỉ số, tham gia đọc từ từ điển, script chỉ giữ vị trí và style | T1 |
| `docs/eerd/export/eerd-u0.svg`, `.png`, `.pdf` | Hình EERD xuất ra, dựng bằng `tools/xuat_eerd.py` | T1 |
| `docs/eerd/export/eerd-u0-a4.pdf`, `eerd-u0-part1.png` đến `part4.png` | Năm trang A4 ngang: cả sơ đồ và bốn góc phóng to | T1 |
| `tools/hinh_hoc.py` | Hình học dùng chung: đặt thuộc tính không chồng lấn và soát chồng lấn trong file .drawio | T1 |
| `tools/xuat_eerd.py` | Xuất SVG, PDF, PNG và bản A4 từ file .drawio | T1 |
| `tools/kiem_tra_nhat_quan.py` | Script đối chiếu tên và soát hình thức | T0 (chế độ tu-dien), mở rộng ở T1, T2, T4, T5 |
| `docs/report/1-2-proposed-system.md` | 1.2.1 và 1.2.2 tiếng Anh | T2 |
| `docs/report/1-1-reference-systems.md` | 1.1 tiếng Anh, thay Claude Doc bản nháp 1.1 từ 9/10 | T3 |
| `docs/report/1-3-semantic-constraints.md` | 1.3 tiếng Anh | T4 |
| `docs/report/1-3-semantic-constraints-group.md` | 1.3 chính thức, chép từ Google Doc của nhóm phụ trách (từ 15/10) | T4 |
| `docs/design/rang-buoc-ngu-nghia.md` | Bảng lọc 32 ứng viên, lý do chọn 15 ràng buộc | T4 |
| `docs/mapping/mapping.md` | Part 3: đoạn đọc hình lược đồ, biện luận đếm bảng và hình (từ 16/10 không còn các bước ánh xạ và bảng truy vết) | T5 |
| `docs/mapping/schema-u0.drawio` và hình xuất | Lược đồ quan hệ theo kiểu `~/Downloads/lab3-relational.drawio` | T5 |
| `docs/mapping/schema-check.sql` | Câu lệnh tạo bảng để thử trên SQLite | T5 |
| `docs/mapping/sample-data.sql` | Chuỗi dữ liệu mẫu qua đủ 25 bảng và 12 câu sai phải bị từ chối | T5 |
| `tools/ve_luoc_do.py`, `tools/xuat_luoc_do.py` | Sinh hình lược đồ từ file SQL, xuất SVG, PDF, PNG và bản A4 dọc ba trang | T5 |
| `docs/report/0-front-matter.md` | Bìa và Introduction tiếng Anh (Rationale, Objectives, Task Assignment) | T6 |
| `docs/report/2-eerd.md` | Part 2 tiếng Anh: bố cục, bảng ký hiệu, bảng thành phần bắt buộc, năm trang hình | T6 |
| `docs/report/references.md` | Danh mục 12 nguồn, đều của Udemy (rút từ 28 ngày 10/10) | T3, T6 |
| `tools/ghep_bao_cao.py` | Soát hai file viết mới rồi ghép mọi phần thành bản nháp HTML và PDF | T6 |
| `docs/report/draft/BTL1-Nhom5-draft.pdf`, `.html` | Bản nháp ghép để nhóm đọc (sinh ra) | T6 |
| DOC trên Drive hoặc bản ghép trong repo | Bản ghép cuối, tùy Q1 | T6 |
| `docs/report/BTL1-Nhom5.pdf` | File nộp | T8 |

## Tình hình hiện tại

Cập nhật Thứ Sáu 16/10/2026. Còn 1 ngày tới ngày nộp dự kiến (Thứ Bảy 17/10) và 2 ngày tới hạn trên LMS (Chủ nhật 18/10).

Nhóm ghép báo cáo trên Overleaf (dự án CO2014_Assignment1_Group5), không còn dùng bản nháp markdown làm bản chính. Bản Overleaf biên dịch với main.tex thật được 16 trang, 0 lỗi, 0 tràn lề; mọi bảng kẻ khung đủ màu đen, Part 2 và Part 3 mỗi phần một hình (anh chốt hình thức này tối 15/10). Ngày 16/10 anh chốt báo cáo bám rubric và bài mẫu: bỏ freeCodeCamp, 1.1 chỉ còn Udemy, Part 3 bỏ các bước ánh xạ và bảng truy vết, chỉ giữ hình và phần đếm bảng; 1.1 bỏ bảng truy vết nhưng giữ References. Bản Overleaf còn 16 trang. Bản nháp `docs/report/draft/` vẫn dựng được nhưng đã cũ: 1.3 trong đó là bản C01 đến C15, Part 2 vẫn còn bốn trang góc.

| Mục rubric | Điểm | Task | Tình trạng | Trên Overleaf |
| --- | --- | --- | --- | --- |
| 1.1 Khảo sát hệ thống tham khảo | 0.5 | T3 | Rút gọn ngày 10/10; ngày 16/10 bỏ freeCodeCamp và bảng truy vết, còn Udemy với khoảng 500 từ, 7 hình, 12 nguồn; không còn chỗ nào trích số ràng buộc của nhóm 1.3. Bước 5 (ảnh chụp khi đăng nhập) và G3 chưa ghi nhận | Có |
| 1.2.1 Người dùng và chức năng | 0.5 | T2 | Ngày 15/10 thêm câu nêu các giới hạn khác Udemy (không giới hạn tuổi, 15 phút video, 5 lựa chọn, không giới hạn topic). G2 chưa ghi nhận | Có |
| 1.2.2 Thực thể, thuộc tính, quan hệ | 1.5 | T2 | Không đổi từ 10/10. G2 chưa ghi nhận | Có |
| 1.3 Ràng buộc ngữ nghĩa | 1.0 | T4 | Bản chính là Google Doc 25 ràng buộc của nhóm phụ trách (id 1p6RyKjHunAtEe5DlZrhbGOLdb-3h7uMjZiQFL9trO8M), chép vào `1-3-semantic-constraints-group.md` và lên Overleaf ngày 15/10, có sửa chữ bốn chỗ. Google Doc vẫn còn câu tiếng Việt ở ràng buộc 19 | Có |
| EERD | 4.0 | T1 | Xong, qua G1 ngày 9/10. Part 2 chỉ có một hình cả sơ đồ trên trang ngang; bốn trang góc phóng to bỏ ngày 15/10 | Có |
| Ánh xạ sang lược đồ quan hệ | 2.5 | T5 | Nhóm chốt ngày 15/10 bản PDF trùng nguyên văn `mapping.md` (G5 coi như qua). Lên Overleaf cùng ngày thành `BTL/part3-mapping.tex` với một hình lược đồ (hai trang nửa phóng to bỏ cùng tối). Ngày 16/10 anh chốt bỏ Step 1 đến Step 9, bảng truy vết và mục kiểm tra lược đồ; Part 3 còn đoạn đọc hình, phần đếm bảng và hình | Có |
| Phần mở đầu (Rationale, Objectives, Task assignment) | | T6 | Lên Overleaf ngày 15/10 từ `0-front-matter.md`, không đánh số, có trong mục lục. Bảng phân công đã có họ tên và MSSV năm người theo bìa, hai cột Main tasks và Contribution để trống chờ anh gửi (Q2) | Có, thiếu phân công |

Tính theo điểm rubric, cả 10 điểm đã có nội dung trên Overleaf (Part 3 lên ngày 15/10). G0, G1 và G5 đã qua (G5 coi như qua ngày 15/10 khi nhóm chốt mapping); G2, G3, G4, G6 chưa được ghi nhận. Việc còn lại theo thứ tự: anh gửi nội dung hai cột Main tasks và Contribution của bảng phân công (Q2, quá hạn từ 6/10); cả nhóm rà chéo T7 trong ngày Thứ Sáu 16/10 (trễ hai ngày so với kế hoạch); anh xuất PDF cuối và nộp Thứ Bảy 17/10 (T8). Trong lúc rà chéo, ai sửa thẳng trên Overleaf thì lệnh đẩy sẽ báo xung đột và không ghi đè, nên sửa nội dung nên đi qua file markdown trong repo. Từ điển đang ở v1.2 (15/10, bỏ luật đủ 18 tuổi); mục 9 của từ điển vẫn là C01 đến C15, chờ đồng bộ với bản 25 ràng buộc khi nhóm chốt, việc này chỉ cần cho BTL2 chứ không chặn việc nộp.

## Tiến độ

Cột Người làm để anh điền khi chốt Q2. Cột Trạng thái nhận một trong bốn giá trị: Chưa làm, Đang làm, Chờ duyệt, Xong.

| Task | Nội dung | Bắt đầu | Hạn | Cần có trước | Cổng | Người làm | Trạng thái |
| --- | --- | --- | --- | --- | --- | --- | --- |
| T0 | Từ điển dữ liệu | CN 4/10 | Thứ Hai 5/10 | | G0 | Anh, Claude | Xong |
| T1 | EERD | Thứ Hai 5/10 | Thứ Năm 8/10 | G0 | G1 | | Xong |
| T2 | 1.2.1 và 1.2.2 | Thứ Hai 5/10 | Thứ Tư 7/10 | G0 | G2 | | Chờ duyệt (trên Overleaf từ 10/10, sửa 15/10) |
| T3 | Hoàn thiện 1.1 | Thứ Hai 5/10 | Thứ Năm 8/10 | | G3 | Anh, Claude | Đang làm (bước 1 đến 4 xong, rút gọn 10/10, trên Overleaf; bước 5 và G3 chưa ghi nhận) |
| T4 | 1.3 ràng buộc ngữ nghĩa | Thứ Năm 8/10, sau G1 | Thứ Sáu 9/10 | G1 | G4 | | Chờ duyệt (bản 25 ràng buộc của nhóm lên Overleaf 15/10) |
| T5 | Mapping | Thứ Năm 8/10, sau G1 | CN 11/10 | G1 | G5 | | Xong (nhóm chốt 15/10, trên Overleaf) |
| T6 | Ghép báo cáo | Thứ Hai 12/10 | Thứ Ba 13/10 | G2, G3, G4, G5 | G6 | | Đang làm (trên Overleaf đủ sáu mục rubric, 16 trang từ 16/10, hình thức đã chốt 15/10; thiếu nội dung bảng phân công, G6 chưa ghi nhận) |
| T7 | Rà chéo và sửa | Thứ Tư 14/10 | Thứ Sáu 16/10 | G6 | | Cả nhóm | Chưa làm (lẽ ra bắt đầu 14/10; còn một ngày 16/10) |
| T8 | Xuất PDF và nộp | Thứ Bảy 17/10 | Thứ Bảy 17/10 | T7 | Nộp | Anh | Chưa làm |

CN 18/10 để trống làm ngày dự phòng.

## T0. Từ điển dữ liệu

Từ CN 4/10 đến Thứ Hai 5/10. Đầu vào là thiet-ke-U0.md, kien-truc-U0.docx và U0-theo-mau-DOC.docx (hai file sau nay ở `docs/archive/`). Đầu ra là `docs/design/data-dictionary.md` phiên bản 1.0.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết mục quy ước đặt tên: thực thể và quan hệ viết hoa nối bằng gạch dưới (COURSE_REVIEW), thuộc tính viết PascalCase (DisplayOrder), khóa ngoại lấy đúng tên khóa được trỏ tới, thêm tên vai trò khi bị trùng hoặc mơ hồ (ParentCategoryID, ApplicantID, DeciderID, InstructorID) | Có mục Naming conventions |
| 2 | Lập bảng 19 thực thể: tên, loại (strong, weak, subclass), thực thể chủ và quan hệ định danh nếu là thực thể yếu, một câu định nghĩa tiếng Anh, hình hoặc nguồn ở 1.1 làm bằng chứng (lấy từ ghi chú từng thực thể trong kien-truc-U0.html) | Đủ 19 dòng, dòng nào cũng có bằng chứng |
| 3 | Lập bảng thuộc tính, mỗi thuộc tính một dòng: tên, loại (key, partial key, secondary key, simple, composite, multivalued, derived), kiểu dữ liệu đề xuất, có cho phép rỗng không, ghi chú | Khớp từng thuộc tính trong thiet-ke-U0.md, không thừa không thiếu |
| 4 | Chốt tập giá trị, đề xuất như sau. USER_ACCOUNT.Status: Active, Deactivated, Suspended. INSTRUCTOR_APPLICATION.Status: Pending, Approved, Rejected. COURSE.Level: Beginner, Intermediate, Expert, All Levels. COURSE.Status: Draft, In Review, Live, Unpublished. LESSON.ContentType: Video, Article. PUBLICATION_REVIEW.Decision: Approved, Needs Fixes, để rỗng khi chưa xử lý. QUIZ.QuizType: Quiz, Practice Test. QUIZ_QUESTION.QuestionType: Multiple Choice, Multiple Selection. ENROLLMENT.Status: Active, Completed, Archived. LESSON_PROGRESS.CompletionStatus: Not Started, In Progress, Completed. Status của COURSE_QUESTION, QUESTION_REPLY và COURSE_REVIEW: Visible, Hidden | Anh duyệt từng tập giá trị |
| 5 | Lập bảng quan hệ cho 25 quan hệ và một chuyên biệt hóa: hai đầu, tên vai trò, tỉ số, ràng buộc tham gia ở cả hai phía, thuộc tính của quan hệ. Quy tắc mặc định: phía nào nghiệp vụ bắt buộc ngay lúc tạo thì toàn phần, còn lại bán phần. Ví dụ khóa ở trạng thái Draft chưa cần module nên COURSE tham gia bán phần trong HAS_MODULE | Không còn ô trống |
| 6 | Ghi công thức của năm thuộc tính dẫn xuất. Age tính từ DateOfBirth tới ngày hiện tại. AverageRating là trung bình Rating của các đánh giá Visible thuộc khóa. ProgressPercentage là số bài Completed chia tổng số bài của khóa. Score là tổng Points của các câu mà tập lựa chọn đã chọn trùng tập lựa chọn đúng. Passed là Score đạt PassingScore, chỉ áp cho Practice Test. Ghi quy tắc mapping theo Q3 | Đủ năm công thức và một quy tắc mapping |
| 7 | Tự soát số lượng: 19 thực thể, 25 quan hệ (20 quan hệ 1:N, 4 quan hệ N:M, 1 quan hệ 1:1), 4 thực thể yếu, 4 quan hệ định danh, 2 thuộc tính đa trị, 5 thuộc tính dẫn xuất, 1 thuộc tính phức hợp, 1 quan hệ đệ quy có tên vai trò. Lập bảng ghép mỗi thành phần bắt buộc của EERD với phần tử U0 tương ứng | Mọi con số khớp thiet-ke-U0.md, bảng thành phần không ô trống |
| 8 | Cổng G0: anh duyệt, gửi nhóm xem trong 24 giờ, không ai phản đối thì đóng băng | Đầu file ghi "v1.0, frozen" kèm ngày |

## T1. EERD

Từ Thứ Hai 5/10 đến Thứ Năm 8/10 (cổng G1 dời từ Thứ Tư 7/10 sang Thứ Năm 8/10 theo chốt của nhóm ngày 7/10). Đầu vào là từ điển v1.0, `~/Downloads/lab2-eerd.drawio`, slide `~/Downloads/2B_EERD.pdf`. Đầu ra là `docs/eerd/eerd-u0.drawio`, các hình xuất và `tools/kiem_tra_nhat_quan.py`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Trích style từ lab2-eerd.drawio thành bảng tra. Thực thể thường là hình chữ nhật; thực thể yếu `shape=ext;double=1`; quan hệ định danh `rhombus;double=1`; thuộc tính đa trị là ellipse đôi; thuộc tính dẫn xuất là ellipse `dashed=1`; khóa gạch chân bằng `fontStyle=4`; tham gia toàn phần `shape=link`; chuyên biệt hóa là vòng tròn chữ o kèm ký hiệu tập con. Tìm trong file mẫu cách vẽ khóa riêng phần (gạch chân nét đứt) | Bảng tra đủ ký hiệu, mỗi ký hiệu trỏ được về một hình trong file mẫu |
| 2 | Chốt bố cục theo bản đồ trong kien-truc-U0.html (nay ở `docs/archive/`): cụm Tài khoản bên trái, cụm Danh mục và khóa học ở giữa, cụm Quiz bên phải, cụm Học tập và tương tác phía dưới, đặt thực thể theo lưới để đường nối ít cắt nhau | Anh duyệt khung bố cục chỉ gồm hộp và hình thoi |
| 3 | Vẽ cụm 1: USER_ACCOUNT, LEARNER, INSTRUCTOR, ADMINISTRATOR, chuyên biệt hóa giao nhau toàn phần, INSTRUCTOR_APPLICATION, SUBMITS, DECIDES. Xuất PNG gửi anh | Anh duyệt cụm 1 |
| 4 | Vẽ cụm 2: CATEGORY với HAS_SUBCATEGORY ghi vai trò ParentCategory và Subcategory, TOPIC, COURSE với hai thuộc tính đa trị và AverageRating dẫn xuất, MODULE, LESSON, PUBLICATION_REVIEW, CLASSIFIES, TAGGED_WITH, TEACHES, HAS_MODULE, HAS_LESSON, UNDERGOES, EVALUATES | Anh duyệt cụm 2 |
| 5 | Vẽ cụm 3: QUIZ, QUIZ_QUESTION, ANSWER_OPTION, QUIZ_ATTEMPT, HAS_QUIZ, HAS_QUESTION, HAS_OPTION, ATTEMPT_OF, SELECTS, RELATES_TO | Anh duyệt cụm 3 |
| 6 | Vẽ cụm 4: ENROLLMENT, COURSE_QUESTION, QUESTION_REPLY, COURSE_REVIEW, ENROLLS, GRANTS, LESSON_PROGRESS, TAKES, ASKS, CONCERNS, HAS_REPLY, WRITES, RATES | Anh duyệt cụm 4 |
| 7 | Thêm chế độ eerd vào `tools/kiem_tra_nhat_quan.py` (script đã có từ T0): đọc các bảng trong data-dictionary.md, đọc nhãn mọi ô trong file .drawio (XML không nén), in ra tên có trong từ điển mà thiếu trên hình và tên có trên hình mà không có trong từ điển, đếm số thực thể yếu, hình thoi đôi, ellipse đôi, ellipse nét đứt | Script báo 0 tên lệch, các con số khớp bước 7 của T0 |
| 8 | Xuất hình bằng `/Applications/draw.io.app/Contents/MacOS/draw.io -x -f svg -o docs/eerd/eerd-u0.svg docs/eerd/eerd-u0.drawio`, làm tương tự với `-f png --scale 3` và `-f pdf`. Mở bản PDF khổ A4 ngang ở zoom 100%. Nếu không đọc được tên thuộc tính thì giữ một trang tổng chỉ có thực thể và quan hệ, thêm bốn trang con mỗi trang một cụm đủ thuộc tính | Hình đọc được trên A4 |
| 9 | Cổng G1: rà bảng thành phần bắt buộc, so ký hiệu với slide 2B, anh duyệt, một thành viên không vẽ xem lại | Ghi Xong vào bảng Tiến độ |

## T2. 1.2.1 và 1.2.2

Từ Thứ Hai 5/10 đến Thứ Tư 7/10, chạy song song với T1. Đầu vào là từ điển v1.0, phần 1.2.1 và 1.2.2 trong U0-theo-mau-DOC.docx (lấy nội dung, nay ở `docs/archive/`), đoạn mô tả cơ sở dữ liệu COMPANY trong slide (lấy văn phong). Đầu ra là `docs/report/1-2-proposed-system.md`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết 1.2.1 thành khoảng sáu đến tám đoạn: tổng quan hệ thống; ba điểm khác Udemy kèm lý do; các tính năng ngoài phạm vi; bốn loại người dùng, trong đó nói rõ Visitor không có tài khoản nên không được lưu, một tài khoản giữ được nhiều vai, admin ẩn nội dung bằng cách đổi Status; bảy nhóm chức năng chính | Không còn tiêu đề con A, B và các dòng nhãn |
| 2 | Viết 1.2.2 theo bốn cụm như T1, mỗi thực thể một đoạn theo mẫu COMPANY: thực thể đại diện cho gì, khóa, các thuộc tính (nói rõ cái nào phức hợp, đa trị, dẫn xuất và dẫn xuất từ đâu), rồi các quan hệ nói bằng lời cả tỉ số lẫn ràng buộc tham gia, ví dụ "Each course must belong to exactly one category, while a category may classify many courses" | 19 đoạn, mỗi quan hệ trong từ điển được nhắc ít nhất một lần |
| 3 | Lớp con chỉ nói thừa kế khóa của USER_ACCOUNT, không có khóa riêng; không nhắc khóa ngoại như thuộc tính; quan hệ đệ quy nêu tên vai trò; quan hệ N:M nêu thuộc tính của quan hệ | Khớp dòng 2 của checklist trong bai-hoc-tu-bai-mau-9-diem.md |
| 4 | Thêm hai câu về đơn giản hóa: AverageRating là trung bình đơn giản; DateOfBirth được lưu để thực thi luật đủ 18 tuổi | Có hai câu |
| 5 | Chạy kiem_tra_nhat_quan.py trên file văn bản: mọi tên viết hoa nối gạch dưới và mọi tên PascalCase phải có trong từ điển | 0 tên lạ |
| 6 | Thêm vào script phần soát hình thức: không dòng nào bắt đầu bằng ký hiệu danh sách hay số thứ tự, không có ký tự kẻ bảng, không có em dash hay en dash | Script báo sạch |
| 7 | Cổng G2: anh duyệt rồi chép vào DOC mục 1.2.1 và 1.2.2 | DOC đã cập nhật |

## T3. Hoàn thiện 1.1

Từ Thứ Hai 5/10 đến Thứ Năm 8/10, anh phụ trách. Đầu vào là Claude Doc bản nháp 1.1, ảnh ở `docs/report/figures/` và từ điển. Đầu ra là mục 1.1 hoàn chỉnh trong DOC. Từ 9/10 bản làm việc là `docs/report/1-1-reference-systems.md` (chuyển từ Claude Doc rev 64); Claude Doc giữ nguyên làm bản cũ.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Bỏ phần Coursera (ba hình coursera-*.png đã dời sang `docs/archive/figures-coursera/` ngày 6/10); giữ freeCodeCamp thành một đoạn ngắn làm bằng chứng cho mô hình miễn phí sống nhờ quyên góp; đánh số lại hình | Không còn nhắc Coursera |
| 2 | Thêm đoạn cuối 1.1 nói hệ thống đề xuất khác Udemy ở ba điểm, và nói rõ các tính năng thấy trong các hình về giá, giỏ hàng, coupon, hoàn tiền, chia doanh thu, chứng chỉ, quyên góp đều nằm ngoài phạm vi | Hình nào có tính năng ngoài phạm vi cũng được nhắc tới |
| 3 | Sửa câu "video content only" cho đúng nguồn [20] | Câu khớp nguồn |
| 4 | Cập nhật bảng truy vết 1.1.4 (nay là 1.1.3): mỗi dòng trỏ tới thực thể hoặc thuộc tính có thật trong từ điển, dòng nào thuộc phần bị bỏ thì ghi Out of scope | Tên trong bảng khớp từ điển |
| 5 | Xử lý 8 màn hình chỉ chụp được khi đăng nhập: anh tự chụp bằng tài khoản của mình, hoặc bỏ và thay bằng ảnh trang trợ giúp. Cập nhật 9/10: ba màn hình nên bỏ vì thuộc phần đã bỏ (giỏ hàng, lịch sử mua có nút hoàn tiền, quiz chấm điểm của Coursera), còn năm màn hình ở bảng dưới | Không còn chỗ trống chờ hình |
| 6 | Cổng G3: một thành viên khác đọc 1.1 đối chiếu với 1.2.1 | DOC đã cập nhật |

Năm màn hình còn lại của bước 5. Giữ thanh địa chỉ, cắt đúng vùng ghi trong bảng, lưu vào `docs/report/figures/` rồi thêm hình và chú thích vào `1-1-reference-systems.md` (script ghép tự soát số hình). Câu "Figures 1 to 16 were captured from Udemy on 1 October 2026 without signing in" phải sửa theo khi thêm ảnh chụp lúc đăng nhập.

| # | Màn hình | Cách chụp | Làm bằng chứng cho dòng của 1.1.3 | Mức cần |
| --- | --- | --- | --- | --- |
| 1 | Trình phát của một khóa miễn phí: thanh curriculum có dấu hoàn thành, không có tab Q&A | Ghi danh vào một khóa miễn phí bất kỳ | 15, 18 | Nên có |
| 2 | Trang My learning có thanh tiến độ của các khóa đã ghi danh | Mở My learning sau khi ghi danh | 15 (ProgressPercentage) | Nên có |
| 3 | Trình soạn curriculum với nút "+ Curriculum item" và các loại Lecture, Quiz | Teach on Udemy, tạo một khóa nháp | 10 | Nên có |
| 4 | Trình soạn câu hỏi quiz có Multiple Choice và Multiple Selection | Cùng khóa nháp, thêm một quiz | 13 | Nên có |
| 5 | Trình phát của khóa trả phí có tab Q&A và lời mời đánh giá | Chỉ khi một thành viên đã có khóa trả phí | 16, 17 | Tùy chọn |

## T4. 1.3 Ràng buộc ngữ nghĩa

Từ Thứ Năm 8/10 đến Thứ Sáu 9/10, cần G1. Đầu vào là 28 ứng viên trong thiet-ke-U0.md, EERD đã qua G1 và từ điển. Đầu ra là `docs/report/1-3-semantic-constraints.md`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Lọc 28 ứng viên bằng ba câu hỏi: EERD đã vẽ được chưa (tham gia toàn phần, tỉ số, khóa); có dựa trên thuộc tính dẫn xuất không; có dùng thuộc tính không có trong từ điển không. Một câu trả lời có là loại. Ràng buộc tuổi phải viết bằng DateOfBirth và CreatedAt, không dùng Age | Bảng lọc 28 dòng có cột lý do |
| 2 | Chọn 15 ràng buộc, mỗi cụm ít nhất ba. Ưu tiên ràng buộc có nguồn Udemy và ràng buộc liên bảng hơn ràng buộc chỉ trên một cột | Danh sách 15 mã |
| 3 | Viết mỗi ràng buộc thành một đoạn tiếng Anh bắt đầu bằng mã từ C01 đến C15, dùng "must" hoặc "must not", nêu đúng tên thực thể và thuộc tính, kèm nửa câu lý do nghiệp vụ hoặc nguồn | 15 đoạn |
| 4 | Ghi vào từ điển (không đưa vào báo cáo) cách cài từng ràng buộc ở BTL2: CHECK, UNIQUE, trigger hay thủ tục | Cột cách cài đủ 15 dòng |
| 5 | Chạy script trên file 1.3: tên có trong từ điển, không bullet, không dash | Script báo sạch |
| 6 | Cổng G4: anh duyệt rồi chép vào DOC | DOC đã cập nhật |

## T5. Mapping sang lược đồ quan hệ

Từ Thứ Năm 8/10 đến CN 11/10, cần G1. Đầu vào là EERD, từ điển, slide `~/Downloads/3A_RelationalDataModelAndRelationalMapping.pdf` và `~/Downloads/lab3-relational.drawio`. Đầu ra là `docs/mapping/mapping.md`, `schema-u0.drawio` kèm hình xuất, `schema-check.sql`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Step 1 của slide, thực thể mạnh: 12 bảng, khóa chính là khóa của thực thể, FullName tách thành FirstName và LastName, không tạo cột cho thuộc tính dẫn xuất nếu Q3 chốt như đề xuất | 12 bảng |
| 2 | Step 2, thực thể yếu: MODULE(CourseID, ModuleNo), QUIZ_QUESTION(QuizID, QuestionNo), ANSWER_OPTION(QuizID, QuestionNo, OptionNo), QUESTION_REPLY(QuestionID, ReplyNo), khóa chính ghép gồm khóa của chủ | 4 bảng |
| 3 | Step 3, quan hệ 1:1: RATES thành khóa ngoại EnrollmentID có UNIQUE và NOT NULL trong COURSE_REVIEW, vì COURSE_REVIEW tham gia toàn phần | Không sinh bảng mới |
| 4 | Step 4, quan hệ 1:N: 20 quan hệ thành khóa ngoại ở phía N. LESSON và QUIZ giữ cặp CourseID, ModuleNo trỏ tới MODULE. Khóa ngoại cho phép rỗng khi thực thể phía N tham gia bán phần (ParentCategoryID, DECIDES, EVALUATES, RELATES_TO, CONCERNS) | Mỗi quan hệ 1:N có đúng một khóa ngoại |
| 5 | Step 5, quan hệ N:M: TEACHES(InstructorID, CourseID, AssignedAt, IsOwner, IsVisible), TAGGED_WITH(TopicID, CourseID, IsPrimary), LESSON_PROGRESS(EnrollmentID, LessonID, CompletionStatus, LastPositionSeconds, CompletedAt), SELECTS(AttemptID, QuizID, QuestionNo, OptionNo) | 4 bảng |
| 6 | Step 6, thuộc tính đa trị: COURSE_LEARNING_OUTCOME(CourseID, LearningOutcome), COURSE_REQUIREMENT(CourseID, Requirement) | 2 bảng, chỉ tính 1 |
| 7 | Step 7 và Step 9: U0 không có quan hệ bậc ba và không có union type, ghi một câu cho mỗi bước | Có ghi chú |
| 8 | Step 8, chuyên biệt hóa giao nhau toàn phần: chọn Option 8A, thêm ba bảng LEARNER, INSTRUCTOR, ADMINISTRATOR có khóa chính UserID đồng thời là khóa ngoại tới USER_ACCOUNT. Lý do: chuyên biệt hóa giao nhau nên không dùng được 8C, và mỗi lớp con có thuộc tính riêng lẫn quan hệ riêng nên cần bảng riêng | 3 bảng, lý do hai câu |
| 9 | Lập bảng truy vết (phần tử EERD, step ánh xạ, bảng hoặc cột kết quả) và đoạn biện luận đếm bảng: 25 bảng, 24 được tính gồm 12 thực thể mạnh, 3 lớp con, 4 thực thể yếu, 4 quan hệ N:M, 1 bảng đa trị. Chạy script so tên bảng và cột với từ điển | Script sạch, tổng là 24 |
| 10 | Viết schema-check.sql gồm CREATE TABLE cho 25 bảng với PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL. Chạy `python3 -c "import sqlite3; c=sqlite3.connect(':memory:'); c.execute('PRAGMA foreign_keys=ON'); c.executescript(open('docs/mapping/schema-check.sql').read())"`, rồi chèn một chuỗi dữ liệu mẫu đi từ USER_ACCOUNT tới SELECTS, và thử chèn một dòng sai khóa ngoại | Tạo bảng không lỗi, chuỗi mẫu chèn được, dòng sai bị từ chối |
| 11 | Vẽ lược đồ trong schema-u0.drawio theo kiểu lab3-relational.drawio: mỗi bảng một hàng, gạch chân khóa chính, mũi tên từ khóa ngoại về khóa chính. Xuất SVG, PNG, PDF như T1 bước 8 | Số mũi tên bằng số khóa ngoại trong schema-check.sql |
| 12 | Cổng G5: một thành viên không làm mapping đếm lại bảng và mũi tên | Ghi Xong vào bảng Tiến độ |

## T6. Ghép báo cáo

Từ Thứ Hai 12/10 đến Thứ Ba 13/10, cần G2, G3, G4, G5. Đầu ra là bản ghép đầy đủ và PDF nháp.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Dựng khung theo đánh số của đề: trang bìa (môn học, nhóm 5, họ tên và MSSV, giảng viên), mục lục, phần Introduction ngắn (lý do chọn đề, mục tiêu, bảng phân công), Part 1 gồm 1.1, 1.2.1, 1.2.2, 1.3, Part 2 là EERD, Part 3 là lược đồ quan hệ, cuối cùng là References | Khung đủ mục |
| 2 | Chép nội dung đã qua cổng, nhúng hình EERD và lược đồ (dùng trang xoay ngang nếu cần), đánh số và chú thích hình bằng tiếng Anh | Mọi hình có chú thích đúng nội dung |
| 3 | Thêm footer, số trang, tên tài liệu thống nhất | Kiểm tra bằng mắt |
| 4 | Cổng G6: xuất PDF nháp v0.9 gửi cả nhóm | Cả nhóm nhận bản nháp |

## T7. Rà chéo và sửa

Từ Thứ Tư 14/10 đến Thứ Sáu 16/10, cả nhóm.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Phân người rà sao cho người rà không phải người viết phần đó | Có bảng phân rà |
| 2 | Chạy lại script trên văn bản cuối (xuất DOC ra text) so với từ điển, EERD và lược đồ | 0 tên lệch |
| 3 | Rà 13 dòng checklist trong `docs/research/bai-hoc-tu-bai-mau-9-diem.md`, 6 mục rubric, 4 ràng buộc hình thức và bảng thành phần EERD | Mỗi dòng có tên người xác nhận |
| 4 | Đọc 1.2.2 song song với EERD: mỗi câu phải chỉ được vào một phần tử trên hình, mỗi phần tử trên hình phải có câu nói tới | Không câu nào và không phần tử nào bị lẻ |
| 5 | Sửa theo Quy tắc thay đổi bên dưới | Không còn mục mở |

## T8. Xuất PDF và nộp

Thứ Bảy 17/10, anh phụ trách.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Xuất PDF cuối, mở trên một máy khác, kiểm tra hình có nét, phông chữ, mục lục, số trang | PDF đạt |
| 2 | Đặt tên file theo quy ước lớp (hỏi giảng viên nếu chưa có), nộp trên LMS và chụp màn hình xác nhận | Có ảnh xác nhận |
| 3 | Lưu bản đã nộp vào `docs/report/` | Có file |

Chuẩn bị thuyết trình Lab tuần 3 diễn ra sau khi nộp, sẽ lập kế hoạch riêng.

## Quyết định cần chốt sớm

| Mã | Câu hỏi | Hạn | Đề xuất | Trạng thái |
| --- | --- | --- | --- | --- |
| Q1 | Ghép PDF bằng công cụ gì | Thứ Ba 6/10 | Google Docs (DOC trên Drive) vì cả nhóm đang làm ở đó; hình EERD lấy `docs/eerd/export/eerd-u0.png` (3x, dựng từ PDF) hoặc các trang của `eerd-u0-a4.pdf`, trang EERD xoay ngang. Phương án khác là markdown trong repo dựng bằng pandoc và XeLaTeX: hình vector, mục lục tự động, nhưng chỉ anh sửa được. Lưu ý: pandoc trong /opt/anaconda3 là bản x86 nên không chạy trên máy này, chọn phương án này thì phải cài pandoc bản Apple Silicon. Cập nhật 9/10: phương án markdown đã chạy được mà không cần pandoc, `tools/ghep_bao_cao.py` dựng PDF bằng Chrome headless và dán hình vector vào trang riêng; bản nháp 33 trang có mục lục số trang và bookmark. Chọn Google Docs thì vẫn chép được từ các file .md | Chốt trên thực tế từ 10/10: Overleaf, dự án CO2014_Assignment1_Group5 do anh dựng; `xuat_latex.py` sinh LaTeX và `day_len_overleaf.py` đẩy lên |
| Q2 | Phân công năm người theo task | Thứ Ba 6/10 | Anh tích hợp và làm T3. T1, T2, T4, T5 mỗi task có một thành viên đứng tên làm cùng Claude. T7 xoay vòng người rà | Chưa chốt, quá hạn; cần để viết bảng Task Assignment của phần mở đầu |
| Q3 | Quy tắc thuộc tính dẫn xuất khi mapping | Trong T0 | Đã chốt ở G0 ngày 5/10: không lưu cột dẫn xuất, BTL2 tính bằng view | Đã chốt |
| Q4 | Có dùng git cho thư mục dự án không | CN 4/10 | Có, để giữ lịch sử từ điển, EERD và lược đồ | Đã chốt ngày 9/10: tạm thời không dùng. Lịch sử vẫn giữ bằng Changelog của từ điển, Nhật ký này và `docs/archive/` |

## Quy tắc thay đổi sau G0

Từ điển là nguồn duy nhất. Muốn đổi bất kỳ tên, thuộc tính, quan hệ hay ràng buộc tham gia nào thì sửa data-dictionary.md trước, tăng số phiên bản và ghi một dòng vào mục Changelog của từ điển, rồi mới sửa lần lượt EERD, 1.2.2, 1.3, lược đồ, sau cùng chạy lại script. Không ai sửa thẳng hình hay văn bản mà bỏ qua từ điển.

Sau G5 (CN 11/10) chỉ nhận thay đổi để sửa lỗi, không nhận thay đổi thiết kế.

## Nhật ký thực hiện

| Ngày | Task | Ghi chép |
| --- | --- | --- |
| 4/10 | T0 | Đã có `docs/design/data-dictionary.md` v1.0 nháp. `python3 tools/kiem_tra_nhat_quan.py tu-dien` báo sạch: 19 thực thể, 25 quan hệ, 102 thuộc tính, mọi con số khớp U0. Đã thử cài 5 lỗi giả vào bản sao, script bắt đủ cả 5 |
| 4/10 | T0 | Quyết định lệch kế hoạch: viết script ngay ở T0 thay vì T1 để có cách kiểm tra từ điển; COURSE.Status thêm Needs Fixes; ENROLLMENT.Status dùng Withdrawn thay Archived; CompletionStatus bỏ Not Started; thêm ba ứng viên ràng buộc C29 đến C31. Tất cả nằm trong bảng "Việc cần duyệt ở G0" của từ điển |
| 4/10 | T0 | Đăng bản HTML của từ điển để gửi nhóm qua Discord: https://claude.ai/artifact/YESzpuD54FMXcnF4uugSWE, dựng bằng `python3 tools/xuat_tu_dien_html.py` (sửa từ điển thì chạy lại rồi đăng lại cùng file) |
| 5/10 | T0 | Nhóm duyệt G0, chấp nhận cả chín điểm. Từ điển ghi "v1.0, frozen ngày 5/10/2026", Changelog thêm dòng v1.0, HTML dựng lại. `kiem_tra_nhat_quan.py tu-dien` vẫn sạch |
| 5/10 | T1 | Bước 1 xong: bảng tra ở `docs/eerd/ky-hieu.md`; lab2 không có mẫu cho tên vai trò và quan hệ 1:1 nên bảng ghi cách vẽ riêng, chờ so slide 2B ở G1 |
| 5/10 | T1 | Quyết định lệch kế hoạch: không vẽ tay từng cụm mà sinh .drawio bằng `tools/ve_eerd.py` đọc thẳng từ điển, để tên trên hình không thể lệch từ điển. Cái giá: sửa tay trong draw.io sẽ bị ghi đè khi chạy lại script, nên mọi chỉnh vị trí phải sửa trong script |
| 5/10 | T1 | Bước 2 chờ duyệt: khung `docs/eerd/khung-bo-cuc.png`, 0 đường cắt nhau. Lệch kế hoạch: cụm Quiz nằm trong tứ giác COURSE, MODULE, LESSON, ENROLLMENT thay vì sát lề phải, vì QUIZ_ATTEMPT nối ENROLLMENT và QUIZ_QUESTION nối LESSON; đặt ở lề phải thì TAKES buộc phải cắt ít nhất một đường. Khung có sẵn tỉ số, tham gia và chuyên biệt hóa vì đều đọc từ từ điển |
| 5/10 | T1 | Theo yêu cầu của anh, đối chiếu ký hiệu với slide 2A, 2B, giáo trình Elmasri và SAMPLE; `docs/eerd/ky-hieu.md` giờ dẫn nguồn slide cho từng ký hiệu. Sửa một chỗ: HAS_SUBCATEGORY vẽ như SUPERVISION ở slide 2A trang 15 (hai cạnh thẳng tới hai góc hình thoi, tên vai trò chữ thường bên ngoài cạnh) thay cho cạnh đi vòng và chữ nghiêng. Giữ nền trắng như SAMPLE và lab2 |
| 6/10 | T1 | Nhóm duyệt khung bố cục (bước 2) |
| 6/10 | T1 | Bước 3 đến 6 xong trong một lượt: `ve_eerd.py` đọc bảng thuộc tính của từ điển và tự đặt 102 ellipse, mỗi ellipse thử mọi góc và khoảng cách quanh thực thể chủ, bỏ chỗ đè lên hình, nét hay nhãn và chỗ có nét nối cắt nét khác, rồi chọn chỗ thoáng nhất (`tools/hinh_hoc.py`). Trang EERD giãn khung đã duyệt 1.4 lần theo cả hai chiều; 1.35 là không đủ chỗ cho 12 thuộc tính của COURSE. Kết quả 0 chồng lấn, 0 nét cắt nhau. Khung đã duyệt giữ nguyên ở trang Frame. Sửa thêm một nhãn tỉ số của TAGGED_WITH và một của CONCERNS đang chạm hình thoi (script tự lật nhãn sang phía bên kia cạnh) |
| 6/10 | T1 | Lệch kế hoạch: duyệt cả bốn cụm một lần ở G1 thay vì duyệt từng cụm, vì script sinh cả trang trong một lần chạy và cụm nào cần chỉnh thì sửa script rồi chạy lại cả trang |
| 6/10 | T1 | Bước 7 xong: `kiem_tra_nhat_quan.py eerd` đọc file .drawio, so tên và loại thực thể, quan hệ, quan hệ định danh, tỉ số, tham gia, tên vai trò, chuyên biệt hóa, tên và loại từng thuộc tính cùng thực thể chủ với từ điển, đếm ký hiệu, rồi dựng lại hình học để soát chồng lấn. Báo sạch. Đã cài 7 lỗi giả vào bản sao (đổi tên thuộc tính, bỏ viền đôi MODULE, bỏ nét đôi GRANTS, đổi nhãn tỉ số, bỏ nét đứt Age, xóa tên vai trò, kéo một ellipse đè lên COURSE), script bắt đủ cả 7 |
| 6/10 | T1 | Bước 8 xong bằng `python3 tools/xuat_eerd.py`. Hình gốc 2228 x 1356 pt; đặt cả sơ đồ lên A4 ngang thì chữ còn 3.3 pt, không đọc được ở zoom 100% nên dùng phương án dự phòng. Lệch kế hoạch ở hai điểm. Thứ nhất, trang tổng giữ đủ thuộc tính thay vì chỉ thực thể và quan hệ, vì đó mới là EERD hoàn chỉnh, lại là vector nên phóng to vẫn nét. Thứ hai, bốn trang con là bốn góc phóng to của cùng hình (chữ khoảng 6.4 pt) thay vì bốn cụm, vì cụm Danh mục và khóa học trải từ MODULE ở mép trên tới LESSON ở mép dưới nên cắt theo cụm thì trang nào cũng gần bằng cả hình. PNG của draw.io ở `--scale 3` bị cụt nửa dưới nên PNG dựng lại từ bản PDF |
| 6/10 | T2 | Bước 1 đến 4 xong: `docs/report/1-2-proposed-system.md`, 1.2.1 bảy đoạn (tổng quan, ba điểm khác Udemy, ngoài phạm vi, bốn loại người dùng, vai không loại trừ nhau và việc ẩn chỉ đổi Status, bảy nhóm chức năng chia hai đoạn), 1.2.2 một đoạn mở và 19 đoạn thực thể, khoảng 2150 từ. Mỗi quan hệ nêu tên, tỉ số và tham gia hai phía bằng lời; đã đối chiếu tay cả 25 quan hệ với cột Participation của từ điển. Thứ tự đoạn theo bốn cụm của từ điển, nên QUIZ_ATTEMPT nhắc tới ENROLLMENT trước khi ENROLLMENT được mô tả |
| 6/10 | T2 | Bước 5 và 6 xong: `kiem_tra_nhat_quan.py van-ban` soát tên (chữ hoa nối gạch dưới phải là thực thể hoặc quan hệ, PascalCase phải là thuộc tính hoặc vai trò), độ phủ (mọi thực thể, quan hệ, và mỗi thuộc tính nằm chung đoạn với chủ của nó) và hình thức (bullet, bảng, em dash, en dash, dòng nhãn). Báo sạch. Đã cài 7 lỗi giả, script bắt đủ cả 7. Chờ G2: anh duyệt rồi chép vào DOC |
| 6/10 | Chung | Dọn thư mục theo yêu cầu của anh. Đề và SAMPLE.pdf dời vào `materials/`; bản cũ (dictionary 1.1, dictionary 1.2 hướng B, kien-truc-U0.docx và .html, U0-theo-mau-DOC.docx, khung-bo-cuc.png, ba ảnh Coursera) dời vào `docs/archive/` kèm README; hình xuất của EERD dời vào `docs/eerd/export/`; xóa ba file .DS_Store; thêm README ở gốc. Đường dẫn trong nhật ký phía trên là đường dẫn lúc ghi. Từ điển v1.0 không bị sửa. Chạy lại cả chuỗi script, tất cả báo sạch, trang HTML của từ điển không đổi |
| 7/10 | T1 | Lệch kế hoạch: nhóm chốt đóng cổng G1 (EERD) vào Thứ Năm 8/10 thay vì Thứ Tư 7/10. T4 và T5 bắt đầu ngay sau G1 trong ngày Thứ Năm, hạn G4 (Thứ Sáu 9/10) và G5 (CN 11/10) giữ nguyên nên hai task mất nửa ngày đến một ngày đệm. G2 vẫn hạn Thứ Tư 7/10 |
| 9/10 | T1 | Anh báo nhóm đã chốt EERD: cổng G1 qua, không yêu cầu sửa. Trước khi mở T4 và T5 đã chạy lại ba chế độ kiểm tra (tu-dien, eerd, van-ban), cả ba báo sạch, file .drawio không bị sửa tay từ 6/10 |
| 9/10 | T4 | Bước 1 đến 5 xong. Bảng lọc ở `docs/design/rang-buoc-ngu-nghia.md`; 1.3 tiếng Anh ở `docs/report/1-3-semantic-constraints.md`, 15 ràng buộc, mỗi cụm ít nhất ba, tám ràng buộc có nguồn Udemy. Lệch kế hoạch ở bốn điểm. Thứ nhất, lọc 32 ứng viên chứ không phải 28: ba ứng viên C29 đến C31 từ mục 8 của từ điển và một ứng viên mới N1 (chỉ ghi danh vào khóa Live, 1.2.1 đã nói mà chưa ứng viên nào giữ). Thứ hai, ba ứng viên gửi duyệt C07, C08, C09 gộp thành một mã C05 vì cùng một danh sách điều kiện và cài bằng một trigger. Thứ ba, ứng viên C11 sửa từ "Multiple Selection có ít nhất một đáp án đúng" thành "ít nhất hai" theo nguồn [14]. Thứ tư, câu hỏi lọc 1 hiểu rộng: giới hạn số lượng trên một quan hệ vẽ được bằng ký hiệu (min, max) của slide 2A trang 63, nên C12 (tối đa 15 lựa chọn) bị loại |
| 9/10 | T4 | Bước 4: từ điển lên v1.1, chỉ thêm mục 9 (mã, tên dùng trong từng đoạn, cách cài ở BTL2), không đổi tên hay cấu trúc nên EERD và 1.2 không phải sửa. Trang HTML của từ điển dựng lại, ô phiên bản giờ đọc từ file thay vì viết cứng, chưa đăng lại. Số nguồn [n] đối chiếu với danh mục 48 nguồn của bản nháp 1.1, khớp cả chín số được trích. Bước 5: thêm chế độ `kiem_tra_nhat_quan.py rang-buoc` (chạy phần soát của van-ban, rồi soát mã liền mạch và khớp mục 9, chữ must, không thuộc tính dẫn xuất, thuộc tính đúng chủ, tên khớp cột Elements). Báo sạch; đã cài 12 lỗi giả, bắt đủ cả 12. Chờ G4 |
| 9/10 | T5 | Bước 1 đến 11 xong, chờ G5. `docs/mapping/mapping.md` viết tiếng Anh để chép thẳng vào báo cáo: chín bước, bảng 16 quan hệ 1:N, bảng truy vết 48 dòng, biện luận đếm bảng (25 bảng, 24 được tính). `schema-check.sql` có 25 bảng, 34 khóa ngoại, 2 UNIQUE, 14 CHECK tập giá trị, xếp bảng theo thứ tự để chạy được cả trên MySQL. `sample-data.sql` có 52 dòng qua đủ 25 bảng (thỏa luôn cả 15 ràng buộc của 1.3) và 12 câu sai đều bị SQLite từ chối |
| 9/10 | T5 | Lệch kế hoạch ở bốn điểm. Thứ nhất, SQL thêm CHECK cho mọi tập giá trị ở mục 4 của từ điển, ngoài PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL như kế hoạch, vì đó là miền giá trị của lược đồ và BTL2 cần sẵn. Thứ hai, hình lược đồ không vẽ tay mà sinh bằng `tools/ve_luoc_do.py` đọc thẳng file SQL, nên hình không thể lệch lược đồ; kiểu vẽ theo lab3 (ô cao 26, rộng 7.2 điểm mỗi ký tự cộng 18, ngoặc cho khóa ngoại nhiều cột). Thứ ba, thứ tự bảng trên hình đặt cụm học tập trước cụm quiz, khác thứ tự cụm của EERD, vì thử năm cách xếp thì cách này ít chỗ mũi tên cắt nhau nhất (16 trên 34 mũi tên, cách giữ thứ tự EERD là 20; để so sánh, bài 6 của lab3 có 20 chỗ cắt trên 15 mũi tên). Thứ tư, hình dọc nên bản A4 là ba trang dọc (cả lược đồ chữ 4.6 pt, hai nửa chữ 6.4 pt như các góc của EERD) |
| 9/10 | T5 | Thêm chế độ `kiem_tra_nhat_quan.py luoc-do`: tự suy lược đồ mong đợi từ từ điển theo các bước của slide 3A rồi so với lược đồ SQLite dựng từ file SQL (bảng, cột, kiểu, NOT NULL, khóa chính, khóa ngoại, UNIQUE, CHECK, thứ tự tạo bảng), nạp dữ liệu mẫu, so hình với SQL bằng hình học (không dựa vào id), soát `mapping.md` (tên, bảng truy vết, bảng 1:N, dòng tổng). Đã cài 33 lỗi giả (14 ở SQL và dữ liệu, 9 ở hình, 10 ở văn bản), bắt đủ cả 33; một lỗi giả làm lộ lỗi thật của script (câu sai hỏng vì lý do khác làm script dừng giữa chừng), đã sửa. `xuat_eerd.py` thêm tham số nguồn để dùng lại cho lược đồ, xuất lại EERD vẫn như cũ |
| 9/10 | T4, T5 | Rà soát độc lập (một agent đọc toàn bộ T4, T5 đối chiếu slide 2A, 3A, bài học từ bài mẫu và nguồn [n]): không lỗi Critical. Đã sửa: C09 chỉ áp cho câu hỏi đã có lựa chọn, vì viết cho mọi câu hỏi thì thành tham gia toàn phần, trái với HAS_OPTION bán phần đã chốt ở G0; C15 viết là cách đơn giản hóa quyền Q&A của Udemy (Udemy còn có trợ giảng không hiển thị) và chỉ kiểm lúc viết; C14 viết thành điều kiện thường trực; C05, C06 và câu mở 1.3 sửa chữ. `mapping.md`: biện luận đếm bảng nói thêm vì sao bảng thực thể yếu và USER_ACCOUNT được tính, lý do ở Step 4 dùng đúng tiêu chí của slide (tránh quá nhiều NULL), Step 8 thêm hai lý do loại 8B, 8D và nói rõ 8A không tự giữ chuyên biệt hóa toàn phần, nhúng thêm hai nửa phóng to. Hình: đoạn ngang cách mép ngoặc 8 điểm, hai nửa A4 cắt ngay trên tên bảng. Cột Enforcement của C06, C07, C09, C11, C14, C15 phủ thêm thao tác sửa và xóa |
| 9/10 | T5 | Ba phép thử mới viết trước khi sửa và đã thấy hỏng trước: phần soát hình báo 6 chỗ mũi tên chạy sát mép ngoặc, `xuat_luoc_do.py` báo MODULE và ENROLLMENT bị tách tên khỏi hàng ô, `luoc-do` giờ bắt khóa ngoại trỏ sai phía A ngay cả khi từ điển và SQL cùng sai. Sau khi sửa cả ba đều sạch; tổng cộng 46 lỗi giả bị bắt đủ. Hình mới cao hơn (cả lược đồ còn 4.3 pt, hai nửa vẫn 6.4 pt) |
| 9/10 | Chung | Để nhóm quyết ở G4, G5 (chưa làm): thêm C16 "một khóa không có quá một topic IsPrimary và tối đa bốn topic" vì 1.2.1 có nói mà EERD và 1.3 đều chưa giữ; 1.2.1 nên khai báo thêm điểm khác Udemy là practice test có ở mọi khóa miễn phí (Udemy chỉ cho ở khóa có phí); câu "rate a course once for each enrollment" ở 1.2 có thể đổi thành "once per course" cho khớp C13. Trang HTML của từ điển đã dựng lại bản v1.1 nhưng chưa đăng lại |
| 9/10 | T6 | Theo yêu cầu của anh (soạn sẵn bản nháp cho các phần đã xong), dựng bản nháp ghép `docs/report/draft/BTL1-Nhom5-draft.pdf` và `.html`. Viết mới ba file tiếng Anh: `0-front-matter.md` (bìa, Rationale, Objectives, Task Assignment), `2-eerd.md` (Part 2: bố cục, bảng 18 ký hiệu kèm ví dụ, bảng 13 thành phần bắt buộc, năm trang hình), `references.md` (48 nguồn chép từ Claude Doc 1.1 rev 64). 1.2, 1.3 và `mapping.md` ghép nguyên văn, chỉ dời cấp tiêu đề. Hình EERD và lược đồ là trang vector của `eerd-u0-a4.pdf` và `schema-u0-a4.pdf` dán vào trang dành sẵn, số hình tự đánh. Ghi chú nháp tiếng Việt nằm trong khung xanh, chỗ trống tô vàng |
| 9/10 | T6 | Lệch kế hoạch ở ba điểm. Thứ nhất, ghép trước khi G2, G3, G4, G5 qua, vì anh muốn nhóm đọc được cả bài khi duyệt; file nguồn không đổi nên duyệt xong chỉ cần chạy lại script. Thứ hai, 1.1 không ghép mà để khung trống, vì T3 do anh làm và bản nháp còn phần Coursera; danh mục nguồn vẫn ghép vì 1.2 và 1.3 trích [1] đến [25], các số này đứng trước Coursera nên không đổi khi T3 bỏ [26] đến [35]. Thứ ba, Q1 chưa chốt nhưng bản nháp đi theo phương án markdown, in bằng Chrome headless thay cho pandoc (pandoc trên máy là bản x86). Bẫy: Chrome headless trên macOS in xong mà không tự thoát, nên script chờ file PDF đứng yên rồi tự tắt Chrome |
| 9/10 | T6 | `ghep_bao_cao.py` soát hai file viết mới trước khi ghép: tên khớp từ điển (cả tên cột khóa ngoại lấy từ `schema-check.sql`), không dash, không bullet, mỗi dòng của bảng thành phần ở 2.2 khớp tập phần tử và số lượng suy từ từ điển, mười một ví dụ ở bảng ký hiệu đúng loại. Đã cài 9 lỗi giả, bắt đủ cả 9. Năm chế độ của `kiem_tra_nhat_quan.py` chạy lại vẫn sạch. Soát PDF bằng mắt: mục lục khớp bookmark, không còn dấu định vị, 8 trang hình vector, chú thích đúng |
| 9/10 | T3 | Theo yêu cầu của anh, Claude làm bước 1 đến 4. 1.1 chuyển từ Claude Doc (rev 64) sang `docs/report/1-1-reference-systems.md` để ghép và soát được bằng script; Claude Doc không sửa. Bước 1: bỏ mục Coursera, ba hình và mười nguồn [26] đến [35]; freeCodeCamp rút còn một đoạn và hai hình (trang Learn, trang Donate) làm bằng chứng cho mô hình miễn phí sống nhờ quyên góp; bỏ mười nguồn freeCodeCamp không còn được trích, ba nguồn còn lại đánh lại thành [26] đến [28]. Hình Udemy giữ số 1 đến 16 nên các chỗ "Fig. N" trong từ điển không đổi; hình freeCodeCamp thành 17 và 18. Bước 2: mục mới 1.1.4 nêu ba điểm khác Udemy và kể từng tính năng ngoài phạm vi theo số hình (Hình 1, 2, 3, 4, 9, 10, 13, 14, 15, 16, 17, 18), đã đối chiếu bằng mắt từng ảnh. Bước 3: câu "video content only" đổi theo đúng chữ của nguồn [20] (simplified learning experience, không chứng chỉ, không Q&A và tin nhắn), đối chiếu với ảnh `udemy-help-free-course.png`. Bước 4: bảng truy vết thành 1.1.3, 26 dòng, cột Status chỉ nhận Modeled, Changed hoặc Out of scope, mỗi dòng Modeled trỏ tới tên có trong từ điển và mã ràng buộc của 1.3 |
| 9/10 | T3 | Lệch kế hoạch ở hai điểm. Thứ nhất, bảng truy vết đổi từ 1.1.4 thành 1.1.3 vì mục Coursera bị bỏ, và đoạn cuối của bước 2 thành mục riêng 1.1.4. Thứ hai, ngoài các tính năng kế hoạch liệt kê, 1.1.4 nhắc thêm năm tính năng nhỏ của Udemy mà U0 không mô hình (bài tập lập trình và assignment, tin nhắn trực tiếp, trợ giảng, câu hỏi nổi bật, giảng viên trả lời đánh giá). Ba tính năng sau chưa có trong câu ngoài phạm vi của 1.2.1, để nhóm quyết ở G2 có thêm vào 1.2.1 hay không |
| 9/10 | T3 | `ghep_bao_cao.py` soát thêm 1.1: tên và cặp THỰC_THỂ.ThuộcTính khớp từ điển, mọi nguồn [n] được trích ở 1.1, 1.2, 1.3, Part 2, Part 3 đều có trong `references.md` và nguồn nào cũng được trích, số nguồn liền mạch, hình được nhắc đều có, chú thích đánh số đúng thứ tự, cột Status đúng tập giá trị. Đã cài 12 lỗi giả, bắt đủ cả 12. Bản nháp ghép giờ 48 trang, có đủ 1.1 với 18 hình |
| 9/10 | Chung | Anh chốt Q4: tạm thời không dùng git. Không đổi cách làm việc: bản cũ vẫn dời vào `docs/archive/` thay vì xóa, mọi thay đổi từ điển vẫn ghi Changelog |
| 10/10 | T2, T3 | Theo yêu cầu của anh, Claude cài ba skill viết báo cáo (technical-writing, reviewing-technical-prose của riekelt/technical-writer và latex-paper-en của bahayonghang/academic-writing-skills) rồi sửa văn phong 1.1, 1.2.1, 1.2.2 theo các skill đó. Nội dung giữ nguyên: tách mọi câu trên 35 từ, tiêu đề viết hoa kiểu câu, bỏ "simply", tách đoạn COURSE thành hai đoạn (thuộc tính, quan hệ), bỏ cụm "described in Section 1.1" ở câu phạm vi của 1.2.1 vì wishlist và notification không có trong 1.1. Bản cũ ở `docs/archive/`. `kiem_tra_nhat_quan.py van-ban` và `ghep_bao_cao.py` vẫn sạch |
| 10/10 | T6 | Lệch kế hoạch: anh đã dựng dự án Overleaf CO2014_Assignment1_Group5 (main.tex, BTL/, Pics/) nên Claude xuất thêm bản LaTeX; Q1 vẫn chờ anh chốt. `tools/xuat_latex.py` mới sinh `docs/report/overleaf/` theo cấu trúc dự án Overleaf của nhóm (BTL/ chứa 1.1, 1.2.1, 1.2.2 và references dạng thebibliography, Pics/ chứa 18 ảnh); biên dịch thử bằng preamble chép từ main.tex của nhóm: 0 lỗi, 0 overfull, 18 trang. Bản docs là ba Claude Doc: 1.1 https://claude.ai/code/artifact/e72ecc6b-3f86-4d89-aeea-2dea3dcc01a0, 1.2.1 https://claude.ai/code/artifact/5e045533-4bc0-4f12-ac94-6cde2669e752, 1.2.2 https://claude.ai/code/artifact/fc842b9b-da03-45f9-a6f3-238c91a585fa |
| 10/10 | T6 | Theo yêu cầu của anh, bản LaTeX gộp thành một file `docs/report/overleaf/BTL/1-1-to-1-2-2.tex` (1.1, 1.2.1, 1.2.2 và thebibliography 28 nguồn); bốn file tách cũ bị xóa vì script sinh lại được. Biên dịch thử: 0 lỗi, 0 overfull, 18 trang |
| 10/10 | T6 | Theo yêu cầu của anh, cài `ols` (overleaf-sync 1.2.0, bản PyPI đã hỏng với Overleaf nên ghép thêm PR 85 và PR 87 chưa merge, đã đọc hết diff) và viết `tools/day_len_overleaf.py`: chỉ đẩy file .tex, .png trong `docs/report/overleaf/`, không xóa, không ghi đè file có người sửa trên Overleaf. Anh tự đăng nhập; phiên lưu ở `~/.config/overleaf-sync/btl1.olauth`. Lúc kiểm tra thấy anh đã dán bản LaTeX vào `BTL/content_updated.tex` nhưng dự án không biên dịch được (main.tex không nạp longtable) và mục bị đánh số 0.1 (main.tex không có \section trước \input). Lệch kế hoạch: `xuat_latex.py` nay xuất thẳng ra `BTL/content_updated.tex`, bảng truy vết chia ba tabular thay cho longtable, file tự mở "Part 1. Data requirements analysis" và đặt số mục là 1. Đã đẩy lên Overleaf và kiểm lại 19/19 file khớp; biên dịch thử với main.tex thật: 0 lỗi, 0 tràn lề, 22 trang |
| 10/10 | T2, T3, T6 | Anh so với bài mẫu và thấy báo cáo quá dài (1.1 khoảng 2000 từ, 18 hình, 28 nguồn; 1.2.1 825 từ; 1.2.2 2255 từ; bài mẫu 1.1 khoảng 500 từ, 2.2 khoảng 1040 từ, không có danh mục nguồn). Anh chọn: 1.1 gọn khoảng 800 từ, nguồn còn khoảng 10, 1.2 rút khoảng 40%. Kết quả: 1.1 còn 646 từ văn xuôi và 141 từ chú thích, 8 hình, bảng truy vết 13 dòng 4 cột, bỏ mục 1.1.4 vì 1.2.1 đã nói điểm khác và phạm vi; nguồn còn 12, đánh số lại và sửa số trong 1.3 (nội dung 1.3 không đổi); 1.2.1 còn 518 từ, 1.2.2 còn 1262 từ, vẫn đủ tên theo từ điển. Bản trước cất ở `docs/archive/*-2026-10-10-truoc-rut-gon.md`. Anh hỏi đề có bắt trình bày chữ cho EERD không: không, đề chỉ đòi hình rõ, không vẽ tay, không link, khớp Part 1, đủ thành phần, nên Part 2 trên Overleaf chỉ có năm trang hình như bài mẫu. Lệch kế hoạch: bản Overleaf thêm cả 1.3 (vẫn chờ G4) để Part 2 không đứng ngay sau 1.2.2. Đã đẩy lên Overleaf (10/10 file khớp), biên dịch thử với main.tex thật 0 lỗi, 18 trang; ba Claude Doc cập nhật theo bản mới; bản nháp ghép còn 35 trang |
| 10/10 | T6 | Anh nhắc 1.3 không thuộc phần anh và hình EERD trên Overleaf không đọc được chữ. Đã gỡ 1.3 khỏi `content_updated.tex`; thay bằng chỗ chờ `\IfFileExists{BTL/semantic-constraints.tex}`, và tương tự `BTL/part3-mapping.tex` cho Part 3, để bạn phụ trách tạo file là phần đó hiện đúng chỗ. File `1-3-semantic-constraints.md` trong repo chỉ đổi số nguồn theo danh mục 12 nguồn. EERD không bị méo (tỉ lệ giữ nguyên) mà chữ quá nhỏ: 1.7 pt ở trang toàn sơ đồ, 3.6 pt ở bốn góc, vì khung đã giãn 1.4 lần và cách nhúng xoay vào lề chữ của template thu thêm khoảng 40%. Thử thu khung xuống 1.0, 1.1, 1.2 thì COURSE thiếu chỗ cho 3 đến 8 thuộc tính, nên giữ 1.4 và đổi cách trình bày: `xuat_latex.py` sinh `eerd-u0-report.pdf` gồm trang toàn sơ đồ và sáu mảnh (3 cột, 2 hàng) cắt từ `eerd-u0.pdf`, đặt trên trang lề hẹp bằng \newgeometry; chữ trong các mảnh còn 6.7 đến 7 pt. Đã đẩy lên Overleaf, biên dịch với main.tex thật 0 lỗi, 19 trang |
| 10/10 | T6 | Anh muốn có một trang xem toàn bộ EERD. Trang toàn sơ đồ cũ bị xoay ngang, chung trang với tiêu đề, chỉ chiếm khoảng nửa trang (chữ 2.35 pt). Nay Part 2 gồm năm trang ngang: nội dung xoay trong minipage cỡ \textheight x \textwidth và trang gắn /Rotate 90 qua \pdfpageattr (như pdflscape, có kiểm \ifdefined cho máy không phải pdfLaTeX) nên trình xem hiện đứng thẳng. Trang toàn sơ đồ phủ gần hết trang (chữ 3.1 pt, vector nên phóng to vẫn nét), bốn góc chữ khoảng 6 pt; sáu mảnh trước đó gộp lại còn bốn. Đã đẩy lên Overleaf, biên dịch với main.tex thật 0 lỗi, 17 trang |
| 15/10 | T2, T3 | Nhóm 1.3 gửi ba phản hồi trên Google Doc của họ: hỏi lại tập giá trị của QuizType, đổi ngưỡng gửi duyệt thành 15 phút video (Udemy là 30) và giới hạn mỗi câu hỏi tối đa 5 ANSWER_OPTION (Udemy là 15), bỏ ràng buộc tối đa bốn topic. QuizType vẫn là Quiz, Practice Test như từ điển, không đổi gì. 1.2.1 thêm câu nêu hai ngưỡng mới cùng việc không giới hạn số topic (lý do 15 phút do Claude đề xuất, chờ nhóm xác nhận), câu chức năng đổi "up to four topics" thành "mark one of them as primary". Bảng truy vết 1.1.3 đổi mã C0x sang số thứ tự của nhóm (3, 4, 6, 8, 11, 12, 16, 19, 20), dòng 2 bỏ trích ràng buộc vì danh sách của nhóm không có ràng buộc 18 tuổi, câu mở bảng thêm dòng 5, 9, 10. Việc để mở ngày 9/10 về C16 (tối đa bốn topic) coi như đã đóng. Từ điển không đổi vì ba điểm này chưa từng nằm trong từ điển; mục 9 của từ điển vẫn là C01 đến C15, lệch với bản 25 ràng buộc của nhóm. Bản cũ ở `docs/archive/*-2026-10-15-truoc-phan-hoi-1-3.md`. `kiem_tra_nhat_quan.py van-ban` sạch, đã sinh lại `content_updated.tex` và bản nháp ghép, chưa đẩy lên Overleaf |
| 15/10 | T0, T2, T3 | Anh chốt theo ý nhóm 1.3 và bỏ luật đủ 18 tuổi vì có khóa cho trẻ dưới 18. Từ điển lên v1.2: ghi chú DateOfBirth không còn nhắc luật 18 tuổi, mục 9 thêm đoạn nói bản 1.3 chính là Google Doc 25 ràng buộc của nhóm và liệt kê các điểm đã khác (bỏ C01, ngưỡng 15 phút, tối đa 5 ANSWER_OPTION, Multiple Selection ít nhất một đáp án đúng); bảng C01 đến C15 chờ đồng bộ. 1.2.1 thêm câu "Users of any age may register, because some courses are made for children", câu mở bảng 1.1.3 thêm dòng 2. Năm chế độ kiểm tra đều sạch; đã sinh lại `content_updated.tex`, bản nháp ghép và trang HTML của từ điển, đăng lại trang từ điển (bản đang đăng trước đó còn là v1.0), cập nhật hai Claude Doc 1.1 và 1.2.1. Chưa đẩy lên Overleaf |
| 15/10 | T6 | Theo yêu cầu của anh, đã đẩy bản mới lên Overleaf: cập nhật `BTL/content_updated.tex` và `Pics/eerd-u0-report.pdf`, không có xung đột, tải về kiểm lại thấy khớp cả hai. Biên dịch thử với main.tex thật: 0 lỗi, 0 tràn lề, 17 trang. Lần chạy đầu hỏng vì tải zip dự án bị đứt giữa chừng (zip khoảng 10 MB, mất gần 2 phút), nên `day_len_overleaf.py` thêm thử lại tối đa ba lần. Trên Overleaf hiện chỉ có bìa, mục lục, Part 1 từ 1.1 tới 1.2.2, Part 2 và References; chưa có `BTL/semantic-constraints.tex` (1.3), `BTL/part3-mapping.tex` (Part 3) và phần mở đầu (Rationale, Objectives, Task Assignment) |
| 15/10 | T4, T6 | Theo yêu cầu của anh, đưa 1.3 của nhóm lên Overleaf (Part 3 chưa, vì mapping chưa xong). Nguồn mới `docs/report/1-3-semantic-constraints-group.md` chép từ Google Doc của nhóm, giữ nguyên 25 ràng buộc và số thứ tự; mỗi ràng buộc là một đoạn mở bằng số và tên in đậm thay cho danh sách. Sửa chữ bốn chỗ: ràng buộc 19 bỏ câu tiếng Việt còn sót và viết "When QuizType is Quiz" thay cho "ordinary quiz" (tên giá trị theo từ điển); 9 đổi "Multiple-Choice" thành "Multiple Choice" cho khớp tên giá trị; 10 đổi "learner–course pair" thành "pair of learner and course"; 12 đổi "or 5" thành "or 5.0." theo tập giá trị. Ý nghĩa giữ nguyên, kể cả 19 vẫn là "may contain values only when". `xuat_latex.py` sinh thêm `BTL/semantic-constraints.tex` (\subsection có nhãn sec:1-3, đúng tên mà HOOK_13 chờ). Biên dịch với main.tex thật: 0 lỗi, 0 tràn lề, 19 trang, 1.3 nằm ngay sau 1.2.2. Đã đẩy và kiểm lại 2 file (thêm `semantic-constraints.tex`, cập nhật `eerd-u0-report.pdf` vì PDF sinh lại khác byte). Nhóm sửa Google Doc thì phải chép lại vào file markdown rồi chạy lại xuat_latex.py và lệnh đẩy |
| 15/10 | Chung | Theo yêu cầu của anh, viết lại mục Tình hình hiện tại cho ngày 15/10 (thêm cột Trên Overleaf và dòng phần mở đầu), cập nhật trạng thái T2 đến T7 trong bảng Tiến độ, ghi Q1 là đã chốt trên thực tế (Overleaf) và Q2 là quá hạn. Bản trước cất ở `docs/archive/ke-hoach-btl1-2026-10-15-truoc-cap-nhat-tien-do.md` |
| 15/10 | T6 | Theo yêu cầu của anh, đưa phần mở đầu lên Overleaf, bảng phân công để trống chờ anh gửi. `0-front-matter.md`: tách các câu trên 35 từ, đổi câu "three ways" thành "how the proposed system differs from Udemy" vì 1.2.1 nay có thêm đoạn giới hạn riêng, tiêu đề "Task assignment" viết hoa kiểu câu, bìa và bảng phân công điền họ tên, MSSV, lớp CC06, mã môn CO2014 theo bìa trong main.tex (email vẫn trống). `xuat_latex.py` sinh `BTL/introduction.tex` (Introduction và ba mục con không đánh số, có trong mục lục) và thêm chỗ chờ HOOK_INTRO ở đầu `content_updated.tex`, sau đó \clearpage rồi mới tới Part 1; "Section 1.3" giờ thành \ref tới nhãn sec:1-3. Bảng 5 cột chỉnh độ rộng để không tràn lề. Biên dịch với main.tex thật: 0 lỗi, 0 tràn lề, 20 trang. Đẩy và kiểm lại 3 file (thêm `introduction.tex`, cập nhật `content_updated.tex` và `eerd-u0-report.pdf`); lần tải zip đầu bị đứt và cơ chế thử lại đã tự tải lại |
| 15/10 | T5, T6 | Anh báo nhóm đã chốt mapping (file `Part3_Mapping.pdf`, trang 37 đến 46 của bản nháp ngày 9/10) và nhờ đưa vào báo cáo tổng. Chữ trong PDF trùng nguyên văn `docs/mapping/mapping.md`, chỉ khác số trang và số hình, nên T5 ghi Xong và G5 coi như qua. Sửa duy nhất là tiêu đề các mục trong `mapping.md` đổi sang viết hoa kiểu câu cho khớp Part 1 (bản trước ở `docs/archive/mapping-2026-10-15-truoc-dua-len-overleaf.md`). `xuat_luoc_do.py` tách hàm `cut_halves` để `xuat_latex.py` dùng lại; `xuat_latex.py` sinh thêm `BTL/part3-mapping.tex` (Part 3 không đánh số, mười hai mục Step 1 đến Checking the schema có trong mục lục, bảng chia nhiều tabular vì main.tex không có longtable) và `Pics/schema-u0-report.pdf` (cả lược đồ và hai nửa phóng to, vector, trên trang lề hẹp như Part 2). Bản trước của script ở `docs/archive/xuat_latex-2026-10-15-truoc-part3.py`. `kiem_tra_nhat_quan.py luoc-do` sạch. Biên dịch với main.tex thật: 0 lỗi, 0 tràn lề, 30 trang. Đẩy và kiểm lại 3 file (thêm `part3-mapping.tex`, `schema-u0-report.pdf`, cập nhật `eerd-u0-report.pdf` vì PDF sinh lại khác byte), không có xung đột |
| 15/10 | T6 | Theo yêu cầu của anh, mọi bảng trong bản Overleaf đổi sang khung đủ màu đen, và Part 2, Part 3 mỗi phần chỉ còn một hình (bỏ bốn trang góc của EERD và hai trang nửa lược đồ). Đường kẻ trước đây bị xanh vì \arrayrulecolor ở trang bìa của main.tex có hiệu lực cho cả tài liệu, nên mỗi bảng đặt lại màu đen. main.tex không có longtable, nên `xuat_latex.py` sinh mỗi dòng bảng thành một tabular có khung xếp sát nhau: bảng dài ngắt trang giữa hai dòng bất kỳ mà khung vẫn liền, không còn lặp dòng tiêu đề giữa trang. `eerd-u0-report.pdf` và `schema-u0-report.pdf` nay là bản chép nguyên `eerd-u0.pdf` và `schema-u0.pdf`. `mapping.md` bỏ hai dòng hình nửa lược đồ và hai câu nói về chúng (bản trước ở `docs/archive/mapping-2026-10-15-truoc-bo-hinh-phong-to.md`); `kiem_tra_nhat_quan.py luoc-do` vẫn sạch. Biên dịch với main.tex thật: 0 lỗi, 0 tràn lề, 23 trang. Đẩy và kiểm lại 5 file (content_updated, introduction, part3-mapping và hai PDF hình), không có xung đột. Bản nháp markdown `2-eerd.md` vẫn còn câu nói về bốn góc vì không còn là bản chính |
| 15/10 | Chung | Theo yêu cầu của anh, cập nhật mục Tình hình hiện tại và bảng Tiến độ cho tối 15/10: Part 3 trên Overleaf, hình thức bảng và hình đã chốt, bản Overleaf 23 trang, thứ tự việc còn lại (Q2, T7 ngày 16/10, T8 ngày 17/10). Đóng gói lại bộ nhớ của Claude cho dự án |
| 16/10 | T3, T5, T6 | Theo yêu cầu của anh (báo cáo bám rubric của đề, tham khảo bài mẫu), bỏ freeCodeCamp và bỏ các bước ánh xạ. Lệch kế hoạch ở hai điểm: D2 (giữ freeCodeCamp một đoạn ngắn) không còn áp dụng, và Part 3 đổi nội dung sau G5 dù nhóm đã chốt ngày 15/10, anh cần báo bạn phụ trách mapping. 1.1: bỏ mục 1.1.2 freeCodeCamp và Figure 8, câu mở chỉ còn Udemy, bảng truy vết thành 1.1.2; sáu ảnh fcc-*.png dời vào `docs/archive/figures-freecodecamp/`. 1.2.1 bỏ cụm "as on freeCodeCamp"; Rationale bỏ cụm "in the way freeCodeCamp is"; Objectives nói Part 3 trình bày lược đồ và biện luận đếm bảng thay cho chín bước. `mapping.md`: bỏ Step 1 đến Step 9, bảng 1:N, bảng truy vết 48 dòng và mục Checking the schema (đề chỉ ghi "Map to relational database schema", bài mẫu chỉ có một hình); giữ hai đoạn đọc hình (tên cột theo vai trò, thuộc tính dẫn xuất không lưu, FullName tách hai cột) và phần Counting the tables vì đề bắt biện luận bảng lớp con và bảng đa trị; hình dời xuống cuối Part 3 để trang chữ không bị trống nửa trang. `kiem_tra_nhat_quan.py luoc-do` bỏ soát bảng truy vết và bảng 1:N, thêm soát từng dòng bảng đếm và báo lỗi nếu còn mục Step hay Traceability; cài 7 lỗi giả, bắt đủ cả 7. `xuat_latex.py` bỏ độ rộng của hai bảng đã bỏ và phần giãn dòng cho Step 1, đưa Counting the tables vào mục lục. Năm chế độ kiểm tra và `ghep_bao_cao.py` sạch. Biên dịch với main.tex thật: 0 lỗi, 0 tràn lề, 17 trang (trước 23). Đẩy và kiểm lại 3 file (content_updated, introduction, part3-mapping), không xung đột. Trên Overleaf vẫn còn `Pics/fcc-donate.png` và 11 file hình cũ không còn được dùng, vì lệnh đẩy không xóa. Bản trước của bốn file nguồn và hai script ở `docs/archive/*-2026-10-16-*`. Hai Claude Doc 1.1 và 1.2.1 chưa cập nhật được vì connector docs của phiên trả lỗi quyền truy cập |
| 16/10 | T3, T6 | Theo yêu cầu của anh, rà bảng truy vết 1.1.2 và References theo rubric rồi làm theo đề xuất đã duyệt. Bỏ bảng truy vết 13 dòng (rubric 1.1 chỉ đòi tên, link, phân tích nghiệp vụ và ảnh; bảng trùng ý văn xuôi; cột cuối trích số ràng buộc của nhóm 1.3 nên dễ lệch khi nhóm đổi thứ tự; trên Overleaf tiêu đề nằm ở trang 4 mà bảng bị đẩy xuống trang 8). Thay bằng một câu nối "Sections 1.2 and 1.3 turn these observations into ...". Giữ References vì 15 chỗ trích trong văn xuôi và chú thích là bằng chứng cho các luật có con số mà ảnh không chụp được; cả 12 nguồn vẫn được trích. Objectives sửa "reference systems" thành "reference system". Lệch kế hoạch: bỏ kết quả bước 4 của T3. Năm chế độ kiểm tra và `ghep_bao_cao.py` sạch; biên dịch với main.tex mới tải về (không đổi): 0 lỗi, 0 tràn lề, 16 trang. Đẩy và kiểm lại 2 file (content_updated, introduction), không xung đột. Bản trước ở `docs/archive/*-2026-10-16-truoc-bo-bang-truy-vet.md` |
| 16/10 | T3, T6 | Theo yêu cầu của anh, bỏ tiêu đề mục con 1.1.1 Udemy vì 1.1 chỉ còn một mục con; dòng Name và Link dời lên ngay dưới tiêu đề 1.1 như bài mẫu (tên và link trước, phân tích sau). Bỏ tiêu đề làm 1.1 ngắn lại, và LaTeX đẩy cả bảy hình của 1.1 xuống giữa 1.2.1. Vì vậy `xuat_latex.py` đổi hình của 1.1 từ figure thả nổi sang minipage với \captionof đặt đúng chỗ. Kết quả: văn xuôi 1.1 ở trang 3, hình 1 đến 7 ở trang 4 tới 7, 1.2 bắt đầu ngay sau Figure 7. Năm chế độ kiểm tra và `ghep_bao_cao.py` sạch; biên dịch với main.tex thật 0 lỗi, 0 tràn lề, 16 trang. Đẩy và kiểm lại 1 file (content_updated), không xung đột. Bản trước ở `docs/archive/1-1-reference-systems-2026-10-16-truoc-bo-muc-1-1-1.md` |
