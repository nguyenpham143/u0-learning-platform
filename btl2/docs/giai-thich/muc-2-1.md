# Mục 2.1: ba thủ tục thêm, sửa, xóa COURSE

Mục 2.1 cài ba thủ tục ghi cho bảng `COURSE` trong `btl2/sql/06-proc-2-1.sql`: `usp_Course_Insert`, `usp_Course_Update` và `usp_Course_Delete`, cùng một thủ tục phụ dùng chung là `usp_Course_CheckFields`. Đây là con đường ghi duy nhất lên bảng `COURSE` từ tầng ứng dụng (màn hình 3.1 và nút đổi trạng thái nhanh, xóa ở màn hình 3.2). Đặc tả chi tiết nằm ở mục 8.1 của `btl2/docs/dac-ta-btl2.md`.

## Mục đích nghiệp vụ

Mọi thao tác thêm, sửa, xóa khóa học từ giao diện cần được kiểm tra đầy đủ ràng buộc trước khi ghi vào cơ sở dữ liệu và trả về thông báo chỉ rõ lỗi cụ thể, thay vì để các ràng buộc bảng hay trigger báo lỗi chung chung khó hiểu cho giảng viên. Phần dữ liệu chung giữa thêm và sửa được chuẩn hóa cùng một chỗ để tiêu đề và ngôn ngữ luôn được cắt khoảng trắng hai đầu, mô tả hay phụ đề toàn khoảng trắng tự thành NULL, và độ dài thật luôn được kiểm tra trước khi cắt chuỗi.

Với thủ tục xóa `usp_Course_Delete`, đề đòi nói rõ khi nào được xóa, khi nào không và vì sao cần xóa. Giảng viên cần xóa các khóa nháp (`Draft`) tạo nhầm hoặc bỏ dở để danh mục và danh sách quản lý không đầy dữ liệu rác. Ngược lại, khóa đã có học viên ghi danh (`ENROLLMENT`) không được xóa (lỗi 51032) để giữ lịch sử học tập, đánh giá và hỏi đáp của người khác; khóa đã từng gửi duyệt (`PUBLICATION_REVIEW`) không được xóa (lỗi 51033) để giữ hồ sơ duyệt của admin; khóa không ở trạng thái `Draft` cũng không được xóa (lỗi 51031). Hai lý do nghiệp vụ (có ghi danh, có hồ sơ duyệt) được kiểm tra trước trạng thái để thông báo luôn nêu đúng nguyên nhân gốc, và khi muốn gỡ một khóa `Live` khỏi danh mục, giảng viên chuyển nó sang `Unpublished` bằng `usp_Course_Update`.

## Đối tượng SQL và bảng liên quan

| Thủ tục | Vai trò | Bảng liên quan | Dãy số lỗi |
| --- | --- | --- | --- |
| `usp_Course_CheckFields` | Kiểm tra bảy quy tắc dùng chung và làm sạch `Title`, `Subtitle`, `Description`, `Level`, `Language`, `CategoryID` qua tham số `OUTPUT` | `CATEGORY` | 51001 đến 51007 |
| `usp_Course_Insert` | Tạo khóa mới ở trạng thái `Draft` với `CreatedAt` hiện tại và thêm dòng `TEACHES` chủ (`IsOwner = 1`, `IsVisible = 1`) trong cùng giao dịch, trả khóa mới qua `@NewCourseID` | `COURSE`, `TEACHES`, `INSTRUCTOR`, `USER_ACCOUNT`, `CATEGORY` | 51001 đến 51011 |
| `usp_Course_Update` | Sửa thông tin khóa (mọi giảng viên có dòng `TEACHES` đều sửa được nội dung; chỉ chủ khóa được đổi `Status`) và tạo dòng `PUBLICATION_REVIEW` mới khi chuyển từ `Draft` hoặc `Needs Fixes` sang `In Review` | `COURSE`, `TEACHES`, `CATEGORY`, `PUBLICATION_REVIEW` | 51001 đến 51008, 51012, 51013, 51020 đến 51023 |
| `usp_Course_Delete` | Chỉ chủ khóa mới được xóa khóa `Draft` chưa có ghi danh và chưa có hồ sơ duyệt; dọn sạch các bảng nội dung rồi xóa `COURSE` trong một giao dịch | `COURSE`, `TEACHES`, `ENROLLMENT`, `PUBLICATION_REVIEW`, `ANSWER_OPTION`, `QUIZ_QUESTION`, `QUIZ`, `LESSON`, `MODULE` | 51030 đến 51034 |

Thủ tục `usp_Course_Update` áp đúng bảng chuyển trạng thái của mục 8.1.3: giữ nguyên trạng thái hiện tại luôn hợp lệ; từ `Draft` hoặc `Needs Fixes` chỉ sang được `In Review`; khóa đang `In Review` bị khóa toàn bộ thao tác sửa (51021); từ `Live` chỉ sang được `Unpublished`; từ `Unpublished` chỉ sang được `Live` (trigger R20 giữ lần duyệt gần nhất là `Approved`, trigger R05 và việc không ghi cột `PublishedAt` giúp giữ nguyên ngày lên `Live` đầu tiên). Khi xóa một khóa hợp lệ, `usp_Course_Delete` xóa lần lượt `ANSWER_OPTION`, `QUIZ_QUESTION`, `QUIZ`, `LESSON`, `MODULE` rồi `COURSE`; bốn bảng chỉ phụ thuộc `COURSE` là `COURSE_LEARNING_OUTCOME`, `COURSE_REQUIREMENT`, `TAGGED_WITH`, `TEACHES` tự xóa theo `ON DELETE CASCADE` (quyết định D9).

## Thao tác DML ảnh hưởng

Ba thủ tục thực hiện các câu lệnh ghi trực tiếp trên `COURSE`, `TEACHES`, `PUBLICATION_REVIEW` và năm bảng nội dung khi xóa. Vì đều nằm trong khối `BEGIN TRY ... BEGIN TRANSACTION ... COMMIT ... CATCH` với `SET XACT_ABORT ON`, mọi trigger đặt trên các bảng đó đều chạy bình thường và lỗi nghiệp vụ do trigger ném ra (`50006` của R06 khi gửi duyệt chưa đủ nội dung, `50020` của R20 khi đưa lại lên `Live` mà lần duyệt gần nhất không `Approved`, `50003` của R03) đi xuyên qua `THROW;` trong khối `CATCH` về nguyên vẹn cho ứng dụng hoặc người gọi. Khi xóa khóa `Draft`, việc xóa dòng `COURSE` kích hoạt cascade xóa dòng `TEACHES` chủ nhưng `trg_TEACHES_R03_OwnerRequired` thấy dòng `COURSE` đã không còn nên cho qua, tránh tự chặn thao tác xóa hợp lệ.

## Cách chạy demo

Lệnh chạy: `python tools/chay_btl2.py demo demo-2-1.sql` (trên database đã dựng sạch bằng `dung`). Mỗi bước trong chín bước của file demo chạy trong một giao dịch kết thúc bằng `ROLLBACK`, nên chạy lại nhiều lần không làm đổi dữ liệu mẫu. Kết quả chạy thật ngày 6/12/2026:

| Bước | Thao tác | Kết quả |
| --- | --- | --- |
| 1 | Giảng viên 6 tạo khóa mới với tiêu đề có khoảng trắng hai đầu | Tạo thành công khóa `Draft`, tiêu đề được cắt khoảng trắng và có dòng `TEACHES` chủ là 6 |
| 2 | Thử ba lệnh `usp_Course_Insert` sai: tiêu đề 3 ký tự, danh mục cấp trên, trùng tiêu đề không phân biệt hoa thường | Chặn đúng lần lượt với lỗi 51002, 51007 và 51008 |
| 3 | Chủ khóa 6 sửa phụ đề, mô tả, trình độ của khóa 1 (`Live`) và giữ nguyên trạng thái | Cập nhật thành công, trạng thái vẫn là `Live` |
| 4 | Thử bốn lệnh `usp_Course_Update` sai: giảng viên 7 không dạy khóa 1, sửa khóa 6 đang `In Review`, đồng giảng dạy 9 đổi trạng thái khóa 2, đưa khóa 1 từ `Live` về `Draft` | Chặn đúng lần lượt với lỗi 51012, 51021, 51013 và 51023 |
| 5 | Chủ khóa 9 gửi duyệt khóa 8 (chưa đủ nội dung R06) | Trigger R06 chặn với lỗi 50006, khóa 8 vẫn là `Draft` và có 0 hồ sơ duyệt |
| 6 | Chủ khóa 8 gửi duyệt lại khóa 7 (`Needs Fixes`, đã đủ nội dung) | Khóa 7 chuyển `In Review` và sinh thêm một dòng `PUBLICATION_REVIEW` mới chưa quyết định |
| 7 | Chủ khóa 7 đưa khóa 5 (`Unpublished`) lên `Live` lại | Khóa 5 về `Live` và giữ nguyên `PublishedAt` `2026-09-12 10:00:00` |
| 8 | Thử ba lệnh `usp_Course_Delete` sai: giảng viên 7 xóa khóa 8 của người khác, chủ khóa 6 xóa khóa 1 có ghi danh, chủ khóa 8 xóa khóa 7 có hồ sơ duyệt | Chặn đúng lần lượt với lỗi 51034, 51032 và 51033 |
| 9 | Chủ khóa 9 xóa khóa `Draft` 8 | Xóa sạch khóa 8 cùng 1 module, 3 bài học, 1 dòng giảng dạy, 2 topic và 2 outcome của nó |

Ảnh kết quả mốc B21 ở `btl2/docs/hinh/B21-1-test-2-1.png`, `btl2/docs/hinh/B21-2-demo-2-1-insert-update.png` và `btl2/docs/hinh/B21-3-demo-2-1-delete.png`. Chạy riêng file test của mục bằng `python tools/chay_btl2.py test test-06-proc-2-1.sql`.

## Câu giảng viên có thể hỏi

**Vì sao các tham số chữ như `@Title` và `@Language` lại khai báo `NVARCHAR(4000)` thay vì đúng độ dài cột là `NVARCHAR(120)` và `NVARCHAR(40)`?** Trong SQL Server, nếu tham số khai báo `NVARCHAR(120)` mà người gọi truyền vào chuỗi 121 ký tự, SQL Server sẽ âm thầm cắt chuỗi xuống 120 ký tự ngay lúc gọi thủ tục mà không báo lỗi. Khi đó câu lệnh kiểm tra `LEN(@Title) > 120` bên trong thủ tục sẽ thấy độ dài bằng 120 và cho lưu dữ liệu bị cắt mất đuôi. Khai báo `NVARCHAR(4000)` giúp thủ tục nhận trọn chuỗi người dùng gửi xuống để báo đúng lỗi 51002 hoặc 51005 kèm độ dài thật (tình huống 1 của bảng Điểm dễ hỏng).

**Khi nào được xóa khóa học, khi nào không được xóa, và xóa khóa Draft có bị trigger R03 chặn không?** Chỉ chủ sở hữu khóa học (`IsOwner = 1` trong `TEACHES`) mới có quyền xóa, và chỉ xóa được khi khóa đang ở trạng thái `Draft`, chưa có dòng ghi danh `ENROLLMENT` nào và chưa có hồ sơ duyệt `PUBLICATION_REVIEW` nào (mục đích là dọn khóa nháp tạo nhầm hoặc bỏ dở, còn khóa có học viên hoặc đã nộp duyệt phải giữ lịch sử; khóa `Live` muốn gỡ thì chuyển `Unpublished`). Khi xóa khóa `Draft` hợp lệ, thủ tục xóa năm bảng nội dung rồi mới xóa `COURSE`; lúc đó khóa ngoại `ON DELETE CASCADE` (D9) xóa dòng `TEACHES` chủ sau khi dòng `COURSE` đã bị xóa, nên `trg_TEACHES_R03_OwnerRequired` kiểm tra `WHERE EXISTS (SELECT 1 FROM dbo.COURSE ...)` không thấy khóa nữa và cho phép lệnh hoàn tất (tình huống 7 của bảng Điểm dễ hỏng).

**Vì sao các bước kiểm tra chạy trước `BEGIN TRANSACTION` và có đánh đổi gì về xử lý đồng thời không?** Thiết kế theo mẫu chung ở mục 5.5 của đặc tả: kiểm tra hết tham số và báo lỗi trước khi mở giao dịch để tránh giữ khóa hoặc mở giao dịch không cần thiết khi đầu vào sai. Đánh đổi là phát hiện cũ S3 (cửa sổ TOCTOU giữa lúc kiểm tra trùng tên, trạng thái cũ, đếm ghi danh và lúc ghi thật trong giao dịch nếu hai phiên thao tác đồng thời vào cùng một khóa). Với phạm vi demo một người dùng, đánh đổi này được chấp nhận và dữ liệu không bị sai toàn vẹn nhờ ràng buộc khóa ngoại, unique và trigger bên dưới vẫn khóa chặt trong giao dịch.

## Kết quả soát

Vai B soát ngày 6/12/2026 (issue 13, nhánh `soat-muc-2-1`), đối chiếu mã thật trong `btl2/sql/06-proc-2-1.sql`, `btl2/sql/demo/demo-2-1.sql` và `btl2/app/web/src/pages/CourseFormModal.jsx` với đề mục 2.1, 3.1 và các mục 5.4, 8.1, 9.3, 9.6, 9.7 của đặc tả.

**Đối chiếu yêu cầu đề và đặc tả.** Ba thủ tục cài đủ kiểm tra ràng buộc và tách rõ thông báo cho từng trường hợp NULL, rỗng, ngoài tập giá trị, sai quyền hay sai thứ tự chuyển trạng thái; các số lỗi 51001 đến 51034 khớp đúng bảng 8.1.2 và 8.1.4. Với các phát hiện cũ: S3 là lựa chọn có chủ đích theo mục 5.5 nên giữ làm câu trả lời vấn đáp; U2 (reset `categoryError` khi tải lại danh mục thành công ở `CourseFormModal.jsx` dòng 53) và U3 (biến `busy` khóa Cancel, X, Esc, bấm nền và nút ngược chiều khi đang lưu/xóa, trả `onSaved({ action, courseId })` ở dòng 44 đến 156) đều đã được kiểm lại trong mã nguồn và xác nhận đã sửa sạch.

**Test SQL và demo.** Bổ sung 18 case mới vào cuối `btl2/sql/tests/test-06-proc-2-1.sql` (tên có chữ "review"). Tất cả PASS, file này đạt `test: 1 files, 84 PASS, 0 FAIL, 0 with SQL errors.` và cả bộ 12 file đạt `test: 12 files, 607 PASS, 0 FAIL, 0 with SQL errors.` Chín bước của `demo-2-1.sql` chạy sạch và đúng nghiệp vụ.

| Nhóm case mới | Thao tác kiểm tra | Kết quả |
| --- | --- | --- |
| `usp_Course_Insert` (8 case) | Tiêu đề 4 ký tự sau khi cắt khoảng trắng; `Language` NULL và toàn khoảng trắng; người tạo 999 không tồn tại; tài khoản `Deactivated`; trùng tiêu đề có khoảng trắng hai đầu sau khi cắt; biên tối đa `Subtitle` 160 ký tự, `Language` 40 ký tự và chuẩn hóa chữ hoa `Level`; biên tiêu đề 5 ký tự có khoảng trắng hai đầu được lưu sạch | Đủ lỗi 51002, 51005, 51010, 51011, 51008 và cho qua đúng |
| `usp_Course_Update` (8 case) | Tiêu đề 4 ký tự sau khi cắt khoảng trắng; `Language` 41 ký tự; `CategoryID` NULL; `Needs Fixes` nhảy thẳng lên `Live` (51023); `Unpublished` có lần duyệt mới `Needs Fixes` đưa lên `Live` (trigger R20 trả 50020); `Unpublished` tụt còn 3 outcome đưa lên `Live` (trigger R06 trả 50006); đồng giảng dạy ẩn (`IsVisible = 0`) sửa nội dung khóa `Live`; chủ khóa sửa nội dung khóa `Unpublished` và giữ nguyên `PublishedAt` | Chặn đúng 51002, 51005, 51006, 51023, 50020, 50006 và cho qua đúng |
| `usp_Course_Delete` (2 case) | Giảng viên 999 không tồn tại xóa khóa 8 (51034); chủ khóa 7 xóa khóa `Unpublished` 5 có ghi danh và có hồ sơ duyệt trả 51032 trước 51033 và 51031 | Chặn đúng thứ tự ưu tiên 51034 và 51032 |

**Ứng dụng và chạy thật màn hình 3.1.** `npm test --prefix btl2/app/server` đạt `163 pass, 0 fail`; `npm run build --prefix btl2/app/web` build xanh trong 579ms. Khởi động máy chủ API (cổng 3001) và giao diện React (cổng 5173) nối cơ sở dữ liệu `U0Learning` dựng sạch bằng `dung`, kiểm tra trực tiếp trên trình duyệt:

| Thao tác trên màn hình 3.1 | Kết quả quan sát trên trình duyệt |
| --- | --- |
| Chưa chọn `Acting as` | Nút `New course` bị khóa; mở `Edit` khóa 1 hiện cảnh báo chọn giảng viên và khóa cả hai nút `Save changes` và `Delete` |
| Chọn giảng viên 6, mở `New course` | Ô `Owner` chỉ đọc hiện đúng giảng viên 6; danh mục cấp trên (`Development`, `Business`) bị khóa không cho chọn; nhập tiêu đề 3 ký tự (`SQL`) và 121 ký tự (`x`) đều bị chặn tại form với bộ đếm đổi đỏ và không gọi API |
| Tạo mới, sửa và xóa khóa `Test Review 3.1` | Tạo thành công khóa 9 (`Draft`) xuất hiện trong danh sách; sửa phụ đề thành `"Review subtitle"` qua `PUT /api/courses/9` trả 200 và cập nhật bảng; bấm `Delete` hiện đúng hộp xác nhận nêu luật xóa, xác nhận xóa hiện toast `"Course 9 was deleted."` và biến mất khỏi danh sách |
| Chọn giảng viên 6, thử xóa khóa 1 (`Live`, có 6 ghi danh) và khóa 8 (`Draft` của giảng viên 9) | Dropdown `Status` của khóa 1 chỉ liệt kê `Live` và `Unpublished`; xóa khóa 1 báo đúng mã `51032`; xóa khóa 8 báo đúng mã `51034` ngay trong hộp thoại |
| Chọn giảng viên 8, mở `Edit` khóa 6 (`In Review`) và bấm `Save changes` | Hộp thoại hiện sẵn cảnh báo khóa đang `In Review` và khi lưu báo đúng mã `51021` |
| Chọn giảng viên 9, mở `Edit` khóa 8 (`Draft`), đổi `Status` sang `In Review` và bấm `Save changes` | Hộp thoại giữ mở và hiện đúng thông báo lỗi trigger R06 kèm mã `50006` (3 bài, 10 phút video, 2 outcome) |

Trình duyệt không có lỗi Console và chỉ phát sinh bốn mã 400 đúng với các ca chặn nghiệp vụ. Hai ghi nhận nhỏ không phải lỗi và không cần sửa: thứ nhất, trường `Subtitle` trong `CourseFormModal.jsx` kiểm tra `max: 160` trước khi `trim()` (đã ghi ở mục L1 của bản rà soát 1/12/2026); thứ hai, `usp_Course_Update` và `usp_Course_Delete` không kiểm tra trạng thái `USER_ACCOUNT.Status = 'Active'` như `usp_Course_Insert` (51011), khớp đúng bảng kiểm tra của mục 8.1.2 và 8.1.4 trong đặc tả.

**Kết luận.** Không tìm thấy lỗi mới ở mục 2.1 và màn hình 3.1. Không có case FAIL.
