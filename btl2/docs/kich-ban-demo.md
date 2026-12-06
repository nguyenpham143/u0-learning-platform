# Kịch bản demo BTL2 (bản nháp cho B31)

Bản nháp này viết ở B33 ngày 1/12/2026, đi theo thứ tự phiếu chấm từ 1.1 đến 3.3. Lệnh SQL và kết quả lấy từ lần chạy trên `main` cùng ngày (`test` 12 file 499 PASS). Ngày 2/12, sau lượt rà soát và hai trigger giữ, hai con số toàn cục đổi theo `main` ở 51fcc69: `test` 12 file 521 PASS và 38 trigger trong catalog (ảnh B05-1 đã chụp lại); sáu demo vẫn thoát 0 trên commit đó, còn chữ in ra ghi trong các bảng dưới là của lần chạy 1/12. Ngày 3/12, lượt sửa theo bản rà soát 3/12 thêm 7 case: `test` 12 file 528 PASS, vẫn 38 trigger, sáu demo vẫn thoát 0. Ngày 5/12, sau khi ghép bốn bài soát của vai C và vai D (kèm bản sửa `@Keyword` và `@MinAvgRating` của mục 2.3): `test` 12 file 589 PASS, vẫn 38 trigger, sáu demo vẫn thoát 0 trên `main` ở d3e37f2. Ngày 6/12, sau khi ghép ba bài soát của vai B (chỉ thêm case test): `test` 12 file 678 PASS, sáu demo vẫn thoát 0 trên `main` ở e5f9b7a. Thao tác ứng dụng lấy từ mười lăm tình huống của B29 và ảnh B26 đến B28, cũng chụp ngày 1/12. Ai trình bày phần nào, demo bao lâu và trên máy nào là việc của B31: anh chốt khi có H1 và H3. Diễn tập xong thì sửa file này theo những gì thấy thật.

Chữ trong cột "Kết quả đúng" là chữ máy in ra, để người trình bày đọc được ngay chỗ đáng chú ý. Mỗi bước chặn của SQL in một dòng `Blocked with error <số>: <thông báo>`; mỗi bước cho qua in bảng trước và sau.

## Chuẩn bị trước buổi demo

| Bước | Việc | Đúng khi |
| --- | --- | --- |
| 1 | Bật SQL Server: macOS chạy `docker start btl2-sql`, Windows kiểm dịch vụ SQL Server đang chạy | `python3 tools/chay_btl2.py dem` không báo lỗi kết nối |
| 2 | `python3 tools/chay_btl2.py dung` | `dung: 20 files ran without error.` |
| 3 | Chạy API và giao diện ở hai terminal: `npm run dev --prefix btl2/app/server` và `npm run dev --prefix btl2/app/web` | Mở `http://localhost:5173` thấy trang Courses với tám khóa học |
| 4 | Đặt cửa sổ trình duyệt khoảng 1366x860, ô Acting as chọn giảng viên 6 (chủ khóa 1) | Góc phải ghi `Acting as Đặng Quốc Bảo (#6)` |
| 5 | Mở sẵn một terminal ở thư mục gốc cho lệnh demo, và VS Code (hoặc SSMS) mở thư mục `btl2/sql/` để giảng viên hỏi mã | Gõ lệnh được ngay |

Không chạy `test` trong buổi demo, vì nó dựng lại database cho từng file và để lại dữ liệu của file test cuối. Giảng viên muốn xem thì chạy rồi `dung` lại trước khi sang phần ứng dụng. Các file demo SQL tự rollback, nên chạy lại bao nhiêu lần cũng được.

## Phần 1: tạo database và dữ liệu (phiếu chấm 1.1, 1.2)

| Phiếu chấm | Làm gì | Kết quả đúng |
| --- | --- | --- |
| 1.1 Bảng, kiểu dữ liệu, ràng buộc khai báo | Mở `01-tables.sql` ở bảng COURSE: kiểu cột, CHECK của Status và CK_COURSE_LivePublishedAt, khóa ngoại; rồi bảng TEACHES với mục lọc duy nhất `UX_TEACHES_R03_OneOwner` | Đọc mã, không chạy. Số liệu toàn database ở ảnh B05-1: 25 bảng, 25 khóa chính, 34 khóa ngoại, 40 CHECK, 8 UNIQUE, 4 mục lọc duy nhất, 38 trigger (33 trigger ràng buộc, 5 trigger tính Score, Passed) |
| 1.1 Ràng buộc ngữ nghĩa | `python3 tools/chay_btl2.py demo demo-constraints.sql` | Năm cụm, 17 bước chặn và 6 bước cho qua. Ví dụ `Blocked with error 50003: R03: Course 1 would have no owner.`, `Blocked with error 50005: R05: Course 4 has been Live since 2026-09-10 10:00, so its topics cannot change (topic 9).` Số lỗi là 50000 cộng số ràng buộc |
| 1.2 Dữ liệu mẫu | `python3 tools/chay_btl2.py dem` | 25 dòng tên bảng kèm số dòng, cuối cùng `dem: 25 of 25 tables, 0 under 5 rows.` Tổng 496 dòng. Tám khóa học phủ đủ năm Status (Table 4.4 của báo cáo) |

## Phần 2: chín đối tượng SQL (phiếu chấm 2.1 đến 2.4)

Mỗi mục chạy đúng một lệnh `python3 tools/chay_btl2.py demo <file>`. Bảng dưới chỉ ghi các bước đáng nói; đầu ra đủ ở ảnh B21-2 đến B24-3.

| Phiếu chấm | File demo | Bước nên dừng lại giải thích | Kết quả đúng |
| --- | --- | --- | --- |
| 2.1 Thêm | `demo-2-1.sql` | Bước 1 và 2 | Bước 1 tạo khóa Draft có giảng viên 6 làm chủ. Bước 2 chặn ba lần: `51002` (tiêu đề 3 ký tự), `51007` (chọn danh mục cấp trên Development), `51008` (trùng tiêu đề của cùng chủ, không phân biệt hoa thường) |
| 2.1 Sửa | Như trên | Bước 3 đến 7 | Bước 4 chặn `51012` (giảng viên 7 không dạy khóa 1), `51021` (khóa 6 đang In Review), `51013` (người không phải chủ đổi Status), `51023` (Live không về Draft). Bước 5: lỗi `50006` của trigger 2.2.1 đi xuyên qua thủ tục |
| 2.1 Xóa | Như trên | Bước 8 và 9 | Bước 8 chặn `51034` (không phải chủ), `51032` (khóa 1 có 6 ghi danh), `51033` (khóa 7 có lịch sử duyệt). Bước 9 chủ xóa khóa Draft 8, nội dung đi theo. Câu trả lời cho đề: chỉ xóa được khóa Draft chưa có người học và chưa từng gửi duyệt; khóa đã Live thì chuyển Unpublished |
| 2.2.1 Trigger ràng buộc (R06) | `demo-2-2-1.sql` | Bước 1, 4 và 5 | Bước 1 chặn khóa 8 gửi duyệt: `3 lessons (minimum 5), 10 video minutes (minimum 15), 2 learning outcomes (minimum 4)`. Bước 2, 3 cho qua sau khi đủ nội dung. Bước 4 và 5 chặn xóa bài, đổi video thành bài viết của khóa Live 4: trigger nằm trên cả bảng con, không chỉ COURSE |
| 2.2.2 Trigger tính toán (Score, Passed) | `demo-2-2-2.sql` | Bước 1, 3, 5 và 7 | Quiz 3, ba lần làm bắt đầu 6, 4, 2 điểm. Bước 1 chèn SELECTS làm lần làm 2 từ 4 lên 6 điểm và Passed từ 0 thành 1; bước 3 hạ PassingScore từ 70 xuống 60 nên 4 trên 6 thành đạt; bước 5 ghi tay Score = 100 thì trigger đặt lại 4; bước 7 một câu UPDATE đổi đáp án của cả ba lần làm |
| 2.3 Thủ tục 1 (usp_Course_Search) | `demo-2-3.sql` | Bước 1 đến 5 | Bước 1 danh mục cha Development lấy cả danh mục con; bước 4 từ khóa `50%` tìm như chữ thường; bước 5 chặn `52001` (cột sắp không có) và `52003` (Level `Hard`) |
| 2.3 Thủ tục 2 (usp_Course_Statistics) | Như trên | Bước 6 đến 10 | Bước 7: HAVING giữ khóa có ít nhất 3 ghi danh và điểm từ 4.0, còn khóa 3 (4.8) và khóa 1 (4.5); khóa 2 (3.5) bị loại. Bước 8: lọc tháng 10 tính trọn ngày 20/10. Bước 10 chặn `52011` (khoảng ngày ngược) và `52013` (điểm ngoài 1.0 đến 5.0) |
| 2.4 Hàm 1 (fn_LearningStreakDays) | `demo-2-4.sql` | Bước 1 đến 4 | Học viên 10 học 26 đến 29/10 nên chuỗi tới 30/10 là 4 ngày; học viên 11 nghỉ ngày 22/10 nên chuỗi đứt. Đầu vào sai trả số âm vì hàm không THROW được |
| 2.4 Hàm 2 (fn_EnrollmentCompletionCheck) | Như trên | Bước 5 đến 7 | Bước 5: ghi danh 1 `Eligible: 7/7 lessons completed, 1/1 practice tests passed.`; ghi danh 2 `Not eligible` kèm module 2 và 3 còn thiếu; ghi danh 3 `Not eligible: enrollment 3 is Withdrawn.`; ghi danh 13 thiếu bài kiểm tra luyện tập của module 2. Bước 6: mã 999 và NULL trả chuỗi mở đầu `Invalid input`. Bước 7: hàm đọc Passed do trigger 2.2.2 ghi |

Khi xóa, thủ tục kiểm theo thứ tự 51030, 51034, 51032, 51033, 51031 và dừng ở lỗi đầu tiên. Giảng viên hỏi vì sao cần thủ tục xóa và vì sao chặn thì dùng lý lẽ của mục 4.3 báo cáo. Thủ tục xóa có để giảng viên dọn khóa nháp bỏ dở hoặc tạo nhầm. Khóa có ghi danh mang lịch sử học, đánh giá và câu hỏi của người khác. Khóa có lịch sử duyệt mang hồ sơ quyết định của quản trị viên.

## Phần 3: ứng dụng (phiếu chấm 3.1 đến 3.3)

Trình bày 3.1 trước như một màn hình riêng: mở hộp thoại New course và nói đây là màn hình thêm, sửa, xóa, rồi mới sang danh sách của 3.2. Mỗi lần ứng dụng ghi vào database, có thể mở terminal chạy một câu SELECT để cho thấy dữ liệu đổi thật.

| Phiếu chấm | Thao tác | Kết quả đúng | Ảnh |
| --- | --- | --- | --- |
| 3.1 Kiểm tra đầu vào | Acting as 6, bấm New course, gõ tiêu đề `abc`, bấm lưu | Ô Title báo lỗi ngay, không có yêu cầu nào gửi đi | B26-2 |
| 3.1 Thêm | Sửa tiêu đề thành `Thiết kế cơ sở dữ liệu với SQL Server`, chọn danh mục Databases, lưu | Thông báo `Course 9 was created as a Draft.`, khóa 9 đứng đầu danh sách với Status Draft | B26-1 |
| 3.1 Sửa | Bấm Edit ở khóa 9, đổi Subtitle, lưu | Dòng khóa 9 hiện Subtitle mới ngay | B26-5 (ảnh chụp khi sửa khóa 7) |
| 3.1 Xóa bị chặn | Bấm Edit ở khóa 1 để mở hộp thoại 3.1, bấm Delete trong hộp thoại, xác nhận (nút Delete trên dòng của danh sách 3.2 gọi cùng thủ tục) | Hiện `Course 1 has 6 enrollments. A course with learners cannot be deleted.` kèm `Code: 51032` | B26-4, B27-3 |
| 3.1 Xóa được | Bấm Edit ở khóa 9 vừa tạo, bấm Delete trong hộp thoại, xác nhận | `Course 9 was deleted.`, khóa 9 biến mất | Không có |
| 3.2 Danh sách và sắp xếp | Bấm tiêu đề cột Course | Bảng sắp theo Title; lệnh sắp chạy trong thủ tục, không sắp ở trình duyệt | B27-1 |
| 3.2 Lọc | Gõ `SQL` vào ô tìm kiếm rồi xóa; chọn Level Beginner rồi bấm nút xóa của ô | Mỗi lần lọc gọi lại `usp_Course_Search`: `SQL` ra khóa 1, Beginner ra 3 khóa, xóa ô thì về đủ 8 khóa | Không có |
| 3.2 Đổi Status ngay trên dòng | Acting as 7 (chủ khóa 5), ô Change của khóa 5 chọn Live | Khóa 5 sang Live, Description giữ nguyên | B27-2 |
| 3.2 Lỗi cụ thể | Acting as 9 (đồng dạy khóa 2), ô Change của khóa 2 chọn Unpublished | `Only the owner of course 2 can change its status.` kèm `Code: 51013`, Status vẫn Live | Không có |
| 3.2 Không có kết quả | Gõ `%` vào ô tìm kiếm | `No course matches these filters.` | B27-6 |
| 3.3 Thủ tục thống kê | Trang Statistics, Min enrollments 3 | Ba khóa 3 (4.8), 1 (4.5), 2 (3.5) | B28-1 |
| 3.3 Lọc ngày | Khoảng 2026-10-02 đến 2026-10-20 (khớp ảnh B28-2 và Figure 5.10) | Ghi danh lúc 18:00 ngày 20/10 vẫn được đếm; khóa 2 và 3 hiện `No ratings` | B28-2 |
| 3.3 Chặn đầu vào | Ngày bắt đầu sau ngày kết thúc | Trang báo lỗi, không gọi thủ tục | B28-3 |
| 3.3 Hàm 1 và hàm 2, đạt | Đặt As of là 2026-10-30 trước, chọn học viên 10 và ghi danh 1 | Chuỗi 4 ngày, kết quả Eligible màu xanh | B28-4 |
| 3.3 Hàm 2, chưa đạt | Chọn học viên 11 (Trương Mỹ Linh) và ghi danh 2 | `Not eligible` màu vàng, liệt kê module 2 và module 3 còn thiếu | B28-5 |

As of mặc định là hôm nay, mà dữ liệu mẫu chỉ có tháng 9 và 10/2026, nên quên đặt 30/10 thì chuỗi ngày ra "No streak". Khi giảng viên hỏi về bước Lọc ngày: khoảng ngày lọc theo ngày ghi danh (EnrolledAt), còn điểm trung bình chỉ tính review Visible của các lần ghi danh nằm trong khoảng, nên khóa 2 và 3 hiện `No ratings` ở khoảng 2/10 đến 20/10 dù bỏ lọc thì có điểm (bài soát của vai E nêu điểm này). Xong phần ứng dụng thì chạy `python3 tools/chay_btl2.py dung` để database về dữ liệu mẫu, vì 3.2 đã đổi Status khóa 5.

## Câu hỏi dễ gặp

Mục "Nhận xét để lại, không sửa trong B29" của `btl2/docs/bao-cao/README.md` có sẵn ý trả lời cho các câu hay bị hỏi: thân trigger của 2.2.1 và 2.2.2 giống nhau, R21 đến R25 dùng trigger trong khi R23 dùng khóa ngoại ghép, sắp theo Level đi theo chữ cái, giảng viên đồng dạy vẫn thấy ô Change. Câu hỏi về từng cụm và từng mục do người soát cụm và mục đó trả lời (B30), theo trang của họ trong `btl2/docs/giai-thich/`.

## Còn chờ anh chốt ở B31

| Việc | Vì sao chưa có |
| --- | --- |
| Ai trình bày phần nào và thứ tự người nói | Anh phân sau khi các bạn soát xong cụm và mục của mình |
| Thời lượng, có phải demo trên máy phòng lab không | Chờ giảng viên trả lời H1 |
| Máy demo và máy dự phòng | H3 chưa chốt; chưa máy Windows nào chạy `dung` (Cổng 0) |
