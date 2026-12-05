# Cụm Học tập: R10, R11, R12, R21, R22 và ba trigger giữ khóa

Cụm Học tập giữ các ràng buộc quanh việc một học viên ghi danh, học bài, làm quiz và đánh giá khóa học. R10 và R12 cài trọn bằng khai báo trong `btl2/sql/01-tables.sql`, vì điều kiện của chúng nằm gọn trong một bảng. R11, R21 và R22 cài bằng trigger trong `btl2/sql/03-triggers-learning.sql`, vì điều kiện của chúng so dữ liệu ở hai hay ba bảng. Ba trigger giữ khóa cùng file đóng nốt phía bảng cha của R21 đến R25. Câu chữ gốc của từng ràng buộc ở `btl1/report/1-3-semantic-constraints-group.md` (ràng buộc số n là Rnn).

## Vế nào khai báo, vế nào trigger

| Ràng buộc | Nội dung ngắn | Cách cài và đối tượng | Vì sao cài như vậy |
| --- | --- | --- | --- |
| R10 | Một học viên ghi danh một khóa nhiều nhất một lần, bất kể Status | UNIQUE `UQ_ENROLLMENT_R10_LearnerCourse` trên (LearnerID, CourseID) | "Không có hai dòng trùng cặp" chính là UNIQUE. Không lọc theo Status, nên học viên đã Withdrawn hay Completed cũng không ghi danh lại được, đúng chữ "regardless of the enrollment's Status" |
| R12 | Rating thuộc chín mức 1.0, 1.5 đến 5.0 | CHECK `CK_COURSE_REVIEW_R12_Rating` với `Rating IN (...)`, cột kiểu DECIMAL(2,1) | Điều kiện chỉ nhìn một cột của một dòng |
| R11 | Chỉ đánh giá khi lần ghi danh đã có ít nhất một dòng LESSON_PROGRESS | Trigger `trg_COURSE_REVIEW_R11_Started` và `trg_LESSON_PROGRESS_R11_KeepStarted`, lỗi 50011 | Điều kiện là "tồn tại một dòng ở bảng khác". Khóa ngoại chỉ đòi dòng được trỏ tới tồn tại, không đòi bảng con có dòng |
| R21 | Bài học trong LESSON_PROGRESS thuộc khóa của lần ghi danh | Trigger `trg_LESSON_PROGRESS_R21_SameCourse`, lỗi 50021 | So CourseID của LESSON với CourseID của ENROLLMENT, hai bảng cha khác nhau của cùng một dòng |
| R22 | Quiz của một lần làm thuộc khóa của lần ghi danh | Trigger `trg_QUIZ_ATTEMPT_R22_SameCourse`, lỗi 50022 | Như R21, với QUIZ thay cho LESSON |
| R21 đến R25, phía bảng cha | Bài học, quiz, lần ghi danh không đổi khóa; lần ghi danh không đổi học viên | Trigger `trg_LESSON_KeepCourse`, `trg_QUIZ_KeepCourse`, `trg_ENROLLMENT_KeepCourse`, lỗi 50099 | Nếu đổi CourseID của bảng cha thì các dòng con đã đúng lúc ghi sẽ thành sai mà trigger phía con không chạy. Chặn ở cha gọn hơn kiểm lại mọi bảng con |

LESSON và QUIZ có cột CourseID cùng khóa ngoại kép (CourseID, ModuleNo) sang MODULE, nên "thuộc khóa qua MODULE" trong câu chữ R21 và R22 được khóa ngoại bảo đảm, trigger chỉ cần so CourseID. Luật chung "vế nào khai báo được thì khai báo" và lý do của nó ở [cau-hoi-chung.md](cau-hoi-chung.md).

## Thao tác DML được kiểm

Danh sách đầy đủ ở dòng 10, 11, 12, 21, 22 và dòng "21 đến 25, phía còn lại" trong bảng mục 6 của `btl2/docs/dac-ta-btl2.md`, và ở bảng chú thích đầu file `03-triggers-learning.sql`.

R11 có hai đường vi phạm. Đường thẳng là ghi một đánh giá (INSERT, hay UPDATE EnrollmentID sang lần ghi danh khác) cho lần ghi danh chưa có tiến độ. Đường vòng là làm mất dòng tiến độ cuối cùng của một lần ghi danh đã có đánh giá, bằng DELETE hoặc UPDATE chuyển dòng đó sang lần ghi danh khác. Trigger phía LESSON_PROGRESS chạy với cả UPDATE và DELETE và chỉ xét các lần ghi danh trong `deleted`, vì chỉ chúng mới có thể mất dòng. INSERT tiến độ và DELETE đánh giá không cần kiểm.

R21 và R22 kiểm mọi INSERT và UPDATE trên bảng con, kể cả UPDATE đổi cả hai khóa ngoại cùng lúc. Phía bảng cha có ba trigger giữ khóa: một bài học hay quiz chỉ được chuyển giữa các module của cùng khóa, một lần ghi danh không đổi khóa cũng không đổi học viên. DELETE bảng cha không cần trigger, vì khóa ngoại (không cascade) đã chặn xóa bài học, quiz hay lần ghi danh còn dòng con.

Mỗi trigger theo mẫu ở mục 5.5 của đặc tả: AFTER, xét cả tập dòng một lần, THROW kèm dòng vi phạm đầu tiên. Một câu lệnh nhiều dòng mà chỉ một dòng sai vẫn bị chặn.

## Dữ liệu mẫu dùng cho cụm

| Dòng trong `09-data-4-learning.sql` | Dùng để |
| --- | --- |
| 17 lần ghi danh của 5 khóa, đủ ba Status Active, Completed, Withdrawn | Dữ liệu hợp lệ của R10; lần ghi danh 3 Withdrawn cho mục 2.4 |
| 12 đánh giá, mỗi cái thuộc một lần ghi danh đã có tiến độ, chèn sau các dòng tiến độ | Dữ liệu hợp lệ của R11; đánh giá 10 Hidden cho mục 2.3 |
| Mức đánh giá 2.0 đến 5.0, có mức lẻ 2.5, 3.5, 4.5 | Dữ liệu hợp lệ của R12 |
| Lần ghi danh 15 có đánh giá 11 | Bước chặn R11 của demo |

## Bằng chứng chạy

Test của R11, R21, R22 và giữ khóa ở `btl2/sql/tests/test-03-learning.sql`; test gốc của R10, R12 ở `btl2/sql/tests/test-01-tables.sql`, và case mới của hai ràng buộc này thêm vào file test cụm. Chạy riêng bằng `python3 tools/chay_btl2.py test test-03-learning.sql`; sau lần soát file cho 56 PASS, 0 FAIL.

Demo nằm ở phần Learning cluster của `btl2/sql/demo/demo-constraints.sql`, chạy bằng `python3 tools/chay_btl2.py demo demo-constraints.sql`. Lần chạy ngày 3/12/2026 cho ba bước chặn với lỗi 50011 (xóa hết tiến độ của lần ghi danh 15 đã có đánh giá), 50021 (lần ghi danh 1 của khóa 1 ghi tiến độ bài 8 của khóa 2), 50099 (lần ghi danh 17 chuyển từ khóa 5 sang khóa 4), rồi một bước cho qua (lần ghi danh 11 đã học bài viết đánh giá).

## Kết quả soát

Vai D soát ngày 3/12/2026 theo mục "Soát cụm" của `AGENTS.md`, nhánh `soat-cum-hoc-tap`. Kết luận: không tìm thấy thao tác DML nào lọt qua R10, R11, R12, R21, R22 hay ba trigger giữ khóa. Lỗi S1 của bản rà soát 1/12 (UPDATE chuyển dòng tiến độ cuối cùng sang lần ghi danh khác) đã được vá và có case.

Đối chiếu câu chữ với cài đặt. R10, R21 và R22 khớp câu chữ. R11 khớp, với một lưu ý: chữ "already" trong câu chữ chỉ kiểm được theo thứ tự câu lệnh, vì LESSON_PROGRESS không có cột thời điểm bắt đầu học, nên không so được CreatedAt của đánh giá với lúc bắt đầu học. R12 khớp với giá trị lưu, nhưng cột DECIMAL(2,1) làm tròn trước khi CHECK chạy: gửi 4.45 thì lưu 4.5 và được nhận, gửi 4.25 thì thành 4.3 và bị chặn. Giá trị lưu luôn đúng một trong chín mức nên đây không phải vi phạm; nếu muốn chặn cả giá trị gửi lên thì đổi cột sang DECIMAL(3,2), việc này do người tích hợp quyết. Ba trigger giữ khóa chặn nhiều hơn câu chữ: chúng chặn đổi khóa cả khi bài học, quiz hay lần ghi danh chưa có dòng con nào. Đây là lựa chọn có chủ đích ở mục 6 của đặc tả, đổi lại sửa nhầm thì phải xóa rồi tạo lại.

Một giới hạn chung của mọi ràng buộc cài bằng trigger: `TRUNCATE TABLE dbo.LESSON_PROGRESS` không kích hoạt trigger DELETE, nên chạy lệnh đó sẽ để 12 đánh giá trong dữ liệu mẫu không còn dòng tiến độ nào. TRUNCATE là lệnh cần quyền ALTER trên bảng và ứng dụng không dùng nó, nên không ghi thành case FAIL; cách phòng là không cấp quyền ALTER cho tài khoản của ứng dụng.

Case mới (19 case, cuối file test, đều PASS):

| Nhóm | Case |
| --- | --- |
| R10 | Rút khỏi khóa rồi ghi danh lại bị chặn; một INSERT ghi danh cùng cặp hai lần bị chặn; học viên khác ghi danh cùng khóa được |
| R12 | INSERT mức 3.7 bị chặn; mức 5.5 và 4.25 bị chặn; hai biên 1.0 và 5.0 được; 4.45 được nhận và lưu thành 4.5 (case ghi lại hành vi làm tròn) |
| R11 | Dòng tiến độ In Progress ở giây 0 đủ để đánh giá; đổi LessonID của dòng tiến độ duy nhất được; ghi lại đúng EnrollmentID cũ vào đánh giá được; hai lần ghi danh đã đánh giá đổi chéo dòng tiến độ trong một UPDATE được; một DELETE làm rỗng hai lần ghi danh đã đánh giá bị chặn và báo lần ghi danh nhỏ hơn |
| R21, R22, giữ khóa | Một UPDATE đổi cả EnrollmentID và LessonID sang cặp cùng khóa được; bài học đã có tiến độ chuyển module trong cùng khóa được; lần làm quiz đổi sang quiz khác cùng khóa được |
| Xóa bảng cha | Xóa bài học còn tiến độ, xóa lần ghi danh còn tiến độ, xóa quiz còn lần làm đều bị khóa ngoại chặn (lỗi 547) |

Soát dữ liệu mẫu: chạy truy vấn đối chiếu thời gian trên `09-data-4-learning.sql` và không thấy dòng vô lý. Không có tiến độ hay lần làm quiz trước lúc ghi danh, không có đánh giá trước lúc ghi danh hay trước bài học hoàn thành đầu tiên, mọi lần ghi danh Completed đã hoàn thành đủ bài trước CompletedAt, không có lần ghi danh nào trước ngày khóa xuất bản, và không học viên nào ghi danh khóa mình dạy. Demo của cụm chưa có bước nào cho R22 và cho trigger giữ khóa của LESSON hay QUIZ; nếu muốn đủ thì thêm một bước chặn R22 (lần ghi danh 1 làm quiz của khóa 2), việc này thuộc file demo của người tích hợp.
