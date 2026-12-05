# Mục 2.3: hai thủ tục truy vấn usp_Course_Search và usp_Course_Statistics

Mục 2.3 gồm hai thủ tục chỉ đọc trong `btl2/sql/07-proc-2-3.sql`. `usp_Course_Search` lọc và sắp xếp danh sách khóa học, là nguồn của màn hình 3.2. `usp_Course_Statistics` gom số liệu ghi danh và đánh giá theo khóa, là nguồn của màn hình 3.3. Mọi tham số đi vào WHERE, HAVING hoặc chọn cột của ORDER BY, đúng yêu cầu của đề. Đặc tả chi tiết ở mục 8.4 của `btl2/docs/dac-ta-btl2.md`.

## Mục đích nghiệp vụ

Giảng viên và admin cần tìm nhanh một khóa trong danh mục theo tên, danh mục, trình độ và trạng thái, giống ô tìm kiếm và thanh lọc của Udemy. Đó là việc của `usp_Course_Search`. Họ cũng cần biết khóa nào hút học viên, bao nhiêu người học xong và khóa được chấm mấy sao, để quyết định khóa nào cần sửa. Đó là việc của `usp_Course_Statistics`, đồng thời là nơi duy nhất tính thuộc tính dẫn xuất AverageRating của COURSE.

## Đối tượng SQL và bảng liên quan

| Thủ tục | Bảng nối | Mệnh đề theo đề | Tham số |
| --- | --- | --- | --- |
| `usp_Course_Search` | COURSE (bảng của mục 2.1), CATEGORY hai lần (danh mục của khóa và danh mục cấp trên), TEACHES (dòng chủ khóa), USER_ACCOUNT (tên chủ khóa) | WHERE bốn điều kiện tùy chọn, ORDER BY theo cột và chiều do tham số chọn, CourseID tách hòa | @Keyword, @CategoryID, @Level, @Status, @SortBy, @SortDir |
| `usp_Course_Statistics` | COURSE, CATEGORY, ENROLLMENT, COURSE_REVIEW (LEFT JOIN, chỉ đánh giá Visible) | WHERE theo trạng thái khóa, khoảng ngày ghi danh, danh mục; GROUP BY khóa; COUNT, SUM, AVG; HAVING số ghi danh và điểm trung bình; ORDER BY điểm trung bình đã làm tròn | @CategoryID, @FromDate, @ToDate, @MinEnrollments, @MinAvgRating |

Phiếu chấm ghi "> 2 bảng", nên cả hai thủ tục nối từ bốn bảng trở lên. Tham số sai bị chặn bằng THROW trước câu truy vấn, số lỗi 52001 đến 52013 ở bảng cuối mục 8.4 của đặc tả. ORDER BY của `usp_Course_Search` dùng một biểu thức CASE cho mỗi cặp cột và chiều, vì chiều ASC hay DESC không truyền bằng tham số được và một CASE gộp cột chữ với cột ngày sẽ lỗi đổi kiểu; cách này tránh SQL động.

Hai thủ tục chỉ đọc nên không có thao tác DML nào làm chúng sai. Kết quả của chúng đổi theo dữ liệu: thêm, sửa, xóa COURSE qua mục 2.1 đổi danh sách; ghi danh mới, đổi Status của ENROLLMENT, thêm hay ẩn COURSE_REVIEW đổi số liệu thống kê.

## Cách chạy demo

Chạy `python3 tools/chay_btl2.py demo demo-2-3.sql`. Demo có mười bước. Bước 1 đến 5 là `usp_Course_Search`: lấy cả danh mục con khi chọn danh mục cấp trên, gộp ba điều kiện WHERE, đổi cột sắp xếp, tìm `50%` như chữ thường, và hai lệnh bị chặn (52001, 52003). Bước 6 đến 10 là `usp_Course_Statistics`: thống kê đủ năm khóa có học viên, HAVING hai điều kiện, WHERE theo tháng 10, lọc danh mục 3, và hai lệnh bị chặn (52011, 52013). Lần chạy ngày 3/12/2026 cho kết quả đúng với dữ liệu mẫu ở mục 7.3 của đặc tả; tính tay bước 8 (ghi danh tháng 10) cũng khớp: khóa 1 có hai lần ghi danh và một đánh giá 4.0, khóa 2 có hai lần chưa đánh giá, khóa 3 có một lần với đánh giá bị ẩn nên điểm trung bình là NULL.

## Câu giảng viên có thể hỏi

**Vì sao không truyền thẳng tên cột và chiều sắp xếp vào ORDER BY?** ORDER BY không nhận tên cột hay ASC, DESC từ biến; muốn vậy phải ghép chuỗi và chạy SQL động, dễ bị SQL injection. Thủ tục kiểm @SortBy, @SortDir thuộc danh sách cho phép (52001, 52002), rồi mỗi cặp cột và chiều có một CASE riêng, chỉ một CASE khác NULL. Case "2.3 Search: SortBy Title DESC" và bước 3 của demo cho thấy điều đó.

**Khóa có học viên nhưng chưa ai đánh giá thì điểm trung bình là bao nhiêu, và có bị loại khi lọc theo điểm không?** COURSE_REVIEW nối bằng LEFT JOIN nên khóa vẫn có dòng, AVG bỏ qua NULL nên điểm trung bình là NULL và khóa xếp cuối. Khi có @MinAvgRating thì so NULL với số cho kết quả không xác định, nên khóa bị loại. Xem case "2.3 Statistics: a course with a NULL average is left out when MinAvgRating is given". Cảnh báo "Null value is eliminated by an aggregate" là chính các lần ghi danh chưa có đánh giá đó, không phải lỗi.

**Lọc @ToDate là 20/10 thì lần ghi danh lúc 18 giờ ngày 20/10 có được tính không?** Có. Thủ tục so phần ngày của EnrolledAt với @ToDate, nên cả ngày 20/10 được tính, và không cộng thêm một ngày nên @ToDate 31/12/9999 không bị tràn. Xem hai case "ToDate 20 Oct counts the enrollment made on 20 Oct at 18:00" và "ToDate 19 Oct leaves that enrollment out".

## Kết quả soát

Vai D soát ngày 3/12/2026 theo mục "Soát mục phần 2" của `AGENTS.md`, nhánh `soat-muc-2-3`. Các lỗi L2 (thứ tự hòa theo Title), L3 (thoát ký tự `\`) và L4 (tràn ngày 9999-12-31) của bản rà soát 3/12 và lỗi ORDER BY của bản rà soát 1/12 đã được vá và có case. Thủ tục khớp mục 8.4 của đặc tả và đủ các mệnh đề đề đòi. Soát tìm ra hai chỗ, ghi bằng hai case FAIL ở cuối `btl2/sql/tests/test-07-proc-2-3.sql`.

| Case FAIL | Vì sao |
| --- | --- |
| `2.3 Search: a keyword of 101 characters is not cut to 100, so a title holding only its first 100 characters is not found` | @Keyword khai báo NVARCHAR(100) nên từ khóa dài hơn bị cắt im lặng còn 100 ký tự đầu, và thủ tục trả về khóa không chứa đủ từ khóa. Đây cùng loại lỗi mà @SortDir đã được nới thành VARCHAR(20) để tránh. Ô tìm kiếm của màn hình 3.2 không giới hạn độ dài, nên người dùng gặp được. Cách sửa gợi ý: nới @Keyword (tiêu đề dài tối đa 120 ký tự) hoặc báo lỗi khi từ khóa quá dài |
| `2.3 Statistics blocked: MinAvgRating 10 is above 5.0 and gets 52013, not a conversion error` | @MinAvgRating khai báo DECIMAL(2,1) chỉ chứa được -9.9 đến 9.9. Gọi với 10 trở lên thì SQL Server báo lỗi 8114 "Error converting data type int to decimal" ngay lúc truyền tham số, trước khi kiểm tra 52013 kịp chạy, nên thông báo không nói rõ vấn đề. API đã chặn giá trị này bằng 400, nên chỉ gặp khi gọi EXEC trực tiếp, ví dụ lúc demo hay vấn đáp. Cách sửa gợi ý: khai báo tham số rộng hơn, ví dụ DECIMAL(4,2), rồi để 52013 bắt |

Nhận xét khác, không ghi thành case FAIL. @MinAvgRating cũng làm tròn im lặng: gửi 4.75 thì thành 4.8. Lọc theo danh mục chỉ đi xuống một cấp, đúng với thiết kế hai cấp ở mục 1.2 của báo cáo BTL1, nhưng bảng CATEGORY không có ràng buộc nào chặn danh mục cấp ba; nếu ai thêm danh mục cấp ba thì chọn danh mục gốc sẽ bỏ sót khóa của nó. Bước 4 của demo tìm `50%` ra danh sách rỗng, chứng minh yếu; nên dựng tạm một khóa có `%` trong tiêu đề như case L3 để thấy nó được tìm ra.

Case mới cho qua (6 case): danh mục 2 lấy khóa 4 và 8 của danh mục con; giá trị chữ thường `live`, `title`, `asc` được nhận đúng; khóa Draft chưa có dòng chủ vẫn hiện với OwnerID NULL; @MinAvgRating ở hai biên 1.0 và 5.0; @FromDate bằng @ToDate; @MinEnrollments NULL tính như 1.

Màn hình 3.2: người soát đọc `CourseListPage.jsx` và `routes/courses.js`, chạy `npm test` của máy chủ (163 pass, 0 fail) và `npm run build` của giao diện (xanh). Mọi lọc và sắp xếp đi qua `GET /api/courses` xuống `usp_Course_Search`; ô đổi Status nhanh gọi `PATCH /api/courses/:id/status`, máy chủ đọc dòng đầy đủ trước khi gọi `usp_Course_Update`, nên Description không mất (tình huống 9 của bảng Điểm dễ hỏng). Thao tác thất bại hiện thông báo kèm số lỗi rồi tải lại danh sách (tình huống 6). Hai lỗi giao diện của bản rà soát 3/12 đã hết trong mã: U4, lỗi tải danh mục nay nằm ở biến trạng thái riêng `categoryError` nên lần tải danh sách thành công không xóa nó; U6, nút Edit đánh số từng lần bấm (`lastEdit`) nên câu trả lời đến muộn của lần bấm cũ bị bỏ, không mở nhầm khóa. Ô tìm kiếm không có giới hạn độ dài, nối với case FAIL thứ nhất ở trên.

Chạy thật ngày 3/12/2026 (API cổng 3001, giao diện cổng 5173, database dựng bằng `dung`, cửa sổ 1280 px), mọi thao tác ra đúng:

| Thao tác trên màn hình Courses | Kết quả |
| --- | --- |
| Gõ `react` vào ô tìm | Chỉ còn khóa 3 |
| Chọn danh mục cấp trên Development, bấm tiêu đề cột Course | Sáu khóa 6, 7, 5, 2, 3, 1 theo Title tăng dần, khớp bước 1 của demo |
| Gõ `SQL`, 97 khoảng trắng rồi `zzz` (103 ký tự) | Khóa 1 vẫn hiện dù tiêu đề không có `zzz`: case FAIL thứ nhất hiện ra trên giao diện. Ảnh `btl2/docs/hinh/B30-1-tu-khoa-qua-100-ky-tu.png` |
| Acting as giảng viên 6, xóa khóa 1 | Thông báo "Course 1 has 6 enrollments. A course with learners cannot be deleted." kèm Code 51032 |
| Giảng viên 6 đổi nhanh khóa 1 từ Live sang Unpublished | Thành công; Description của khóa 1 trước và sau giống hệt (tình huống 9) |
| Giảng viên 6 đổi nhanh khóa 2 của người khác | Thông báo "Instructor 6 does not teach course 2." kèm Code 51012, khóa 2 vẫn Live |
| Mở Edit khóa 8, xóa khóa 8 ở nơi khác, rồi bấm Save changes | Hộp thoại hiện "Course 8 does not exist." kèm Code 51020, danh sách phía sau tải lại và mất khóa 8 (tình huống 6) |

Một nhận xét nhỏ về giao diện: ở cửa sổ hẹp 800 px, hộp xác nhận Delete của cột cuối bị tràn ra ngoài mép phải và che mất nút Delete; ở 1280 px thì hiện đủ. Đặc tả nhắm bảng rộng 1200 px nên đây không phải lỗi.

### Xử lý ngày 5/12/2026

Người tích hợp sửa `07-proc-2-3.sql` ngay trên nhánh này. Hai case FAIL ở bảng trên nay PASS, và file test có thêm bốn case cho chính bản sửa.

| Lỗi | Sửa | Case |
| --- | --- | --- |
| Từ khóa dài hơn 100 ký tự bị cắt im lặng | `@Keyword` thành NVARCHAR(4000). Từ khóa dài hơn 1000 ký tự trả về danh sách rỗng mà không chạy LIKE, vì LIKE từ chối mẫu dài hơn 4000 ký tự bằng lỗi 8152 | Case FAIL thứ nhất nay PASS; thêm case từ khóa 1000 và 2500 ký tự không báo lỗi, và case từ khóa 119 ký tự có thật trong Subtitle vẫn tìm ra khóa |
| `MinAvgRating` 10 báo lỗi đổi kiểu 8114 | `@MinAvgRating` thành DECIMAL(38,2) để giá trị ngoài khoảng tới được phép kiểm 52013 | Case FAIL thứ hai nay PASS; thêm case -10 |
| `MinAvgRating` làm tròn im lặng (nhận xét không ghi thành case) | Cùng bản sửa trên: giá trị giữ hai chữ số thập phân, nên 5.01 không còn bị làm tròn xuống 5.0 rồi được nhận | Thêm case 5.01 báo 52013 |

Điểm trung bình đem so vẫn là bản làm tròn một chữ số như cột AverageRating, nên mức 4.75 nay giữ khóa hiện 4.8 và loại khóa hiện 4.7. Ba nhận xét còn lại (danh mục cấp ba, bước 4 của demo, hộp xác nhận Delete ở cửa sổ 800 px) chưa xử lý.
