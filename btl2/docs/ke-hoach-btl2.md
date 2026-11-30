# Kế hoạch thực hiện Bài tập lớn 2 (Nhóm 5, Online Learning Platform)

Lập ngày 30/10/2026. Sửa ngày 4/11/2026 theo review hai model ở [review-ke-hoach-2026-11-04.md](review-ke-hoach-2026-11-04.md); bản trước đó ở `docs/archive/ke-hoach-btl2-2026-11-04-truoc-sua-theo-review.md`. Hạn nộp và ngày demo BTL2 chưa biết (mục 12 của đặc tả), nên lịch dưới giả định demo sau Thứ Hai 30/11/2026. Biết hạn thật thì dời mốc theo luật ở mục Lịch sprint; hạn sớm hơn thì nén theo mục Phạm vi khi hạn sớm.

**Mục tiêu:** đủ 10 điểm theo phiếu chấm ở cuối đề: database U0 trên SQL Server với đủ ràng buộc và dữ liệu mẫu, chín đối tượng SQL của phần 2, ba màn hình web nối database thật, và cả năm người giải thích được mọi mục.

**Đặc tả:** [dac-ta-btl2.md](dac-ta-btl2.md). Mỗi task dưới đây trỏ tới mục của đặc tả chứa tên đối tượng, chữ ký, số lỗi và thông báo. Task không lặp lại những thứ đó; người làm đọc mục được trỏ.

**Cách tiếp cận:** chia lược đồ thành năm cụm theo EERD (Tài khoản, Khóa học, Quiz, Học tập, Tương tác). Mỗi vai giữ một cụm suốt bài: dữ liệu mẫu của cụm, trigger ràng buộc của cụm, một mục phần 2 và một màn hình gần cụm đó. Từ 30/11/2026 "giữ" nghĩa là soát: vai A (anh và Claude) viết mọi thứ, vai B đến E soát cụm, mục và màn hình của vai mình. Sprint 1 dựng bảng và dữ liệu, Sprint 2 cài trigger ràng buộc, Sprint 3 viết phần 2, Sprint 4 làm giao diện và diễn tập. Cuối mỗi sprint có một cổng để kiểm cả nhóm. Task nào ghi cổng ở cột Cần trước thì chờ cổng đó; task khác bắt đầu ngay khi các task nó cần đã xong, không chờ hết sprint.

## Tình hình hiện tại

Cập nhật ngày 30/11/2026. Từ 7/11 đến 26/11 không có việc BTL2 nào được làm. Ngày 27/11 anh cùng Claude làm trước mười hai task B04 đến B14 và B19; ngày 28/11 chạy lại toàn bộ trên máy anh, soát từng dòng Xong khi, bổ sung ảnh kết quả, và anh duyệt cả mười hai (nay là Xong). Cùng ngày anh quyết cho làm trước bốn task trigger cụm B15 đến B18; cả bốn chạy xanh và anh đã duyệt (nay là Xong). Trong đó B06 đến B13 và B15 đến B18 vốn của các vai khác; lúc đó vai B đến E còn giữ mục phần 2 của mình (đến 30/11 thì đổi, đoạn Đổi cách chia việc bên dưới). Ngày 29/11 B26 đã làm hết phần không cần thủ tục; phần còn lại của B26 và các task ứng dụng khác chờ B21 đến B24 (`05-trigger-2-2-2.sql` đến `08-func-2-4.sql` vẫn chỉ có dòng đầu file). Cũng ngày 29/11 anh quyết viết trước riêng route `GET /api/courses/:id` của B25 (câu SELECT, không cần thủ tục) trong `btl2/app/server/src/routes/courses.js`; năm route còn lại chờ B21, B23. Cũng ngày 29/11 anh yêu cầu giao diện tham khảo UX/UI của Udemy: theme chung, thanh trên nền trắng và hộp thoại 3.1 đã đổi, hướng cho 3.2 và 3.3 ghi ở mục 9.7 và quyết định D12 của đặc tả, kèm bảng thiết kế năm khung trên claude.ai (https://claude.ai/artifact/U7JpG6pKP3C1xXUjasvAyQ, riêng tư, anh chia sẻ cho vai D và E khi cần); anh duyệt cả hai ngày 29/11.

| Phần | Đã có | Còn thiếu |
| --- | --- | --- |
| 1.1 Bảng và ràng buộc | 25 bảng, mọi ràng buộc khai báo (`01-tables.sql`); đủ 31 trigger nêu ở mục 6 và 8.2 (mọi ràng buộc cần trigger, cộng ba trigger giữ khóa), B14 đến B19 đều Xong; 8 file test cho 314 PASS, 0 FAIL, mỗi R01 đến R25 có case chặn và case cho qua | Không (B20 đóng 28/11, Cổng 2 đạt trên máy anh) |
| 1.2 Dữ liệu mẫu | Đủ 25 bảng, `dem` thoát 0, khớp bảng 7.3 | Score và Passed thật của QUIZ_ATTEMPT chờ trigger B22 |
| 2 Chín đối tượng SQL | 2.2.1 (view và bốn trigger R06, B19) | 2.1, 2.2.2, 2.3, 2.4 (B21 đến B24); từ 30/11 anh và Claude viết, vai B đến E soát |
| 3 Ứng dụng | API Express cổng 3001 với bốn route tra cứu và `GET /api/courses/:id`; giao diện HCMUT Learning cổng 5173 theo kiểu Udemy (mục 9.7 của đặc tả) với menu hai trang, ô Acting as và hộp thoại khóa học của 3.1 (B26 phần giao diện) | Năm route khóa học còn lại của B25, API thống kê (B32), ba màn hình (B26 đến B28) |
| Demo | `demo-constraints.sql` đủ năm cụm (17 bước chặn, 5 bước cho qua), `demo-2-2-1.sql` | Demo của các mục còn lại, soát phiếu chấm, diễn tập (B29 đến B31), đóng gói (B33) |
| Báo cáo (chờ H1) | Khung tiếng Anh ở `btl2/docs/bao-cao/`: Part 4 mục 4.1, 4.2, 4.4.1 và đoạn mở đầu Part 5 đã viết; bảng bằng chứng theo phiếu chấm (30/11, chờ anh duyệt) | Bảy mục chờ task của vai B đến E (4.3, 4.4.2, 4.5, 4.6, 5.1 phần gọi thủ tục, 5.2, 5.3), vai A viết khi task ghép xong; ảnh còn thiếu ghi trong README của thư mục, đường lên Overleaf |

Còn mở: H1 (hạn nộp, ngày demo) chưa có nên lịch vẫn giả định demo sau Thứ Hai 30/11; H2 (phân vai) chốt 30/11, H3 (máy demo) chưa chốt; Cổng 0 chưa qua vì chưa máy Windows nào chạy `dung`; từ 29/11 cả nhóm làm trên repo GitHub riêng tư `hcmut-database-system-hk261/group5-online-learning-platform` (D13 thay D11, nhánh `main` thay `ban-ghep/` trên Drive); ngày 30/11 đã gửi lời mời quyền Write cho bốn tài khoản kgbao0905, hoangnguyen2807, nguyenpham143, huylehcmutk24-blip, chờ các bạn chấp nhận (lời mời hết hạn sau bảy ngày); tài khoản nào giữ vai nào ở bảng phân vai của mục Vai và phân công gợi ý. Cũng ngày 30/11: mục 8.3 của đặc tả vá ba đường làm Score, Passed sai trước khi vai C viết B22; route tra cứu học viên kiểm mã bằng hàm chung `positiveId` (`btl2/app/server/src/ids.js`, luật ở mục 9.6); vai A viết ba trang giải thích đầu tiên trong `btl2/docs/giai-thich/` (cụm Tài khoản, câu hỏi chung, mục 2.2.1), phần R06 và cụm Tài khoản chờ vai B soát. Máy anh đã đạt các điều kiện kỹ thuật của Cổng 1.

Anh duyệt ngày 28/11 cùng mười hai task, giữ nguyên như đã làm: từ điển v1.5 (sửa CHECK của R18, R19 và phạm vi kiểm của R07, R16); tên hiển thị HCMUT Learning; đồng giảng dạy của user 9 ở khóa 2 để ẩn; Language của khóa 4, 8 là Vietnamese; lần ghi danh 8 để Completed; harness có `@MessageContains`. Vì lần ghi danh 8 là Completed nên dữ liệu mẫu chưa có lần ghi danh Active nào đủ điều kiện cho demo B24; vai A thêm hoặc chọn lần khác khi viết B24.

Ngày 28/11 anh quyết giữ trg_ANSWER_OPTION_R08_OptionRules kiểm mọi UPDATE trên ANSWER_OPTION (bắt cả câu đổi khóa chuyển lựa chọn sang câu hỏi khác); từ điển lên v1.6 và mục 6 của đặc tả đã sửa theo.

Đổi cách chia việc ngày 30/11/2026 (anh quyết): anh và Claude làm mọi task còn lại từ đầu đến cuối, gồm bốn mục phần 2 (B21 đến B24), API (B25, B32), ba màn hình (B26 đến B28), đóng gói và báo cáo (B33). Vai B đến E không viết task nào; việc của các bạn là soát thật: cụm ràng buộc của vai mình (B30 bước 1), rồi mục phần 2 và màn hình đi kèm khi chúng lên `main` (B30 bước 2). Bảng phân vai giữ nguyên, chỉ đổi nghĩa từ "viết" sang "soát"; cách soát ở `AGENTS.md`.

Việc kế tiếp: anh và Claude viết B21, B22, B23 (không phụ thuộc nhau), rồi B24 (cần B22), B25, B32, B26 đến B28. Song song, hỏi giảng viên H1, nhắc bốn bạn chấp nhận lời mời vào repo (gửi 30/11) và nhờ một bạn Windows clone repo rồi chạy `dung`. Các bạn soát ngay cụm ràng buộc của vai mình, vai B soát thêm cụm Tài khoản và R06 của vai A (mục Soát phần viết trước của `AGENTS.md`), rồi soát mục phần 2 của vai mình khi mục đó lên `main`: test và mã do cùng một người viết nên test xanh chưa chứng minh là đúng, và các bạn sẽ bị hỏi cụm và mục của mình khi vấn đáp.

## Cách dùng kế hoạch

Mỗi task có một người làm, ghi ở cột Người làm của bảng Tiến độ. Task ghi "Cả nhóm" thì mỗi người tự làm phần của mình. Một task xong khi mọi dòng "Xong khi" của nó đúng và người tích hợp đã chạy lại trên máy mình. Cột Trạng thái nhận một trong bốn giá trị: Chưa làm, Đang làm, Chờ duyệt, Xong.

Từng bước bắt đầu, chạy thử, nộp bài và ghép bài viết bằng lệnh cụ thể trong `AGENTS.md` ở gốc repo, để agent của mỗi người tự làm. Từ 29/11 (D13 thay D11) cả nhóm làm trên repo GitHub riêng tư `hcmut-database-system-hk261/group5-online-learning-platform`. Người làm tạo nhánh riêng từ `main`, chỉ sửa file đúng tên ở mục 4 của đặc tả, đẩy nhánh lên rồi mở pull request; người tích hợp lấy nhánh về, chạy `python3 tools/chay_btl2.py test`, merge vào `main` rồi đổi Trạng thái. Lỗi phát sinh khi ghép quay về người làm task gây lỗi. Mỗi file chỉ một người sửa.

Từ 30/11/2026 người làm của mọi task còn lại là vai A (anh và Claude). Vai B đến E chỉ mở pull request soát: thêm case vào file test của cụm hoặc mục mình soát và viết trang giải thích kèm kết quả soát, không sửa file của task. Lỗi do bài soát tìm ra thì người tích hợp sửa.

Đường về: nhánh `main` chỉ nhận bản đã chạy `test` thoát 0, nên `main` thay cho thư mục `ban-ghep/` trên Drive; chỗ nào trong kế hoạch còn nhắc `ban-ghep/` thì hiểu là `main`. Trước khi viết hay chạy thử, mỗi người `git pull` bản `main` mới nhất. Repo không chứa `.env` (mỗi máy tự tạo từ `btl2/.env.example`), `node_modules` (cài lại bằng `npm ci`) và video ôn tập. Repo trên GitHub cũng là bản sao lưu ngoài máy của người tích hợp.

Hạn gửi file trong mỗi sprint là tối Thứ Sáu, để người tích hợp có từ Thứ Bảy đến Thứ Hai chạy lại và trả lỗi trước cổng.

## Vai và phân công gợi ý

Vai A nên là người tích hợp (anh), làm cùng Claude. Anh gán năm vai cho năm người ở B01. Từ 30/11/2026 vai A làm mọi task; ở dòng của vai B đến E, các cột Mục phần 2, Màn hình và Việc khác ghi phần vai đó soát (đoạn cuối mục này).

Từ 7/11/2026 bốn bạn còn lại bận bài môn khác, nên anh cùng Claude làm trước mọi việc không cần họ: việc của vai A, cộng bốn việc dựng sẵn trước đây giao cho E và D. Đó là dữ liệu cụm Tài khoản (B07), test ràng buộc khai báo (B06), khung Express (B12) và khung React (B13). Bốn việc này không phải mục phần 2 nên không ai mất phần đứng tên. Dữ liệu, trigger và mục phần 2 của các cụm B đến E vẫn để chủ cụm làm, vì họ phải giải thích được cụm của mình khi vấn đáp. Để bớt tải cho C (giữ 2.2.2, mục khó nhất), API thống kê và hàm (B32) giao cho E, người dùng chúng ở màn hình 3.3.

Cột Dự phòng ghi ai đọc hiểu việc của vai đó: vai chính vắng thì người dự phòng làm thay, và ở B30 người dự phòng trình bày cụm và mục phần 2 của vai mình dự phòng.

| Vai | Cụm và ràng buộc 1.3 | Mục phần 2 | Màn hình | Dữ liệu mẫu | Việc khác | Dự phòng |
| --- | --- | --- | --- | --- | --- | --- |
| A | Tài khoản: R07, R16 | 2.2.1 (R06) | | 09-data-1 | Khung và công cụ chạy, từ điển v1.4, `01-tables.sql`, test ràng buộc khai báo, khung Express, khung React, tích hợp mỗi sprint, đóng gói và báo cáo (B33), soát cuối | B |
| B | Khóa học: R03, R04, R05, R20 | 2.1 (ba thủ tục COURSE) | 3.1 | 09-data-2 | | C |
| C | Quiz: R08, R09, R15, R24 | 2.2.2 (Score, Passed) | | 09-data-3, 09-data-5 | API khóa học (B25) | D |
| D | Học tập: R11, R21, R22, ba trigger giữ khóa | 2.3 (hai thủ tục truy vấn) | 3.2 | 09-data-4 | | E |
| E | Tương tác: R13, R14, R25 | 2.4 (hai hàm) | 3.3 | 09-data-6 | API thống kê và hàm | A |

Phân vai chốt ngày 30/11/2026 (H2), anh giao Claude tự chia. Vai B giao cho Khôi Nguyên vì bạn làm Part 2 và Part 3 của BTL1 (EERD và ánh xạ) nên nắm lược đồ sát nhất, mà vai B nặng nhất: mục 2.1 có nhiều số lỗi nhất, thêm màn hình 3.1, soát hai cụm (Khóa học và Tài khoản kèm R06) và dự phòng cho vai A. Ba bạn còn lại cùng làm Part 1 và Part 2, trình độ ngang nhau theo hồ sơ nhóm, nên vai C, D, E chia theo thứ tự trong bảng thành viên của BTL1. Tài khoản kgbao0905 không có tên hiển thị, ghép với Kiều Gia Bảo theo chữ đầu của tên; ba tài khoản kia có tên hiển thị trùng tên thật. Đổi vai thì sửa bảng dưới, cột Người làm của bảng Tiến độ và dòng H2.

| Vai | Người | MSSV | Tài khoản GitHub |
| --- | --- | --- | --- |
| A | Nguyễn Đình Đăng Khoa | 2411630 | kevinclaude07 |
| B | Phạm Vũ Khôi Nguyên | 2412372 | nguyenpham143 |
| C | Kiều Gia Bảo | 2410236 | kgbao0905 |
| D | Lê Bảo Huy | 2452385 | huylehcmutk24-blip |
| E | Nguyễn Hồng Huy Hoàng | 2452357 | hoangnguyen2807 |

Đổi cách chia việc ngày 30/11/2026 (anh quyết): vai A, tức anh cùng Claude, làm mọi task từ đầu đến cuối, kể cả mục phần 2, API và màn hình ghi ở dòng của vai B đến E trong bảng vai. Bốn vai B đến E chỉ soát. Mỗi vai soát cụm ràng buộc của mình, mục phần 2 của mình và phần ứng dụng đi kèm: vai B soát 2.1 và màn hình 3.1 (cùng cụm Tài khoản và 2.2.1 của vai A); vai C soát 2.2.2 và API khóa học; vai D soát 2.3 và màn hình 3.2; vai E soát 2.4, API thống kê và màn hình 3.3. Kết quả soát là case test mới và trang trong `btl2/docs/giai-thich/`. Cột Dự phòng giữ nghĩa cũ cho buổi trình bày ở B30.

## Ràng buộc chung

Mọi task đều phải tuân theo bảng này.

| Quy định | Giá trị | Nguồn |
| --- | --- | --- |
| Hệ quản trị, database | SQL Server 2022 Developer, database `U0Learning` | Đặc tả D1, mục 3 |
| Tên bảng, cột, tập giá trị | Lấy nguyên từ `design/data-dictionary.md`; kiểu theo bảng 5.1 | Đặc tả 5.1 |
| Tên đối tượng và số lỗi | Theo bảng 5.4; ràng buộc 1.3 viết R01 đến R25; trigger ràng buộc Rnn THROW số 50000 cộng nn | Đặc tả 5.4 |
| Khung trigger và thủ tục | AFTER, xử lý theo tập, không con trỏ, không ROLLBACK trong trigger; thủ tục kiểm tham số trước giao dịch, tham số chữ khai báo NVARCHAR(4000) | Đặc tả 5.5 |
| File và thứ tự chạy | Đúng tên ở mục 4; mỗi người chỉ sửa file của mình | Đặc tả 4 |
| Dữ liệu mẫu | Ngày cố định từ 1/9 đến 31/10/2026, không `GETDATE()`, khóa theo bảng 7.2, thứ tự chèn theo trigger, chạy khi mọi trigger bật | Đặc tả 7, D10 |
| Lời trong code | Chú thích và thông báo lỗi bằng tiếng Anh; đầu mỗi file SQL có ba dòng chú thích: mục đề phục vụ, người viết, lệnh chạy | Đặc tả D6 |
| Đầu file SQL | Ngay sau ba dòng chú thích là `SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;` | Đặc tả 3 |
| Ảnh kết quả | Task tạo đối tượng SQL, file demo hay màn hình thì lưu ảnh kết quả chạy vào `btl2/docs/hinh/`, tên `Bnn-m-mo-ta.png`. Đây là một dòng "Xong khi" ngầm của các task đó | Đặc tả dòng Sản phẩm, B33 |
| Văn phong | Không em dash hay en dash, không bullet, hạn chế dấu gạch chen giữa câu, áp cho cả chú thích trong code | Quy tắc riêng của anh |
| Phần 2 | Mỗi người đứng tên ít nhất một mục và giải thích được mọi mục | Đề |

## Điểm dễ hỏng cần chặn

| # | Tình huống | Kết quả đúng | Chặn ở |
| --- | --- | --- | --- |
| 1 | Tiêu đề 121 ký tự gửi vào thủ tục có tham số NVARCHAR(120) bị cắt im lặng còn 120 và được lưu | Thủ tục báo 51002 với độ dài thật | B21 bước 2, B26 bước 3 |
| 2 | Từ khóa tìm kiếm chứa `%`, `_`, `[` hoặc dấu nháy đơn | Tìm đúng chuỗi đó, không lỗi, không ghép chuỗi SQL | B23 bước 2, B25 bước 2 |
| 3 | Một câu UPDATE hay DELETE chạm nhiều dòng cùng lúc | Trigger kiểm và tính đúng cho mọi dòng | Bước test của B14 đến B19, B22 |
| 4 | Ngày từ lịch chọn ngày bị đổi sang UTC và lùi một ngày; ToDate bỏ sót ghi danh trong chính ngày đó | Lọc gồm trọn ngày ToDate, ngày giữ nguyên từ giao diện tới thủ tục | B23 bước 3, B25 bước 2, B28 bước 3 |
| 5 | Dữ liệu mẫu viết ở Sprint 1 bị trigger của Sprint 2 chặn | `chay_btl2.py dung` sạch sau khi thêm trigger | B20 |
| 6 | Khóa bị xóa ở tab khác trong lúc đang mở form sửa | Thông báo 51020 hoặc 51030, danh sách tải lại | B27 bước 4 |
| 7 | Xóa khóa Draft vấp trigger R03 vì dòng TEACHES chủ bị xóa trước COURSE | TEACHES xóa theo cascade sau COURSE (D9), trigger thấy khóa không còn nên cho qua | B21 bước 4 |
| 8 | Chạy script bằng sqlcmd bản ODBC trên Windows, QUOTED_IDENTIFIER tắt, câu ghi lên bảng có mục lọc lỗi 1934 | `dung` vẫn sạch vì mọi file SQL tự bật QUOTED_IDENTIFIER và `chay_btl2.py` truyền `-I` | B03 bước 1, 2 và 7 |
| 9 | Đổi Status nhanh trên danh sách gửi lại dòng thiếu Description, thủ tục ghi đè làm mất mô tả | Description còn nguyên sau khi đổi Status | B25 bước 3, B27 bước 2 |
| 10 | Ghi tay Score hoặc Passed vào QUIZ_ATTEMPT; đổi khóa của lựa chọn hay câu hỏi mà không chạm IsCorrect, Points (thêm 30/11) | Score trở về giá trị tính từ lựa chọn, Passed theo Score đó và tổng điểm hiện tại | B22 bước 3 |

## Lịch sprint

| Sprint | Thời gian | Mục tiêu | Cổng (điều kiện qua) |
| --- | --- | --- | --- |
| 0 | Thứ Bảy 31/10 đến Thứ Sáu 6/11 (lệch kế hoạch: gia hạn từ Thứ Hai 2/11) | Chốt quyết định, phân vai, cài môi trường, dựng khung | Phần chặn: năm vai đã có người (H2); `chay_btl2.py dung` tạo được database rỗng trên máy anh và trên ít nhất một máy Windows. Phần còn lại (cả năm máy chạy được `dung`) phải xong trước Cổng 1 |
| 1 | Thứ Ba 3/11 đến Thứ Hai 9/11 | 25 bảng, ràng buộc khai báo, dữ liệu mẫu, khung ứng dụng. Viết file bắt đầu ngay, không chờ Cổng 0 | `dung` sạch trên cả năm máy; `dem` báo 25 bảng đủ 5 dòng; `test` 0 FAIL; năm chế độ của `kiem_tra_nhat_quan.py` sạch; trang web hiện danh mục lấy từ database |
| 2 | Thứ Ba 10/11 đến Thứ Hai 16/11 | Mọi trigger của 25 ràng buộc, kể cả 2.2.1; giải thích chéo phần ràng buộc | Mỗi ràng buộc có case chặn và case cho qua; `test` 0 FAIL; dữ liệu mẫu vẫn chạy sạch với mọi trigger |
| 3 | Thứ Ba 17/11 đến Thứ Hai 23/11 | Bảy đối tượng còn lại của phần 2, API, khung màn hình 3.1 | Chín đối tượng phần 2 có test và demo; mọi route ở 9.2 trả đúng dữ liệu và đúng lỗi |
| 4 | Thứ Ba 24/11 đến Thứ Hai 30/11 | Hoàn thiện ba màn hình, soát theo phiếu chấm, giải thích chéo phần 2, đóng gói, diễn tập | Ba màn hình chạy trên máy demo với database thật; diễn tập trọn kịch bản hai lần; mỗi người trình bày được cụm và mục của vai mình dự phòng |

Luật dời lịch: cổng nào qua trễ hơn hai ngày so với ngày cuối sprint thì dời mọi mốc sau đó cùng số ngày trễ và ghi "Lệch kế hoạch" vào Nhật ký. Nếu dời làm Sprint 4 kết thúc sau ngày demo thật thì nén theo mục dưới. Cổng 0 trễ bốn ngày nhưng không dời lịch, vì Sprint 1 chỉ cần Cổng 0 ở bước chạy thử, còn việc viết file đã bắt đầu được.

## Phạm vi khi hạn sớm

Dùng khi biết hạn thật (H1) và thời gian còn lại không đủ cho lịch trên. Đề đòi đủ mọi ràng buộc ở mục 1.1, nên nén bằng cách chạy chồng sprint chứ không bỏ ràng buộc.

| Thời gian còn lại từ khi biết hạn | Cách nén |
| --- | --- |
| Từ bốn tuần trở lên | Giữ lịch, dời mốc theo luật trên |
| Hai đến bốn tuần | Sprint 2 và Sprint 3 chạy chồng: mỗi người viết trigger của cụm và mục phần 2 của mình cùng lúc, vì chúng chỉ cần Cổng 1 (riêng B24 chờ B22). Khung màn hình 3.1 và 3.3 làm song song với API. Diễn tập một lần thay vì hai |
| Dưới hai tuần | Làm theo thứ tự: năm mục phần 2 (thiếu mục của ai thì người đó mất điểm BTL2); màn hình 3.1 và 3.2; trigger ràng buộc theo cụm; màn hình 3.3. Trigger ràng buộc vẫn phải đủ trước demo, chỉ đổi thứ tự làm. Báo cáo chỉ làm nếu H1 xác nhận phải nộp |

## Tiến độ

| Task | Sprint | Nội dung | Vai gợi ý | Mục phần 2 | Người làm | Cần trước | Trạng thái |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B01 | 0 | Chốt quyết định và phân vai | Anh | | Anh | | Đang làm (bước 2 xong 1/11; bước 3 xong 30/11, anh giao Claude chia vai) |
| B02 | 0 | Cài môi trường | Cả nhóm | | | | Đang làm (máy anh xong bước 1, 2, 4, 5, 7 ngày 4/11; bốn máy Windows chưa bắt đầu) |
| B03 | 0 | Khung thư mục, `chay_btl2.py`, harness test | A | | Anh, Claude | | Đang làm (bước 1 đến 6 xong 4/11; harness thêm `@MessageContains` 27/11 ở B06, anh duyệt 28/11; bước 7: bản đầu tiên lên `main` trên GitHub 29/11, lời mời cho bốn bạn gửi 30/11; chờ các bạn chấp nhận và một máy Windows clone rồi chạy `dung`) |
| B04 | 1 | Từ điển v1.4 | A | | Anh, Claude | B01 | Xong (v1.4 ngày 7/11, v1.5 ngày 27/11; anh duyệt 28/11) |
| B05 | 1 | `01-tables.sql`: 25 bảng và ràng buộc khai báo | A | | Anh, Claude | B03 | Xong (anh duyệt 28/11; ảnh B05-1 dựng lại 28/11) |
| B06 | 1 | Test ràng buộc khai báo | A (từ E, 7/11) | | Anh, Claude | B05, B07 (lệch kế hoạch 27/11: không chờ B08 đến B11) | Xong (94 case, anh duyệt 28/11) |
| B07 | 1 | Dữ liệu mẫu cụm Tài khoản | A (từ E, 7/11) | | Anh, Claude | B05 | Xong (anh duyệt 28/11) |
| B08 | 1 | Dữ liệu mẫu cụm Khóa học | B | | Anh, Claude (làm thay vai B 27/11) | B05 | Xong (anh duyệt 28/11) |
| B09 | 1 | Dữ liệu mẫu cụm Quiz và lần làm | C | | Anh, Claude (làm thay vai C 27/11) | B05 | Xong (anh duyệt 28/11; Score, Passed thật kiểm lại khi có B22) |
| B10 | 1 | Dữ liệu mẫu cụm Học tập | D | | Anh, Claude (làm thay vai D 27/11) | B05 | Xong (anh duyệt 28/11) |
| B11 | 1 | Dữ liệu mẫu cụm Tương tác | E | | Anh, Claude (làm thay vai E 27/11) | B05 | Xong (anh duyệt 28/11) |
| B12 | 1 | Khung máy chủ Express | A (từ E, 7/11) | | Anh, Claude | B02 (bước 5 cần B05, B08) | Xong (anh duyệt 28/11) |
| B13 | 1 | Khung giao diện React | A (từ D, 7/11) | | Anh, Claude | B12 (bước 4 cần B08) | Xong (anh duyệt 28/11; ảnh B13-1) |
| B14 | 2 | Trigger cụm Tài khoản (R07, R16) | A | | Anh, Claude | B05, B07 (viết trước Cổng 1) | Xong (anh duyệt 28/11; ảnh B14-1, B14-2) |
| B15 | 2 | Trigger cụm Khóa học (R03, R04, R05, R20) | B | | Anh, Claude (làm thay vai B 28/11) | Cổng 1 (lệch kế hoạch 28/11: viết trước Cổng 1) | Xong (anh duyệt 28/11; bước 1 đến 5 xong 28/11: 30 case chặn FAIL trước khi có trigger, sau đó 48 PASS; vá thêm 2 case sau lượt soát, nay 50 PASS; ảnh B15-1, B15-2) |
| B16 | 2 | Trigger cụm Quiz (R08, R09, R15, R24) | C | | Anh, Claude (làm thay vai C 28/11) | Cổng 1 (lệch kế hoạch 28/11: viết trước Cổng 1) | Xong (anh duyệt 28/11; bước 1 đến 5 xong 28/11: 26 case chặn FAIL trước khi có trigger, sau đó 43 PASS; vá thêm 3 case sau lượt soát, nay 46 PASS; ảnh B16-1, B16-2; R08 kiểm mọi UPDATE, anh giữ 28/11) |
| B17 | 2 | Trigger cụm Học tập (R11, R21, R22, giữ khóa) | D | | Anh, Claude (làm thay vai D 28/11) | Cổng 1 (lệch kế hoạch 28/11: viết trước Cổng 1) | Xong (anh duyệt 28/11; bước 1 đến 5 xong 28/11: 20 case chặn FAIL trước khi có trigger, sau đó 34 PASS; sửa 1 case sau lượt soát; ảnh B17-1, B17-2) |
| B18 | 2 | Trigger cụm Tương tác (R13, R14, R25) | E | | Anh, Claude (làm thay vai E 28/11) | Cổng 1 (lệch kế hoạch 28/11: viết trước Cổng 1) | Xong (anh duyệt 28/11; bước 1 đến 5 xong 28/11: 13 case chặn FAIL trước khi có trigger, sau đó 26 PASS; vá thêm 2 case sau lượt soát, nay 28 PASS; ảnh B18-1, B18-2) |
| B19 | 2 | Trigger ràng buộc 6 | A | 2.2.1 | Anh, Claude | B05 (viết trước Cổng 1; bước 1 chờ B08) | Xong (anh duyệt 28/11; ảnh B19-1, B19-2) |
| B20 | 2 | Tích hợp Sprint 2 | A | | Anh, Claude | B14 đến B19 | Xong (28/11: `dung`, `dem`, `test` thoát 0 với 314 PASS; không dòng dữ liệu nào bị chặn; bảng đếm ở `btl2/docs/b20-bang-dem-case.md`) |
| B21 | 3 | Thủ tục thêm, sửa, xóa COURSE | A (từ B, 30/11) | 2.1 | Anh, Claude; Khôi Nguyên soát | Cổng 2 | Chưa làm |
| B22 | 3 | Trigger tính Score và Passed | A (từ C, 30/11) | 2.2.2 | Anh, Claude; Gia Bảo soát | Cổng 2 | Chưa làm |
| B23 | 3 | Hai thủ tục truy vấn | A (từ D, 30/11) | 2.3 | Anh, Claude; Bảo Huy soát | Cổng 2 | Chưa làm |
| B24 | 3 | Hai hàm | A (từ E, 30/11) | 2.4 | Anh, Claude; Huy Hoàng soát | Cổng 2, B22 | Chưa làm |
| B25 | 3 | API khóa học | A (từ C, 30/11) | | Anh, Claude; Gia Bảo soát | B12, B21, B23 | Đang làm (`GET /api/courses/:id` xong 29/11; năm route còn lại và bốn lệnh curl của bước 3, 4 chờ B21, B23) |
| B26 | 3, 4 | Màn hình 3.1 | A (từ B, 30/11) | | Anh, Claude; Khôi Nguyên soát | B13 (bước 1 đến 3), B25 (bước 4, 5) | Đang làm (bước 1, 2 xong 28/11, chế độ sửa kiểm 29/11 và kiểm lại trên dòng thật của `GET /api/courses/:id` sau khi đổi sang `forceRender`; bước 3 xong phần kiểm tra phía giao diện, còn đường lỗi 51002 của thủ tục chờ B21 và B25; bước 4 có nút Delete và hộp xác nhận, phần chạy thật (51032, 51034) chờ usp_Course_Delete của B21, route DELETE của B25 và nút Edit của B27; bước 5 có ảnh B26-2, hai ảnh còn lại chờ B21, B25; 29/11 đổi sang giao diện tham khảo Udemy, chụp lại B26-2) |
| B27 | 4 | Màn hình 3.2 | A (từ D, 30/11) | | Anh, Claude; Bảo Huy soát | B13, B25, B26 | Chưa làm |
| B28 | 4 | Màn hình 3.3 | A (từ E, 30/11) | | Anh, Claude; Huy Hoàng soát | B13, B32 | Chưa làm |
| B29 | 4 | Soát theo phiếu chấm | A, C | | | B26 đến B28 | Chưa làm |
| B30 | 2 đến 4 | Giải thích chéo và chuẩn bị phản biện | Cả nhóm | | Anh, Claude (phần của vai A) | Cổng 1 (bước 1), Cổng 3 (bước 2 trở đi) | Đang làm (30/11: vai A viết `cum-tai-khoan.md`, `cau-hoi-chung.md` của bước 1 và `muc-2-2-1.md` của bước 2; cụm Tài khoản chờ vai B soát; bốn trang cụm và bốn trang mục còn lại do các bạn viết khi soát) |
| B31 | 4 | Diễn tập demo | Cả nhóm | | | B29, B30 | Chưa làm |
| B32 | 3 | API thống kê và hàm | A (từ E, 30/11) | | Anh, Claude; Huy Hoàng soát | B12, B23, B24 | Chưa làm |
| B33 | 4 | Đóng gói và báo cáo BTL2 | A | | Anh, Claude | B29, H1 (lệch kế hoạch 30/11: viết trước khung báo cáo, không chờ B29 và H1) | Đang làm (30/11: bước 3 có khung tiếng Anh ở `btl2/docs/bao-cao/`, viết đủ 4.1, 4.2, 4.4.1 và đoạn mở đầu Part 5; bảy mục ứng với task của vai B đến E là chỗ chờ, vai A viết khi task đó ghép xong (anh chốt 30/11: vai A viết toàn bộ báo cáo); bước 1 có bảng bằng chứng theo phiếu chấm trong README của thư mục đó; bước 2 chưa làm; chờ anh duyệt) |

## Sprint 0

### B01. Chốt quyết định và phân vai

Anh làm, hạn Thứ Sáu 6/11. Đầu vào là mục 2 và mục 12 của đặc tả. Đầu ra là đặc tả đã chốt và bảng Tiến độ đủ tên.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Hỏi giảng viên các câu còn mở ở mục 12 của đặc tả: hạn nộp và ngày demo, có phải nộp file hay báo cáo không, demo bao lâu và trên máy nào | Có câu trả lời, hoặc ghi rõ câu nào chưa có |
| 2 | Duyệt D1 đến D11. Đổi quyết định nào thì báo để sửa đặc tả trước Sprint 1. Nếu lớp bắt buộc MySQL thì dừng kế hoạch này, viết lại D1 và các mục bị ảnh hưởng | Cột Trạng thái của mục 2 không còn "Đề xuất" |
| 3 | Gán năm vai A đến E cho năm người, điền cột Người làm của bảng Tiến độ; người dự phòng theo cột Dự phòng của bảng vai | Mỗi người có đúng một vai, một mục phần 2 và biết mình dự phòng cho ai |
| 4 | Gửi nhóm đặc tả và kế hoạch; mỗi người xác nhận đã đọc mục 2, mục 5 của đặc tả và các task của mình | Đủ năm xác nhận |
| 5 | Có hạn thật thì áp luật dời lịch và mục Phạm vi khi hạn sớm | Bảng Lịch sprint khớp hạn |
| 6 | Chốt H3: máy demo, máy dự phòng, ai mang, cần sẵn gì (database đã dựng, Node, trình duyệt, sạc) | Ghi vào bảng Quyết định cần chốt và bước 3 của B31 |

### B02. Cài môi trường

Cả nhóm, mỗi người trên máy mình. Đầu vào là mục 3 của đặc tả. Máy anh (MacBook Air M4, 16 GB RAM, còn 45 GB trống, macOS 27.0.1) xong bước 1, 2 và 5 ngày 4/11/2026 với OrbStack và go-sqlcmd; lệnh ở mục 3 của đặc tả không cần sửa, chỉ thêm dòng nạp `btl2/.env`. Bốn bạn còn lại dùng Windows x86 nên cài trực tiếp.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Cài SQL Server 2022 Developer theo mục 3 (macOS qua Docker Desktop hoặc OrbStack). Windows chọn Custom, bật Mixed Mode, đặt mật khẩu sa theo luật ở mục 3; cài xong bật TCP/IP trong SQL Server Configuration Manager rồi khởi động lại dịch vụ | Server chạy, nghe ở cổng 1433 |
| 2 | Cài go-sqlcmd; `sqlcmd --version` phải in phiên bản 1.x. Chạy `sqlcmd -S localhost,1433 -U sa -Q "SELECT @@VERSION"` | In ra dòng có "Microsoft SQL Server 2022" |
| 3 | Cài VS Code với extension SQL Server (Windows có thể dùng SSMS), kết nối tới server | Mở được cửa sổ truy vấn |
| 4 | Cài Node.js 24, chạy `node --version` | In v24 |
| 5 | Người dùng macOS đầu tiên làm xong: nếu lệnh docker ở mục 3 cần sửa thì báo người tích hợp sửa đặc tả | Mục 3 khớp lệnh đã chạy thật |
| 6 | Gửi ảnh chụp kết quả bước 2 vào nhóm | Đủ năm ảnh |
| 7 | Sau B03: clone repo GitHub (từ 29/11 thay cho lấy `ban-ghep/` trên Drive), tạo `btl2/.env` từ `btl2/.env.example`, chạy `python3 tools/chay_btl2.py dung` | Thoát 0 trên máy mình (một máy Windows trước Cổng 0, cả năm máy trước Cổng 1) |

### B03. Khung thư mục, công cụ chạy và harness test

Vai A. Đầu vào là mục 3, 4, 10 của đặc tả. Đầu ra là cây `btl2/`, `tools/chay_btl2.py`, `btl2/sql/tests/test-00-harness.sql`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Tạo cây thư mục ở mục 4; mỗi file SQL có ba dòng chú thích đầu file, rồi `SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;`, phần thân để trống; `00-database.sql` xóa rồi tạo lại `U0Learning` với `COLLATE SQL_Latin1_General_CP1_CI_AS`; tạo `btl2/.env.example` và `btl2/docs/hinh/` | Đủ file, đúng tên |
| 2 | Viết `tools/chay_btl2.py` với bốn chế độ `dung`, `test`, `dem`, `demo` như bảng ở mục 4; đọc `btl2/.env`; gọi sqlcmd với `-b -I`; truyền mật khẩu qua `SQLCMDPASSWORD`; thoát mã 1 khi có lỗi hoặc có dòng `FAIL:`; chạy được trên cả macOS lẫn Windows (đường dẫn bằng `pathlib`, không gọi lệnh shell riêng của hệ nào) | `python3 tools/chay_btl2.py dung` tạo database rỗng, thoát 0 |
| 3 | Viết `test.ExpectError` và `test.ExpectOk` theo mục 10 | File chạy sạch |
| 4 | Viết `tests/test-00-selftest.sql` với bốn case tự kiểm: ExpectError với `THROW 50001, 'x', 1` phải PASS; ExpectOk với `SELECT 1` phải PASS; ExpectError với một thủ tục tạm theo khung 5.5 (mở giao dịch, THROW 51001, CATCH thì ROLLBACK rồi THROW) phải PASS với số 51001; ExpectError chờ 50001 nhưng chạy `SELECT 1` phải in FAIL | Ba case đầu PASS; case thứ tư in FAIL và `test` thoát mã 1 |
| 5 | Xóa case thứ tư sau khi đã thấy nó FAIL | `test` thoát 0 |
| 6 | Thêm các lệnh của `chay_btl2.py` vào bảng Cách chạy trong `README.md` | README có bốn dòng mới |
| 7 | Đưa bản đầu tiên lên `ban-ghep/` trên Drive (từ 29/11 là nhánh `main` trên GitHub); nhờ một bạn Windows làm bước 7 của B02 | `dung` thoát 0 trên ít nhất một máy Windows |

## Sprint 1

### B04. Từ điển v1.4

Vai A, làm cùng Claude. Đầu vào là mục 5.2 và mục 6 của đặc tả. Đầu ra là `design/data-dictionary.md` v1.4.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Chép bản v1.3 vào `docs/archive/data-dictionary-2026-11-03-truoc-btl2.md`, thêm một dòng vào `docs/archive/README.md` | Có bản lưu |
| 2 | Mục 6: cột Mapping của QUIZ_ATTEMPT.Score và QUIZ_ATTEMPT.Passed ghi "Stored column, computed by triggers (BTL2, 2.2.2)"; câu đầu mục và dòng 1 của bảng các điểm đã chốt ở G0 ghi ngoại lệ này | Hai dòng đổi, ba thuộc tính dẫn xuất còn lại giữ "View" |
| 3 | Mục 9: thay bảng C01 đến C15 bằng bảng R01 đến R25 với cột Enforcement lấy từ mục 6 của đặc tả; giữ nguyên tên các cột của bảng | 25 dòng |
| 4 | Thêm dòng v1.4 vào Changelog và sửa dòng phiên bản đầu file | Có dòng v1.4 |
| 5 | Chạy năm chế độ của `tools/kiem_tra_nhat_quan.py`. Nếu `rang-buoc` hỏng vì mục 9 đã đổi thì sửa chế độ này để soát `btl1/report/1-3-semantic-constraints-group.md` với bảng R01 đến R25, và sửa đoạn "Bẫy đã gặp" trong `CLAUDE.md` | Cả năm chế độ thoát 0 |
| 6 | Chạy `python3 tools/xuat_tu_dien_html.py` | Trang HTML có v1.4 |

### B05. 25 bảng và ràng buộc khai báo

Vai A. Đầu vào là `btl1/mapping/schema-check.sql`, mục 5 và cột "Khai báo" của mục 6 trong đặc tả. Đầu ra là `btl2/sql/01-tables.sql`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết 25 CREATE TABLE theo thứ tự của `schema-check.sql`, kiểu theo 5.1, tên ràng buộc theo 5.4 | File chạy được |
| 2 | Thêm thay đổi của 5.2 (Score, Passed, UQ_QUIZ_ATTEMPT_R23_AttemptQuiz, FK_SELECTS_QUIZ_ATTEMPT_R23) và hành vi xóa theo D9 | Có đủ |
| 3 | Thêm các CHECK, UNIQUE của 5.3 và các ràng buộc khai báo của mục 6: R01, R02, R10, R12, R17, R18, R19, R23 và phần khai báo của R03, R04, R08, R14, R15. Mục lọc duy nhất viết trong CREATE TABLE; nếu SQL Server báo lỗi cú pháp thì viết CREATE UNIQUE INDEX ngay sau bảng đó | Có đủ |
| 4 | Chạy `python3 tools/chay_btl2.py dung` | Thoát 0 |
| 5 | Chạy `SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'dbo' AND TABLE_TYPE = 'BASE TABLE'` và đếm tương tự trong `INFORMATION_SCHEMA.COLUMNS` | 25 bảng, 137 cột (135 của BTL1 cộng Score và Passed) |

### B06. Test ràng buộc khai báo

Vai A (chuyển từ E ngày 7/11/2026). Đầu vào là mục 5.3, mục 6 và mục 10 của đặc tả. Đầu ra là `btl2/sql/tests/test-01-tables.sql`. Tài khoản dùng khóa ở bảng 7.2; mọi bảng khác dùng dữ liệu dựng sẵn ở đầu file với khóa từ 9001 (mục 10 của đặc tả), nên không chờ B08 đến B11 (lệch kế hoạch 27/11/2026).

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Mỗi ràng buộc khai báo ở mục 6 (R01, R02, R10, R12, R17, R18, R19, R23, phần khai báo của R03, R04, R08, R14, R15) có một case ExpectError với số lỗi 547, 2601 hoặc 2627 và một case ExpectOk | Đủ case |
| 2 | Mỗi dòng của bảng 5.3 có một case ExpectError | Đủ case |
| 3 | R17 và R18 mỗi cái có ba case chặn: thiếu người quyết định, thiếu thời điểm, thời điểm sớm hơn lúc gửi | Có đủ |
| 4 | Chạy `python3 tools/chay_btl2.py test` | 0 FAIL |

### B07 đến B11. Dữ liệu mẫu theo cụm

Năm task cùng một khuôn. Đầu vào là mục 7 của đặc tả. Bảng dưới ghi file và phần của bảng 7.3 mà task phải phủ.

Năm file viết song song ngay khi có B05, vì khóa đã dành sẵn ở bảng 7.2 nên không cần chờ file đứng trước. Chạy thử thì theo thứ tự `09-data-1` đến `09-data-6`: người viết lấy `ban-ghep/` mới nhất, thêm file của mình, chạy `dung`; file đứng trước chưa có thì chạy thử trên bản ghép có sẵn tới đâu hay tới đó. Thứ tự chèn trong một file theo trigger (mục 7.1 của đặc tả).

| Task | Vai | File | Bảng | Dữ liệu demo phải có (bảng 7.3) |
| --- | --- | --- | --- | --- |
| B07 | A | `09-data-1-accounts.sql` | USER_ACCOUNT, ADMINISTRATOR, INSTRUCTOR, LEARNER, INSTRUCTOR_APPLICATION | User 5 vừa là admin vừa là giảng viên; đơn của user 5 do admin khác quyết định |
| B08 | B | `09-data-2-courses.sql` | CATEGORY, TOPIC, COURSE, COURSE_LEARNING_OUTCOME, COURSE_REQUIREMENT, TAGGED_WITH, TEACHES, PUBLICATION_REVIEW, MODULE, LESSON | Tám khóa đúng trạng thái; khóa 3 có lịch sử Needs Fixes rồi Approved; khóa 4 đúng 5 bài và 16 phút video, ghi rõ bài nào dùng để demo xóa; khóa 8 có 3 bài và 2 outcome; user 5 đồng giảng dạy khóa 3 |
| B09 | C | `09-data-3-quizzes.sql`, `09-data-5-attempts.sql` | QUIZ, QUIZ_QUESTION, ANSWER_OPTION; QUIZ_ATTEMPT, SELECTS | Practice test của khóa 1 với PassingScore 70 và Points 1, 1, 2, 2; ba lần làm cho kết quả 6 điểm, 4 điểm, và một lần chưa nộp đã chọn đúng hai câu đầu |
| B10 | D | `09-data-4-learning.sql` | ENROLLMENT, LESSON_PROGRESS, COURSE_REVIEW | Số ghi danh khóa 1 đến 5 là 6, 5, 3, 1, 2; chuỗi ngày của học viên 10 và 11; một lần ghi danh đủ điều kiện, một lần thiếu, một lần Withdrawn; bài của khóa 4 mà B08 ghi để demo xóa không có dòng LESSON_PROGRESS nào |
| B11 | E | `09-data-6-interaction.sql` | COURSE_QUESTION, QUESTION_REPLY | Hai top answer chèn sau `sp_set_session_context` với UserID giảng viên của khóa |

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết file theo luật 7.1, khóa theo 7.2. Khóa học đi đúng vòng đời ở 7.1 dù Sprint 1 chưa có trigger, để Sprint 2 không phải viết lại (D10) | File chạy sạch sau các file đứng trước |
| 2 | Đối chiếu từng dòng 7.3 của cụm với dữ liệu, ghi chú đầu file dòng nào phục vụ demo nào | Mỗi dòng 7.3 của cụm chỉ được tới dữ liệu |
| 3 | Chạy `python3 tools/chay_btl2.py dung` rồi `python3 tools/chay_btl2.py dem` | Thoát 0; các bảng của cụm đạt số dòng tối thiểu ở 7.2 |

### B12. Khung máy chủ Express

Vai A (chuyển từ E ngày 7/11/2026). Đầu vào là mục 9.1, 9.2, 9.6 của đặc tả. Đầu ra là `btl2/app/server/`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Khởi tạo dự án Node trong `btl2/app/server` với `express`, `mssql`, `dotenv`; lệnh `npm run dev` chạy máy chủ ở cổng 3001 | Máy chủ chạy |
| 2 | `src/db.js`: một pool kết nối đọc `btl2/.env`; `GET /api/health` chạy `SELECT 1` | `curl localhost:3001/api/health` trả 200 |
| 3 | `src/errors.js`: hàm `toHttpError(err)` đổi lỗi `mssql` thành `{ status, body: { code, message } }` theo bảng 9.6, có bảng tên ràng buộc sang câu dễ hiểu | Có hàm |
| 4 | Test bằng `node --test`: số 51002 ra 400 giữ nguyên thông báo; số 2627 với tên UQ_ENROLLMENT_R10_LearnerCourse ra 409 với câu trong bảng; lỗi kết nối ra 503; lỗi lạ ra 500 không lộ chi tiết | 4 test PASS |
| 5 | Viết bốn route tra cứu `/api/lookups/...` ở 9.2 | `curl localhost:3001/api/lookups/categories` trả 7 danh mục |

### B13. Khung giao diện React

Vai A (chuyển từ D ngày 7/11/2026). Đầu vào là mục 9 của đặc tả. Đầu ra là `btl2/app/web/`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Tạo dự án Vite mẫu React trong `btl2/app/web`, cài `antd` và `dayjs`; cấu hình proxy `/api` sang `http://localhost:3001` | `npm run dev` mở được trang |
| 2 | Khung trang có menu hai mục Courses và Statistics, mỗi mục một trang trống | Chuyển trang được |
| 3 | `src/api.js`: hàm gọi API, khi HTTP khác 2xx thì ném lỗi mang `code` và `message` từ máy chủ; component `ErrorAlert` hiện lỗi đó | Có |
| 4 | Trang Courses tạm hiện danh sách danh mục từ `/api/lookups/categories` để chứng minh nối được database | Trang hiện 7 danh mục |

## Sprint 2

### B14 đến B18. Trigger ràng buộc theo cụm

Năm task cùng một khuôn. Đầu vào là mục 5.5 và mục 6 của đặc tả: hàng của mỗi ràng buộc ghi tên trigger và thao tác phải kiểm. Thông báo theo dạng `Rnn: ` cộng câu nêu dòng vi phạm và con số cụ thể, như ví dụ ở 5.5.

| Task | Vai | File trigger | File test | Ràng buộc |
| --- | --- | --- | --- | --- |
| B14 | A | `03-triggers-accounts.sql` | `tests/test-03-accounts.sql` | R07, R16 |
| B15 | B | `03-triggers-courses.sql` | `tests/test-03-courses.sql` | R03, R04, R05, R20 |
| B16 | C | `03-triggers-quizzes.sql` | `tests/test-03-quizzes.sql` | R08, R09, R15, R24 |
| B17 | D | `03-triggers-learning.sql` | `tests/test-03-learning.sql` | R11, R21, R22, trg_LESSON_KeepCourse, trg_QUIZ_KeepCourse, trg_ENROLLMENT_KeepCourse |
| B18 | E | `03-triggers-interaction.sql` | `tests/test-03-interaction.sql` | R13, R14, R25 |

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết test trước: mỗi thao tác ở cột "Thao tác được kiểm" của mục 6 có một case ExpectError với số 50000 cộng nn (giữ khóa là 50099) và một case ExpectOk cho thao tác hợp lệ cùng loại | Chạy `test` thấy các case mới FAIL vì chưa có trigger |
| 2 | Thêm một case câu lệnh chạm nhiều dòng cho mỗi trigger, trong đó chỉ một dòng vi phạm | Có case |
| 3 | Viết trigger theo khung 5.5 | `test` 0 FAIL |
| 4 | Chạy `python3 tools/chay_btl2.py dung` | Dữ liệu mẫu vẫn chạy sạch; dòng nào bị chặn thì báo vai giữ file dữ liệu đó |
| 5 | Thêm vào `demo/demo-constraints.sql` một đoạn cho cụm: hai thao tác bị chặn và một thao tác được phép, có PRINT tiêu đề | Đoạn chạy được bằng `chay_btl2.py demo` |

### B19. Trigger ràng buộc 6 (mục 2.2.1)

Vai A. Đầu vào là mục 8.2 của đặc tả. Đầu ra là `vw_CoursePublicationCheck` trong `02-view-2-2-1.sql`, bốn trigger trong `04-trigger-2-2-1.sql`, `tests/test-04-r06.sql`, `demo/demo-2-2-1.sql`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết view; kiểm bằng SELECT trên dữ liệu mẫu | Khóa 8 có 3 bài và 2 outcome, MeetsRequirements 0; khóa 4 có 5 bài và 16 phút video, MeetsRequirements 1 |
| 2 | Viết test: mỗi dòng của bảng DML ở 8.2 có một case ExpectError 50006 và một case ExpectOk; thêm case INSERT LESSON vào khóa Live luôn qua | Các case mới FAIL |
| 3 | Viết bốn trigger dùng view | `test` 0 FAIL |
| 4 | Viết demo theo đoạn Demo của 8.2, kết thúc bằng ROLLBACK | `chay_btl2.py demo demo-2-2-1.sql` in đủ năm bước |
| 5 | Ghi bảng DML của 8.2 thành chú thích đầu file trigger để trả lời "thao tác nào gây vi phạm" khi demo | Có |

### B20. Tích hợp Sprint 2

Vai A. Đầu vào là file của B14 đến B19.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Chép mọi file vào repo, chạy `dung`, `dem`, `test` | Ba lệnh thoát 0 |
| 2 | Dòng dữ liệu nào bị trigger chặn thì trả về vai giữ file đó sửa trong một ngày | Không còn dòng bị chặn |
| 3 | Đếm case trong mọi file test: mỗi R01 đến R25 có ít nhất một case chặn và một case cho qua | Bảng đếm đủ 25 dòng |
| 4 | Ghi kết quả vào Nhật ký, đổi Trạng thái của B14 đến B19 | Cổng 2 qua |

## Sprint 3

### B21. Thủ tục thêm, sửa, xóa COURSE (mục 2.1)

Vai A làm, vai B soát (từ 30/11). Đầu vào là mục 8.1 của đặc tả. Đầu ra là `06-proc-2-1.sql`, `tests/test-06-proc-2-1.sql`, `demo/demo-2-1.sql`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết test trước: mỗi số lỗi ở 8.1.2 và 8.1.4 có một case ExpectError | Các case FAIL |
| 2 | Thêm case tiêu đề 121 ký tự phải ra 51002 với "(got 121)"; tiêu đề có dấu tiếng Việt lưu đúng chữ | Có case |
| 3 | Thêm case thành công: Insert trả NewCourseID và có đúng một dòng TEACHES chủ; mỗi chuyển trạng thái được phép ở 8.1.3 một case; Draft sang In Review tạo đúng một PUBLICATION_REVIEW chưa xử lý; khóa 8 sang In Review bị trigger chặn với số 50006 | Có case |
| 4 | Thêm case xóa khóa 8: thành công, sau đó không còn dòng nào của khóa 8 trong MODULE, LESSON, QUIZ, QUIZ_QUESTION, ANSWER_OPTION, TEACHES, TAGGED_WITH, COURSE_LEARNING_OUTCOME, COURSE_REQUIREMENT | Có case |
| 5 | Viết ba thủ tục theo khung 5.5 | `test` 0 FAIL |
| 6 | Viết demo theo dòng 2.1 của bảng 7.3: thêm một khóa, sửa nó, gửi duyệt bị chặn, xóa nó; giảng viên khác xóa khóa 8 bị chặn (51034); xóa khóa 1 bị chặn (51032); xóa khóa 7 bị chặn (51033); giảng viên không dạy khóa 1 sửa khóa 1 bị chặn (51012); sửa khóa 6 bị chặn (51021) | `chay_btl2.py demo demo-2-1.sql` chạy hết |
| 7 | Viết đoạn giải thích luật xóa (mục 8.1.4) thành chú thích trên usp_Course_Delete | Có |

### B22. Trigger tính Score và Passed (mục 2.2.2)

Vai A làm, vai C soát (từ 30/11). Đầu vào là mục 8.3 của đặc tả. Đầu ra là `vw_AttemptQuestionResult` trong `02-view-2-2-2.sql`, năm trigger trong `05-trigger-2-2-2.sql`, `tests/test-05-score.sql`, `demo/demo-2-2-2.sql`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết view; kiểm từng câu của ba lần làm ở 7.3 | Kết quả từng câu khớp đáp án đã chọn |
| 2 | Viết test: sau `dung`, ba lần làm của practice test khóa 1 có (Score, Passed) là (6, 1), (4, 0), (2, NULL); lần làm quiz thường có Passed NULL | Các case FAIL |
| 3 | Thêm một case cho mỗi dòng của bảng DML ở 8.3, so Score và Passed sau thao tác; thêm case UPDATE PassingScore từ 70 xuống 60 làm lần làm 4 điểm thành Passed 1; thêm case một câu DELETE xóa nhiều dòng SELECTS; thêm case `UPDATE QUIZ_ATTEMPT SET Score = 100` và case INSERT QUIZ_ATTEMPT kèm Score = 5, cả hai phải ra Score tính từ lựa chọn; thêm case `UPDATE QUIZ_ATTEMPT SET Passed = 1` ở lần làm 4 điểm (Passed phải về 0) và ở lần làm quiz thường (phải về NULL); thêm case chỉ đổi QuestionNo để chuyển một lựa chọn đúng chưa ai chọn sang câu hỏi khác (Score của lần làm ở cả hai câu đổi theo) và case chuyển một câu hỏi chưa có lựa chọn sang quiz khác (Passed của cả hai quiz tính theo tổng điểm mới), theo đoạn "Ba trigger" của 8.3 (thêm 30/11) | Có case |
| 4 | Viết năm trigger theo thứ tự tính ở 8.3 | `test` 0 FAIL |
| 5 | Viết demo theo đoạn Demo của 8.3, mỗi bước SELECT Score, Passed trước và sau | Chạy hết |
| 6 | Ghi bảng DML của 8.3 và câu giải thích thứ tự Score trước Passed thành chú thích đầu file | Có |

### B23. Hai thủ tục truy vấn (mục 2.3)

Vai A làm, vai D soát (từ 30/11). Đầu vào là mục 8.4 của đặc tả. Đầu ra là `07-proc-2-3.sql`, `tests/test-07-proc-2-3.sql`, `demo/demo-2-3.sql`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết test lỗi: mỗi số 52001 đến 52013 một case | Các case FAIL |
| 2 | Viết test kết quả cho usp_Course_Search: từ khóa `SQL` có khóa 1; CategoryID 1 (Development) trả các khóa thuộc danh mục con của nó; SortBy Title ASC đúng thứ tự; từ khóa `50%` và `O'Brien` không lỗi và không trả dòng sai | Có case |
| 3 | Viết test kết quả cho usp_Course_Statistics: MinEnrollments 3 trả đúng khóa 1, 2, 3; thêm MinAvgRating loại bớt đúng khóa; ToDate là ngày của một ghi danh thì ghi danh đó được đếm | Có case |
| 4 | Viết hai thủ tục | `test` 0 FAIL |
| 5 | Viết demo: ba lần gọi mỗi thủ tục với tham số khác nhau cho thấy WHERE, HAVING và ORDER BY tác động | Chạy hết |

### B24. Hai hàm (mục 2.4)

Vai A làm, vai E soát (từ 30/11). Đầu vào là mục 8.5 của đặc tả. Đầu ra là `08-func-2-4.sql`, `tests/test-08-func-2-4.sql`, `demo/demo-2-4.sql`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết test cho fn_LearningStreakDays: học viên 10 tính đến 30/10/2026 ra 4; học viên 11 tính đến 23/10/2026 ra 1 và tính đến 30/10/2026 ra 0; LearnerID không tồn tại ra -1; AsOfDate NULL ra -2 | Các case FAIL |
| 2 | Viết test cho fn_EnrollmentCompletionCheck: lần ghi danh đủ điều kiện bắt đầu bằng `Eligible: `; lần ghi danh thiếu bắt đầu bằng `Not eligible: ` và nêu đúng module thiếu; lần ghi danh Withdrawn bắt đầu bằng `Not eligible: `; số không tồn tại bắt đầu bằng `Invalid input: ` | Các case FAIL |
| 3 | Viết hai hàm, mỗi hàm một con trỏ theo thuật toán ở 8.5 | `test` 0 FAIL |
| 4 | Viết demo gọi mỗi hàm với các trường hợp ở bước 1 và 2 | Chạy hết |
| 5 | Ghi lý do dùng con trỏ (8.5) thành chú thích trên mỗi hàm | Có |

### B25. API khóa học

Vai A làm, vai C soát (từ 30/11). Đầu vào là mục 9.2, 9.6 của đặc tả và chữ ký ở mục 8.1, 8.4. Đầu ra là route `/api/courses` trong `btl2/app/server/src/`. Route nào xong thì B26 dùng được ngay, không chờ cả task.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết sáu route khóa học ở bảng 9.2, gồm `PATCH /api/courses/:id/status` đọc dòng hiện tại rồi gọi usp_Course_Update với đủ cột; mọi giá trị đi qua `request.input` với kiểu đúng | Có route |
| 2 | Từ khóa truyền `sql.NVarChar`; actorInstructorId và ownerInstructorId truyền `sql.Int` | Có |
| 3 | Thử bằng curl: `POST /api/courses` với Title `abc` trả 400 và code 51002; `DELETE /api/courses/1?actorId=` với chủ khóa 1 trả 400 và code 51032; `GET /api/courses?keyword=50%25` trả 200; `PATCH /api/courses/5/status` đổi khóa 5 sang Live với chủ khóa 5 trả 200 và Description của khóa 5 còn nguyên | Bốn lệnh cho kết quả đúng |
| 4 | Ghi bốn lệnh curl ở bước 3 vào `btl2/app/server/README.md` | Có |

### B32. API thống kê và hàm

Vai A làm, vai E soát (từ 30/11). Đầu vào là mục 9.2, 9.6 của đặc tả và chữ ký ở mục 8.4, 8.5. Đầu ra là route thống kê và hai hàm trong `btl2/app/server/src/`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết ba route `/api/statistics/courses`, `/api/learners/:id/streak`, `/api/enrollments/:id/completion-check` theo bảng 9.2; mọi giá trị đi qua `request.input` | Có route |
| 2 | Ngày nhận dạng chuỗi `YYYY-MM-DD` và truyền `sql.Date` nguyên chuỗi | Có |
| 3 | Thử bằng curl: `GET /api/statistics/courses?minEnrollments=3` trả ba khóa; `GET /api/statistics/courses?from=2026-10-20&to=2026-10-10` trả 400 và code 52011; `GET /api/learners/10/streak?asOf=2026-10-30` trả 4 | Ba lệnh cho kết quả đúng |
| 4 | Ghi ba lệnh curl ở bước 3 vào `btl2/app/server/README.md` | Có |

## Sprint 4

### B26. Màn hình 3.1: form khóa học

Vai A làm, vai B soát (từ 30/11). Đầu vào là mục 9.3 của đặc tả. Đầu ra là `btl2/app/web/src/pages/CourseFormModal.jsx` và ô "Acting as instructor" ở thanh trên cùng. Bước 1 đến 3 làm từ Sprint 3, chỉ cần B13 và route tra cứu của B12; bước 4, 5 cần B25.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Ô "Acting as instructor" ở thanh trên cùng, dùng chung cho 3.1 và 3.2; hộp thoại dùng chung cho thêm và sửa với các trường và điều khiển ở bảng 9.3 | Mở được từ trang Courses; chưa chọn Acting as thì nút ghi bị khóa |
| 2 | Ô Status chỉ liệt kê trạng thái được phép theo 8.1.3; Owner lấy từ Acting as, hiện chỉ đọc khi thêm | Đúng |
| 3 | Kiểm tra phía giao diện theo cột cuối bảng 9.3; cố ý tắt kiểm tra Title một lần để thấy thông báo 51002 của thủ tục hiện trong hộp thoại, rồi bật lại | Cả hai đường báo lỗi đều hiện đúng |
| 4 | Nút Delete hỏi xác nhận có ghi luật xóa; Acting as là chủ khóa 1, xóa khóa 1 hiện thông báo 51032; Acting as là giảng viên khác, xóa khóa 8 hiện 51034 | Đúng |
| 5 | Chụp ảnh ba trạng thái: thêm thành công, lỗi kiểm tra, lỗi thủ tục | Có ba ảnh |

### B27. Màn hình 3.2: danh sách khóa học

Vai A làm, vai D soát (từ 30/11). Đầu vào là mục 9.4 của đặc tả. Đầu ra là `btl2/app/web/src/pages/CourseListPage.jsx`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Thanh lọc và bảng theo 9.4; mỗi lần đổi lọc hoặc bấm tiêu đề cột thì gọi lại API với sortBy, sortDir | Đổi lọc, đổi sắp xếp thấy dữ liệu đổi theo |
| 2 | Nút New course và Edit mở hộp thoại của B26; ô Status đổi nhanh trên dòng gọi `PATCH /api/courses/:id/status` | Đúng; đổi Status của một khóa có Description xong, mở Edit thấy Description còn nguyên |
| 3 | Nút Delete hỏi xác nhận, hiện thông báo của thủ tục khi bị chặn | Acting as là chủ khóa tương ứng: xóa khóa 8 được, xóa khóa 1 hiện 51032 |
| 4 | Mở hai tab, xóa một khóa ở tab này rồi sửa nó ở tab kia | Tab kia hiện 51020 và tải lại danh sách |
| 5 | Có trạng thái đang tải và trạng thái không có kết quả | Thấy cả hai |

### B28. Màn hình 3.3: thống kê và tiến độ học viên

Vai A làm, vai E soát (từ 30/11). Đầu vào là mục 9.5 của đặc tả. Đầu ra là `btl2/app/web/src/pages/StatisticsPage.jsx`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Phần thống kê theo 9.5, gọi `/api/statistics/courses` | Min enrollments 3 hiện ba khóa |
| 2 | Phần tiến độ học viên gọi hai hàm, tô màu kết quả theo tiền tố | Học viên 10 tính đến 30/10/2026 hiện 4 ngày |
| 3 | Chọn khoảng ngày có ngày kết thúc là ngày của một ghi danh; chặn chọn ngày bắt đầu sau ngày kết thúc | Ghi danh ngày đó được đếm; giao diện chặn khoảng ngày ngược |
| 4 | Giá trị -1, -2 của hàm hiện thành câu dễ hiểu | Đúng |

### B29. Soát theo phiếu chấm

Vai A và C. Đầu vào là bảng ở mục 1 của đặc tả, phiếu chấm cuối đề, bảng Điểm dễ hỏng cần chặn ở trên.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Dựng lại từ đầu trên máy demo: `dung`, `dem`, `test` | Ba lệnh thoát 0 |
| 2 | Đi từng dòng phiếu chấm (1.1 đến 3.3), ghi bằng chứng cho mỗi ý: tên file, tên case test, bước demo hoặc ảnh màn hình | Mỗi ý có một bằng chứng |
| 3 | Thử lại mười tình huống của bảng Điểm dễ hỏng cần chặn trên ứng dụng chạy thật | Mười tình huống ra kết quả đúng |
| 4 | Lỗi tìm thấy giao lại cho vai giữ file, hạn một ngày | Không còn lỗi mở |

### B30. Giải thích chéo

Cả nhóm, bắt đầu từ Sprint 2 chứ không dồn vào tuần cuối. Đầu ra là `btl2/docs/giai-thich/` với mười một file (năm cụm ràng buộc, năm mục phần 2, một trang câu hỏi chung) và hai buổi trình bày.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Sau Cổng 1, mỗi vai soát rồi viết một trang cho cụm ràng buộc của mình (`cum-tai-khoan.md`, `cum-khoa-hoc.md`, `cum-quiz.md`, `cum-hoc-tap.md`, `cum-tuong-tac.md`): vế nào khai báo, vế nào trigger và vì sao (mục 6 của đặc tả), thao tác DML được kiểm, và kết quả soát. Cách soát và file được sửa ở mục Soát phần viết trước của `AGENTS.md` (thêm 29/11); vai B soát cụm Tài khoản của vai A. Vai A viết thêm trang câu hỏi chung `cau-hoi-chung.md`: vì sao SQL Server (D1), vì sao Score lưu thành cột (D3), vì sao không cài bằng trigger những vế khai báo được, cách đổi chủ khóa | Đủ sáu file; năm pull request soát đã ghép |
| 2 | Khi mục phần 2 của vai mình đã lên `main`, người soát mục đó (vai A với 2.2.1) soát theo mục Soát của `AGENTS.md` rồi viết một trang kèm kết quả soát (`muc-2-1.md`, `muc-2-2-1.md`, `muc-2-2-2.md`, `muc-2-3.md`, `muc-2-4.md`; tên đặt 30/11): mục đích nghiệp vụ, đối tượng SQL và bảng liên quan, thao tác DML ảnh hưởng (với trigger), cách chạy demo, ba câu giảng viên có thể hỏi kèm câu trả lời | Đủ năm file |
| 3 | Hai buổi trình bày (sau Cổng 2 cho ràng buộc, trong Sprint 4 cho phần 2): mỗi người trình bày cụm và mục của vai mình dự phòng, vai chính sửa chỗ sai | Năm người đều đã trình bày cả hai buổi |
| 4 | Mỗi người tự chạy được mọi file demo trên máy mình | Năm người xác nhận |

### B31. Diễn tập demo

Cả nhóm. Đầu ra là `btl2/docs/kich-ban-demo.md`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết kịch bản theo thứ tự phiếu chấm: dựng database, đếm dòng, demo ràng buộc, 2.1, 2.2.1, 2.2.2, 2.3, 2.4, ba màn hình; mỗi phần ghi người trình bày và số phút | Có kịch bản |
| 2 | Diễn tập trọn kịch bản trên máy demo, bấm giờ | Xong trong thời lượng cho phép |
| 3 | Chuẩn bị máy demo và máy dự phòng đã chốt ở H3, cả hai dựng từ cùng một bản `ban-ghep/` | Cả hai máy chạy được ba màn hình |
| 4 | Diễn tập lần hai sau khi sửa | Không vấp |

### B33. Đóng gói và báo cáo BTL2

Vai A, cả nhóm gửi ảnh. Đầu vào là ảnh trong `btl2/docs/hinh/`, bằng chứng của B29 bước 2, câu trả lời H1, phần BTL2 (mục 5, 6) của `materials/SAMPLE.pdf`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Đối chiếu ảnh trong `btl2/docs/hinh/` với từng dòng phiếu chấm; dòng nào thiếu ảnh thì giao vai giữ dòng đó chụp bổ sung | Mỗi dòng phiếu chấm có ít nhất một ảnh |
| 2 | Gói bài: `btl2/sql/`, `btl2/app/` (bỏ `node_modules` và `.env`), `tools/chay_btl2.py`, một README tiếng Anh ghi cách dựng và chạy | Có gói, giải nén ra chạy được `dung` trên một máy sạch |
| 3 | Nếu H1 xác nhận phải nộp báo cáo: viết tiếng Anh theo dàn mục 5, 6 của bài mẫu (tạo bảng và ảnh kết quả, dữ liệu mẫu, từng đối tượng phần 2 kèm lệnh gọi và ảnh kết quả, ảnh ba giao diện), theo luật văn phong của báo cáo BTL1. Không phải nộp thì bỏ bước này | Có bản báo cáo, hoặc ghi rõ "không phải nộp" vào Nhật ký |

## Quyết định cần chốt

| Mã | Câu hỏi | Hạn | Đề xuất | Trạng thái |
| --- | --- | --- | --- | --- |
| D1 đến D11 | Mười một quyết định ở mục 2 của đặc tả | Thứ Hai 2/11 (B01) | Như đặc tả | Chốt 1/11, như đề xuất |
| H1 | Hạn nộp, ngày demo, có phải nộp file hay báo cáo không, demo bao lâu và trên máy nào | Thứ Sáu 6/11 (gia hạn từ 2/11) | Hỏi giảng viên | Chưa có |
| H2 | Ai giữ vai nào, ai dự phòng cho ai | Thứ Sáu 6/11 (gia hạn từ 2/11) | Vai A là anh; dự phòng theo cột Dự phòng | Chốt 30/11: anh giao Claude chia, bảng ở mục Vai và phân công gợi ý. Cùng ngày anh đổi cách chia việc: vai A làm mọi task, vai B đến E soát |
| H3 | Máy demo và máy dự phòng | Thứ Sáu 6/11 | Máy anh làm máy demo vì bản ghép nằm sẵn ở đó và SQL Server đã chạy thật; một máy Windows dựng từ `ban-ghep/` làm dự phòng. Đổi nếu H1 cho biết phải demo trên máy phòng lab | Chưa chốt |

## Nhật ký thực hiện

| Ngày | Task | Ghi chép |
| --- | --- | --- |
| 30/10 | Lập kế hoạch | Theo yêu cầu của anh, đọc đề BTL2 (chép vào `materials/Assignment 2.docx`), lập đặc tả `docs/btl2/dac-ta-btl2.md` và kế hoạch này: 5 sprint, 31 task, 5 vai theo năm cụm của EERD. Chưa task nào bắt đầu; mười một quyết định chờ anh chốt ở B01 |
| 1/11 | B01, B02 | Anh chốt cả mười một quyết định D1 đến D11 đúng như đề xuất; cột Trạng thái mục 2 của đặc tả đổi thành "Chốt". B01 còn bước 1, 3, 4, 5 (hỏi giảng viên, gán vai, gửi nhóm, chỉnh lịch). Soát trước cho B02: image SQL Server của Microsoft chỉ có bản linux/amd64 (2022-latest là 16.0.4305.5), nên Mac chip Apple chạy qua Rosetta; ghi thêm vào mục 3 của đặc tả cùng phương án OrbStack. Chưa chạy thử container |
| 1/11 | B01 | Anh xem lại D1 so với MySQL (MySQL chạy gốc trên Mac, hàm được báo lỗi, trigger BEFORE gán thẳng giá trị) và giữ SQL Server, vì chỉ mục duy nhất có điều kiện cài khai báo được ràng buộc 2, 3, 4, 14 và trigger theo câu lệnh kiểm được ràng buộc 8 khi chèn cả nhóm dòng |
| 4/11 | B01 | Anh hỏi lại SQL Server hay MySQL theo năm tiêu chí: dễ cài, dễ làm quen, dễ hiện thực, dễ trình bày và phản biện, dễ kiểm thử và đối chiếu. MySQL hơn ở hai tiêu chí đầu nhưng chỉ vướng máy Mac của anh; SQL Server hơn ở ba tiêu chí sau. Giữ D1 với điều kiện SQL Server chạy được trên M4. Hai dữ kiện mới: đề cho chọn một trong hai hệ, và phần BTL2 của bài mẫu 9 điểm dùng MySQL 8.0 |
| 4/11 | B02 | Máy anh: cài OrbStack 2.2.5 (Docker 29.8.2), chạy container `btl2-sql` bằng lệnh ở mục 3 của đặc tả, cài go-sqlcmd 1.10.0. `SELECT @@VERSION` trả về SQL Server 2022 16.0.4305.5 Developer Edition, collation SQL_Latin1_General_CP1_CI_AS. Thử trong database tạm (đã xóa): mục lọc duy nhất, trigger theo câu lệnh và THROW đều đúng dưới Rosetta. Mật khẩu SA do Claude sinh ngẫu nhiên, nằm trong `btl2/.env` (quyền 600), không ghi ra chỗ khác. Mục 3 và mục 12 của đặc tả cập nhật theo. Còn bước 3, 4, 6 trên máy anh và cả B02 trên bốn máy Windows |
| 4/11 | Review kế hoạch | Theo yêu cầu của anh, chạy luồng review tám agent: Opus 5.5 và Fable 5.1 mỗi bên ba reviewer độc lập (đúng đề, kỹ thuật SQL Server, tiến độ), rồi kiểm chéo phát hiện của nhau. 60 phát hiện, 41 xác nhận trọn, 19 đúng một phần, không bác bỏ. Gộp thành 15 việc nên sửa, nặng nhất: Sprint 0 quá hạn và chưa phân vai, thiếu task báo cáo và đóng gói, đường găng dồn vào vai A, chưa có phương án hạn sớm, đường cài Windows chưa thử (sa, TCP, QUOTED_IDENTIFIER), thứ tự kiểm khi xóa khóa của 2.1 mâu thuẫn với demo, R08 cài bằng trigger cả vế đã khai báo được. Kết quả ở `docs/btl2/review-ke-hoach-2026-11-04.md`. Chưa sửa kế hoạch hay đặc tả, chờ anh duyệt |
| 4/11 | Sửa theo review | Anh duyệt sửa cả 15 việc. Bản cũ của kế hoạch và đặc tả chép vào `docs/archive/` hậu tố `2026-11-04-truoc-sua-theo-review`. Đặc tả: dòng Sản phẩm không còn khẳng định đề không đòi báo cáo; mục 3 thêm cách cài Windows (Custom, Mixed Mode, TCP/IP, go-sqlcmd) và QUOTED_IDENTIFIER; collation ghi thẳng ở database; hai view tách hai file; R08 sang nhóm một phần khai báo (8, 5, 12); cách đổi chủ khóa trong một câu UPDATE; ngày dữ liệu mẫu lùi về 1/9 đến 31/10; 2.1 thêm @ActorInstructorID và lỗi 51012, 51013, 51034, thứ tự kiểm khi xóa thành 51030, 51034, 51032, 51033, 51031; trigger trg_QUIZ_ATTEMPT_ScorePassed tính lại Score rồi Passed; mẫu ORDER BY; route PATCH đổi Status nhanh; ô Acting as. Kèm ba việc thấp: DurationMinutes >= 0, thứ tự chèn theo trigger, bài khóa 4 để demo xóa không có tiến độ. Kế hoạch: thêm đường về `ban-ghep/` và hạn gửi Thứ Sáu; B07 và B12 chuyển sang E; thêm cột Dự phòng, B32 (API thống kê và hàm, E), B33 (đóng gói và báo cáo, A), H3 (máy demo), mục Phạm vi khi hạn sớm, luật dời lịch, ba điểm dễ hỏng mới; B05 bỏ phụ thuộc B04; B08 đến B11 chỉ cần B05; B30 bắt đầu từ Sprint 2. Lệch kế hoạch: Cổng 0 gia hạn tới Thứ Sáu 6/11 và tách phần chặn; H1, H2 gia hạn tới 6/11; lịch Sprint 1 đến 4 giữ nguyên |
| 4/11 | B03 | Theo yêu cầu của anh, dựng cây `btl2/` đúng mục 4 của đặc tả: 20 file SQL (`00-database.sql` xóa rồi tạo `U0Learning` với collation SQL_Latin1_General_CP1_CI_AS và RECURSIVE_TRIGGERS OFF; 19 file còn lại chỉ có ba dòng chú thích ghi mục đề, vai và task, rồi dòng SET), `tests/`, `demo/`, `app/server/`, `app/web/`, `.env.example`, `docs/btl2/hinh/`. Viết `tools/chay_btl2.py` (bốn chế độ, sqlcmd với `-b -I -C`, mật khẩu qua `SQLCMDPASSWORD`, pathlib), `tests/test-00-harness.sql` (test.ExpectError, test.ExpectOk) và `tests/test-00-selftest.sql`. Chạy thật trên container `btl2-sql`: `dung` thoát 0 với 20 file; database có đúng collation, QUOTED_IDENTIFIER bật, RECURSIVE_TRIGGERS tắt; `test` với bốn case cho 3 PASS, 1 FAIL và thoát 1, bỏ case 4 thì 3 PASS, 0 FAIL, thoát 0; case 3 xác nhận thủ tục tự mở giao dịch rồi ROLLBACK và THROW vẫn trả đúng 51001 qua harness; `dem` trên database rỗng báo 0 trên 25 bảng và thoát 1; một file có THROW dừng ngay ở lỗi và thoát 1. README thêm bốn dòng lệnh. Lệch kế hoạch nhỏ: thêm cờ `-C` và tham số tên file cho chế độ `test`, đã ghi vào mục 4 của đặc tả. go-sqlcmd đọc file SQL dạng UTF-8 đúng trên Mac (chuỗi N'Nguyễn Văn Ánh' giữ nguyên, UNICODE của ễ là 7877); trên Windows chưa thử, soát ở bước 7. Còn bước 7: anh đưa bản đầu lên `ban-ghep/` trên Drive và nhờ một bạn Windows chạy `dung` |
| 4/11 | B02 | Máy anh: Node v24.22.0 có sẵn (bước 4); `chay_btl2.py dung` thoát 0 sau B03 (bước 7). Còn bước 3 (VS Code với extension SQL Server) và bước 6 (ảnh kết quả bước 2) trên máy anh |
| 7/11 | Giao việc làm trước | Anh báo bốn bạn còn lại đang bận bài môn khác, chưa bắt tay vào BTL2 được. Lệch kế hoạch: anh cùng Claude làm trước mọi việc không cần họ. Việc vai A giữ nguyên (B03 bước 7, B04, B05, B14, B19, B20, B33) và điền Người làm. Bốn việc dựng sẵn chuyển về A: B06 và B07 từ E (B07 cùng cụm Tài khoản với trigger R07, R16 của A, và là gốc khóa của mọi file dữ liệu khác), B12 từ E, B13 từ D. Không vai nào mất mục phần 2 đứng tên. B14 và B19 viết trước Cổng 1; bước 1 của B19 vẫn chờ dữ liệu khóa học của B08. Thứ tự làm: B05, B04, B07, B06, B12, B13, B14, B19. Phần anh tự làm: hỏi giảng viên (H1), chốt máy demo (H3), đưa `ban-ghep/` lên Drive (B03 bước 7), bước 3 và 6 của B02 trên máy anh. Chưa dời lịch vì chưa biết khi nào các bạn rảnh; Cổng 0 (H2, một máy Windows) và Cổng 1 ngày 9/11 sẽ không qua đúng hạn, biết ngày thì áp luật dời lịch hoặc mục Phạm vi khi hạn sớm. Bản trước ở `docs/archive/ke-hoach-btl2-2026-11-07-truoc-giao-viec-lam-truoc.md` |
| 7/11 | B05 | Viết `btl2/sql/01-tables.sql`: 25 bảng theo thứ tự của `schema-check.sql`, kiểu theo 5.1, tên ràng buộc theo 5.4, thay đổi của 5.2 (Score mặc định 0, Passed, UQ_QUIZ_ATTEMPT_R23_AttemptQuiz, FK_SELECTS_QUIZ_ATTEMPT_R23 thay khóa ngoại cũ chỉ trên AttemptID), mọi CHECK và UNIQUE của 5.3, phần khai báo của R01, R02, R03, R04, R08, R10, R12, R14, R15, R17, R18, R19, R23, và ON DELETE CASCADE cho bốn bảng của D9. Bốn mục lọc duy nhất viết thẳng trong CREATE TABLE, SQL Server nhận không lỗi. Chạy thật trên `btl2-sql` (phải `orb start` trước vì OrbStack đang tắt): `dung` thoát 0; catalog có 25 bảng, 137 cột, 12 cột IDENTITY, 25 khóa chính, 34 khóa ngoại, 36 CHECK, 8 UNIQUE, 1 DEFAULT, 4 mục lọc, đúng 4 khóa ngoại cascade; `test` 3 PASS, 0 FAIL. Ảnh `docs/btl2/hinh/B05-1-dung-dem-bang.png`. Tên tự đặt ngoài 5.4 (CK tập giá trị như CK_COURSE_Status, UQ_USER_ACCOUNT_Email, UQ_COURSE_REVIEW_Enrollment, CK_QUIZ_ATTEMPT_Score, tên khóa ngoại kèm vai trò Applicant, Reviewer, Parent, Related, Author) theo đúng mẫu của 5.4; B12 bước 3 lấy tên từ file này |
| 7/11 | B04 | Theo yêu cầu của anh. Bản v1.3 chép vào `docs/archive/data-dictionary-2026-11-07-truoc-btl2.md` (lệch kế hoạch nhỏ: kế hoạch ghi hậu tố 11-03, lấy ngày làm thật). Từ điển v1.4: điểm 1 của bảng G0, câu đầu mục 6 và cột Mapping của QUIZ_ATTEMPT.Score, Passed ghi "Stored column, computed by triggers (BTL2, 2.2.2)"; hai dòng thuộc tính của QUIZ_ATTEMPT giữ Kind derived để EERD và `schema-check.sql` không đổi. Mục 9 thay bằng bảng R01 đến R25, giữ tên cột: Candidate trỏ ứng viên của `thiet-ke-U0.md` (R18 ghi Nhóm), Elements lấy từ đúng các tên mà đoạn văn của bản đã nộp gọi, Enforcement theo mục 6 của đặc tả và tên trong `01-tables.sql`. Bước 5: `rang-buoc` hỏng như dự đoán nên sửa chế độ này (bản cũ của script ở `docs/archive/kiem_tra_nhat_quan-2026-11-07-truoc-soat-ban-25-rang-buoc.py`): mặc định soát `1-3-semantic-constraints-group.md`, nhận dạng `**1. Tiêu đề:**` thành R01, bỏ phần in đậm khi so tên, nhận must hoặc may (năm đoạn 9, 11, 13, 14, 20 chỉ có may), và hạ lỗi thuộc tính không đúng chủ thành cảnh báo cho bản đã nộp (R04 nhắc IsPrimary mà không gọi tên TAGGED_WITH). Sửa đoạn Bẫy đã gặp trong `CLAUDE.md` và dòng rang-buoc trong README. Năm chế độ thoát 0; thử hỏng một tên trong đoạn R10 thì `rang-buoc` báo lỗi và thoát 1. Bước 6: dựng lại `data-dictionary.html` |
| 27/11 | B07 | Theo yêu cầu của anh, viết `btl2/sql/09-data-1-accounts.sql`. USER_ACCOUNT có 18 dòng (UserID 1 đến 18, tên có dấu dạng `N'...'` với FirstName là tên gọi, email `example.com`, PasswordHash giả dạng bcrypt dài 60 ký tự). ADMINISTRATOR có 5 dòng (1 đến 5), LEARNER có 10 (9 đến 18). INSTRUCTOR_APPLICATION có 9 dòng, ApplicationID theo thứ tự SubmittedAt: đơn 1 của user 5 do admin 1 quyết định; user 6 bị Rejected ở đơn 2 rồi Approved ở đơn 6; user 10, 11 bị Rejected (đơn 7, 8); user 12 đang Pending (đơn 9). INSTRUCTOR có 5 dòng (5 đến 9), chèn sau đơn Approved vì R16. Tài khoản tạo từ 1/9 đến 8/9, đơn từ 1/9 đến 28/10. Đầu file ghi dòng nào phục vụ demo hay test nào (R01, R02, R07, R16, mục 2.4). Chạy thật trên `btl2-sql`: `dung` thoát 0; `dem` báo đủ 18, 5, 5, 10, 9 dòng ở năm bảng của cụm (thoát 1 vì 20 bảng cụm khác còn rỗng, đúng dự kiến); `test` 3 PASS, 0 FAIL. Soát thêm bằng truy vấn: tên tiếng Việt giữ đúng dấu (UNICODE của Á là 193); IDENT_CURRENT là 18 và 9; giảng viên nào cũng có đơn Approved; tài khoản nào cũng thuộc ít nhất một lớp con; chồng lấn đúng hai chỗ là user 5 và user 9; chèn đơn Pending thứ hai cho user 12 bị chặn với lỗi 2601. Headline của giảng viên gợi ý cách chia khóa cho B08 (6 cơ sở dữ liệu, 7 web, 8 dữ liệu và mobile, 9 Agile) nhưng B08 không bị buộc theo. Chưa kiểm: D10 (dữ liệu chạy sạch khi trigger R07, R16 đã bật) chờ B14; file này là file đầu tiên có chữ có dấu thật nên cần thử trên Windows ở B03 bước 7; `ban-ghep/` trên Drive chưa thay. Lệch kế hoạch: B07 thuộc Sprint 1 hạn 9/11, xong 27/11, vì từ 7/11 đến 26/11 không có việc BTL2 nào được làm; lịch chưa dời vì vẫn chưa có H1 |
| 27/11 | B06 | Theo yêu cầu của anh, viết `btl2/sql/tests/test-01-tables.sql`. Lệch kế hoạch: case cần dữ liệu cụm khác không chờ B08 đến B11 mà dùng dữ liệu dựng sẵn ở đầu file với khóa từ 9001 (tài khoản vẫn lấy của B07); dữ liệu này đã tuân theo các trigger dự kiến của Sprint 2 (khóa 9001 ở Draft, có chủ, một topic chính, 5 bài, 24 phút video, 4 outcome; thứ tự bài và quiz không trùng; mọi quan hệ cùng khóa; top answer có session context). Phủ phần khai báo của R01, R02, R03, R04, R08, R10, R12, R14, R15, R17, R18, R19, R23 (mỗi cái có case chặn và case cho qua, R17 có năm case chặn, R18 có bốn), mọi dòng của bảng 5.3, các tập giá trị, hai UNIQUE còn lại, bốn khóa ngoại tới lớp con và luật xóa D9. Hai tập giá trị bỏ ngoài vì vi phạm luôn kéo theo R17 hay R19. Harness (B03): `test.ExpectError` thêm tham số tùy chọn `@MessageContains` để đòi tên ràng buộc trong thông báo lỗi, vì mọi CHECK và FK cùng báo 547; mọi case chặn của file đều dùng nó; selftest thêm case 4; thử một lần với tên sai thì in FAIL. Lần chạy đầu ra 95 PASS, 2 FAIL và bắt được hai lỗi thật của B05: CHECK của R18 cho qua lần duyệt có quyết định mà ReviewedAt NULL, CHECK của R19 cho qua practice test thiếu TimeLimitMinutes (cột NULL làm biểu thức thành UNKNOWN, CHECK coi UNKNOWN là đạt). Sửa cả hai bằng `IS NOT NULL` trong `01-tables.sql`, mục 6 của đặc tả và mục 9 của từ điển (lên v1.5, thêm dòng Changelog); mục 5.3 của đặc tả thêm luật viết CHECK với cột được NULL; thêm case practice test thiếu PassingScore. Chạy lại: `test` 2 file, 98 PASS, 0 FAIL, thoát 0; năm chế độ của `kiem_tra_nhat_quan.py` sạch; dựng lại `data-dictionary.html`; CLAUDE.md ghi từ điển v1.5. Chưa kiểm: dữ liệu dựng sẵn chạy sạch dưới trigger thật (chờ Sprint 2); `ban-ghep/` trên Drive chưa thay |
| 27/11 | B12 | Theo yêu cầu của anh, dựng `btl2/app/server` (ESM, Node 24): `npm install` lấy express 5.3.0, mssql 12.8.1, dotenv 18.0.10; `npm run dev` chạy `node --watch` ở cổng 3001. `src/db.js` đọc `btl2/.env` (tách `localhost,1433` thành host và cổng, encrypt tắt cho server cục bộ), giữ một pool, kết nối hỏng thì quên pool để lần gọi sau thử lại. `src/errors.js` có `toHttpError` theo bảng 9.6: THROW 50001 đến 52099 ra 400 giữ nguyên thông báo; 547, 2601, 2627 ra 409, đọc tên ràng buộc trong thông báo rồi tra bảng 22 câu dễ hiểu, tên chưa có thì ra câu "This change violates rule {tên}."; lỗi kết nối ra 503; lỗi khác ra 500 và chỉ ghi chi tiết vào log. Trường `code` là số lỗi SQL Server khi lỗi đến từ SQL Server, ngược lại là một từ ngắn (BAD_REQUEST, NOT_FOUND, DB_UNAVAILABLE, INTERNAL). `src/app.js` tách khỏi `src/index.js` để test dựng được app; có route `GET /api/health`, bốn route `/api/lookups/...` của 9.2 (tên hiển thị theo thứ tự họ trước tên, mọi giá trị người dùng nhập đi qua tham số), 404 dạng JSON cho đường dẫn `/api` lạ. `npm test`: 6 test PASS (bốn case của bước 4, thêm tên ràng buộc chưa có trong bảng và ba dạng thông báo). Chạy thật qua `.claude/launch.json` (cấu hình mới `btl2-api`) trên database vừa `dung`: health trả 200; instructors trả 5 giảng viên, learners trả 10 học viên, tên có dấu đúng; categories và enrollments của học viên 10 trả mảng rỗng vì chưa có B08, B10; id không phải số trả 400; đường dẫn lạ trả 404. Thử thêm qua pool thật: đơn Pending thứ hai ra 409 với câu của R02, Status sai ra 409 với tên CK_USER_ACCOUNT_Status, email trùng ra 409, THROW 51002 ra 400 nguyên văn, bảng không tồn tại ra 500 không lộ tên bảng, cổng 1499 không có server ra 503. Theo soát lại: dựng lại database bằng `test test-01-tables.sql` trong lúc API đang giữ kết nối vẫn qua (94 PASS), sau đó health vẫn 200 mà không phải khởi động lại; trên dữ liệu dựng sẵn của test, categories trả danh mục cha trước con và enrollments nối đúng tên khóa. Ngày giờ ban đầu trả dạng `2026-10-05T10:00:00.000Z`, trình duyệt ở Việt Nam sẽ hiện lệch thành 17:00, nên thêm `src/json.js` cho JSON trả `2026-10-05T10:00:00` (giờ đã lưu, không múi giờ) cùng 2 test; `npm test` còn 8 PASS. Mục 9.2 của đặc tả ghi luật tên khóa JSON và dạng ngày giờ, mục 9.6 ghi luật trường `code`. README thêm ba dòng lệnh npm. Còn bước 5: `curl localhost:3001/api/lookups/categories` trả 7 danh mục khi có B08. Chưa thử trên Windows |
| 27/11 | B13 | Theo yêu cầu của anh, dựng `btl2/app/web`. Lệch kế hoạch nhỏ: không chạy `npm create vite` mà viết tay các file tối thiểu của mẫu React (`package.json`, `vite.config.js`, `index.html`, `src/main.jsx`) để khỏi kéo theo eslint và file mẫu; `npm install` lấy react 19.3.1, antd 6.7.2, dayjs 1.11.23, vite 8.4.0, @vitejs/plugin-react 6.3.0. Vite chạy cổng 5173, chuyển `/api` sang 3001. Bước 2: thanh trên có tên ứng dụng và menu Courses, Statistics; trang lưu ở hash của URL (`#/courses`, `#/statistics`) nên tải lại vẫn giữ trang mà không cần thêm gói router. Bước 3: `src/api.js` có hàm `api(path, { method, query, body })`, phản hồi khác 2xx ném `ApiError` mang `code` và `message` của máy chủ; proxy trả thân rỗng khi API tắt thì ra câu "The API server did not answer (HTTP 502). Check that it is running on port 3001."; `src/components/ErrorAlert.jsx` hiện câu đó kèm dòng Code. Bước 4: trang Courses tạm hiện bảng danh mục lấy từ `/api/lookups/categories`, có tên danh mục cha. Theo đề xuất của anh giữa chừng ("HCMUT Learning hay gì đó"), tên hiển thị tạm đổi thành HCMUT Learning ở `src/App.jsx` và `index.html`; database vẫn tên `U0Learning`; mục 9.1 của đặc tả ghi tên tạm này. Chạy thật qua `.claude/launch.json` (cấu hình mới `btl2-web`): database sạch thì bảng hiện "No categories in the database yet."; trên dữ liệu dựng sẵn của test, bảng hiện 2 danh mục, cha trước con; bấm Statistics thì hash đổi và trang đổi; tắt API thì hiện hộp lỗi đỏ với Code NO_API; bật lại thì tải được; gọi `api()` trong trang với id sai và đường dẫn lạ thì nhận `ApiError` 400 BAD_REQUEST và 404 NOT_FOUND kèm đúng câu của máy chủ; mở thẳng `#/statistics` thì vào trang Statistics và menu chọn đúng mục. Ở khung hẹp của pane (khoảng 350 px), menu ban đầu bị gập thành dấu ba chấm, rồi khi tên dài hơn thì rơi ra ngoài thanh trên; sửa bằng `disabledOverflow` và cho menu xuống dòng dưới tên khi thiếu chỗ; ở 1280 px menu nằm cùng dòng. `vite build` qua (gói 925 kB, Vite cảnh báo gói lớn, chưa cần tách). README thêm hai dòng lệnh npm. Database dựng lại sạch sau khi thử. Còn bước 4: trang hiện đủ 7 danh mục khi có B08. Chưa thử trên Windows |
| 27/11 | B14 | Theo yêu cầu của anh. Bước 1: viết `btl2/sql/tests/test-03-accounts.sql` trước, dữ liệu dựng sẵn khóa từ 9001 như B06 (khóa 9001 do 6 làm chủ, admin 5 đồng giảng dạy; khóa 9002 do 7 làm chủ, admin 5 đã duyệt lần gửi 9002; hai khóa đều đủ điều kiện R06 để còn đúng khi có trigger 2.2.1); chạy khi chưa có trigger thì 15 case chặn FAIL, 7 case cho qua PASS. Bước 2: mỗi trigger có một case câu lệnh chạm hai dòng mà chỉ một dòng vi phạm, thông báo phải nêu đúng dòng đó. Bước 3: `03-triggers-accounts.sql` có bốn trigger theo khung 5.5 (AFTER, theo tập, THROW không ROLLBACK, nêu dòng vi phạm đầu tiên): trg_PUBLICATION_REVIEW_R07_ReviewerNotTeaching và trg_TEACHES_R07_NotReviewer báo 50007, trg_INSTRUCTOR_R16_Approved và trg_INSTRUCTOR_APPLICATION_R16_KeepApproved báo 50016; đầu file có bảng câu lệnh nào gây vi phạm và câu lệnh nào không cần kiểm. Lệch kế hoạch: R07 kiểm thêm UPDATE CourseID của PUBLICATION_REVIEW, R16 kiểm thêm UPDATE UserID của INSTRUCTOR, vì hai câu đó cũng làm vi phạm; đã sửa mục 6 của đặc tả và mục 9 của từ điển (gộp vào v1.5 cùng ngày, năm chế độ soát vẫn sạch). Theo soát lại, thêm 6 case cho các câu lệnh chưa có case: UPDATE InstructorID của TEACHES, UPDATE UserID của INSTRUCTOR (chặn và cho qua), INSERT PUBLICATION_REVIEW cho qua, từ chối đơn Approved của người chưa là giảng viên, chuyển đơn Rejected sang người khác. `test` cả ba file: 126 PASS, 0 FAIL, nên dữ liệu B07 và dữ liệu dựng sẵn của B06 chạy sạch dưới trigger mới. Bước 4: `dung` thoát 0; dòng TEACHES và PUBLICATION_REVIEW của B08 chưa có nên phần R07 của D10 kiểm lại khi có B08. Bước 5: tạo `btl2/sql/demo/demo-constraints.sql` với đoạn cụm Tài khoản cho R16: in đơn của giảng viên 7 và user 12, chặn user 12 làm giảng viên (50016), chặn từ chối đơn Approved duy nhất của giảng viên 7 (50016), cho admin 1 duyệt đơn 9 rồi user 12 làm giảng viên; mỗi bước tự ROLLBACK, chạy hai lần liền cho cùng kết quả. Lệch kế hoạch: đoạn R07 (admin 5 đồng giảng dạy khóa 3 nên không duyệt được khóa 3, bảng 7.3) thêm khi có khóa 3 của B08. File demo là file mới; các cụm khác nối thêm đoạn của mình vào cuối |
| 27/11 | B19 | Theo yêu cầu của anh. Bước 1: `02-view-2-2-1.sql` có `vw_CoursePublicationCheck(CourseID, LessonCount, VideoMinutes, OutcomeCount, MeetsRequirements)`, LEFT JOIN và COALESCE nên khóa chưa có bài hay outcome ra 0 chứ không NULL. Lệch kế hoạch: chưa có khóa 4 và 8 của B08 nên kiểm view trên dữ liệu dựng sẵn khóa từ 9001 thay vì dữ liệu mẫu: khóa 9001 ra 5, 17, 4, đạt; khóa 9002 ra 3, 10, 2, không đạt; khóa 9003 (Live, đi đúng vòng đời Draft, gửi duyệt, In Review, Approved, Live) ra 5, 16, 4, đạt; case ExpectOk soát đủ ba dòng. Bước 2: `tests/test-04-r06.sql` có case chặn và case cho qua cho cả năm dòng của bảng DML ở 8.2, mỗi trigger có một câu lệnh chạm hai dòng mà chỉ một dòng sai, thêm case INSERT LESSON vào khóa Live luôn qua, case khóa In Review mất bài (D4) và case biên đúng 15 phút video; chạy khi chưa có trigger thì 14 case chặn FAIL, 13 case PASS. Không có case chuyển bài sang khóa khác vì trg_LESSON_KeepCourse của B17 sẽ chặn câu đó bằng 50099 và thứ tự hai trigger không cố định; trigger R06 vẫn kiểm câu đó. Bước 3: `04-trigger-2-2-1.sql` có bốn trigger dùng view, báo 50006 với đúng thông báo của 8.2 (hai case so nguyên văn cả câu); trigger COURSE bỏ qua câu UPDATE không chạm Status, trigger LESSON bỏ qua câu UPDATE không chạm bốn cột của 8.2, trigger outcome nối với COURSE nên không xét khóa đã bị xóa (chưa có case, vì khóa In Review hay Live còn module thì khóa ngoại chặn việc xóa). Theo soát lại: lệch kế hoạch, trigger PUBLICATION_REVIEW kiểm thêm UPDATE CourseID (chuyển một lần gửi sang khóa chưa đủ điều kiện cũng là gửi duyệt khóa đó), đã sửa bảng DML ở mục 8.2 của đặc tả và bảng đầu file trigger; từ điển không liệt kê câu lệnh của R06 nên không phải sửa. Thêm case cho câu đó và case khóa Unpublished mất bài rồi lên lại Live bị chặn (nửa Live của trigger COURSE, giống khóa 5 ở 7.3). `test` cả bốn file: 156 PASS, 0 FAIL, nên dữ liệu dựng sẵn của B06, B14 và dữ liệu B07 vẫn sạch. Bước 5: đầu file trigger có bảng câu lệnh nào gây vi phạm, vì sao, trigger nào kiểm, và câu lệnh nào không cần kiểm. Lệch kế hoạch: bước 4 (demo theo đoạn Demo của 8.2 với khóa 8, 7, 4) chờ B08 |
| 27/11 | B08 | Theo yêu cầu của anh. Lệch kế hoạch: B08 thuộc vai B nhưng anh cùng Claude làm trước vì nó chặn bước cuối của B12, B13, B14, B19 và `dem`; vai B vẫn giữ mục 2.1 (B21) và các việc khác. Viết `btl2/sql/09-data-2-courses.sql`: 7 danh mục (2 cấp trên, 5 cấp dưới theo 7.2), 10 topic, 8 khóa đúng trạng thái của 7.3 (1 đến 4 Live, 5 Unpublished có PublishedAt, 6 In Review, 7 Needs Fixes đã đủ điều kiện R06, 8 Draft), 31 outcome (khóa 8 có 2), 8 requirement, 15 dòng TAGGED_WITH chèn trong một câu với đúng một topic chính mỗi khóa, 10 dòng TEACHES (user 5 đồng giảng dạy khóa 3; user 9 đồng giảng dạy khóa 2 và để ẩn, dùng cho R13), 16 module, 43 bài (khóa 4 đúng 5 bài, 16 phút video, bài 23 là video 5 phút để demo đổi sang article, bài 24 là article để demo xóa nên không dòng LESSON_PROGRESS, QUIZ_QUESTION.RelatedLessonID hay COURSE_QUESTION.LessonID nào được trỏ tới; mục 7.3 của đặc tả ghi theo), 10 lần duyệt đi đúng vòng đời theo ngày (chờ, In Review, quyết định, Live hoặc Needs Fixes): khóa 3 Needs Fixes rồi Approved, khóa 7 hai lần Needs Fixes, khóa 6 Needs Fixes rồi đang chờ; admin 5 chỉ duyệt khóa 4, không duyệt khóa 3 mình dạy. Đầu file có bảng tám khóa, dòng nào phục vụ demo nào (2.1, 2.2.1, R07, R13) và lưu ý cho 09-data-3, 09-data-4 (thứ tự quiz nối sau bài, chỉ ghi danh vào khóa 1 đến 5, không ghi danh user 9 vào khóa mình dạy). Chạy thật: `dung` thoát 0 với mọi trigger đang có (R06, R07, R16); `dem` báo mười bảng của cụm đều đạt tối thiểu ở 7.2 (thoát 1 vì cụm Quiz, Học tập, Tương tác còn rỗng); `test` 4 file 156 PASS, 0 FAIL. Soát bằng truy vấn: trạng thái, chủ khóa, số bài, phút video, outcome, topic chính và lần duyệt gần nhất của từng khóa khớp 7.3; không lần duyệt nào do người dạy khóa đó duyệt; thứ tự bài trong module liền nhau; mọi ngày trong 1/9 đến 31/10; TEACHES không sớm hơn ngày tạo khóa; IDENT_CURRENT là 7, 10, 8, 10, 43. Soát với luật kiểm của usp_Course_Update ở 8.1.2 (thủ tục kiểm lại cả dòng, kể cả khi chỉ đổi Status qua PATCH): mọi Title dài 5 đến 120 ký tự, Subtitle không quá 160, Level đúng tập giá trị hoặc NULL (khóa 8), Language có giá trị, mọi khóa thuộc danh mục cấp dưới, chủ khóa không có hai khóa trùng tên. Hai lựa chọn ngoài 7.2 và 7.3, chờ anh duyệt: đồng giảng dạy của user 9 ở khóa 2 để ẩn (ảnh hưởng case R13 của vai E), và Language của khóa 4, 8 là Vietnamese dù tên khóa tiếng Anh |
| 27/11 | B12, B13, B14, B19 | Làm nốt các bước chờ B08. B19 bước 1: view trên dữ liệu mẫu cho khóa 8 ra 3 bài, 10 phút, 2 outcome, MeetsRequirements 0 và khóa 4 ra 5 bài, 16 phút, 4 outcome, MeetsRequirements 1, đúng dòng Xong khi. B19 bước 4: viết `btl2/sql/demo/demo-2-2-1.sql` đủ năm bước của đoạn Demo ở 8.2 (gửi khóa 8 bị chặn với đủ ba con số; thêm hai bài, hai outcome rồi gửi lại khóa 8 được, view ra 5, 16, 4; gửi lại khóa 7 được; xóa bài 24 của khóa 4 bị chặn; đổi bài 23 thành article bị chặn với 11 phút), mỗi bước tự ROLLBACK, chạy hai lần liền cho cùng kết quả. B14 bước 4: dữ liệu TEACHES và PUBLICATION_REVIEW của B08 chạy sạch dưới trigger R07. B14 bước 5: `demo-constraints.sql` thêm đoạn R07 (ghi admin 5 làm người duyệt lần duyệt 5 của khóa 3 bị chặn 50007; admin 5 vào dạy khóa 4 mình đã duyệt bị chặn 50007; admin 5 vào dạy khóa 1 được), chạy được. B12 bước 5: `GET /api/lookups/categories` trả đủ 7 danh mục, cấp trên đứng trước cấp dưới của nó. B13 bước 4: trang Courses hiện 7 danh mục kèm tên danh mục cha. Hai máy chủ preview bị app tắt giữa hai lượt, đã bật lại để kiểm |
| 27/11 | B09, B10, B11 | Theo yêu cầu của anh. Lệch kế hoạch: ba task của vai C, D, E do anh cùng Claude làm trước; ba vai vẫn giữ mục phần 2 của mình (B22, B23, B24) và các trigger cụm (B16 đến B18). B09: `09-data-3-quizzes.sql` có 10 quiz (3 practice test: quiz 3 khóa 1 với PassingScore 70 và Points 1, 1, 2, 2; quiz 6 khóa 3; quiz 9 khóa 6), 23 câu hỏi, 93 lựa chọn (mỗi câu một INSERT, câu Multiple Choice đúng một đáp án, Multiple Selection hai đáp án, một câu năm lựa chọn), mỗi quiz lấy thứ tự kế tiếp sau bài trong module; `09-data-5-attempts.sql` có 14 lần làm và 41 dòng SELECTS, không ghi Score, Passed. B10: `09-data-4-learning.sql` có 17 lần ghi danh (khóa 1 đến 5 lần lượt 6, 5, 3, 1, 2; 4 Completed, 1 Withdrawn), 65 dòng LESSON_PROGRESS chèn bằng một câu INSERT SELECT lấy thời lượng bài làm vị trí cuối, 12 đánh giá (một Hidden). B11: `09-data-6-interaction.sql` có 6 câu hỏi, 10 trả lời, 3 top answer chèn sau `sp_set_session_context` với giảng viên của khóa (6 cho khóa 1, 8 cho khóa 2), một trả lời Hidden. Mỗi file có bảng tóm tắt và ghi dòng nào phục vụ demo nào. Chạy thật: `dung` thoát 0; `dem` báo 25 trên 25 bảng, không bảng nào dưới 5 dòng, thoát 0 lần đầu tiên; `test` 4 file 156 PASS, 0 FAIL; hai file demo vẫn cho đúng các lỗi 50006, 50016, 50007. Soát bằng truy vấn mô phỏng các trigger chưa có: điểm tính theo công thức mục 6 của từ điển cho lần làm 1, 2, 3 ra 6 (Passed 1), 4 (Passed 0), 2 (Passed NULL), lần 10 và 11 ra 1 rồi 4; không vi phạm R08, R09, R11, R13, R14, R15, R21, R22, R24, R25; không dòng nào trỏ tới bài 24; ghi danh sau ngày Live; giảng viên không ghi danh khóa mình dạy; mọi ngày trong 1/9 đến 31/10. Mục 2.4: học viên 10 hoàn thành bài vào 26, 27, 28, 29/10 và không ngày nào khác từ 19/10; học viên 11 vào 20, 21, 23/10; lần ghi danh 1 xong 7/7 bài và có practice test qua, lần 2 thiếu bài 6, 7 và trượt, lần 3 Withdrawn, lần 13 xong mọi bài khóa 3 nhưng chưa làm practice test. Mục 2.3: điểm trung bình hiện được của khóa 1 đến 5 là 4.5, 3.5, 4.75, 3.0, 2.5, ghi danh rải từ 10/9 đến 20/10. Chưa kiểm: Score, Passed thật (cột vẫn 0 và NULL tới khi có trigger B22), và dữ liệu chạy sạch dưới trigger của B15 đến B18. API `GET /api/lookups/learners/10/enrollments` trên dữ liệu thật trả lần ghi danh 7 và 1, ngày dạng `2026-10-29T18:00:00`. Năm chế độ của `kiem_tra_nhat_quan.py` chạy lại sau các việc này vẫn sạch. Với dữ liệu đủ, máy anh đạt các điều kiện kỹ thuật của Cổng 1 (`dem`, `test`, năm chế độ soát, trang web hiện danh mục); phần chạy trên năm máy và Cổng 0 (H2, một máy Windows) vẫn chưa. Một lựa chọn chờ anh duyệt: trạng thái ghi danh trùng với kết quả hàm kiểm tra hoàn thành (bốn lần Completed đều đủ điều kiện, mọi lần Active đều chưa), nên demo của B24 chưa có lần Active nào đủ điều kiện; muốn có thì để lần ghi danh 8 ở Active, khi đó khóa 2 chỉ còn một lần Completed |
| 28/11 | B03 đến B14, B19 | Theo yêu cầu của anh, duyệt mười hai task làm trước. Chạy lại trên máy anh: `test` 4 file, 156 PASS, 0 FAIL (test-00 có 4, test-01 có 94, test-03 có 28, test-04 có 30); `dung`, `dem` (mọi bảng đạt mức tối thiểu của 7.2, không chỉ 5 dòng), hai file demo, năm chế độ của `kiem_tra_nhat_quan.py` và 8 test máy chủ đều thoát 0; `/api/health` trả 200, bốn route tra cứu chạy, trang Courses hiện 7 danh mục, trang Statistics giữ được khi tải lại. Soát độ phủ: mọi ràng buộc khai báo có case chặn và case cho qua, trừ hai tập giá trị cố ý bỏ (Status của đơn, QuizType) như chú thích trong `test-01-tables.sql`; mọi thao tác ở hàng R07, R16 của mục 6 và mọi dòng bảng DML của 8.2 có case; không có GETDATE, con trỏ hay ROLLBACK trong trigger; ngày của dữ liệu mẫu nằm trong 1/9 đến 31/10/2026, trừ ngày sinh. Bổ sung ảnh kết quả còn thiếu: B13-1 chụp từ trình duyệt; B14-1, B14-2, B19-1, B19-2 và B05-1 dựng thành PNG từ log thật của lần chạy này (B05-1 dựng lại vì bản 7/11 chụp lúc chưa có dữ liệu, bản cũ lưu ở `docs/archive/`). Lệch kế hoạch: ảnh SQL dựng từ log chứ không chụp màn hình, anh đồng ý. Anh duyệt cả mười hai task cùng năm lựa chọn đang chờ và harness `@MessageContains` của B03; B03 vẫn còn bước 7. |
| 28/11 | B15, B16, B17, B18 | Theo quyết định của anh, làm trước bốn task trigger cụm. Lệch kế hoạch: bốn task thuộc vai B, C, D, E và vốn chờ Cổng 1; anh cùng Claude viết trước vì các bạn vẫn bận, còn mỗi vai giữ mục phần 2 (B21 đến B24) và phải tự giải thích cụm của mình ở B30. Mỗi cụm theo đúng khuôn B14: viết test trước và chạy thấy case chặn FAIL (B15 có 30, B16 có 26, B17 có 20, B18 có 13), viết trigger theo khung 5.5, rồi chạy cả bộ test chứ không chỉ file mới, `dung`, `dem` và đoạn demo của cụm. Kết quả cuối: `test` 8 file, 307 PASS, 0 FAIL, 0 lỗi SQL (156 case cũ giữ nguyên; courses 48, quizzes 43, learning 34, interaction 26); `dung`, `dem`, `demo-constraints.sql` (17 bước chặn, 0 bước bất thường), `demo-2-2-1.sql`, `tu-dien`, `rang-buoc`, `luoc-do` và 8 test máy chủ đều thoát 0. Đối chiếu: 31 tên trigger ở mục 6 và 8.2 khớp đúng 31 trigger trong `sys.triggers`; mỗi R01 đến R25 có ít nhất một case chặn và một case cho qua (bước 3 của B20); output của `demo-2-2-1.sql` và đoạn Tài khoản của `demo-constraints.sql` giống hệt bản chụp sáng 28/11. Dữ liệu mẫu không phải sửa dòng nào. Cách làm đáng ghi: mỗi case chặn chỉ phạm đúng một ràng buộc, vì SQL Server không hứa thứ tự giữa nhiều trigger AFTER trên một bảng (COURSE có R03, R06, R20; TAGGED_WITH có R04, R05; QUESTION_REPLY có R13, R14); case chặn của trg_QUIZ_QUESTION_R09_TypeChange tắt tạm trigger R08 trong chính giao dịch của case, vì câu Multiple Selection có lựa chọn luôn có từ hai đáp án đúng nên đổi sang Multiple Choice luôn phạm R08 trước, và case kế tiếp chứng minh trigger R08 đã bật lại; case R14 tự đặt `SESSION_CONTEXT` vì ROLLBACK không xóa nó. trg_ANSWER_OPTION_R08_OptionRules kiểm mọi UPDATE (đặc tả ghi UPDATE IsCorrect) để bắt cả câu đổi khóa chuyển lựa chọn sang câu hỏi khác; kết quả với các câu đặc tả nêu không đổi nên không sửa từ điển. Bước demo của cụm Quiz dùng UPDATE thay cho INSERT để số LessonID trong thông báo không đổi giữa các lần chạy. Ảnh B15-1 đến B18-2 dựng từ log thật như ảnh ngày 28/11. B20 chưa đóng, chờ anh duyệt B15 đến B18. |
| 28/11 | B15, B16, B17, B18 | Vá sau một lượt soát độ phủ theo dòng Xong khi: thêm case nhiều dòng và case cho qua cho trg_QUIZ_QUESTION_R09_TypeChange (vẫn tắt tạm trigger R08 trong case); sửa case nhiều dòng của trg_QUIZ_KeepCourse để chỉ một dòng vi phạm; thêm case chặn INSERT COURSE ở Live cho R20 (tắt tạm trg_COURSE_R06_PublicationRequirements trong case, case kế tiếp chứng minh R06 bật lại); thêm case cho qua cùng loại cho UPDATE AuthorID (R13) và UPDATE EnrollmentID (R25); thêm case đổi khóa cho R08. Kết quả: `test` 8 file, 314 PASS, 0 FAIL (courses 50, quizzes 46, learning 34, interaction 28), `dung`, `dem`, demo vẫn thoát 0; ảnh B15-1 đến B18-1 dựng lại. Lệch kế hoạch: trigger R08 phía ANSWER_OPTION kiểm mọi UPDATE thay vì chỉ UPDATE IsCorrect như đặc tả; ghi vào Tình hình làm lựa chọn chờ anh. |
| 28/11 | B16, B04 | Anh quyết giữ trg_ANSWER_OPTION_R08_OptionRules kiểm mọi UPDATE. Từ điển lên v1.6: mục 9, cột Enforcement của R08 ghi thêm UPDATE cột khóa chuyển lựa chọn sang câu hỏi khác; thêm dòng Changelog; sửa mục 6 của đặc tả và dòng phiên bản trong `CLAUDE.md`. Năm chế độ của `kiem_tra_nhat_quan.py` thoát 0, `xuat_tu_dien_html.py` dựng lại trang có v1.6. Sửa nhỏ một ô nên không chép bản v1.5 vào archive; Changelog đã ghi nội dung cũ. |
| 28/11 | B15, B16, B17, B18 | Anh duyệt cả bốn task trigger cụm sau khi xem kết quả (314 PASS, 0 FAIL; 31 trigger khớp đặc tả; demo năm cụm sạch) và quyết định giữ R08 kiểm mọi UPDATE (từ điển v1.6). Trạng thái đổi sang Xong. Còn B20 để đóng Sprint 2. |
| 28/11 | B20 | Đóng tích hợp Sprint 2. Bước 1: `test` 8 file 314 PASS, 0 FAIL, 0 lỗi SQL; `dung` 20 file không lỗi; `dem` 25 bảng, không bảng nào dưới 5 dòng. Bước 2: không dòng dữ liệu mẫu nào bị trigger chặn nên không phải trả về vai nào. Bước 3: bảng đếm ở `docs/btl2/b20-bang-dem-case.md`, R01 đến R25 và nhóm giữ khóa đều có case chặn và case cho qua. Bước 4: B14 đến B19 đã Xong. Cổng 2 (mỗi ràng buộc có case chặn và cho qua, `test` 0 FAIL, dữ liệu mẫu chạy sạch với mọi trigger) đạt trên máy anh; Cổng 0 và Cổng 1 vẫn thiếu phần chạy trên máy Windows nên chưa tính là qua cả ba cổng. Lệch kế hoạch: Cổng 2 đạt trước Cổng 0, 1 vì việc dựng trên Windows chờ các bạn. |
| 28/11 | B26 | Theo yêu cầu của anh làm các task kế tiếp. B21 đến B24 là mục phần 2 của từng bạn nên không làm thay; B25, B27, B28, B32 chờ các thủ tục đó; task duy nhất làm được ngay là phần giao diện của B26. Lệch kế hoạch: B26 thuộc vai B, anh cùng Claude làm trước phần không cần API. Bước 1: `src/ActingAs.jsx` có ô "Acting as instructor" ở thanh trên (danh sách từ `/api/lookups/instructors`, có gõ tìm, nhớ lựa chọn trong trình duyệt), `src/pages/CourseFormModal.jsx` là hộp thoại dùng chung cho thêm và sửa với đủ trường của bảng 9.3; nút "New course" trên trang Courses mở hộp thoại; chưa chọn Acting as thì nút New course, nút lưu và nút xóa bị khóa kèm gợi ý. Bước 2: `src/courseRules.js` giữ bảng chuyển trạng thái 8.1.3, ô Status khi sửa chỉ liệt kê trạng thái được phép (khóa In Review hiện cảnh báo 51021); Owner lấy từ Acting as, chỉ đọc. Bước 3 phần giao diện: Title bắt buộc 5 đến 120 ký tự sau khi cắt khoảng trắng (bộ đếm đổi đỏ nhưng không cắt chữ, để sau này thấy được 51002 của thủ tục), Subtitle tối đa 160, Language và Category bắt buộc, danh mục cấp trên không chọn được. Kiểm trên trình duyệt: bấm lưu khi trống hiện hai lỗi, tiêu đề 4 ký tự báo "now 4", bấm Development không chọn được, lưu hợp lệ gửi `POST /api/courses` và lỗi 404 của máy chủ hiện trong hộp thoại; màn hình 375 px xếp gọn. Tên trường của thân yêu cầu ghi thêm vào mục 9.2 của đặc tả để B25 dùng. Còn lại: đường lỗi 51002 (chờ B21, B25), bước 4, 5 (chờ B25). |
| 29/11 | B26 | Theo yêu cầu của anh làm tiếp B26. Soát lại thì `06-proc-2-1.sql` vẫn chỉ có dòng đầu file nên B21 chưa có; không làm thay B21 và không giả lập lỗi thủ tục. Chế độ sửa của hộp thoại chưa từng được mở vì trang Courses chỉ có nút New course, nên gắn tạm một lối mở bằng tham số URL với dòng của khóa 8 (Draft), 6 (In Review), 1 (Live), 7 (Needs Fixes) rồi gỡ ngay sau khi kiểm. Kết quả: ô Status liệt kê đúng bảng 8.1.3 (Draft được Draft, In Review; Needs Fixes được Needs Fixes, In Review; Live được Live, Unpublished; In Review chỉ một lựa chọn bị khóa kèm cảnh báo 51021); Owner chỉ đọc; nút Delete mở hộp xác nhận có luật 8.1.4 và gửi `DELETE /api/courses/8?actorId=6`; Save gửi `PUT /api/courses/7` đúng thân yêu cầu của 9.2; lỗi 404 của máy chủ hiện trong hộp thoại; màn hình 375 px không tràn ngang. Sửa hai chỗ trong `CourseFormModal.jsx`: Owner và Status khi sửa bỏ nhãn "(optional)" vì Status là tham số bắt buộc của usp_Course_Update; hộp thoại dùng `forceRender` thay `destroyOnHidden` để hết cảnh báo antd "useForm is not connected" mỗi lần mở (mở, gõ, Cancel, mở lại thì form vẫn trắng); lượt kiểm chế độ sửa ở trên làm trước thay đổi này, sau đó chỉ kiểm lại chế độ thêm, vốn đi cùng đường đặt lại form. Chụp `docs/btl2/hinh/B26-2-loi-kiem-tra.png` (tiêu đề 3 ký tự, chưa chọn danh mục, không có yêu cầu nào gửi đi). Đặc tả 9.2 ghi thêm OwnerFullName ghép LastName rồi FirstName như route tra cứu. Lệch kế hoạch: bước 4 cần mở hộp thoại sửa trên một khóa thật, tức `GET /api/courses/:id` của B25 và nút Edit của B27, trong khi B27 ghi B26 là việc cần trước; khi có B25 thì bước 4 làm cùng bước 2 của B27. Còn lại: đường lỗi 51002, phần chạy thật của bước 4, ảnh B26-1 và B26-3, tất cả chờ B21 và B25. |
| 29/11 | B25, B26 | Anh quyết viết trước riêng route `GET /api/courses/:id` của B25 để mở hộp thoại sửa trên khóa thật. Lệch kế hoạch: B25 thuộc vai C; chỉ viết route GET vì là câu SELECT, không đụng thủ tục của B21, B23. File mới `btl2/app/server/src/routes/courses.js` gắn ở `/api/courses` trong `app.js`, vai C viết tiếp năm route còn lại vào chính file này. Route trả một dòng COURSE với mười cột kèm OwnerInstructorID và OwnerFullName (LEFT JOIN TEACHES với IsOwner = 1, tên lấy chung hằng FULL_NAME với route tra cứu); khóa không có trả 404 NOT_FOUND; mã không phải số nguyên dương trong tầm INT trả 400 BAD_REQUEST trước khi chạm database. Viết test trước (`test/courses.test.js`, năm case 400 không cần SQL Server), thấy FAIL 404 rồi mới viết route; `npm test` của máy chủ 13 PASS. Thử bằng curl trên dữ liệu mẫu: khóa 8 trả Level null, Subtitle null, Description đủ, ngày không có Z; khóa 1, 6, 7 đúng chủ khóa 6, 8, 8; khóa 99 trả 404; `abc` trả 400; `POST /api/courses` vẫn 404 vì chưa có route. B26: gắn tạm bốn nút mở hộp thoại sửa bằng dòng của route GET rồi gỡ ngay (grep sạch, build xanh). Lần đầu kiểm chế độ sửa sau khi đổi sang `forceRender`: khóa 8, 1, 6, 7 hiện đúng từng trường, ô Status đúng bảng 8.1.3, khóa 6 có cảnh báo 51021; sửa chữ ở khóa 7 rồi Cancel, mở lại thì về giá trị gốc; mở khóa 1 rồi khóa 8 thì Level và Subtitle về trống; sửa rồi bấm New course thì form trắng với English; lỗi kiểm tra của form thêm không sót sang lần mở sửa; console không cảnh báo. Tìm thấy và sửa một lỗi: đóng hộp thoại sửa thì trong lúc mờ dần tiêu đề đổi thành "New course" và ô Status biến mất, vì trang gọi đặt course về null khi đóng; `CourseFormModal.jsx` nay giữ khóa cuối cùng trong state khi đang đóng, kiểm lại thì tiêu đề giữ "Edit course 8". Save và Delete trên khóa 8 vẫn hiện lỗi 404 của máy chủ trong hộp thoại. Còn lại của B26: đường lỗi 51002, phần chạy thật của bước 4 (51032, 51034), ảnh B26-1 và B26-3, tất cả chờ B21 và các route ghi của B25. |
| 29/11 | B13, B26 | Anh hỏi giao diện đã có thiết kế final chưa; câu trả lời là chưa (chỉ có thiết kế chức năng ở 9.3 đến 9.5, phần nhìn là antd mặc định). Anh yêu cầu tham khảo UX/UI của Udemy. Kiểm lại trước khi sửa: hộp thoại New course đóng đúng sau Cancel và sau nút X, cả khi bấm chuột thật; dấu hiệu chưa đóng của lượt trước nhiều khả năng do khung trình duyệt của app đang ẩn nên hiệu ứng chạy chậm (lượt này cũng thấy hộp thoại hiện trễ khi khung ẩn). Màu đo trên ảnh Udemy của báo cáo BTL1 (`#6d28d2`, `#5022c3`, `#16161d`, `#c2e9eb` với `#1e616e`, `#c4710d`), các màu xám và nhãn còn lại do em chọn; không dùng logo, chữ thương hiệu, font hay ảnh của Udemy, font giữ font hệ thống vì máy demo có thể không có mạng. File mới: `src/theme.js` (token antd và màu nhãn trạng thái), `src/app.css` (bóng thanh trên, chữ đậm, nhãn), `src/components/StatusBadge.jsx`. Sửa: `main.jsx` gắn theme; `App.jsx` thanh trên nền trắng, chữ HCMUT màu tím, menu chữ, dính khi cuộn trừ màn hình dưới 768 px; `ActingAs.jsx` có tiền tố "Acting as"; `CourseFormModal.jsx` chia ba phần Course details, Basic info, Ownership, danh mục hiện dạng "Development › Web Development", tiêu đề hộp thoại sửa kèm nhãn trạng thái, rộng 720 px. Kiểm trên trình duyệt: trang Courses, hộp thoại thêm (lỗi kiểm tra vẫn hiện, không gửi yêu cầu nào), hộp thoại sửa trên khóa 8 (nhãn Draft), 1 (Live), 6 (In Review, kèm cảnh báo 51021), 7 (Needs Fixes) qua lối mở tạm bằng tham số URL đã gỡ; nút Delete vẫn đỏ, hộp xác nhận mở được và không gửi yêu cầu xóa; chế độ thêm và chế độ sửa ở 375 px không tràn ngang, console không cảnh báo, `npm run build` xanh. Chụp lại `B13-1` và `B26-2`; bản cũ và bản đặc tả trước khi sửa lưu ở `docs/archive/`. Đặc tả thêm D12 và mục 9.7 (bảng kiểu dùng, hướng cho 3.2 của vai D và 3.3 của vai E; 3.2 vẫn là bảng sắp xếp theo cột vì phiếu chấm chấm việc đó). Lệch kế hoạch: không task nào có việc đổi phong cách giao diện, và B13 đã duyệt ngày 28/11; B27, B28 không làm thay, chỉ ghi hướng. |
| 29/11 | B26, B27, B28 | Anh yêu cầu trình giao diện toàn bộ màn ở dạng artifact. Dựng một bảng thiết kế riêng tư trên claude.ai (https://claude.ai/artifact/U7JpG6pKP3C1xXUjasvAyQ) gồm năm khung theo mục 9.7: danh sách khóa học 3.2, hộp thoại thêm và sửa 3.1, thống kê và tiến độ học viên 3.3, và một khung trạng thái (chưa chọn Acting as, lỗi 51002 trong hộp thoại, lọc rỗng, ba kết quả kiểm hoàn thành). Các khung có liên kết sang nhau cho chế độ Play nhưng chưa bấm thử, và chưa mở bảng ra xem lần nào; một lượt soát mã nguồn đã viết lại các dòng bảng thành markup thường và sửa thuộc tính disabled để tránh bảng hiện trống. Ô đổi trạng thái nhanh đặt cạnh nhãn Status như 9.7; cột PublishedAt chưa vẽ. Dữ liệu là 8 khóa thật; bảng thống kê đếm thật trên dữ liệu mẫu bằng một truy vấn đọc tạm, không viết thủ tục; chuỗi ngày học và câu kết quả kiểm hoàn thành là minh họa chờ B24. Khung 3.2 và 3.3 chỉ là bản vẽ hướng cho vai D, E, không phải code. Nút Delete trong bản vẽ dùng đỏ `#cf1322` cho đủ tương phản, app hiện còn đỏ mặc định của antd. |
| 29/11 | B26, B27, B28 | Anh duyệt bản nhìn kiểu Udemy của app và bảng thiết kế năm khung; quyết định D12 của đặc tả chuyển sang Chốt. Vai D và E làm 3.2, 3.3 theo mục 9.7 và bảng thiết kế; link còn riêng tư tới khi anh chia sẻ. Sự cố: lúc ghi D12, một script mở `dac-ta-btl2.md` để ghi trước khi đọc nên file bị xóa trắng; đã dựng lại từ `docs/archive/dac-ta-btl2-2026-11-29-truoc-giao-dien-udemy.md` cộng D12 và mục 9.7, đối chiếu thì khác bản archive đúng phần thêm đó. |
| 29/11 | B26 | Theo lựa chọn của anh, đổi màu đỏ của app sang `#cf1322` cho khớp bảng thiết kế: `colorError` trong `src/theme.js`, áp cho nút Delete, hộp xác nhận xóa, chữ báo lỗi và khung lỗi. Kiểm trên trình duyệt: biến `--ant-color-error` là `#cf1322`, chữ báo lỗi của hộp thoại đo được `rgb(207, 19, 34)`; nút Delete dùng cùng token nhưng chưa mở hộp thoại sửa để nhìn tận mắt. `npm run build` xanh. Đặc tả 9.7 và ghi chú trên bảng thiết kế sửa theo. |
| 29/11 | B03 | Theo yêu cầu của anh, đóng gói bản ghép cho `ban-ghep/` theo luật Đường về: `outputs/ban-ghep/ban-ghep-2026-11-29.zip` (61 file, 132 KB) gồm `btl2/` và `tools/chay_btl2.py`, bỏ `.env`, `node_modules`, `dist` và ba thư mục `.claude` rỗng; không file nào chứa mật khẩu sa. Trước khi gói, container `btl2-sql` đang tắt nên bật lại qua tab terminal; trên repo `test` 8 file 314 PASS, 0 FAIL, `dung` 20 file sạch, `dem` 25 bảng đủ, `npm test` máy chủ 13 pass. Bung bản gói ra thư mục sạch, chép `.env` vào: `test` 314 PASS, `dung` và `dem` thoát 0; `npm ci` rồi `npm test` máy chủ 13 pass, `npm ci` rồi `npm run build` giao diện xanh. Chưa đưa lên Drive (anh làm); chưa máy Windows nào chạy nên Cổng 0 vẫn chưa qua. Bản gói chưa kèm đặc tả `docs/btl2/dac-ta-btl2.md`, đúng luật Đường về. |
| 29/11 | B03, D13 | Lệch kế hoạch: anh quyết chuyển sang GitHub cho cả nhóm, thay Q4 của BTL1 và D11. Repo riêng tư `kevinclaude07/CO2014_Database_Assignment` (tên theo mã môn và tên bài), nhánh `main`; commit đầu 2425a92 gồm 295 file, khoảng 48 MB. `.gitignore` bỏ `.env`, `node_modules`, `dist`, `__pycache__`, video ôn tập 250 MB và `outputs/ban-ghep/`; đã soát không file nào trong repo chứa mật khẩu sa. Bản zip ở dòng trên không cần đưa lên Drive nữa, giữ trên máy anh. Sửa theo: D11 và D13 của đặc tả, Cách dùng kế hoạch và Đường về, bước 7 của B02 và B03, bốn dòng BTL2 trong README, Q4 của kế hoạch BTL1, CLAUDE.md. Bản trước khi sửa của các file này nằm ở commit 2425a92 nên không chép vào archive. Chưa mời bạn nào vì chưa có username GitHub. Lệnh git ghi phải chạy qua tab terminal vì sandbox chặn ghi `.git`. |
| 29/11 | D13 | Theo yêu cầu của anh, chuyển repo vào tổ chức GitHub `hcmut-database-system-hk261` (anh tạo trên web, kevinclaude07 là thành viên) và đổi tên thành `group5-online-learning-platform`: tên org đã nói môn và học kỳ, tên repo nói nhóm và đề, không gắn số bài vì repo chứa cả BTL1 lẫn BTL2. Repo vẫn riêng tư, giữ nguyên hai commit; remote trên máy anh đổi sang địa chỉ mới, `git fetch` khớp `main`. Link cũ dưới kevinclaude07 được GitHub tự chuyển hướng. Sửa tên repo ở CLAUDE.md, D13 của đặc tả, mục Tình hình và Cách dùng kế hoạch; dòng Nhật ký trên giữ tên cũ vì là ghi chép lúc đó. |
| 29/11 | D13 | Theo yêu cầu của anh, tổ chức lại repo cho người và agent (thiết kế `docs/superpowers/specs/2026-11-29-quy-trinh-agent-design.md`, anh chọn hướng A chỉ tài liệu, rồi duyệt dời thư mục theo cách A). Thêm `AGENTS.md` (bản đồ, bảng task và file, luật cứng, bốn việc bắt đầu, chạy thử, nộp bài, ghép bài bằng git và `gh`, mọi cờ `gh` đã soát với `--help`), `.gitattributes` (LF cho mọi file chữ; không file nào bị đổi), `CLAUDE.md` nạp `AGENTS.md`, README viết lại. Dời: `docs/btl2/` thành `btl2/docs/`, `docs/design/` thành `design/`, phần BTL1 vào `btl1/`, `outputs/slides/` thành `btl1/slides/`; `outputs/` chỉ còn trên máy. Sửa 171 chỗ ghi đường dẫn ở script và tài liệu đang dùng; Nhật ký, archive, kế hoạch BTL1, bản nháp cũ và LaTeX đã đẩy lên Overleaf giữ đường dẫn cũ, README có bảng tra. Từ điển lên v1.7 chỉ vì đổi đường dẫn. Kiểm sau khi dời: năm chế độ `kiem_tra_nhat_quan.py` cho kết quả giống hệt trước khi dời, hai hình sinh lại không đổi byte nào, trang ôn tập dựng lại chỉ khác đường dẫn, `test` 314 PASS, `dung` sạch, `npm test` 13 pass, build giao diện xanh. Chưa chạy `xuat_eerd.py`, `xuat_luoc_do.py`, `xuat_latex.py`, `ghep_bao_cao.py` vì hình và nội dung không đổi; đường dẫn trong các script đó đã soát là có thật. |
| 29/11 | B30 | Theo nhận xét của anh (anh và Claude đều có thể sai), thêm việc soát phần viết trước vào `AGENTS.md`: bảng Soát (cụm, người soát, ràng buộc, file đọc, file được sửa), quy trình tám bước "soát cụm", ngoại lệ cho phép bài soát FAIL ở đúng các case mới đã khai, cách người tích hợp xử lý bài soát đỏ, và cho phép ghi `btl2/docs/hinh/` cùng `btl2/docs/giai-thich/` (trước đó luật cứng chặn cả `btl2/docs/` dù bản đồ cho ghi ảnh). File trigger và dữ liệu mẫu viết trước chỉ được đọc khi soát. Cả 25 ràng buộc đều có người soát: tám ràng buộc chỉ cài bằng khai báo (1, 2, 10, 12, 17, 18, 19, 23) chia cho cụm có bảng mà chúng chạm tới, case mới của chúng thêm vào file test cụm thay vì `test-01-tables.sql`. Mục Bốn việc đổi thành Năm việc, `CLAUDE.md` sửa theo; B30 bước 1 ghi tên sáu trang và điều kiện năm pull request soát đã ghép. Vai B gánh hai cụm (Khóa học, Tài khoản) theo cột Dự phòng; anh đổi nếu thấy nặng. |
| 30/11 | B03, D13 | Theo yêu cầu của anh, mời bốn tài khoản GitHub anh đưa vào repo `hcmut-database-system-hk261/group5-online-learning-platform` với quyền Write, đủ để đẩy nhánh và mở pull request theo `AGENTS.md`: kgbao0905, hoangnguyen2807 (tên hiển thị Nguyen Hong Huy Hoang), nguyenpham143 (Nguyen Pham), huylehcmutk24-blip (Huy Le Bao). Soát trước bằng `gh api users/{login}`: cả bốn là tài khoản người dùng có thật, anh là admin repo. Lệnh `gh api -X PUT .../collaborators/{login} -f permission=push` chạy qua tab terminal; danh sách lời mời đang chờ có đủ bốn tên với quyền write. Lời mời hết hạn sau bảy ngày nếu chưa chấp nhận. Quyền Write vẫn đẩy thẳng được `main` vì repo riêng tư gói miễn phí không khóa được nhánh, nên vẫn trông vào luật cứng của `AGENTS.md`. Chưa ghép tài khoản nào với vai nào (H2 còn mở). |
| 30/11 | B22 | Anh duyệt vá mục 8.3 của đặc tả trước khi vai C viết B22. Lúc phân tích dự án em thấy bảng DML của 8.3 sót hai đường, khi kiểm lại thấy thêm đường thứ ba. Chạy thử trên database thật trong một giao dịch rồi hủy, dùng dữ liệu dựng sẵn của `test-03-quizzes.sql`: `UPDATE QUIZ_ATTEMPT SET Passed = 1` ở lần làm quiz thường được nhận; chỉ đổi QuestionNo để chuyển đáp án đúng chưa ai chọn từ câu 5 sang câu 2 được R08 cho qua, và câu 5 của lần làm 9002 đổi từ sai thành đúng; chuyển câu 3 chưa có lựa chọn sang quiz 9002 được R24 cho qua (đặt RelatedLessonID về NULL trong cùng câu), tổng điểm hai quiz đổi từ 7 và 1 thành 6 và 2. Sau ROLLBACK không còn dòng hay view nào sót lại. Sửa đặc tả 8.3: trigger trên ANSWER_OPTION, QUIZ_QUESTION và QUIZ_ATTEMPT chạy ở mọi UPDATE, không lọc theo cột, và tính lại cho lần làm lấy từ cả inserted lẫn deleted; bảng DML thêm UPDATE cột khóa của ANSWER_OPTION và QUIZ_QUESTION, câu ghi tay Passed, AttemptID cũ của SELECTS; demo thêm bước ghi tay Passed. Kế hoạch: B22 bước 3 thêm bốn case, điểm dễ hỏng số 10 mở rộng. Từ điển không đổi vì mục 6 chỉ ghi công thức. Bản trước khi sửa nằm ở commit 5942e9b nên không chép vào archive. |
| 30/11 | B12 | Theo yêu cầu của anh làm tiếp phần của vai A. Route `GET /api/lookups/learners/:id/enrollments` kiểm mã bằng `Number()` nên nhận `1e3` thành học viên 1000 (trả 200) và để `2147483648` xuống SQL Server (trả 500). Viết test trước (`test/lookups.test.js`, sáu mã sai), thấy đúng hai case FAIL như trên, rồi mới sửa: hàm `positiveId` mới ở `src/ids.js` (chữ số không có 0 đứng đầu, tối đa 2147483647), dùng cho route này và cho route `GET /api/courses/:id` thay hàm kiểm riêng của nó (thông báo giữ nguyên, năm test cũ vẫn qua). `npm test` 19 pass; gọi thật học viên 10 và khóa 8, khóa 99 vẫn đúng. Đặc tả 9.6 thêm luật cho route của B25, B32: mã trên đường dẫn luôn kiểm bằng `positiveId`; mã trong chuỗi truy vấn hay thân yêu cầu chỉ kiểm khi có mặt, thiếu thì truyền NULL để thủ tục tự báo lỗi (51012, 51034 với `(none)`) hoặc bỏ điều kiện lọc. Lệch kế hoạch: B12 đã duyệt ngày 28/11, và `courses.js` là file của B25 (vai C) nhưng vai C chưa bắt đầu. |
| 30/11 | B30 | Viết ba trang của vai A trong `btl2/docs/giai-thich/`: `cum-tai-khoan.md` (bước 1: R01, R02, R17 khai báo, R07, R16 trigger, vì sao mỗi ràng buộc cần trigger ở hai phía, dữ liệu mẫu và demo của cụm; mục Kết quả soát để chờ vai B), `cau-hoi-chung.md` (bước 1: D1, D3, vế khai báo được, đổi chủ khóa) và `muc-2-2-1.md` (bước 2: mục đích, view và bốn trigger, năm nhóm thao tác DML, demo, ba câu hỏi kèm trả lời). Mỗi câu trả lời dẫn tên case test có thật; riêng lời giải thích DELETE MODULE không cần trigger đã chạy thử trong một giao dịch rồi hủy (lỗi 547 của `FK_LESSON_MODULE`), `demo-2-2-1.sql` và phần Accounts cluster của `demo-constraints.sql` chạy lại cho đúng kết quả ghi trong trang. R06 cũng nằm trong phạm vi soát của vai B (bảng Soát của `AGENTS.md`), nên `muc-2-2-1.md` có mục Kết quả soát để chờ như trang cụm. Bước 2 của B30 ghi thêm tên năm trang mục phần 2. Lệch kế hoạch: `muc-2-2-1.md` thuộc bước 2, vốn chờ Cổng 3, nhưng mục 2.2.1 đã xong nên viết trước. |
| 30/11 | B01, H2 | Anh giao Claude tự chia vai cho bốn bạn. Vai B: Phạm Vũ Khôi Nguyên (nguyenpham143), vì bạn làm Part 2 và Part 3 của BTL1 nên nắm lược đồ sát nhất, hợp với vai nặng nhất và là dự phòng của vai A. Vai C: Kiều Gia Bảo (kgbao0905, ghép theo chữ đầu vì tài khoản không có tên hiển thị). Vai D: Lê Bảo Huy (huylehcmutk24-blip). Vai E: Nguyễn Hồng Huy Hoàng (hoangnguyen2807). Ba vai C, D, E chia theo thứ tự trong bảng thành viên của BTL1 vì ba bạn cùng làm Part 1 và Part 2. Ghi bảng phân vai dưới bảng vai, cột Người làm của B21 đến B28 và B32, dòng H2 (Chốt), bước 3 của B01; `AGENTS.md` trỏ agent của các bạn tới bảng phân vai. Chưa điền tên vào ba dòng chú thích đầu các file SQL ghi "name filled in after B01": file viết trước thì để người soát xác nhận, file của B21 đến B24 thì người làm tự điền. |
| 30/11 | B33 | Lệch kế hoạch: anh yêu cầu chuẩn bị phần viết báo cáo ngay, nên làm bước 3 của B33 trước khi có H1 và trước B29. Tạo `btl2/docs/bao-cao/` với ba file. `4-physical-design.md` (Part 4, nối số sau Part 3 của BTL1 như bài mẫu): viết đủ 4.1 (kiểu dữ liệu, hai bảng trích, đếm ràng buộc, bảng 25 ràng buộc chia khai báo và trigger, một trigger mẫu), 4.2 (cách nạp, số dòng 25 bảng, tám khóa học) và 4.4.1 (mục 2.2.1); 4.3, 4.4.2, 4.5, 4.6 là dòng `> TODO` chờ B21 đến B24. `5-application.md` (Part 5): kiến trúc, bảng xử lý lỗi và đoạn hộp thoại 3.1 theo phần đang chạy thật; phần còn lại là chỗ chờ. `README.md`: tình trạng từng mục, sáu việc anh cần quyết (đánh số, Conclusion, bảng phân công, độ dài mã trích, đường lên Overleaf, đường các bạn gửi phần viết vì `AGENTS.md` chưa cho vai B đến E sửa thư mục này), dự thảo bảng phân công chép từ cột Người làm, bảng bằng chứng theo phiếu chấm (bước 1 của B33: 15 ảnh đang có phủ 1.1, 1.2, 2.2.1 và một phần 3.1; B05-1 phải chụp lại vì dòng test đã cũ) và việc mỗi bạn gửi. Mã trích chép nguyên từ file SQL và đã soát bằng script: mọi tên đối tượng có trong `btl2/sql/`, mọi dòng mã có trong file nguồn (riêng Listing 4.3 rút còn khóa 1, chỗ lược có chú thích), không câu nào quá 35 từ, không gạch đầu dòng. Không chạy lại được `dem` và `test` trong phiên này vì từ phiên này không nối được `localhost,1433`; số dòng lấy từ ảnh B05-1 (dựng 28/11, file dữ liệu không đổi từ 27/11). Chưa sửa `tools/xuat_latex.py`, chưa đụng Overleaf. Chờ anh duyệt |
| 30/11 | B33 | Anh chốt: vai A viết toàn bộ báo cáo BTL2, vai B đến E không viết phần nào của báo cáo. Các bạn vẫn làm task, chụp ảnh kết quả vào `btl2/docs/hinh/` và viết trang `giai-thich/muc-2-x.md` của mình (B30 bước 2); vai A lấy mã, lý do và ảnh từ đó để viết bảy mục còn chờ khi từng task ghép vào `main`. `AGENTS.md` giữ nguyên. README của `btl2/docs/bao-cao/` và các dòng `> TODO` đã sửa theo; việc chờ anh quyết còn năm |
| 30/11 | B01, H2 | Lệch kế hoạch: anh quyết đổi cách chia việc. Anh và Claude làm mọi task còn lại từ đầu đến cuối (B21 đến B28, B32, B33); vai B đến E không viết task nào, chỉ soát cụm ràng buộc, mục phần 2 và phần ứng dụng đi kèm của vai mình. Sửa theo: mục Tình hình (dòng phần 2, đoạn Việc kế tiếp), Cách dùng kế hoạch, Vai và phân công (đổi tên cột "Mục phần 2 đứng tên" thành "Mục phần 2", thêm đoạn nói ai soát gì), cột Vai gợi ý và Người làm của B21 đến B28 và B32 trong bảng Tiến độ, dòng đầu chín mục task, B30 bước 2 (người soát viết trang `muc-2-x.md` kèm kết quả soát), dòng H2. `AGENTS.md` sửa cùng lượt: vai A viết mọi file của task, thêm bảng và các bước soát mục phần 2. Bản trước ở `docs/archive/ke-hoach-btl2-2026-11-30-truoc-doi-cach-chia-viec.md` và `docs/archive/AGENTS-2026-11-30-truoc-doi-cach-chia-viec.md` |
