# Cụm Tương tác: R13, R14, R25

Cụm Tương tác giữ ba ràng buộc quanh phần hỏi đáp của khóa học: ai được trả lời một câu hỏi (R13), ai được đánh dấu câu trả lời hay nhất (R14), và câu hỏi gắn bài học phải cùng khóa với lần ghi danh của người hỏi (R25). Vế khai báo duy nhất là mục lọc duy nhất của R14 trong `btl2/sql/01-tables.sql`; mọi vế còn lại cài bằng trigger trong `btl2/sql/03-triggers-interaction.sql`. Câu chữ gốc ở `btl1/report/1-3-semantic-constraints-group.md` (ràng buộc số n là Rnn).

## Vế nào khai báo, vế nào trigger

| Ràng buộc | Nội dung ngắn | Cách cài và đối tượng | Vì sao cài như vậy |
| --- | --- | --- | --- |
| R13 | Người trả lời là học viên có ghi danh vào khóa, hoặc giảng viên đang hiển thị trên khóa | Trigger `trg_QUESTION_REPLY_R13_AuthorEligible`, lỗi 50013 | Phải đi từ câu trả lời qua COURSE_QUESTION, ENROLLMENT tới khóa học rồi tra ENROLLMENT và TEACHES của khóa đó; CHECK không nhìn được bảng khác |
| R14 | Mỗi câu hỏi có tối đa một câu trả lời hay nhất, và chỉ giảng viên của khóa được đánh dấu | Khai báo: mục lọc duy nhất `UX_QUESTION_REPLY_R14_OneTop` trên `(QuestionID)` với `WHERE IsTopAnswer = 1`. Trigger `trg_QUESTION_REPLY_R14_MarkedByInstructor`, lỗi 50014 | Vế "tối đa một" là một khóa duy nhất có lọc. Vế "ai đánh dấu" cần biết người đang thao tác, mà lược đồ không có cột này, nên ứng dụng đặt `sp_set_session_context N'UserID'` và trigger đọc `SESSION_CONTEXT(N'UserID')` (quyết định D5) |
| R25 | Câu hỏi có `LessonID` thì bài học đó thuộc đúng khóa của lần ghi danh hỏi | Trigger `trg_COURSE_QUESTION_R25_SameCourse`, lỗi 50025; trigger giữ khóa `trg_COURSE_QUESTION_KeepCourse`, lỗi 50099 | Bài học và lần ghi danh nằm ở hai bảng khác nhau. Câu hỏi chung có `LessonID = NULL` là hợp lệ |

Luật chung "vế nào khai báo được thì khai báo" ở [cau-hoi-chung.md](cau-hoi-chung.md).

## Thao tác DML được kiểm

Bảng đầy đủ nằm ở chú thích đầu file `03-triggers-interaction.sql` và các dòng 13, 14, 25 của bảng mục 6 trong đặc tả.

R13 chạy khi INSERT câu trả lời và khi UPDATE đổi `AuthorID` hoặc `QuestionID`. Chuyển câu trả lời sang câu hỏi khác được coi như viết lại ở đó (từ điển v1.9). R13 chỉ kiểm lúc viết (ghi chú C15 của từ điển): ẩn giảng viên hay xóa dòng TEACHES sau đó không làm câu trả lời cũ thành sai.

R14 chạy khi INSERT có `IsTopAnswer = 1`, khi UPDATE đổi `IsTopAnswer` từ 0 sang 1, và khi UPDATE dời một top answer sang câu hỏi khác. Câu lệnh ghi `QuestionID`, hoặc ghi cả `ReplyNo` lẫn `IsTopAnswer`, thì mọi top answer nó ghi đều kiểm lại (phát hiện S6 của bản rà soát 3/12). Bỏ đánh dấu và sửa nội dung không kiểm. Giảng viên ẩn vẫn đánh dấu được nếu còn dòng TEACHES, vì câu chữ R14 chỉ đòi "giảng viên của khóa".

R25 chạy khi INSERT câu hỏi và khi UPDATE đổi `LessonID` hoặc `EnrollmentID`. Phía bên kia (dời bài học hay lần ghi danh sang khóa khác) do `trg_LESSON_KeepCourse` và `trg_ENROLLMENT_KeepCourse` của cụm Học tập chặn. `trg_COURSE_QUESTION_KeepCourse` chặn đổi `EnrollmentID` sang lần ghi danh của khóa khác, vì các câu trả lời đã được kiểm R13, R14 trong khóa cũ.

## Dữ liệu mẫu dùng cho cụm

`btl2/sql/09-data-6-interaction.sql` có 6 câu hỏi và 10 câu trả lời: ba top answer (câu hỏi 1, 2, 3, chèn sau `sp_set_session_context` với giảng viên của khóa), một câu hỏi chung không gắn bài (câu hỏi 6), một câu trả lời ẩn (câu hỏi 3, trả lời 2) và một câu trả lời của đồng giảng dạy (admin 5 ở câu hỏi 4). Câu hỏi 4 chưa có top answer để demo: giảng viên 7 hoặc 5 đánh dấu được, học viên 14 thì không.

## Bằng chứng chạy

Test ở `btl2/sql/tests/test-03-interaction.sql`, chạy riêng bằng `python tools/chay_btl2.py test test-03-interaction.sql`. Demo là phần Interaction cluster của `btl2/sql/demo/demo-constraints.sql` (ba bước chặn 50013, 50014, 50025 và một bước cho qua: giảng viên 7 đánh dấu trả lời 1 của câu hỏi 4). Ảnh `btl2/docs/hinh/B18-1-test-r13-r14-r25.png` và `B18-2-demo-r13-r14-r25.png`.

## Kết quả soát

Vai E (Nguyễn Hồng Huy Hoàng) soát ngày 5/12/2026 trên bản ZIP của `main` lúc 528 PASS (sau lượt sửa 3/12), bằng SQL Server Express trên Windows, sqlcmd ODBC và xác thực Windows. Bạn gửi kết quả dạng một file markdown, không mở pull request và không thêm case test; vai A chép phần cụm Tương tác vào trang này ngày 6/12/2026 và đóng issue 18. Trên bản đó cả bộ đạt 528 PASS, riêng file của cụm 42 PASS.

| Ràng buộc | Nhận xét của vai E |
| --- | --- |
| R13 | Khớp câu chữ 1.3. Trigger nhận học viên có ghi danh hoặc giảng viên đang hiển thị, kiểm khi thêm, đổi tác giả, đổi câu hỏi. 1.3 không đòi ghi danh phải `Active`, nên xét sự tồn tại của lần ghi danh là nhất quán; muốn loại `Withdrawn` thì phải chốt nghiệp vụ trước |
| R14 | Khớp. Mục lọc duy nhất giữ tối đa một top answer; trigger đọc `SESSION_CONTEXT(N'UserID')`. Giảng viên ẩn vẫn đánh dấu được theo R14 dù R13 không cho họ viết câu trả lời. Bản sửa S6 có mặt và các case hồi quy chạy qua |
| R25 | Khớp. Câu hỏi chung `LessonID = NULL` hợp lệ; trigger giữ khóa ở câu hỏi, bài học, ghi danh giữ điều kiện từ phía bảng liên quan |
| Dữ liệu B11 | Đủ để minh họa cụm. Bạn nêu đặc tả 7.2 ghi 9 QUESTION_REPLY trong khi `dem` đếm 10; cột đó là số tối thiểu nên không lệch, không sửa |

**Kết luận.** Không tìm thấy lỗi trong cụm Tương tác. Điểm "giảng viên ẩn vẫn đánh dấu được top answer" giữ nguyên vì đúng câu chữ R14; dùng làm câu trả lời khi vấn đáp.
