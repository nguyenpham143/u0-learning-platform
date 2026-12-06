# Cụm Khóa học: R03, R04, R05, R18, R20

Cụm Khóa học giữ năm ràng buộc quanh chủ sở hữu khóa học, topic gắn kèm, hồ sơ duyệt và điều kiện để khóa học ở trạng thái Live. R18 cài trọn bằng khai báo trong `btl2/sql/01-tables.sql`. R03, R04 và R05 cài một phần bằng khai báo trong `01-tables.sql`, phần còn lại bằng trigger trong `btl2/sql/03-triggers-courses.sql`. R20 chỉ cài được bằng trigger trong `03-triggers-courses.sql` vì phải tìm lần duyệt gần nhất trên bảng khác. Câu chữ gốc của từng ràng buộc ở `btl1/report/1-3-semantic-constraints-group.md` (ràng buộc số n là Rnn). R06 (điều kiện nội dung khi gửi duyệt và khi đang In Review hay Live) là mục 2.2.1 nên được giải thích riêng ở [muc-2-2-1.md](muc-2-2-1.md).

## Vế nào khai báo, vế nào trigger

| Ràng buộc | Nội dung ngắn | Cách cài và đối tượng | Vì sao cài như vậy |
| --- | --- | --- | --- |
| R03 | Mỗi khóa có đúng một giảng viên chủ sở hữu (`IsOwner = 1`) | Khai báo: mục lọc duy nhất `UX_TEACHES_R03_OneOwner` trên `(CourseID)` với `WHERE IsOwner = 1`. Trigger: `trg_TEACHES_R03_OwnerRequired` và `trg_COURSE_R03_OwnerBeforeSubmit` | Mục lọc duy nhất chặn tối đa một chủ cho mỗi khóa. Điều kiện ít nhất một chủ phải nhìn cả bảng TEACHES và trạng thái COURSE khi chèn hay đổi trạng thái nên cần trigger |
| R04 | Khóa có topic thì có đúng một topic chính (`IsPrimary = 1`) | Khai báo: mục lọc duy nhất `UX_TAGGED_WITH_R04_OnePrimary` trên `(CourseID)` với `WHERE IsPrimary = 1`. Trigger: `trg_TAGGED_WITH_R04_PrimaryRequired` | Mục lọc duy nhất giữ vế nhiều nhất một topic chính. Vế ít nhất một khi khóa còn ít nhất một topic cần đếm và cộng trên các dòng TAGGED_WITH cùng CourseID nên dùng trigger |
| R05 | Không đổi topic sau khi khóa đã Live | Khai báo: CHECK `CK_COURSE_LivePublishedAt` giữ cho `PublishedAt` luôn khớp việc khóa đã từng Live. Trigger: `trg_TAGGED_WITH_R05_LockedAfterLive` và `trg_COURSE_R05_KeepPublishedAt` | Topic nằm ở bảng TAGGED_WITH còn dấu đã từng Live (`PublishedAt`) nằm ở bảng COURSE, nên CHECK không nhìn chéo bảng được; trigger trên COURSE khóa cứng `PublishedAt` một khi đã có giá trị |
| R18 | Trạng thái xử lý lần duyệt khớp `ReviewedAt` và `ReviewerID` | Khai báo: CHECK `CK_PUBLICATION_REVIEW_R18_Processed` trên `PUBLICATION_REVIEW` | Cả bốn cột `Decision`, `ReviewerID`, `ReviewedAt` và `SubmittedAt` nằm trên cùng một dòng |
| R20 | Khóa ở `Live` chỉ khi lần duyệt gần nhất có `Decision = 'Approved'` | Trigger: `trg_COURSE_R20_LiveNeedsApproval` và `trg_PUBLICATION_REVIEW_R20_KeepApproval` | Phải tìm dòng `PUBLICATION_REVIEW` có `SubmittedAt` lớn nhất (hòa thì `PublicationReviewID` lớn nhất) của khóa và đối chiếu với `COURSE.Status` ở bảng khác |

Luật chung "vế nào khai báo được thì khai báo" và lý do của nó ở [cau-hoi-chung.md](cau-hoi-chung.md).

## Thao tác DML được kiểm

Danh sách đầy đủ câu lệnh nào kiểm ở trigger nào nằm ở các dòng 3, 4, 5, 18, 20 trong bảng mục 6 của `btl2/docs/dac-ta-btl2.md`, và ở bảng chú thích đầu file `03-triggers-courses.sql`. Đoạn dưới giải thích vì sao mỗi ràng buộc cần kiểm ở những phía đó.

R03 giải quyết thế vòng tham chiếu giữa COURSE và TEACHES. Dòng TEACHES phải trỏ tới COURSE đã có, nên ngay lúc `INSERT INTO dbo.COURSE` khóa chưa thể có chủ. Vì vậy `trg_COURSE_R03_OwnerBeforeSubmit` chạy cả `INSERT` lẫn `UPDATE` trên COURSE: mọi khóa mới bắt buộc bắt đầu ở `Draft`, và khóa không thể rời `Draft` khi chưa có chủ trong TEACHES. Thủ tục `usp_Course_Insert` chèn khóa `Draft` rồi chèn dòng TEACHES chủ trong cùng một giao dịch. Phía TEACHES, `trg_TEACHES_R03_OwnerRequired` canh `UPDATE` và `DELETE` khi khóa còn tồn tại. Khi xóa khóa Draft, khóa ngoại cascade (quyết định D9) xóa TEACHES sau COURSE, nên trigger thấy dòng COURSE không còn và cho qua. Muốn đổi chủ khóa, phải đổi cả chủ cũ và chủ mới trong một câu `UPDATE` duy nhất vì SQL Server kiểm mục lọc duy nhất và trigger AFTER sau cả câu lệnh; tách hai câu thì thứ tự nào cũng bị chặn.

R04 canh mọi `INSERT`, `UPDATE`, `DELETE` trên TAGGED_WITH qua `trg_TAGGED_WITH_R04_PrimaryRequired`. Trigger gom `CourseID` từ cả `inserted` lẫn `deleted`, nên chuyển topic chính sang khóa khác vẫn bị chặn ở khóa bị bỏ lại. Khóa có `TopicCount = 0` được phép tồn tại vì câu chữ R04 nói "nếu khóa có topic gắn kèm", nên xóa hết toàn bộ topic của một khóa Draft hợp lệ được phép. Giống R03, thêm nhiều topic cho một khóa phải làm trong một câu `INSERT`, và đổi topic chính phải làm trong một câu `UPDATE`.

R05 khóa topic ngay từ thời điểm khóa lần đầu lên `Live`, kể cả sau khi chuyển sang `Unpublished`. `trg_TAGGED_WITH_R05_LockedAfterLive` canh `INSERT`, `UPDATE`, `DELETE` trên TAGGED_WITH bằng điều kiện `c.PublishedAt IS NOT NULL`, đọc cả `inserted` lẫn `deleted` để không chuyển được topic vào hoặc ra khỏi khóa đã Live. Phía COURSE, CHECK `CK_COURSE_LivePublishedAt` bảo đảm `PublishedAt` có giá trị khi và chỉ khi khóa đang `Live` hoặc `Unpublished`, còn `trg_COURSE_R05_KeepPublishedAt` chặn mọi câu `UPDATE` xóa `PublishedAt` về NULL hoặc đổi ngày đã đặt. Nhờ cặp này, một khóa đã từng Live không thể lùi về Draft để mở khóa sửa topic.

R20 có hai phía. Phía COURSE, `trg_COURSE_R20_LiveNeedsApproval` chạy khi `INSERT` hoặc `UPDATE` đưa khóa sang `Live` (từ Draft, Needs Fixes hay Unpublished), đọc lần duyệt có `SubmittedAt` lớn nhất rồi `PublicationReviewID` lớn nhất và đòi `Decision = 'Approved'`. Phía PUBLICATION_REVIEW, `trg_PUBLICATION_REVIEW_R20_KeepApproval` canh mọi `INSERT`, `UPDATE`, `DELETE` chạm tới một khóa đang `Live` để bảo đảm khóa không bị mất lần duyệt gần nhất là `Approved` trong lúc vẫn đang hiển thị cho học viên (muốn gửi duyệt lại phải `Unpublished` trước).

R18 là CHECK nên SQL Server tự kiểm trên mọi `INSERT` và `UPDATE` của `PUBLICATION_REVIEW`. Mọi trigger của cụm tuân theo mẫu ở mục 5.5 của đặc tả: `AFTER`, xử lý theo tập, không con trỏ, `THROW` lỗi 50003, 50004, 50005 hoặc 50020 kèm mã khóa vi phạm đầu tiên.

## Dữ liệu mẫu dùng cho cụm

| Dòng trong `09-data-2-courses.sql` | Dùng để |
| --- | --- |
| 7 danh mục (1, 2 cấp trên; 3 đến 7 cấp dưới) và 10 topic (1 đến 10) | Dữ liệu tra cứu cho khóa học và bộ lọc màn hình 3.2 |
| 8 khóa học đi đúng vòng đời từ Draft qua In Review đến Live, Needs Fixes hoặc Unpublished | Dữ liệu hợp lệ của R03, R04, R05, R18, R20 và đủ các trạng thái cho mục 2.1, 2.3 |
| Khóa 8 (Draft, chủ 9, 3 bài, 2 outcome, không ghi danh) | Demo xóa khóa ở 2.1 và demo bị chặn khi gửi duyệt ở 2.2.1 |
| Khóa 4 (Live, chủ 9, đúng 5 bài và 16 phút video) | Demo chặn R06 ở 2.2.1 và demo R05 chặn thêm topic 9 |
| Khóa 3 (Live, chủ 7, đồng giảng dạy admin 5, review 3 Needs Fixes rồi review 5 Approved) | Demo R07 (admin 5 không duyệt được) và lịch sử gửi duyệt lại |
| Khóa 5 (Unpublished, review 6 Approved, giữ `PublishedAt` `2026-09-12 10:00:00`) | Demo đưa lại lên Live (R20) và kiểm R05 vẫn khóa topic khi Unpublished |
| Khóa 6 (In Review, review 10 chưa quyết định) và khóa 7 (Needs Fixes, đủ nội dung R06) | Demo chặn đổi trạng thái R20 ở khóa 6, chặn sửa 51021 và gửi lại khóa 7 |

## Bằng chứng chạy

Test của R03, R04, R05 và R20 nằm ở `btl2/sql/tests/test-03-courses.sql`; vế khai báo của R03, R04, R18 và `CK_COURSE_LivePublishedAt` có thêm case ở `btl2/sql/tests/test-01-tables.sql`. Bảng đếm case cũ ở [b20-bang-dem-case.md](../b20-bang-dem-case.md) ghi mốc trước đợt rà soát 2/12 và trước đợt soát của vai B. Chạy riêng file test của cụm bằng `python tools/chay_btl2.py test test-03-courses.sql`.

Demo nằm trong phần Courses cluster của `btl2/sql/demo/demo-constraints.sql`, chạy bằng `python tools/chay_btl2.py demo demo-constraints.sql`. Có ba bước bị chặn (R03 xóa chủ khóa 1 ra lỗi 50003, R05 thêm topic 9 vào khóa Live 4 ra lỗi 50005, R20 đưa khóa 6 lên Live khi review 10 chưa quyết định ra lỗi 50020) và một bước cho qua: khóa Draft 8 chuyển topic chính từ 8 sang 7 trong một câu `UPDATE`. Ảnh kết quả mốc B15 ở `btl2/docs/hinh/B15-1-test-r03-r04-r05-r20.png` và `btl2/docs/hinh/B15-2-demo-r03-r04-r05-r20.png`.

## Kết quả soát

Vai B soát ngày 6/12/2026 (issue 12, nhánh `soat-cum-khoa-hoc`), trên database dựng lại từ `main` ở commit `4b37668` trong SQL Server 2022 Developer chạy bằng Docker. Trước khi soát cụm này, cả bộ trên `main` cho `test: 12 files, 589 PASS, 0 FAIL, 0 with SQL errors.` Phát hiện cũ S4 của bản rà soát 1/12/2026 đã được vá ngày 2/12/2026 (`trg_COURSE_R03_OwnerBeforeSubmit` kiểm thêm `INSERT` và thêm `trg_COURSE_R05_KeepPublishedAt`) và đã kiểm lại sạch lỗi, kể cả trường hợp chèn hoặc chuyển khóa sang `Unpublished`.

**Đối chiếu câu chữ.** Năm ràng buộc trong phạm vi khớp câu chữ 1.3, không có chỗ để lọt.

| Ràng buộc | Nhận xét |
| --- | --- |
| R03 | Khớp. Mục lọc duy nhất `UX_TEACHES_R03_OneOwner` giữ tối đa một chủ, hai trigger giữ ít nhất một chủ và buộc khóa mới bắt đầu ở `Draft` cho tới khi có chủ. Đổi chủ trực tiếp bằng `UPDATE TEACHES SET InstructorID = ...` hoặc hoán đổi `IsOwner` trong một câu đều hoạt động đúng |
| R04 | Khớp. Mục lọc duy nhất và trigger `trg_TAGGED_WITH_R04_PrimaryRequired` giữ đúng một topic chính khi khóa có ít nhất một topic, vẫn cho phép khóa không có topic |
| R05 | Khớp. Dựa trên `PublishedAt IS NOT NULL` kết hợp `CK_COURSE_LivePublishedAt` và `trg_COURSE_R05_KeepPublishedAt` để topic bị khóa vĩnh viễn sau lần Live đầu tiên, kể cả khi khóa chuyển `Unpublished` hay thử lùi về `Draft` hoặc `Needs Fixes` |
| R18 | Khớp, và chặn thêm một trường hợp câu chữ 1.3 không nói tường minh: `ReviewedAt IS NOT NULL` khi `Decision IS NULL`. Chặn điều này hoàn toàn hợp lý vì lần duyệt chưa xử lý không thể có thời điểm duyệt; ghi lại để trả lời được nếu giảng viên hỏi |
| R20 | Khớp. Kiểm cả hai phía COURSE và PUBLICATION_REVIEW theo quy tắc lần duyệt gần nhất (`SubmittedAt DESC, PublicationReviewID DESC`), giữ lần duyệt cuối của khóa đang `Live` luôn là `Approved` |

**Thao tác chưa có case.** 28 case mới thêm vào cuối `btl2/sql/tests/test-03-courses.sql`, tên có chữ "review". Tất cả PASS, file cho `test: 1 files, 87 PASS, 0 FAIL, 0 with SQL errors.` (cả bộ 12 file đạt `617 PASS, 0 FAIL, 0 with SQL errors.`).

| Ràng buộc | Thao tác thêm case | Kết quả |
| --- | --- | --- |
| R03 | Cập nhật đồng giảng dạy thành chủ thứ hai và chèn hai chủ cùng lúc (`UX_TEACHES_R03_OneOwner`); cập nhật khóa Draft chưa có chủ sang `Unpublished` (kiểm lại S4); một `UPDATE` nhiều dòng trên TEACHES; đổi thẳng `InstructorID` của dòng chủ (cho qua) | Chặn đúng 2601, 50003 và cho qua đúng |
| R04 | Chèn topic chính thứ hai và chèn hai topic chính cùng lúc (`UX_TAGGED_WITH_R04_OnePrimary`); chuyển topic phụ vào khóa rỗng; một `DELETE` chạm hai khóa; một `UPDATE` đổi topic chính một khóa và làm mất topic chính khóa kia; đổi thẳng `TopicID` của topic chính (cho qua) | Chặn đúng 2601, 50004 và cho qua đúng |
| R05 | Chuyển topic phụ của khóa Live ra khóa khác; đổi `TopicID` của topic trên khóa Live; đưa khóa Unpublished về `Needs Fixes` kèm xóa `PublishedAt`; thêm topic vào khóa Unpublished; thêm topic vào khóa `In Review` chưa từng Live (cho qua) | Chặn đúng 50005 và cho qua đúng |
| R20 | Xóa quyết định `Approved` của khóa Live về NULL; đẩy `SubmittedAt` của lần duyệt `Needs Fixes` cũ vượt lên mới nhất; thêm lần duyệt `Needs Fixes` cho khóa Unpublished rồi đưa Live lại; xóa lần duyệt `Approved` làm lộ lần duyệt `Needs Fixes` cũ; hai lần duyệt cùng `SubmittedAt` với ID lớn hơn là `Approved` (cho qua); thêm rồi xóa lần duyệt cũ hơn trên khóa Live (cho qua) | Chặn đúng 50020 và cho qua đúng |
| R18 | Các case cũ chỉ dùng `UPDATE`. Case mới kiểm `INSERT` chưa quyết định nhưng có `ReviewedAt` hoặc `ReviewerID`, `ReviewedAt` bằng đúng `SubmittedAt`, `Needs Fixes` thiếu `ReviewerID`, `UPDATE` đẩy `SubmittedAt` bằng `ReviewedAt`, và biên hơn đúng 1 giây (cho qua) | Chặn đúng 547 và cho qua đúng |

**Dữ liệu mẫu.** Không có dòng nào vô lý trong `09-data-2-courses.sql`; ngày tạo, ngày phân công giảng dạy, ngày nộp duyệt, ngày duyệt và `PublishedAt` nhất quán theo đúng vòng đời và đáp ứng đủ tình huống demo mục 2.1, 2.2.1 và R07. Hai điểm nhỏ có thể nói thêm khi vấn đáp (không cần sửa): thứ nhất, tám khóa mẫu hiện có chưa có khóa nào đặt `Level = 'Expert'` (chỉ có `Beginner`, `Intermediate`, `All Levels` và `NULL`), nên lọc theo `Expert` ở màn hình 3.2 ra rỗng nếu chưa thêm khóa mới; thứ hai, cả tám khóa đều đã gắn ít nhất một topic nên tình huống khóa chưa có topic của R04 chỉ thấy trong file test.

**Kết luận.** Không tìm thấy lỗi mới trong cụm Khóa học. Không có case FAIL.
