# Báo cáo BTL2: khung, tình trạng và bằng chứng theo phiếu chấm

Thư mục này chứa bản markdown tiếng Anh của báo cáo BTL2 (bước 3 của B33). Hai file nội dung là `4-physical-design.md` và `5-application.md`. File này là tài liệu làm việc của nhóm, không đi vào báo cáo.

Báo cáo viết trước khi giảng viên trả lời H1 (có phải nộp báo cáo hay không) và trước B29. Nếu H1 trả lời "không phải nộp" thì thư mục này dừng ở đây; ảnh và bảng bằng chứng bên dưới vẫn dùng được cho B29 và buổi demo.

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
| 5.1 Data management interface | 3.1 | Vai A | Đã viết đủ (1/12, trên nhánh `b25-api-courses`) |
| 5.2 Data retrieval and list interface | 3.2 | Vai A | Đã viết đủ (1/12, trên nhánh `b25-api-courses`) |
| 5.3 Procedure and function demonstration | 3.3 | Vai A | Đã viết đủ (1/12, trên nhánh `b25-api-courses`) |

Chỗ chờ trong hai file nội dung là dòng trích dẫn bắt đầu bằng `> TODO`. Tìm chữ `TODO` để biết còn bao nhiêu chỗ.

## Việc anh cần quyết

| Việc | Em đang để | Lựa chọn khác |
| --- | --- | --- |
| Đánh số | Part 4 và Part 5, nối tiếp Part 1 đến Part 3 của BTL1 trong cùng một file Overleaf | Báo cáo BTL2 đứng riêng, có bìa và Introduction riêng |
| Conclusion | Không viết, vì đề và phiếu chấm không đòi | Thêm một đoạn khoảng 120 từ như bài mẫu |
| Bảng phân công BTL2 | Chưa viết vào báo cáo. Dự thảo lấy từ cột Người làm của bảng Tiến độ nằm ở mục dưới | Thêm vào Introduction khi B21 đến B24 đã ghép |
| Độ dài mã trích | Trích hai bảng, một trigger ràng buộc, view và một trigger của 2.2.1 | Trích đủ 25 bảng như bài mẫu (thêm khoảng 8 trang) |
| Đường lên Overleaf | Chưa làm. `tools/xuat_latex.py` chỉ sinh các file của BTL1 và xóa file lạ trong `BTL/` | Mở rộng script đó cho Part 4, Part 5 khi nội dung đã đủ |

## Dự thảo bảng phân công (chờ anh soát)

Bảng này chép bảng Tiến độ ngày 30/11/2026, sau khi anh đổi cách chia việc: vai A viết mọi mục, vai B đến E soát.

| Thành viên | Vai | Mục phần 2 của vai | Tình trạng mục phần 2 | Việc theo bảng Tiến độ |
| --- | --- | --- | --- | --- |
| Nguyễn Đình Đăng Khoa | A | 2.2.1 | Đã viết (B19) | B03 đến B07, B12 đến B14, B20; làm thay B08 đến B11, B15 đến B18, một route của B25 và phần giao diện của B26; từ 30/11 làm B21 đến B28, B32, B33 |
| Phạm Vũ Khôi Nguyên | B | 2.1 | Vai A viết 30/11 (B21), chờ soát | Soát cụm Khóa học, cụm Tài khoản, mục 2.1 và màn hình 3.1 |
| Kiều Gia Bảo | C | 2.2.2 | Vai A viết 30/11 (B22), chờ soát | Soát cụm Quiz, mục 2.2.2 và API khóa học |
| Lê Bảo Huy | D | 2.3 | Vai A viết 30/11 (B23), chờ soát | Soát cụm Học tập, mục 2.3 và màn hình 3.2 |
| Nguyễn Hồng Huy Hoàng | E | 2.4 | Vai A viết 30/11 (B24), chờ soát | Soát cụm Tương tác, mục 2.4, API thống kê và màn hình 3.3 |

Bảng phân công đưa vào báo cáo ghi thế nào là việc anh quyết; em không tự điền.

## Bằng chứng theo phiếu chấm

Đây là bước 1 của B33. Thư mục `btl2/docs/hinh/` có 15 ảnh lúc lập bảng (30/11); mỗi task đóng xong thì thêm ảnh của nó và sửa dòng tương ứng. Cột "Ảnh còn thiếu" là ảnh phải chụp trước khi báo cáo đủ; tên ảnh theo mẫu `Bnn-m-mo-ta.png`.

| Dòng phiếu chấm | Mục báo cáo | Nguồn | Ảnh đã có | Ảnh còn thiếu | Người chụp ảnh |
| --- | --- | --- | --- | --- | --- |
| 1.1 Đủ bảng, kiểu dữ liệu, ràng buộc | 4.1 | `01-tables.sql`, năm file `03-triggers-*.sql` | B05-1 (dựng và đếm), B14-1 đến B18-2 (test và demo năm cụm) | Chụp lại B05-1: dòng cuối còn ghi `test: 4 files, 156 PASS` của ngày 28/11 | Vai A |
| 1.2 Dữ liệu đủ và có nghĩa | 4.2 | Sáu file `09-data-*.sql` | B05-1 (kết quả `dem`) | Một ảnh SELECT bảng COURSE hoặc ảnh danh sách trên ứng dụng | Vai A |
| 2.1 Thêm | 4.3 | `06-proc-2-1.sql`, `demo/demo-2-1.sql` | B21-1 (63 case), B21-2 (bước 1, 2 của demo) | Không | Vai A |
| 2.1 Sửa | 4.3 | Như trên | B21-2 (bước 3 đến 5), B21-3 (bước 6, 7) | Không | Vai A |
| 2.1 Xóa | 4.3 | Như trên | B21-3 (bước 8, 9) | Không | Vai A |
| 2.2 Trigger 1 (ràng buộc) | 4.4.1 | `02-view-2-2-1.sql`, `04-trigger-2-2-1.sql`, `demo-2-2-1.sql` | B19-1, B19-2 | Không | Vai A |
| 2.2 Trigger 2 (tính toán) | 4.4.2 | `02-view-2-2-2.sql`, `05-trigger-2-2-2.sql`, `demo/demo-2-2-2.sql` | B22-1 (32 case), B22-2 và B22-3 (demo tám bước) | Không | Vai A |
| 2.3 Thủ tục 1 | 4.5 | `07-proc-2-3.sql`, `demo/demo-2-3.sql` | B23-1 (47 case), B23-2 (usp_Course_Search) | Không | Vai A |
| 2.3 Thủ tục 2 | 4.5 | Như trên | B23-3 (usp_Course_Statistics, bước 7 thấy HAVING loại bớt dòng) | Không | Vai A |
| 2.4 Hàm 1 | 4.6 | `08-func-2-4.sql`, `demo/demo-2-4.sql` | B24-1 (32 case), B24-2 (fn_LearningStreakDays) | Không | Vai A |
| 2.4 Hàm 2 | 4.6 | Như trên | B24-3 (fn_EnrollmentCompletionCheck) | Không | Vai A |
| 3.1 Giao diện thêm, sửa, xóa | 5.1 | `CourseFormModal.jsx`, `routes/courses.js` của B25 | B26-2 (kiểm tra đầu vào), B26-1 (thêm), B26-5 (sửa), B26-3 (lỗi 51002 của thủ tục), B26-4 (xóa bị chặn 51032) | Không | Vai A |
| 3.2 Giao diện danh sách | 5.2 | `CourseListPage.jsx` | B27-1 (sắp theo Title), B27-2 (đổi Status nhanh), B27-3 (xóa bị chặn 51032), B27-4 (hai tab, 51020), B27-5 (đang tải), B27-6 (không có kết quả) | Không | Vai A |
| 3.3 Giao diện hàm, thủ tục | 5.3 | `StatisticsPage.jsx`, `routes/statistics.js` của B32 | B28-1 (Min enrollments 3), B28-2 (lọc ngày, No ratings), B28-3 (chặn khoảng ngày ngược), B28-4 (chuỗi 4 ngày, Eligible), B28-5 (Not eligible), B28-6 (-1 và Invalid input, thử bằng lựa chọn tạm) | Không | Vai A |

Ảnh B13-1 (trang danh mục của khung giao diện) không gắn với dòng phiếu chấm nào và sẽ lỗi thời khi 3.2 xong, nên báo cáo không dùng.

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

Các con số dưới đây đúng với `main` ngày 30/11/2026 và sẽ đổi khi B21 đến B24 ghép vào.

| Con số trong báo cáo | Ở đâu | Soát bằng |
| --- | --- | --- |
| 25 khóa chính, 34 khóa ngoại, 36 CHECK, 8 UNIQUE, 4 mục lọc duy nhất | 4.1.2 | Ảnh B05-1 hoặc đếm trong `01-tables.sql` |
| 31 trigger ràng buộc (thêm 5 trigger tính Score, Passed ở file `05`, tổng 36) | 4.1.3 | Đếm `CREATE OR ALTER TRIGGER` trong các file `03` và `04` |
| Số dòng 25 bảng, tổng 496 | 4.2.2, Table 4.3 | `python3 tools/chay_btl2.py dem` |
| Tám khóa học | Table 4.4 | Bảng chú thích đầu `09-data-2-courses.sql` và `vw_CoursePublicationCheck` |
| Năm bước demo 2.2.1 | Table 4.6 | `python3 tools/chay_btl2.py demo demo-2-2-1.sql` |
