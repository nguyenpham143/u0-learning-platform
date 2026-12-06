# Báo cáo BTL2: khung, tình trạng và bằng chứng theo phiếu chấm

Thư mục này chứa bản markdown tiếng Anh của báo cáo BTL2 (bước 3 của B33). Ba file nội dung là `0-introduction.md` (thêm 5/12), `4-physical-design.md` và `5-application.md`. File này là tài liệu làm việc của nhóm, không đi vào báo cáo.

Báo cáo viết trước khi giảng viên trả lời H1 (có phải nộp báo cáo hay không) và trước B29. Ngày 1/12 anh báo phải nộp cả gói mã nguồn lẫn báo cáo, và bảo ưu tiên bản PDF dựng cục bộ (`python3 tools/dung_pdf_btl2.py`); đưa lên Overleaf để sau.

## Tình trạng từng mục

Số mục nối tiếp báo cáo BTL1 (Part 1 đến Part 3), giống cách bài mẫu gộp hai bài thành một file. Anh chốt ngày 30/11/2026: vai A làm mọi task và viết toàn bộ báo cáo, kể cả chụp ảnh kết quả vào `btl2/docs/hinh/`. Vai B đến E chỉ soát (mục Soát của `AGENTS.md`).

| Mục báo cáo | Mục của đề | Người viết | Tình trạng |
| --- | --- | --- | --- |
| 4.1 Database creation and data constraints | 1.1 | Vai A | Đã viết đủ |
| 4.2 Sample data | 1.2 | Vai A | Đã viết đủ |
| 4.3 Data manipulation procedures | 2.1 | Vai A | Đã viết đủ (30/11) |
| 4.4.1 Trigger for a business constraint | 2.2.1 | Vai A | Đã viết đủ |
| 4.4.2 Trigger for a derived attribute | 2.2.2 | Vai A | Đã viết đủ (30/11) |
| 4.5 Query procedures | 2.3 | Vai A | Đã viết đủ (30/11) |
| 4.6 Functions | 2.4 | Vai A | Đã viết đủ (30/11) |
| Part 5, đoạn mở đầu (kiến trúc, xử lý lỗi) | 3 | Vai A | Đã viết đủ (1/12) |
| 5.1 Data management interface | 3.1 | Vai A | Đã viết đủ (1/12) |
| 5.2 Data retrieval and list interface | 3.2 | Vai A | Đã viết đủ (1/12) |
| 5.3 Procedure and function demonstration | 3.3 | Vai A | Đã viết đủ (1/12) |

Chỗ chờ trong hai file nội dung là dòng trích dẫn bắt đầu bằng `> TODO`. Tìm chữ `TODO` để biết còn bao nhiêu chỗ.

## Việc anh cần quyết

| Việc | Em đang để | Lựa chọn khác |
| --- | --- | --- |
| Đánh số | Anh chốt 1/12: nộp bản đứng riêng Part 4, Part 5 dựng bằng `tools/dung_pdf_btl2.py` (bìa, mục lục, số mục giữ từ 4 để khớp Part 1 đến 3 của BTL1). Trước đó em để nối tiếp Part 1 đến Part 3 trong cùng file Overleaf | Báo cáo BTL2 đứng riêng, có bìa và Introduction riêng. Đã làm 5/12: `0-introduction.md` có Rationale và Objectives, `tools/dung_pdf_btl2.py` đặt nó sau mục lục, không đánh số |
| Conclusion | Không viết, vì đề và phiếu chấm không đòi | Thêm một đoạn khoảng 120 từ như bài mẫu |
| Bảng phân công BTL2 | Chưa viết vào báo cáo. Dự thảo lấy từ cột Người làm của bảng Tiến độ nằm ở mục dưới | Thêm vào Introduction khi B21 đến B24 đã ghép. Đã làm 5/12: anh chốt ghi theo dự thảo ở mục dưới, bảng bốn cột (No., Full name, Student ID, Main tasks), không có cột Contribution |
| Độ dài mã trích | Trích hai bảng, một trigger ràng buộc, view và một trigger của 2.2.1 | Trích đủ 25 bảng như bài mẫu (thêm khoảng 8 trang) |
| Đường lên Overleaf | Đã làm 1/12 theo lựa chọn nối Part 4, Part 5: `tools/xuat_latex.py` sinh thêm `BTL/part4-physical-design.tex`, `BTL/part5-application.tex` và chép 24 ảnh vào `Pics/`; chưa đẩy lên Overleaf. Anh bảo dựng bản cục bộ trước: `python3 tools/dung_pdf_btl2.py` ra `outputs/bao-cao-btl2/group5-btl2-report.pdf` (bìa, mục lục, Part 4 và Part 5, số mục bắt đầu từ 4). Anh chốt 1/12: nộp bản cục bộ này, Overleaf để sau | Báo cáo BTL2 đứng riêng, có bìa và Introduction riêng |

Khung của bản PDF (5/12/2026): anh gửi bản BTL1 đã nộp (`CO2014_Assignment1_CC06_Group5.pdf`) và bảo làm theo mẫu đó. `tools/dung_pdf_btl2.py` nay dựng đúng khung ấy: lớp article cỡ 10, phông vntex, bìa có logo với dòng ASSIGNMENT 2 và khối Instructor, Class, Group, Students, trang Contents không đầu trang, đầu trang có logo cùng hai dòng tên trường và khoa, chân trang ghi môn học, học kỳ và `Page n/N`. Vị trí từng phần tử của bìa, đầu trang và chân trang đo từ bản mẫu và so lại bằng PyMuPDF, lệch dưới 0,4 điểm; logo trích từ chính bản mẫu, nằm ở `btl2/docs/bao-cao/hcmut.jpg`. Bảng tính lại cho bề rộng dòng 418 pt, mã trích đặt cứng 8 pt, ảnh rộng 0,9 dòng như hình của BTL1 và cao tối đa 0,9 trang, nhãn `Figure n:` chữ thường như chú thích hình của BTL1 (nhãn Table và Listing vẫn in đậm vì mẫu không có chú thích loại này). Bản dựng có 39 trang (40 trang từ khi thêm Introduction cùng ngày), 0 Overfull; script chép thêm một bản tên `CO2014_Assignment2_CC06_Group5.pdf` cạnh `group5-btl2-report.pdf`. Bản mẫu còn mục Introduction (Rationale, Objectives, Task assignment); bản BTL2 chưa có mục này vì bảng phân công là việc anh quyết.

## Dự thảo bảng phân công (chờ anh soát)

Bảng này chép bảng Tiến độ ngày 30/11/2026, sau khi anh đổi cách chia việc: vai A viết mọi mục, vai B đến E soát.

| Thành viên | Vai | Mục phần 2 của vai | Tình trạng mục phần 2 | Việc theo bảng Tiến độ |
| --- | --- | --- | --- | --- |
| Nguyễn Đình Đăng Khoa | A | 2.2.1 | Đã viết (B19) | B03 đến B07, B12 đến B14, B20; làm thay B08 đến B11, B15 đến B18, một route của B25 và phần giao diện của B26; từ 30/11 làm B21 đến B28, B32, B33 |
| Phạm Vũ Khôi Nguyên | B | 2.1 | Vai A viết 30/11 (B21), vai B soát 6/12 (pull request 30) | Soát cụm Khóa học, cụm Tài khoản, mục 2.1 và màn hình 3.1 |
| Kiều Gia Bảo | C | 2.2.2 | Vai A viết 30/11 (B22), vai C soát 3/12 (pull request 23) | Soát cụm Quiz, mục 2.2.2 và API khóa học |
| Lê Bảo Huy | D | 2.3 | Vai A viết 30/11 (B23), vai D soát 3/12 (pull request 24) | Soát cụm Học tập, mục 2.3 và màn hình 3.2 |
| Nguyễn Hồng Huy Hoàng | E | 2.4 | Vai A viết 30/11 (B24), vai E soát 5/12 (gửi file, vai A chép vào `giai-thich/muc-2-4.md`) | Soát cụm Tương tác, mục 2.4, API thống kê và màn hình 3.3 |

Bảng phân công đưa vào báo cáo ghi thế nào là việc anh quyết; em không tự điền. Anh chốt 6/12/2026: cột Main tasks của `0-introduction.md` ghi "Implementation of" cho cả năm thành viên theo mục phần 2 của từng vai (bảng trên vẫn là ghi nhận ai viết, ai soát); cụm Tài khoản và mục 4.4.1 nằm ở dòng của vai A. Cùng ngày anh bảo chia lại cho đều: mỗi dòng gồm dữ liệu mẫu và ràng buộc của một cụm bảng, một mục của Part 4 và một phần ứng dụng; dòng vai A giữ thêm việc tạo bảng, tích hợp và báo cáo.

## Bằng chứng theo phiếu chấm

Đây là bước 1 của B33. Thư mục `btl2/docs/hinh/` có 15 ảnh lúc lập bảng (30/11) và 43 ảnh ngày 1/12; mỗi task đóng xong thì thêm ảnh của nó và sửa dòng tương ứng. Ngày 1/12 (B33) mọi dòng đã có ảnh đúng với `main`, cột "Ảnh còn thiếu" không còn ảnh nào. Cột "Ảnh còn thiếu" là ảnh phải chụp trước khi báo cáo đủ; tên ảnh theo mẫu `Bnn-m-mo-ta.png`.

| Dòng phiếu chấm | Mục báo cáo | Nguồn | Ảnh đã có | Ảnh còn thiếu | Người chụp ảnh |
| --- | --- | --- | --- | --- | --- |
| 1.1 Đủ bảng, kiểu dữ liệu, ràng buộc | 4.1 | `01-tables.sql`, năm file `03-triggers-*.sql` | B05-1 (dựng, đếm trên catalog, `dem` và `test`; dựng lại ở B33 từ log ngày 1/12), B14-1 đến B18-2 (test và demo năm cụm) | Không | Vai A |
| 1.2 Dữ liệu đủ và có nghĩa | 4.2 | Sáu file `09-data-*.sql` | B05-1 (kết quả `dem`), B27-1 (danh sách tám khóa lấy từ database) | Không | Vai A |
| 2.1 Thêm | 4.3 | `06-proc-2-1.sql`, `demo/demo-2-1.sql` | B21-1 (66 case, dựng lại ở B33), B21-2 (bước 1, 2 của demo) | Không | Vai A |
| 2.1 Sửa | 4.3 | Như trên | B21-2 (bước 3 đến 5), B21-3 (bước 6, 7) | Không | Vai A |
| 2.1 Xóa | 4.3 | Như trên | B21-3 (bước 8, 9) | Không | Vai A |
| 2.2 Trigger 1 (ràng buộc) | 4.4.1 | `02-view-2-2-1.sql`, `04-trigger-2-2-1.sql`, `demo-2-2-1.sql` | B19-1, B19-2 | Không | Vai A |
| 2.2 Trigger 2 (tính toán) | 4.4.2 | `02-view-2-2-2.sql`, `05-trigger-2-2-2.sql`, `demo/demo-2-2-2.sql` | B22-1 (32 case), B22-2 và B22-3 (demo tám bước) | Không | Vai A |
| 2.3 Thủ tục 1 | 4.5 | `07-proc-2-3.sql`, `demo/demo-2-3.sql` | B23-1 (48 case, dựng lại ở B33), B23-2 (usp_Course_Search) | Không | Vai A |
| 2.3 Thủ tục 2 | 4.5 | Như trên | B23-3 (usp_Course_Statistics, bước 7 thấy HAVING loại bớt dòng) | Không | Vai A |
| 2.4 Hàm 1 | 4.6 | `08-func-2-4.sql`, `demo/demo-2-4.sql` | B24-1 (32 case), B24-2 (fn_LearningStreakDays) | Không | Vai A |
| 2.4 Hàm 2 | 4.6 | Như trên | B24-3 (fn_EnrollmentCompletionCheck) | Không | Vai A |
| 3.1 Giao diện thêm, sửa, xóa | 5.1 | `CourseFormModal.jsx`, `routes/courses.js` của B25 | B26-2 (kiểm tra đầu vào), B26-1 (thêm), B26-5 (sửa), B26-3 (lỗi 51002 của thủ tục), B26-4 (xóa bị chặn 51032) | Không | Vai A |
| 3.2 Giao diện danh sách | 5.2 | `CourseListPage.jsx` | B27-1 (sắp theo Title), B27-2 (đổi Status nhanh), B27-3 (xóa bị chặn 51032), B27-4 (hai tab, 51020), B27-5 (đang tải), B27-6 (không có kết quả), B27-7 (xóa thành công) | Không | Vai A |
| 3.3 Giao diện hàm, thủ tục | 5.3 | `StatisticsPage.jsx`, `routes/statistics.js` của B32 | B28-1 (Min enrollments 3), B28-2 (lọc ngày, No ratings), B28-3 (chặn khoảng ngày ngược), B28-4 (chuỗi 4 ngày, Eligible), B28-5 (Not eligible), B28-6 (-1 và Invalid input, thử bằng lựa chọn tạm) | Không | Vai A |

Ảnh B13-1 (trang danh mục của khung giao diện) không gắn với dòng phiếu chấm nào và sẽ lỗi thời khi 3.2 xong, nên báo cáo không dùng.

## Soát theo phiếu chấm (B29)

B29 làm ngày 1/12/2026 trên nhánh `b29-soat-phieu-cham`, trên máy anh (máy demo đề xuất ở H3, chưa chốt). Mỗi bằng chứng dưới đây đã được chạy hoặc mở lại trong lần soát này, không chép từ Nhật ký; chỗ nào chỉ dựa vào ảnh của task trước thì ghi rõ. Ngoài lần chạy lại của em, một agent đọc mã đối chiếu phiếu chấm mà không dựa vào lời ghi của người viết, vì mã và test cùng một nơi viết. Lần soát tìm ra ba lỗi và một chỗ lọt của ràng buộc 5 mà anh duyệt cho thêm CHECK; cả bốn đã sửa trên nhánh này theo lối viết test trước (mục Bước 4 ở cuối), nên bảng bước 1 ghi cả số trước và sau khi sửa.

### Bước 1: dựng lại từ đầu

| Lệnh | Kết quả ngày 1/12 |
| --- | --- |
| `python3 tools/chay_btl2.py dung` | `dung: 20 files ran without error.` |
| `python3 tools/chay_btl2.py dem` | `dem: 25 of 25 tables, 0 under 5 rows.` |
| `python3 tools/chay_btl2.py test` | Trước khi sửa: `test: 12 files, 488 PASS, 0 FAIL, 0 with SQL errors.`, số case từng file khớp số ghi trên ảnh: 63 (2.1), 32 (2.2.2), 47 (2.3), 32 (2.4). Sau ba lỗi đầu: `test: 12 files, 495 PASS, 0 FAIL, 0 with SQL errors.`, với 97 (khai báo), 66 (2.1), 48 (2.3). Sau lỗi 4: `test: 12 files, 499 PASS, 0 FAIL, 0 with SQL errors.`, với 101 (khai báo) |
| `npm test --prefix btl2/app/server` | 151 pass, 0 fail, trước và sau khi sửa |
| `npm run build --prefix btl2/app/web` | Build xanh, trước và sau khi sửa |
| `python3 tools/chay_btl2.py demo <file>` cho sáu file demo | Cả sáu thoát 0, không có lỗi SQL ngoài các bước chặn có chủ đích. Sau mỗi lần sửa, kết quả của cả sáu file giống hệt từng byte lần chạy trước, nên ảnh demo B19-2, B21-2, B21-3, B22-2, B22-3, B23-2, B23-3, B24-2, B24-3 vẫn đúng |

### Bước 2: bằng chứng từng ý của phiếu chấm

Cột Bằng chứng ghi tên file, tên case (chép nguyên văn từ log `test` ngày 1/12), bước demo, tình huống của bước 3 và ảnh. Tên case, ảnh và câu đầu của bước demo trong bảng này đã được một script trong scratchpad đối chiếu với log và thư mục `btl2/docs/hinh/`. "Tình huống n" trỏ tới bảng bước 3 bên dưới.

| Dòng | Ý | Bằng chứng | Kết quả soát |
| --- | --- | --- | --- |
| 1.1 | Đủ bảng | `01-tables.sql` tạo 25 bảng; `dem` ra 25 of 25. Script trong scratchpad dựng lược đồ mong đợi từ từ điển bằng hàm `expected_schema` của `kiem_tra_nhat_quan.py` rồi so với `INFORMATION_SCHEMA` của database thật: đủ 25 bảng, đủ cột, NOT NULL, khóa chính và khóa ngoại. Ảnh B05-1 | Đạt. Chỉ khác đúng ba chỗ đã ghi ở mục 5.2 của đặc tả (Score, Passed, khóa ngoại ghép của SELECTS); hai view không phải bảng |
| 1.1 | Kiểu dữ liệu | Bảng 5.1 của đặc tả và Table 4.1 của báo cáo. Cùng script so kiểu từng cột: chữ có thể có dấu tiếng Việt thành NVARCHAR, TEXT thành NVARCHAR(MAX), TIMESTAMP thành DATETIME2(0), BOOLEAN thành BIT, Rating là DECIMAL(2,1) | Đạt |
| 1.1 | Ràng buộc | Đếm trong database: 25 khóa chính, 34 khóa ngoại, 40 CHECK, 8 UNIQUE, 4 mục lọc duy nhất. Cả 14 tập giá trị của từ điển đều có CHECK. Vế nào không khai báo được thì cài bằng 36 trigger (mục 6 của đặc tả); mỗi R01 đến R25 có case chặn và case cho qua (`btl2/docs/b20-bang-dem-case.md`). Demo `demo-constraints.sql` (17 bước chặn, 6 bước cho qua; kế hoạch ghi 5 là đếm thiếu). Ảnh B14-1 đến B18-2 | Đạt sau khi sửa lỗi 1 (thiếu CHECK số dương cho ModuleNo, QuestionNo, ReplyNo) và lỗi 4 (CHECK nối Status với PublishedAt cho ràng buộc 5) |
| 1.2 | Đủ và có nghĩa | `dem` ra 25 bảng, không bảng nào dưới 5 dòng. Sáu file `09-data-*.sql` đi đúng vòng đời khóa học (Draft, gửi duyệt, quyết định, Live), ngày cố định trong tháng 9 và 10/2026. Ứng dụng và sáu demo chạy trên đúng dữ liệu này. Ảnh B05-1, B27-1 | Đạt |
| 2.1 | Bảng | COURSE; ba thủ tục `usp_Course_Insert`, `usp_Course_Update`, `usp_Course_Delete` trong `06-proc-2-1.sql` | |
| 2.1 | Thêm: kiểm ràng buộc | Kiểm chung qua `usp_Course_CheckFields` (51001 đến 51007), thêm 51008, 51010, 51011; 20 case `2.1 Insert`, ví dụ `2.1 Insert blocked: a title of 121 characters is not cut to 120 silently`. Demo `demo-2-1.sql` bước 2. Tình huống 1. Ảnh B21-1, B21-2 | Đạt sau khi sửa lỗi 2 (thông báo khi tham số là NULL) |
| 2.1 | Thêm: phù hợp nghiệp vụ | Khóa mới luôn là Draft; chủ khóa phải là giảng viên có tài khoản Active; COURSE và dòng TEACHES chủ chèn trong một giao dịch nên khóa không bao giờ thiếu chủ (ràng buộc 3). Case `2.1 Insert passes: the course is created in Draft, with one owner row in TEACHES, and its key comes back`. Demo bước 1. Tình huống a | Đạt |
| 2.1 | Sửa: kiểm ràng buộc | 51020, 51012, 51021, kiểm chung 51001 đến 51008, 51022, 51013, 51023; lỗi trigger của ràng buộc 6 và 20 đi xuyên qua thủ tục. 32 case `2.1 Update`, ví dụ `2.1 Update blocked: course 8 goes to In Review but does not meet R06, and the trigger error comes through`. Demo bước 4, 5 | Đạt sau khi sửa lỗi 2 |
| 2.1 | Sửa: phù hợp nghiệp vụ | Bảng chuyển trạng thái 8.1.3 của đặc tả; giảng viên đồng dạy sửa nội dung, chỉ chủ khóa đổi Status; gửi duyệt sinh PUBLICATION_REVIEW mở; Unpublished sang Live giữ ngày Live đầu tiên. Case `2.1 Update passes: co-teacher 8 edits the content of course 9001 and keeps its status`. Demo bước 3, 6, 7. Tình huống 9 và b. Ảnh B21-2, B21-3 | Đạt |
| 2.1 | Xóa: kiểm ràng buộc | 51030, 51034, 51032, 51033, 51031; 14 case `2.1 Delete`. Demo bước 8. Trên giao diện, chủ khóa 6 xóa khóa 1 ra `Course 1 has 6 enrollments. A course with learners cannot be deleted.` kèm `Code: 51032` | Đạt |
| 2.1 | Xóa: khi nào được xóa, vì sao cần xóa | Chỉ chủ khóa, chỉ khóa Draft chưa có ghi danh và chưa có hồ sơ duyệt; mục đích là dọn khóa nháp bỏ dở. Ghi ở chú thích thủ tục, mục 8.1.4 của đặc tả, mục 4.3 của báo cáo và ngay trong hộp xác nhận xóa trên giao diện. Case `2.1 Delete passes: owner 9 deletes the Draft course 8 and none of its rows stay behind`. Demo bước 9. Tình huống 7 | Đạt |
| 2.2 | Trigger 1: ràng buộc | Mục 2.2.1 là ràng buộc 6 (đủ 5 bài, 15 phút video, 4 learning outcome mới được gửi duyệt hay giữ Live). `vw_CoursePublicationCheck` và bốn trigger trên COURSE, PUBLICATION_REVIEW, LESSON, COURSE_LEARNING_OUTCOME; Table 4.7 của báo cáo kể từng thao tác DML. 30 case trong `test-04-r06.sql`. Demo `demo-2-2-1.sql` năm bước. Ảnh B19-1, B19-2 | Đạt |
| 2.2 | Trigger 1: hợp lý, độ phức tạp | Ràng buộc không khai báo được vì đếm qua ba bảng con; chặn cả lúc gửi duyệt lẫn lúc làm khóa đang Live mất điều kiện; xử lý theo tập, có case chạm nhiều dòng (tình huống 3) | Đạt. Bốn thân trigger giống nhau vì cùng đọc một view, mỗi cái trên một bảng; khi vấn đáp nói rõ lý do |
| 2.2 | Trigger 2: tính toán | Mục 2.2.2 là Score và Passed của QUIZ_ATTEMPT. `vw_AttemptQuestionResult` và năm trigger trên SELECTS, ANSWER_OPTION, QUIZ_QUESTION, QUIZ_ATTEMPT, QUIZ; Score tính trước rồi Passed tính từ Score đó, đúng ý đề nêu. Table 4.9 kể từng thao tác DML. 32 case `2.2.2`, ví dụ `2.2.2 QUIZ_ATTEMPT UPDATE Score by hand: Score 100 goes back to the computed 4, and Passed is not computed from the fake score`. Demo `demo-2-2-2.sql` tám bước. Ảnh B22-1, B22-2, B22-3 | Đạt |
| 2.2 | Trigger 2: hợp lý, độ phức tạp | Score là thuộc tính dẫn xuất của từ điển, lưu thành cột theo D3; điểm từng câu tính cả Multiple Selection; đổi khóa của lựa chọn hay câu hỏi cũng tính lại (tình huống 10); practice test không có câu hỏi cho Passed NULL (tình huống e) | Đạt |
| 2.3 | Thủ tục 1: bảng 2.1, số bảng, mệnh đề | `usp_Course_Search` lấy COURSE (bảng của 2.1), nối COURSE, CATEGORY hai lần, TEACHES, USER_ACCOUNT; WHERE bốn điều kiện từ tham số; ORDER BY năm cột hai chiều; không có câu ghi. 28 case `2.3 Search`. Demo `demo-2-3.sql` bước 1 đến 5. Ảnh B23-1, B23-2 | Đạt |
| 2.3 | Thủ tục 1: hợp lý, độ phức tạp | Là nguồn của danh sách 3.2; thoát `%`, `_`, `[`, `\` để tìm đúng chữ (tình huống 2); danh mục cấp trên gồm cả danh mục con; sắp theo tham số mà không dùng SQL động. Sắp theo cột trên giao diện: Title tăng, Title giảm và Published tăng đều gọi lại thủ tục với `sortBy`, `sortDir` tương ứng và ra đúng thứ tự | Đạt |
| 2.3 | Thủ tục 2: hàm gộp, GROUP BY, HAVING | `usp_Course_Statistics` nối COURSE, CATEGORY, ENROLLMENT, COURSE_REVIEW; COUNT, SUM, AVG; WHERE theo khoảng ngày và danh mục; GROUP BY khóa; HAVING theo `@MinEnrollments` và `@MinAvgRating`; ORDER BY điểm trung bình. 20 case `2.3 Statistics`, ví dụ `2.3 Statistics: ToDate 20 Oct counts the enrollment made on 20 Oct at 18:00 (the whole day is included)`. Demo bước 6 đến 10. Ảnh B23-3 | Đạt sau khi sửa lỗi 3 (HAVING so điểm chưa làm tròn) |
| 2.3 | Thủ tục 2: hợp lý, độ phức tạp | Là nơi duy nhất tính AverageRating (mục 11 của đặc tả); hai thủ tục khác hẳn loại nên không vướng mức phạt logic giống nhau | Đạt |
| 2.4 | Hàm 1 | `fn_LearningStreakDays`: con trỏ `DayCursor` duyệt các ngày có bài hoàn thành, WHILE và IF đếm chuỗi ngày liền nhau, kiểm tham số trả -1 (học viên sai) và -2 (thiếu ngày). 20 case `2.4 streak`. Demo `demo-2-4.sql` bước 1 đến 4. Giao diện: học viên 10 tính đến 30/10/2026 ra `4 days in a row`. API: học viên 999 ra `{"Value":-1}`, thiếu `asOf` ra `{"Value":-2}`. Ảnh B24-1, B24-2, B28-4 | Đạt |
| 2.4 | Hàm 2 | `fn_EnrollmentCompletionCheck`: con trỏ `ModuleCursor` duyệt module, mỗi vòng truy vấn số bài đã xong và practice test đã qua (đọc Passed của 2.2.2), IF quyết Eligible; kiểm tham số trả `Invalid input: ...`. 12 case `2.4 completion`. Demo bước 5 đến 7. Giao diện: ghi danh 7 ra `Eligible`, ghi danh 12 ra `Not eligible` kèm số bài từng module. API: ghi danh 999 ra `Invalid input: enrollment 999 does not exist.` Ảnh B24-3, B28-5 | Đạt. Hai hàm khác bài toán |
| 3.1 | Gọi thủ tục 2.1 | POST, PUT, DELETE trong `routes/courses.js` gọi ba thủ tục; agent dò cả máy chủ không thấy câu INSERT, UPDATE, DELETE, MERGE nào khác. Tình huống a, b, 7 đọc lại dòng trong database sau thao tác | Đạt |
| 3.1 | Validate data | Luật từng ô trong `CourseFormModal.jsx` (bắt buộc, độ dài có bộ đếm, chỉ chọn danh mục con), thủ tục kiểm lại lần nữa. Tình huống 1. Ảnh B26-2, B26-3 | Đạt |
| 3.1 | Phù hợp | Hộp thoại mở từ New course và Edit, chỉ liệt kê bước chuyển trạng thái hợp lệ, chủ khóa là giảng viên ở ô Acting as | Đạt. 3.1 là hộp thoại mà 3.2 dùng lại, đúng ví dụ của đề; kịch bản demo phải mở nó như một màn hình riêng |
| 3.1 | Thêm, sửa, xóa | Thêm: tình huống a, ảnh B26-1. Sửa: tình huống b, ảnh B26-5. Xóa: tình huống 7; xóa bị chặn 51032 ở dòng 2.1 Xóa, ảnh B26-4 | Đạt |
| 3.2 | Gọi thủ tục 2.3 | `GET /api/courses` gọi `usp_Course_Search`; mỗi lần đổi bộ lọc hay cột sắp đều gọi lại (đọc yêu cầu mạng) | Đạt |
| 3.2 | Validate data | Bộ lọc trống không gửi xuống (tình huống c); ký tự đặc biệt không gây lỗi (tình huống 2); ô Change chỉ hiện bước hợp lệ; nút ghi khóa khi chưa chọn Acting as | Đạt |
| 3.2 | Phù hợp | Bảng có ô tìm, ba ô chọn, sắp theo cột, trạng thái rỗng có nút Clear filters, trạng thái đang tải. Ảnh B27-1, B27-5, B27-6 | Đạt |
| 3.2 | Tìm kiếm, filter | Tình huống 2 và c; Level Beginner ra 3 khóa; sắp theo cột như dòng 2.3 Thủ tục 1 | Đạt |
| 3.2 | Thêm, sửa, xóa trên danh sách | New course dùng lại hộp thoại 3.1; Edit và Delete trên từng dòng; đổi Status nhanh ở ô Change. Tình huống 6, 7, 9, b và xóa bị chặn 51032. Ảnh B27-2, B27-3, B27-4 | Đạt |
| 3.3 | Gọi hàm, thủ tục | `routes/statistics.js` gọi `usp_Course_Statistics` và hai hàm. Tình huống 4, d; chuỗi ngày và hai kết quả kiểm tra hoàn thành ở dòng 2.4 | Đạt |
| 3.3 | Validate data | Chọn ngày kết thúc 3/10 sau ngày bắt đầu 20/10 thì màn hình báo `The start date is after the end date. Pick the dates again.` và không gửi yêu cầu; gửi thẳng API thì thủ tục trả 52011. Ngày đi nguyên chuỗi `YYYY-MM-DD` (tình huống 4). Câu cho -1, -2, `Invalid input` dựa vào ảnh B28-6 của B28 vì giao diện chỉ cho chọn học viên có thật; lần soát này chỉ thử giá trị đó qua API | Đạt |
| 3.3 | Phù hợp | Lịch chọn ngày, cây danh mục, ô số, ô chọn mức điểm từ 1.0 đến 5.0, nhãn "No ratings" | Đạt. Ô As of mặc định là hôm nay mà dữ liệu dừng ở 31/10/2026, nên mở trang ra ngay "No streak"; kịch bản demo phải chọn 30/10/2026 trước |

Luật chung của đề cũng đạt: ứng dụng nối database thật (mỗi thao tác ghi đọc lại được bằng sqlcmd), mọi thao tác ghi đi qua thủ tục 2.1, tham số nhập bằng ô chữ, ô chọn và lịch.

### Bước 3: mười lăm tình huống trên ứng dụng chạy thật

Mười tình huống đầu là bảng Điểm dễ hỏng cần chặn của kế hoạch BTL2; năm tình huống sau (a đến e) là bảng Điểm cần soát kỹ của kế hoạch làm nốt. Ứng dụng chạy bằng `btl2-api` và `btl2-web` trên database vừa dựng, khung 1366x860. Tình huống nào không có mặt trên giao diện thì cột Cách thử ghi rõ thử ở tầng nào. Sau mỗi lượt thử có ghi dữ liệu, `dung` chạy lại cho sạch.

| # | Tình huống | Cách thử | Kết quả |
| --- | --- | --- | --- |
| 1 | Tiêu đề quá 120 ký tự | Giao diện: gõ 122 ký tự vào ô Title của hộp thoại New course. API: POST và PUT khóa 8 với tiêu đề 121 ký tự bằng curl | Đạt. Ô giữ đủ 122 ký tự, bộ đếm `122 / 120`, form báo `Course title must be 5 to 120 characters (now 122).` và không gửi gì. POST và PUT đều trả `51002`, `(got 121)` |
| 2 | Từ khóa có `%`, `_`, `[`, `'` | Giao diện: gõ lần lượt từng ký tự vào ô tìm kiếm của Courses, đọc yêu cầu mạng và bảng | Đạt. Mỗi ký tự đi xuống đúng nguyên văn (`keyword=%25`, `_`, `%5B`, `%27`), trả 200 và trạng thái rỗng "No course matches these filters.", không lỗi. `Node.js` ra đúng khóa 5 |
| 3 | Một câu lệnh chạm nhiều dòng | SQL: đối chiếu 36 trigger (31 ràng buộc và 5 của 2.2.2) với tên case trong log `test` | Đạt. Trigger nào cũng có ít nhất một case INSERT, UPDATE hoặc DELETE chạm hai dòng trở lên mà chỉ một dòng phạm luật, ví dụ `R03 blocked: one DELETE removes co-teacher 8 of course 9001 and owner 7 of course 9002, only 9002 loses its owner` và `2.2.2 QUIZ_QUESTION UPDATE: one UPDATE doubles the points of every question of quizzes 3 and 9001`. Đọc mã cũng thấy mọi trigger ràng buộc lọc dòng phạm luật trên cả tập `inserted` hoặc `deleted` (`SELECT TOP (1) ... WHERE <điều kiện phạm>`), biến chỉ giữ dòng phạm đầu tiên để ghi thông báo |
| 4 | Ngày từ lịch bị lùi một ngày; ToDate bỏ sót ghi danh trong ngày | Giao diện Statistics: gõ ngày bắt đầu 2026-10-03, bấm ô 20 trên lịch tháng 10 làm ngày kết thúc, đọc yêu cầu mạng; so với `EXEC usp_Course_Statistics` cùng khoảng ngày | Đạt. Yêu cầu là `from=2026-10-03&to=2026-10-20`. Khóa 2 đếm 2 ghi danh, gồm ghi danh 11 lúc 18:00 ngày 20/10; ba dòng trên màn hình trùng ba dòng của thủ tục |
| 5 | Dữ liệu mẫu bị trigger chặn | SQL: `dung` với đủ 36 trigger | Đạt, như bước 1 |
| 6 | Khóa bị xóa ở tab khác khi đang mở form sửa | Giao diện: tab một mở Edit khóa 9 (vừa tạo), tab hai xóa khóa 9, tab một bấm Save changes | Đạt. Hộp thoại báo `Course 9 does not exist.` kèm `Code: 51020`; danh sách tab một tải lại, không còn khóa 9 |
| 7 | Xóa khóa Draft vấp R03 | Giao diện tab hai: Acting as 9 xóa khóa 9 (Draft, có dòng TEACHES chủ) qua hộp xác nhận trên dòng | Đạt. `DELETE /api/courses/9?actorId=9` trả 204, thông báo `Course 9 was deleted.` |
| 8 | sqlcmd bản ODBC trên Windows tắt QUOTED_IDENTIFIER | Kiểm tĩnh 39 file SQL (đầu file có `SET QUOTED_IDENTIFIER ON`) và cờ `-I` trong `SQLCMD_FLAGS`. Giả lập trên máy anh: mỗi file build chạy trong phiên bắt đầu bằng `SET QUOTED_IDENTIFIER OFF` rồi nạp file thật bằng `:r` | Đạt trên máy anh: 20 file chạy sạch, 46 đối tượng (2 view, 6 thủ tục, 36 trigger, 2 hàm) lưu `uses_quoted_identifier = 1`, `dem` sạch. Còn mở: chưa có máy Windows nào chạy `dung` (Cổng 0) |
| 9 | Đổi Status nhanh làm mất Description | Giao diện: Acting as 7 chọn Live ở ô Change của khóa 5, rồi đọc dòng khóa 5 trong database | Đạt. `PATCH /api/courses/5/status` trả 200; database có Status Live, Description còn nguyên 79 ký tự |
| 10 | Ghi tay Score, Passed; đổi khóa lựa chọn hay câu hỏi | SQL: case của `test-05-score.sql` | Đạt: `QUIZ_ATTEMPT UPDATE Score by hand`, `QUIZ_ATTEMPT UPDATE Passed by hand`, `ANSWER_OPTION UPDATE of a key column`, `QUIZ_QUESTION UPDATE of a key column` đều PASS |
| a | Tiêu đề tiếng Việt có khoảng trắng hai đầu | Giao diện: Acting as 9 tạo khóa tiêu đề `  Cơ sở dữ liệu cho người mới bắt đầu  `, phụ đề ba khoảng trắng; đọc dòng mới trong database | Đạt. POST trả 201; database lưu đúng 35 ký tự, so khớp nhị phân với chuỗi đã cắt; Subtitle là NULL; TEACHES có dòng chủ 9 |
| b | Giảng viên đồng dạy sửa nội dung rồi đổi Status | Giao diện: Acting as 9 sửa phụ đề khóa 2 (giữ Live), rồi chọn Move to Unpublished ở ô Change | Đạt. Lần đầu PUT 200, database lưu phụ đề mới. Lần sau PATCH 400 với `Only the owner of course 2 can change its status.` và `Code: 51013`; Status vẫn Live |
| c | Bộ lọc để trống | Giao diện: ô tìm kiếm ba khoảng trắng; chọn Level Beginner rồi bấm nút xóa của ô | Đạt. Khoảng trắng ra đủ 8 khóa; Beginner ra 3 khóa, xóa ô thì yêu cầu không còn `level` và ra đủ 8 khóa, không có 52003 |
| d | Khóa có ghi danh mà không có đánh giá Visible | Giao diện Statistics, khoảng 3/10 đến 20/10 như tình huống 4 | Đạt. Khóa 2 và 3 hiện "No ratings", xếp sau khóa 1 có điểm |
| e | Practice test chưa có câu hỏi có lần làm đã nộp | SQL: case của `test-05-score.sql` | Đạt: `loaded data: ... Passed NULL for a practice test without questions (no division by zero)` PASS |

Thử bằng giao diện cũng là bằng chứng ứng dụng nối database thật (luật chung của đề cho phần 3): mỗi thao tác ghi trên màn hình được đọc lại thẳng trong database bằng sqlcmd, không qua ứng dụng (khóa 5 ở tình huống 9, khóa 2 ở b, khóa 9 ở a). Log máy chủ không có lỗi. Console trình duyệt có ba dòng: hai dòng 400 của các lần thủ tục chặn có chủ đích, và một cảnh báo `rc-virtual-list` về `scrollTo` của bản dev, chỉ hiện trong console.

### Bước 4: lỗi tìm thấy

Vai A giữ mọi file từ 30/11, nên bốn lỗi dưới đây sửa ngay trên nhánh `b29-soat-phieu-cham`, mỗi lỗi một commit, theo lối viết test trước: sửa hoặc thêm case, chạy thấy FAIL, rồi mới sửa mã. Ba lỗi đầu không đổi cách hiểu ràng buộc nào nên từ điển giữ nguyên; lỗi 4 thêm một ràng buộc khai báo mới nên em hỏi anh trước, anh duyệt ngày 1/12, và từ điển lên v1.8 trước khi sửa mã.

| # | Lỗi | Sửa | Test | Commit |
| --- | --- | --- | --- | --- |
| 1 | Từ điển ghi ModuleNo, QuestionNo, ReplyNo là số nguyên dương nhưng `01-tables.sql` chưa có CHECK, nên MODULE nhận ModuleNo 0 | Thêm CK_MODULE_ModuleNo, CK_QUIZ_QUESTION_QuestionNo, CK_QUESTION_REPLY_ReplyNo; mục 5.3 của đặc tả thêm một dòng; số CHECK thành 39 | Ba case `5.3 ... blocked: ... number 0` trong `test-01-tables.sql`: FAIL "got no error", sau khi sửa PASS | 18ca3e2 |
| 2 | Thông báo chưa nói rõ vấn đề khi tham số bắt buộc là NULL (`Category (none) does not exist.`, `User (none) is not an instructor.`, `Instructor (none) does not teach course 1.`, `Course (none) does not exist.`, `Status '(none)' is not valid.`); Language rỗng và Language quá dài chung một câu; Status sai không kể tập giá trị | Giữ số lỗi, tách câu: `Course category is required. Choose a subcategory.`, `Course owner is required.`, `An acting instructor is required to edit course {id}.`, `Course ID is required.`, `Course status is required.`, `Course language must be at most 40 characters (got {n}).`, Status sai kể đủ năm giá trị (51022 và 52004). Bảng thông báo ở 8.1.2, 8.1.4, 8.4 của đặc tả, Table 4.5, 4.6, bảng lỗi của 4.5 và Listing 4.4 của báo cáo sửa theo | Sửa 7 case, thêm 3 case (khóa NULL ở Update và Delete, Status NULL): 10 FAIL, sau khi sửa 66 và 47 PASS (case thứ 48 của 2.3 đến ở lỗi 3) | 5a39c8f |
| 3 | HAVING của `usp_Course_Statistics` so điểm chưa làm tròn trong khi cột AverageRating hiện một chữ số, nên khóa 3 (4.75) hiện 4.8 mà `@MinAvgRating = 4.8` lại loại nó | HAVING so `CAST(AVG(r.Rating) AS DECIMAL(2,1))`; câu chữ 8.4 của đặc tả, đoạn văn và Listing 4.11 của báo cáo sửa theo. Màn hình 3.3 chỉ cho chọn bước 0.5 nên không đổi | Case `2.3 Statistics: HAVING compares the average as shown, so MinAvgRating 4.8 keeps course 3 (4.75 shown as 4.8)` FAIL trên dữ liệu mẫu, sau khi sửa PASS | fe5f831 |
| 4 | Ràng buộc 5 (không đổi topic sau khi khóa đã Live) dựa vào PublishedAt khác NULL, nhưng chưa gì buộc PublishedAt có giá trị khi khóa Live; một câu UPDATE tay đưa khóa sang Live mà quên PublishedAt sẽ để topic sửa được | Anh duyệt thêm CK_COURSE_LivePublishedAt: PublishedAt có giá trị khi và chỉ khi Status là Live hoặc Unpublished. Từ điển lên v1.8 (ghi chú PublishedAt, cột Enforcement của R05), mục 5.3 và bảng mục 6 của đặc tả, Table 4.2 và Listing 4.1 của báo cáo sửa theo; số CHECK thành 40 | Ba case `5.3 CK_COURSE_LivePublishedAt blocked: ...` trong `test-01-tables.sql` FAIL (hai cái "got no error", một cái ra 50020 của R20), sau khi sửa PASS; case cũ của CK_COURSE_PublishedAt đổi sang khóa Unpublished để chỉ phạm đúng một ràng buộc; fixture khóa 9010 của `test-06-proc-2-1.sql` thêm PublishedAt | b8dba71 |

### Câu hỏi đã trả lời

Câu hỏi 1 (thêm CHECK nối Status với PublishedAt để ràng buộc 5 không lọt khi Status được đổi bằng tay): anh trả lời "Thêm CHECK" ngày 1/12/2026. Đã làm thành lỗi 4 ở bảng trên. Dữ liệu mẫu không phải sửa; chỉ một fixture test thêm PublishedAt, đúng như chi phí đã báo.

### Nhận xét để lại, không sửa trong B29

| Nhận xét | Vì sao để lại |
| --- | --- |
| Update và Delete không kiểm tài khoản của người thao tác còn Active (Insert thì có, 51011) | Đúng mục 8.1 của đặc tả; không phải ràng buộc của 1.3 |
| Sắp theo Level đi theo chữ cái (All Levels, Beginner, Expert, Intermediate) | Đặc tả chỉ ghi cột được sắp; muốn sắp theo bậc thì cần một CASE và sửa case `2.3 Search: SortBy Level ASC, ties by CourseID` |
| Đổi Status nhanh đọc dòng rồi mới gọi `usp_Course_Update`, không bọc giao dịch; một lần sửa lưu đúng giữa hai bước sẽ bị ghi đè | Cửa sổ rất ngắn, không xảy ra khi demo một người |
| `@Keyword` khai báo NVARCHAR(100) như chữ ký ở 8.4, khác luật chung "tham số chữ NVARCHAR(4000)" của kế hoạch; từ khóa dài hơn 100 ký tự bị cắt rồi mới tìm | Lúc B29 để lại vì chỉ làm kết quả rộng hơn. Đã sửa ngày 5/12/2026 sau khi vai D soát mục 2.3 và chứng minh bằng case FAIL: `@Keyword` nay là NVARCHAR(4000), chữ ký ở 8.4 đổi theo |
| Tiêu đề dài hơn 4000 ký tự báo `(got 4000)` vì tham số NVARCHAR(4000) cắt trước khi đếm | Vẫn bị chặn đúng số lỗi 51002, chỉ con số trong câu sai |
| Bốn trigger của 2.2.1 và ba trigger tính Score của 2.2.2 có thân gần giống nhau | Mỗi cái nằm trên một bảng và đọc chung một view; chuẩn bị câu trả lời cho mức phạt "logic giống nhau" |
| R21, R22, R24, R25 cài bằng trigger trong khi R23 dùng khóa ngoại ghép | Mục 6 của đặc tả đã giải thích (không thêm cột CourseID thừa); chuẩn bị câu trả lời |
| Giảng viên đồng dạy vẫn thấy ô Change trên dòng, bấm thì nhận 51013 | Thông báo rõ; ẩn ô đó là việc giao diện, không thuộc phiếu chấm |
| Cảnh báo `rc-virtual-list` về `scrollTo` lại hiện một lần trong console bản dev | Không hiện cho người dùng; ô Change trên dòng còn dùng danh sách ảo |

### Còn mở sau B29

Tình huống 8 mới giả lập trên máy anh; một máy Windows phải chạy `dung` (Cổng 0). Máy demo chưa chốt (H3). Ba ảnh B05-1, B21-1, B23-1 đã dựng lại ở B33 từ log thật ngày 1/12. Bản nháp kịch bản demo ở `btl2/docs/kich-ban-demo.md` đã mở hộp thoại 3.1 như một màn hình riêng và đặt As of là 30/10/2026 trước khi trình bày 3.3.

## Gói nộp (B33 bước 2)

Gói gồm `btl2/sql/`, `btl2/app/`, `btl2/.env.example`, `tools/chay_btl2.py` và README tiếng Anh `btl2/README.md` đặt ở gốc gói. Gói dựng bằng `git archive` nên chỉ lấy file git đang theo dõi: `.env`, `node_modules`, `dist`, `.claude` và `.DS_Store` tự bị loại. `tools/` và `btl2/` giữ cạnh nhau vì `chay_btl2.py` tìm `btl2/` ở thư mục cha của nó. Sau mỗi lần sửa mã thì commit rồi dựng lại gói bằng đúng lệnh dưới, chạy từ thư mục gốc. Từ 2/12 lệnh tự đặt ngày dựng vào tên file (`date +%F`, chạy trên macOS hay Linux), vì gói dựng lại từ commit 2/12 vẫn mang tên `group5-btl2-2026-12-01.zip`. Lần dựng cuối trước hạn 6/12 thì chỉ đưa gói mới nhất vào bài nộp. Từ 3/12 lệnh tạo `outputs/nop-bai/` trước, vì `git archive -o` không tự tạo thư mục cha và thư mục này bị `.gitignore` chặn nên không có trên bản clone mới (thiếu thì lệnh dừng với mã 128).

```bash
mkdir -p outputs/nop-bai && git archive --format=zip --prefix=group5-btl2/ --add-file=btl2/README.md -o "outputs/nop-bai/group5-btl2-$(date +%F).zip" HEAD btl2/sql btl2/app btl2/.env.example tools/chay_btl2.py
```

Gói nằm ở `outputs/nop-bai/`, thư mục chỉ có trên máy anh (`.gitignore` chặn), nên không lên GitHub. Thử ngày 1/12 trên máy anh: bung gói ra một thư mục trống, `dung` không có `btl2/.env` thì dừng với câu hướng dẫn chép `.env.example`. Chép `.env` vào thì kết quả như bảng dưới. Xong thì xóa `.env` đã chép và chạy `dung` từ repo.

| Lệnh, chạy trong thư mục đã bung | Kết quả |
| --- | --- |
| `python3 tools/chay_btl2.py dung` | `dung: 20 files ran without error.` |
| `python3 tools/chay_btl2.py dem` | `dem: 25 of 25 tables, 0 under 5 rows.` |
| `python3 tools/chay_btl2.py test` | `test: 12 files, 499 PASS, 0 FAIL, 0 with SQL errors.` |
| `python3 tools/chay_btl2.py demo demo-2-4.sql` | Thoát 0 |
| `npm ci` cho `server` và `web` | Cài được từ `package-lock.json`; `web` chỉ cảnh báo `fsevents` (gói tùy chọn của macOS) chưa được chạy script cài |
| `npm test --prefix btl2/app/server` | 151 pass, 0 fail |
| `npm run build --prefix btl2/app/web` | Build xanh |
| Mã của API trong gói gọi `usp_Course_Search` | Nối được database, trả dòng |

Thử lại ngày 5/12 với gói `group5-btl2-2026-12-05.zip` dựng từ `main` ở 497c7a8 (77 file, sau khi ghép bốn bài soát): thiếu `.env` thì `dung` dừng với câu hướng dẫn; có `.env` thì `dung` 20 file sạch, `dem` 25 of 25, `test: 12 files, 589 PASS, 0 FAIL, 0 with SQL errors.`, `demo-2-3.sql` và `demo-2-4.sql` thoát 0, `npm ci` hai thư mục cài được, `npm test` 163 pass, build xanh. Lần này không gọi thử API từ mã trong gói.

Thư mục trống này vẫn trên máy anh và vẫn dùng container `btl2-sql`, nên chưa phải "máy sạch" theo cột Xong khi của B33 bước 2. Chứng minh trên máy khác cần một bạn Windows bung gói và chạy `dung` (cùng việc với Cổng 0).

## Nội dung từng mục còn chờ

Vai A viết mỗi mục dưới đây khi task tương ứng đã ghép vào `main`, lấy mã từ file SQL và ảnh từ `btl2/docs/hinh/`. Bài soát của các bạn làm đổi mã thì sửa mục đó theo. Mục 4.4.1 là mẫu về bố cục và độ dài. `AGENTS.md` giữ nguyên: vai B đến E không sửa thư mục này.

| Dòng | Mục báo cáo | Phải có, theo đề và phiếu chấm |
| --- | --- | --- |
| 2.1 | 4.3 | Một đoạn nói bảng COURSE và ba thủ tục. Bảng các lỗi kiểm tra kèm số lỗi và thông báo. Đoạn riêng cho luật xóa: khi nào được xóa, khi nào không, vì sao cần xóa (đề hỏi đúng ba ý này). Mã một thủ tục, hai thủ tục còn lại mô tả bằng lời. Lệnh gọi và ảnh kết quả |
| 2.2.2 | 4.4.2 | Thuộc tính dẫn xuất Score và Passed, Passed tính từ Score nên Score tính trước (đề nêu đúng tình huống này). Bảng thao tác DML làm đổi giá trị, cùng dạng Table 4.5. Mã view và một trigger. Kịch bản thử và ảnh |
| 2.3 | 4.5 | Mỗi thủ tục một đoạn: tham số ứng với điều kiện WHERE hoặc HAVING nào, nối những bảng nào, sắp xếp theo gì. Mã hai thủ tục. Lệnh gọi và ảnh kết quả |
| 2.4 | 4.6 | Mỗi hàm một đoạn: tham số và cách kiểm tra tham số, con trỏ duyệt gì, IF hoặc vòng lặp tính gì, câu truy vấn nào lấy dữ liệu. Mã hai hàm (có thể cắt bớt). Lệnh gọi và ảnh kết quả |
| 3.1 | 5.1 | Thêm, sửa, xóa đều gọi thủ tục 2.1. Một câu về kiểm tra đầu vào (đã có). Ảnh thêm, sửa, xóa bị chặn |
| 3.2 | 5.2 | Danh sách lấy từ thủ tục 2.3. Các điều khiển lọc và sắp xếp. Sửa và xóa ngay trên danh sách. Thông báo lỗi cụ thể. Ảnh |
| 3.3 | 5.3 | Màn hình gọi thủ tục thống kê và hai hàm. Kiểm tra đầu vào. Ảnh |

## Luật viết của hai file nội dung

Áp luật văn phong của báo cáo BTL1: tiếng Anh, mỗi câu tối đa 35 từ, tiêu đề viết hoa kiểu câu, không gạch đầu dòng, không em dash hay en dash, bảng kẻ khung đủ. Bài mẫu dùng gạch đầu dòng ở phần ứng dụng; báo cáo này không theo chỗ đó. Mã trích chép nguyên từ file SQL đang chạy, không viết lại theo trí nhớ. Mỗi hình và bảng có số và chú thích, và được nhắc tới trong đoạn văn trước nó.

## Số liệu phải soát lại trước khi nộp

Bảng lập ngày 30/11/2026. Ngày 1/12 (B33) em soát lại từng dòng trên database dựng từ `main` (sau B29): mọi con số trong `4-physical-design.md` khớp, kết quả ở cột cuối.

| Con số trong báo cáo | Ở đâu | Soát bằng | Kết quả ngày 1/12 (B33) |
| --- | --- | --- | --- |
| 25 khóa chính, 34 khóa ngoại, 40 CHECK (36 trước B29), 8 UNIQUE, 4 mục lọc duy nhất | 4.1.2 | Đếm trong `sys.objects` và `sys.indexes` (ảnh B05-1) | Khớp: PRIMARY_KEY 25, FOREIGN_KEY 34, CHECK 40, UNIQUE 8, 4 mục lọc |
| 31 trigger ràng buộc (thêm 5 trigger tính Score, Passed ở file `05`, tổng 36) | 4.1.3 | Đếm SQL_TRIGGER trong `sys.objects`; tên năm trigger Score, Passed trong `sys.triggers` | Khớp: 36 trigger, trong đó 5 là trg_QUIZ_ATTEMPT_ScorePassed, trg_SELECTS_Score, trg_ANSWER_OPTION_Score, trg_QUIZ_QUESTION_Score, trg_QUIZ_Passed. Ngày 2/12 thêm trg_COURSE_R05_KeepPublishedAt và trg_COURSE_QUESTION_KeepCourse: catalog đếm 38, mục 4.1.3 ghi 33 trigger ràng buộc |
| Số dòng 25 bảng, tổng 496 | 4.2.2, Table 4.3 | `python3 tools/chay_btl2.py dem` so từng bảng với Table 4.3 | Khớp cả 25 bảng, tổng 496 |
| Tám khóa học | Table 4.4 | Câu SELECT đếm bài, phút video, mục tiêu học và ghi danh của từng khóa | Khớp cả tám dòng, bảy cột |
| Năm bước demo 2.2.1 | Table 4.8 | `python3 tools/chay_btl2.py demo demo-2-2-1.sql` | Khớp: bước 1, 4, 5 chặn 50006, bước 2, 3 cho qua |
| 12 file test, 678 PASS; 496 dòng; 40 CHECK; 33 trigger ràng buộc (file `03` và `04`) | `btl2/README.md` (README của gói nộp, viết cứng các con số này) | `test`, `dem` và câu đếm catalog như các dòng trên | Khớp ngày 1/12 với 499 PASS; ngày 2/12 lượt sửa theo rà soát thêm 13 case nên README và ảnh B05-1 đổi sang 512 PASS, các số khác giữ nguyên. Cùng ngày thêm hai trigger giữ (từ điển v1.10) và 9 case: 521 PASS, 33 trigger ràng buộc, 38 trigger trong catalog; README và ảnh B05-1 đổi theo. Ngày 3/12 lượt sửa theo bản rà soát 3/12 thêm 7 case (S6, L3, L4): 528 PASS, số trigger giữ nguyên; README đổi theo, ảnh B05-1 chưa chụp lại. Ngày 5/12 ghép bốn bài soát (pull request số 22 đến 25: cụm Quiz 22 case, mục 2.2.2 8 case, mục 2.3 12 case kèm bản sửa hai thủ tục, cụm Học tập 19 case): 589 PASS, số trigger giữ nguyên; README đổi theo, ảnh ảnh B05-1 vẽ lại dòng cuối thành 589 PASS cùng ngày (các số đếm catalog và `dem` trong ảnh đã đếm lại, không đổi). Ngày 6/12 ghép ba bài soát của vai B (pull request số 28 đến 30: cụm Tài khoản 43 case, cụm Khóa học 28 case, mục 2.1 18 case): 678 PASS, số trigger và số đếm catalog giữ nguyên; README đổi theo, ảnh B05-1 vẽ lại dòng cuối thành 678 PASS. Bài soát của vai E không thêm case |
