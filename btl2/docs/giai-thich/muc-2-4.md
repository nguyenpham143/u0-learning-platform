# Mục 2.4: hai hàm về tiến độ của học viên

Mục 2.4 cài hai hàm vô hướng trong `btl2/sql/08-func-2-4.sql`: `fn_LearningStreakDays` và `fn_EnrollmentCompletionCheck`. Màn hình 3.3 gọi cả hai qua API thống kê (`btl2/app/server/src/routes/statistics.js`). Đặc tả ở mục 8.5 của `btl2/docs/dac-ta-btl2.md`.

## Mục đích nghiệp vụ

Chuỗi ngày học liên tiếp là con số quen thuộc trên các nền tảng học trực tuyến: nó cho học viên biết mình đã học đều bao nhiêu ngày tính tới một ngày cho trước. Kiểm tra hoàn thành trả lời câu hỏi một lần ghi danh đã được đánh dấu Completed chưa, và nếu chưa thì còn thiếu bài nào, bài kiểm tra luyện tập nào, ở module nào. Hai hàm phục vụ cả học viên lẫn giảng viên khi theo dõi tiến độ.

## Đối tượng SQL và bảng liên quan

| Hàm | Tham số và kết quả | Bảng đọc | Vì sao cần cursor |
| --- | --- | --- | --- |
| `fn_LearningStreakDays` | `@LearnerID INT`, `@AsOfDate DATE`, trả `INT`: số ngày liên tiếp có ít nhất một bài hoàn thành, đếm lùi từ `@AsOfDate` (ngày đầu được là `@AsOfDate` hoặc hôm trước). Trả `-1` khi học viên NULL hay không phải học viên, `-2` khi thiếu ngày | LEARNER, ENROLLMENT, LESSON_PROGRESS | Mỗi ngày phải so với ngày đọc ngay trước nó; cursor duyệt các ngày khác nhau theo thứ tự giảm dần và dừng ở chỗ đứt quãng đầu tiên. Một phép SUM hay COUNT không diễn đạt được điều này |
| `fn_EnrollmentCompletionCheck` | `@EnrollmentID INT`, trả `NVARCHAR(1000)` bắt đầu bằng `Invalid input: `, `Not eligible: ` hoặc `Eligible: ` | ENROLLMENT, MODULE, LESSON, LESSON_PROGRESS, QUIZ, QUIZ_ATTEMPT | Kết quả dựng theo từng module theo `DisplayOrder`: đếm bài, bài đã xong, practice test và practice test đã đạt, rồi IF quyết module đó có vào câu trả lời không |

SQL Server không cho THROW trong hàm, nên mỗi hàm kiểm tham số trước và báo lỗi qua giá trị trả về; màn hình 3.3 đổi các giá trị đó thành câu. `fn_EnrollmentCompletionCheck` đọc cột `Passed` do năm trigger của mục 2.2.2 giữ, nên luật chấm điểm không lặp lại ở đây.

## Thao tác DML ảnh hưởng

Hàm không ghi gì. Kết quả đổi theo các thao tác trên bảng nó đọc: thêm hay sửa LESSON_PROGRESS đổi chuỗi ngày và số bài đã xong; thêm bài, module, practice test đổi mẫu số; đổi `PassingScore` của QUIZ hay lựa chọn của một lần làm bài làm trigger 2.2.2 tính lại `Passed`, và hàm đọc ngay giá trị mới (bước 7 của demo).

## Cách chạy demo

Lệnh: `python tools/chay_btl2.py demo demo-2-4.sql` trên database vừa `dung`. Kết quả chạy thật ngày 6/12/2026:

| Bước | Thao tác | Kết quả |
| --- | --- | --- |
| 1 | Chuỗi ngày của học viên 10 tính tới 30/10, 27/10, 31/10 | 4, 2, 0 (học ngày 26 đến 29/10; ngày 29 có hai bài vẫn tính một ngày) |
| 2 | Học viên 11 tính tới 21/10, 23/10, 30/10 | 2, 1, 0 (ngày 22/10 đứt quãng) |
| 3 | Học viên không tồn tại, người không phải học viên, thiếu ngày | -1, -1, -2 |
| 4 | Gọi hàm trong một câu SELECT cho mọi học viên tới 30/10 | Học viên 10 có 4, còn lại 0 |
| 5 | Kiểm tra hoàn thành ghi danh 1, 2, 3, 13 | 1 `Eligible` (7/7 bài, 1/1 test); 2 thiếu module 2 và 3; 3 là Withdrawn; 13 đủ bài nhưng thiếu một practice test |
| 6 | Ghi danh 999 và NULL | `Invalid input: ...` |
| 7 | Hạ `PassingScore` của quiz 3 trong một giao dịch rồi ROLLBACK | Module 3 của ghi danh 2 đổi từ 0/1 sang 1/1 practice test |

Trên màn hình 3.3: đặt As of là 2026-10-30, chọn học viên 10 và ghi danh 1 (chuỗi 4 ngày, Eligible); đổi sang học viên 11 và ghi danh 2 (Not eligible, liệt kê module 2 và 3).

## Câu giảng viên có thể hỏi

**Vì sao hàm không báo lỗi bằng THROW như thủ tục?** SQL Server không cho THROW hay RAISERROR trong hàm do người dùng định nghĩa. Vì vậy hàm kiểm tham số trước rồi trả giá trị đặc biệt (`-1`, `-2`, tiền tố `Invalid input: `). API vẫn trả 400 cho mã sai định dạng hay ngày không hợp lệ trước khi gọi hàm; mã đúng kiểu nhưng không tồn tại thì trả 200 kèm giá trị báo lỗi của hàm.

**Học viên chưa học hôm nay thì chuỗi ngày có về 0 không?** Không. Ngày đầu tiên được phép là `@AsOfDate` hoặc hôm trước, nên chuỗi kết thúc hôm qua vẫn giữ nguyên cho tới hết hôm nay; như bước 1, học viên 10 tính tới 30/10 vẫn được 4 dù không học ngày 30.

**Một practice test làm nhiều lần đạt thì tính mấy lần?** Một lần. Hàm dùng `EXISTS` trên QUIZ_ATTEMPT có `Passed = 1` của đúng lần ghi danh đó, nên mỗi practice test chỉ cộng tối đa một.

## Kết quả soát

Vai E (Nguyễn Hồng Huy Hoàng) soát ngày 5/12/2026 trên bản ZIP của `main` lúc 528 PASS, bằng SQL Server Express trên Windows, sqlcmd ODBC và xác thực Windows, kèm API và trình duyệt Edge. Bạn gửi kết quả dạng một file markdown, không mở pull request và không thêm case test; vai A chép phần mục 2.4, API thống kê và màn hình 3.3 vào trang này ngày 6/12/2026, sửa những điểm cần sửa và đóng issue 19. Trên bản đó file test của mục đạt 32 PASS, 163 test API đạt, build giao diện xanh.

| Phần | Nhận xét của vai E | Xử lý |
| --- | --- | --- |
| `fn_LearningStreakDays` | Đạt yêu cầu 2.4: cursor duyệt ngày khác nhau, dừng ở chỗ đứt quãng; mã `-1`, `-2` đúng | Không cần sửa |
| `fn_EnrollmentCompletionCheck` | Đạt yêu cầu 2.4: cursor theo module, `EXISTS` để mỗi practice test chỉ tính một lần, đọc `Passed` của 2.2.2 | Không cần sửa |
| Demo Active sang Eligible | Bốn ghi danh trả `Eligible` đều đã Completed; ghi danh 13 chỉ thiếu một practice test, nên có thể thêm một ca trong giao dịch | Để sau hạn nộp: thêm bước thì kết quả demo đổi, ảnh B24-2 và B24-3 phải chụp lại |
| Cắt ở 1000 ký tự, CATCH của bước 7 chỉ in lỗi | Khóa lớn có thể mất phần cuối danh sách module; demo không báo thất bại cho `sqlcmd -b` | Giữ: giới hạn đã ghi ở mục 8.5 của đặc tả, dữ liệu mẫu dài nhất chưa tới 300 ký tự |
| Màn hình 3.3 khi tải danh mục hay học viên thất bại | Hai khối `catch` đổi lỗi thành mảng rỗng, ô chọn chỉ hiện `No data` | Đã sửa 6/12: `StatisticsPage.jsx` giữ lỗi trong `categoryError` và `learnerError` rồi hiện bằng `ErrorAlert`, cùng mẫu với `CourseListPage.jsx` |
| Nghĩa của số liệu thống kê | Khoảng ngày lọc theo ngày ghi danh; điểm trung bình chỉ tính review Visible trong khoảng, nên khóa 2 và 3 hiện `No ratings` ở khoảng 2/10 đến 20/10 | Đã thêm một câu vào `btl2/README.md` và `btl2/docs/kich-ban-demo.md` |
| README gói nộp | Coi sqlcmd ODBC là lỗi dù script hỗ trợ; thiếu cách đặt cổng khác 1433, thiếu `GET /api/health`, cảnh báo xóa database nằm sau lệnh | Đã sửa cả bốn ý trong `btl2/README.md` |
| README của API và README gốc | Lệnh cài chưa đổi sang `npm ci`; thiếu ví dụ completion-check và câu nói khi nào trả 200, khi nào 400 | Đã sửa 6/12 trong `btl2/app/server/README.md` và `README.md`; các câu trả lời trong ví dụ thử lại bằng curl trên API chạy thật |

**Kết luận.** Hai hàm đạt yêu cầu của đề, không có case FAIL. Một lỗi giao diện ở màn hình 3.3 đã sửa. Lần chạy của bạn trên Windows qua nhánh ODBC của `tools/chay_btl2.py` là bằng chứng đầu tiên cho Cổng 0, dù chưa phải SQL Server 2022 với tài khoản sa như máy demo.
