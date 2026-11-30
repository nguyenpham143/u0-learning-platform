# Cụm Tài khoản: R01, R02, R07, R16, R17

Cụm Tài khoản giữ năm ràng buộc quanh việc trở thành giảng viên và việc admin duyệt. R01, R02 và R17 cài trọn bằng khai báo trong `btl2/sql/01-tables.sql`, vì mỗi điều kiện nằm gọn trong một dòng hoặc một tập dòng của chính bảng INSTRUCTOR_APPLICATION. R07 và R16 chỉ cài được bằng trigger trong `btl2/sql/03-triggers-accounts.sql`, vì điều kiện của chúng so dữ liệu ở hai bảng khác nhau. Câu chữ gốc của từng ràng buộc ở `btl1/report/1-3-semantic-constraints-group.md` (ràng buộc số n là Rnn). R06 (điều kiện gửi duyệt) là mục 2.2.1 của vai A nên được giải thích riêng ở [muc-2-2-1.md](muc-2-2-1.md).

## Vế nào khai báo, vế nào trigger

| Ràng buộc | Nội dung ngắn | Cách cài và đối tượng | Vì sao cài như vậy |
| --- | --- | --- | --- |
| R01 | Admin không quyết định đơn của chính mình | CHECK `CK_INSTRUCTOR_APPLICATION_R01_NotSelfDecided`: `DeciderID IS NULL OR DeciderID <> ApplicantID` | Hai cột nằm trên cùng một dòng. ADMINISTRATOR dùng chung UserID với USER_ACCOUNT nên so thẳng hai mã là so hai tài khoản |
| R02 | Mỗi tài khoản tối đa một đơn Pending | Mục lọc duy nhất `UX_INSTRUCTOR_APPLICATION_R02_OnePending` trên ApplicantID với `WHERE Status = 'Pending'` | "Nhiều nhất một dòng thỏa điều kiện" chính là UNIQUE trên tập dòng thỏa điều kiện đó. SQL Server có mục lọc có điều kiện, là một lý do chọn SQL Server (quyết định D1) |
| R17 | Trạng thái đơn khớp DecisionAt và người quyết định | CHECK `CK_INSTRUCTOR_APPLICATION_R17_Decision` | Mọi vế (Status, DecisionAt, DeciderID, SubmittedAt) nằm trên cùng một dòng |
| R07 | Admin không duyệt khóa mình đang dạy | Trigger `trg_PUBLICATION_REVIEW_R07_ReviewerNotTeaching` và `trg_TEACHES_R07_NotReviewer` | Điều kiện là "không tồn tại dòng TEACHES nối người duyệt với khóa đó". CHECK chỉ nhìn một dòng của một bảng, còn khóa ngoại chỉ đòi dòng được trỏ tới phải tồn tại, không đòi một dòng nào đó không tồn tại |
| R16 | Mỗi giảng viên có ít nhất một đơn Approved | Trigger `trg_INSTRUCTOR_R16_Approved` và `trg_INSTRUCTOR_APPLICATION_R16_KeepApproved` | Điều kiện là "tồn tại ít nhất một dòng ở bảng khác có Status Approved". Khóa ngoại từ INSTRUCTOR sang INSTRUCTOR_APPLICATION không gắn được điều kiện Status, và một tài khoản có thể có nhiều đơn |

Luật chung "vế nào khai báo được thì khai báo" và lý do của nó ở [cau-hoi-chung.md](cau-hoi-chung.md).

## Thao tác DML được kiểm

Danh sách đầy đủ câu lệnh nào kiểm ở trigger nào nằm ở dòng R07 và R16 trong bảng mục 6 của `btl2/docs/dac-ta-btl2.md`, và ở bảng chú thích đầu file `03-triggers-accounts.sql`. Đoạn dưới giải thích vì sao mỗi ràng buộc cần trigger ở cả hai phía.

R07 có hai đường vi phạm. Đường thẳng là ghi một lần duyệt (INSERT, hay UPDATE ReviewerID hoặc CourseID) mà người duyệt đang dạy khóa đó. Đường vòng là một admin đã duyệt khóa X, sau đó mới được thêm vào TEACHES của khóa X. Nếu chỉ có trigger trên PUBLICATION_REVIEW thì đường vòng lọt qua, nên trigger thứ hai nằm trên TEACHES. Dòng TEACHES ẩn (IsVisible = 0) vẫn tính là đang dạy, vì câu chữ R07 nói mọi giảng viên gắn với khóa qua TEACHES. DELETE ở cả hai bảng không cần kiểm, vì xóa chỉ làm bớt cặp người duyệt và khóa đang dạy.

R16 cũng có hai đường. Đường thẳng là thêm một dòng INSTRUCTOR (hay đổi UserID của nó) cho tài khoản chưa có đơn Approved. Đường vòng là làm mất đơn Approved cuối cùng của một người đã là giảng viên: đổi Status sang Rejected hay Pending, chuyển đơn sang tài khoản khác bằng UPDATE ApplicantID, hoặc xóa đơn. Trigger phía đơn chỉ xét các dòng trong `deleted` có Status Approved, vì chỉ những dòng từng là Approved mới làm mất điều kiện được. INSERT đơn mới không cần kiểm vì chỉ thêm đơn. DELETE dòng INSTRUCTOR cũng không cần kiểm, vì ràng buộc chỉ nói về người đang là giảng viên.

Mỗi trigger theo mẫu ở mục 5.5 của đặc tả: chạy AFTER một lần cho cả câu lệnh, xét mọi dòng trong `inserted` và `deleted`, và THROW lỗi 50007 hoặc 50016 kèm dòng vi phạm đầu tiên. Vì vậy một câu lệnh chạm nhiều dòng mà chỉ một dòng sai vẫn bị chặn, và thông báo nêu đúng dòng sai đó.

Dữ liệu mẫu chèn đơn trước dòng INSTRUCTOR, vì trigger R16 phía INSTRUCTOR đòi đơn Approved phải có sẵn (mục 7.1 của đặc tả).

## Dữ liệu mẫu dùng cho cụm

| Dòng trong `09-data-1-accounts.sql` | Dùng để |
| --- | --- |
| User 5 vừa là admin vừa là giảng viên, đồng giảng dạy khóa 3 (dòng TEACHES nằm ở `09-data-2-courses.sql`) | Ca R07: user 5 không được duyệt khóa 3 |
| Đơn 1 của user 5 do admin 1 quyết định | Dữ liệu hợp lệ của R01 |
| User 6 có đơn 2 bị Rejected rồi đơn 6 Approved | R16 phải nhận đơn Approved bất kỳ, không chỉ đơn đầu tiên |
| User 12 có đơn 9 đang Pending | Ca chặn của R02 (đơn Pending thứ hai) và của R16 (user 12 thành giảng viên) |

## Bằng chứng chạy

Test của R07 và R16 ở `btl2/sql/tests/test-03-accounts.sql`; test của R01, R02, R17 ở `btl2/sql/tests/test-01-tables.sql`. Số case chặn và case cho qua của từng ràng buộc ở [b20-bang-dem-case.md](../b20-bang-dem-case.md). Chạy riêng file test của cụm bằng `python3 tools/chay_btl2.py test test-03-accounts.sql`.

Demo nằm trong phần Accounts cluster của `btl2/sql/demo/demo-constraints.sql`, chạy bằng `python3 tools/chay_btl2.py demo demo-constraints.sql`. R16 có hai bước bị chặn: user 12 có đơn còn Pending được thêm làm giảng viên, và đơn Approved duy nhất của giảng viên 7 bị đổi sang Rejected. Sau đó là một bước cho qua: admin 1 duyệt đơn 9 rồi user 12 mới thành giảng viên. R07 có hai bước bị chặn: admin 5 được ghi là người duyệt lần gửi 5 của khóa 3, và admin 5 đã duyệt khóa 4 được thêm làm đồng giảng dạy khóa 4. Sau đó là một bước cho qua: admin 5 tham gia khóa 1, khóa chưa từng duyệt. Lần chạy ngày 30/11/2026 cho đúng sáu kết quả này, bốn bước chặn ra lỗi 50016, 50016, 50007, 50007. Ảnh kết quả ở `btl2/docs/hinh/B14-1-test-r07-r16.png` và `btl2/docs/hinh/B14-2-demo-r07-r16.png`.

## Kết quả soát

Chưa soát. Trigger và test của cụm do cùng người viết, nên test xanh chưa chứng minh cách hiểu ràng buộc là đúng. Vai B soát cụm này cùng R06 (mục 2.2.1, kết quả ghi ở [muc-2-2-1.md](muc-2-2-1.md)) theo mục "Soát phần viết trước" của `AGENTS.md` và ghi kết quả vào thân pull request nhánh `soat-cum-tai-khoan`. Sau khi pull request đó được ghép, mục này chép lại kết luận và tên các case mới.
