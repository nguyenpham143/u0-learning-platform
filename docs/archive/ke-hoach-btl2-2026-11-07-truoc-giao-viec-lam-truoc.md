# Kế hoạch thực hiện Bài tập lớn 2 (Nhóm 5, Online Learning Platform)

Lập ngày 30/10/2026. Sửa ngày 4/11/2026 theo review hai model ở [review-ke-hoach-2026-11-04.md](review-ke-hoach-2026-11-04.md); bản trước đó ở `docs/archive/ke-hoach-btl2-2026-11-04-truoc-sua-theo-review.md`. Hạn nộp và ngày demo BTL2 chưa biết (mục 12 của đặc tả), nên lịch dưới giả định demo sau Thứ Hai 30/11/2026. Biết hạn thật thì dời mốc theo luật ở mục Lịch sprint; hạn sớm hơn thì nén theo mục Phạm vi khi hạn sớm.

**Mục tiêu:** đủ 10 điểm theo phiếu chấm ở cuối đề: database U0 trên SQL Server với đủ ràng buộc và dữ liệu mẫu, chín đối tượng SQL của phần 2, ba màn hình web nối database thật, và cả năm người giải thích được mọi mục.

**Đặc tả:** [dac-ta-btl2.md](dac-ta-btl2.md). Mỗi task dưới đây trỏ tới mục của đặc tả chứa tên đối tượng, chữ ký, số lỗi và thông báo. Task không lặp lại những thứ đó; người làm đọc mục được trỏ.

**Cách tiếp cận:** chia lược đồ thành năm cụm theo EERD (Tài khoản, Khóa học, Quiz, Học tập, Tương tác). Mỗi vai giữ một cụm suốt bài: dữ liệu mẫu của cụm, trigger ràng buộc của cụm, một mục phần 2 và một màn hình gần cụm đó. Sprint 1 dựng bảng và dữ liệu, Sprint 2 cài trigger ràng buộc, Sprint 3 viết phần 2, Sprint 4 làm giao diện và diễn tập. Cuối mỗi sprint có một cổng để kiểm cả nhóm. Task nào ghi cổng ở cột Cần trước thì chờ cổng đó; task khác bắt đầu ngay khi các task nó cần đã xong, không chờ hết sprint.

## Cách dùng kế hoạch

Mỗi task có một người làm, ghi ở cột Người làm của bảng Tiến độ. Task ghi "Cả nhóm" thì mỗi người tự làm phần của mình. Một task xong khi mọi dòng "Xong khi" của nó đúng và người tích hợp đã chạy lại trên máy mình. Cột Trạng thái nhận một trong bốn giá trị: Chưa làm, Đang làm, Chờ duyệt, Xong.

Người làm gửi file đúng tên ở mục 4 của đặc tả vào thư mục Drive chung (D11); người tích hợp chép vào repo, chạy `python3 tools/chay_btl2.py test`, rồi đổi Trạng thái. Lỗi phát sinh khi ghép quay về người làm task gây lỗi. Mỗi file chỉ một người sửa.

Đường về: sau mỗi lần `test` thoát 0, người tích hợp thay thư mục `ban-ghep/` trên Drive bằng bản vừa chạy xanh, gồm `btl2/` (bỏ `.env` và `node_modules`) và `tools/chay_btl2.py`, rồi ghi ngày giờ vào Nhật ký. Trước khi viết hay chạy thử, mỗi người lấy `ban-ghep/` mới nhất về máy. Thư mục này cũng là bản sao lưu ngoài máy của người tích hợp.

Hạn gửi file trong mỗi sprint là tối Thứ Sáu, để người tích hợp có từ Thứ Bảy đến Thứ Hai chạy lại và trả lỗi trước cổng.

## Vai và phân công gợi ý

Vai A nên là người tích hợp (anh), làm cùng Claude. Anh gán năm vai cho năm người ở B01. Cột "Mục phần 2" bảo đảm ai cũng đứng tên ít nhất một mục, đúng luật của đề.

Để rút ngắn đường găng của A, dữ liệu cụm Tài khoản (B07) giao cho E; A chỉ giữ khung, `01-tables.sql` và tích hợp ở Sprint 1. Để bớt tải cho C (giữ 2.2.2, mục khó nhất), khung Express (B12) và API thống kê, hàm (B32) giao cho E, người dùng chúng ở màn hình 3.3.

Cột Dự phòng ghi ai đọc hiểu việc của vai đó: vai chính vắng thì người dự phòng làm thay, và ở B30 người dự phòng trình bày cụm và mục phần 2 của vai mình dự phòng.

| Vai | Cụm và ràng buộc 1.3 | Mục phần 2 đứng tên | Màn hình | Dữ liệu mẫu | Việc khác | Dự phòng |
| --- | --- | --- | --- | --- | --- | --- |
| A | Tài khoản: R07, R16 | 2.2.1 (R06) | | | Khung và công cụ chạy, từ điển v1.4, `01-tables.sql`, tích hợp mỗi sprint, đóng gói và báo cáo (B33), soát cuối | B |
| B | Khóa học: R03, R04, R05, R20 | 2.1 (ba thủ tục COURSE) | 3.1 | 09-data-2 | | C |
| C | Quiz: R08, R09, R15, R24 | 2.2.2 (Score, Passed) | | 09-data-3, 09-data-5 | API khóa học (B25) | D |
| D | Học tập: R11, R21, R22, ba trigger giữ khóa | 2.3 (hai thủ tục truy vấn) | 3.2 | 09-data-4 | Khung giao diện React | E |
| E | Tương tác: R13, R14, R25 | 2.4 (hai hàm) | 3.3 | 09-data-1, 09-data-6 | Test ràng buộc khai báo, khung Express, API thống kê và hàm | A |

## Ràng buộc chung

Mọi task đều phải tuân theo bảng này.

| Quy định | Giá trị | Nguồn |
| --- | --- | --- |
| Hệ quản trị, database | SQL Server 2022 Developer, database `U0Learning` | Đặc tả D1, mục 3 |
| Tên bảng, cột, tập giá trị | Lấy nguyên từ `docs/design/data-dictionary.md`; kiểu theo bảng 5.1 | Đặc tả 5.1 |
| Tên đối tượng và số lỗi | Theo bảng 5.4; ràng buộc 1.3 viết R01 đến R25; trigger ràng buộc Rnn THROW số 50000 cộng nn | Đặc tả 5.4 |
| Khung trigger và thủ tục | AFTER, xử lý theo tập, không con trỏ, không ROLLBACK trong trigger; thủ tục kiểm tham số trước giao dịch, tham số chữ khai báo NVARCHAR(4000) | Đặc tả 5.5 |
| File và thứ tự chạy | Đúng tên ở mục 4; mỗi người chỉ sửa file của mình | Đặc tả 4 |
| Dữ liệu mẫu | Ngày cố định từ 1/9 đến 31/10/2026, không `GETDATE()`, khóa theo bảng 7.2, thứ tự chèn theo trigger, chạy khi mọi trigger bật | Đặc tả 7, D10 |
| Lời trong code | Chú thích và thông báo lỗi bằng tiếng Anh; đầu mỗi file SQL có ba dòng chú thích: mục đề phục vụ, người viết, lệnh chạy | Đặc tả D6 |
| Đầu file SQL | Ngay sau ba dòng chú thích là `SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;` | Đặc tả 3 |
| Ảnh kết quả | Task tạo đối tượng SQL, file demo hay màn hình thì lưu ảnh kết quả chạy vào `docs/btl2/hinh/`, tên `Bnn-m-mo-ta.png`. Đây là một dòng "Xong khi" ngầm của các task đó | Đặc tả dòng Sản phẩm, B33 |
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
| 10 | Ghi tay Score vào QUIZ_ATTEMPT, Passed tính từ điểm giả | Score trở về giá trị tính từ lựa chọn, Passed theo Score đó | B22 bước 3 |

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
| B01 | 0 | Chốt quyết định và phân vai | Anh | | | | Đang làm (bước 2 xong 1/11) |
| B02 | 0 | Cài môi trường | Cả nhóm | | | | Đang làm (máy anh xong bước 1, 2, 4, 5, 7 ngày 4/11; bốn máy Windows chưa bắt đầu) |
| B03 | 0 | Khung thư mục, `chay_btl2.py`, harness test | A | | | | Đang làm (bước 1 đến 6 xong 4/11, còn bước 7) |
| B04 | 1 | Từ điển v1.4 | A | | | B01 | Chưa làm |
| B05 | 1 | `01-tables.sql`: 25 bảng và ràng buộc khai báo | A | | | B03 | Chưa làm |
| B06 | 1 | Test ràng buộc khai báo | E | | | B05, B07 đến B11 | Chưa làm |
| B07 | 1 | Dữ liệu mẫu cụm Tài khoản | E | | | B05 | Chưa làm |
| B08 | 1 | Dữ liệu mẫu cụm Khóa học | B | | | B05 | Chưa làm |
| B09 | 1 | Dữ liệu mẫu cụm Quiz và lần làm | C | | | B05 | Chưa làm |
| B10 | 1 | Dữ liệu mẫu cụm Học tập | D | | | B05 | Chưa làm |
| B11 | 1 | Dữ liệu mẫu cụm Tương tác | E | | | B05 | Chưa làm |
| B12 | 1 | Khung máy chủ Express | E | | | B02 (bước 5 cần B05, B08) | Chưa làm |
| B13 | 1 | Khung giao diện React | D | | | B12 | Chưa làm |
| B14 | 2 | Trigger cụm Tài khoản (R07, R16) | A | | | Cổng 1 | Chưa làm |
| B15 | 2 | Trigger cụm Khóa học (R03, R04, R05, R20) | B | | | Cổng 1 | Chưa làm |
| B16 | 2 | Trigger cụm Quiz (R08, R09, R15, R24) | C | | | Cổng 1 | Chưa làm |
| B17 | 2 | Trigger cụm Học tập (R11, R21, R22, giữ khóa) | D | | | Cổng 1 | Chưa làm |
| B18 | 2 | Trigger cụm Tương tác (R13, R14, R25) | E | | | Cổng 1 | Chưa làm |
| B19 | 2 | Trigger ràng buộc 6 | A | 2.2.1 | | Cổng 1 | Chưa làm |
| B20 | 2 | Tích hợp Sprint 2 | A | | | B14 đến B19 | Chưa làm |
| B21 | 3 | Thủ tục thêm, sửa, xóa COURSE | B | 2.1 | | Cổng 2 | Chưa làm |
| B22 | 3 | Trigger tính Score và Passed | C | 2.2.2 | | Cổng 2 | Chưa làm |
| B23 | 3 | Hai thủ tục truy vấn | D | 2.3 | | Cổng 2 | Chưa làm |
| B24 | 3 | Hai hàm | E | 2.4 | | Cổng 2, B22 | Chưa làm |
| B25 | 3 | API khóa học | C | | | B12, B21, B23 | Chưa làm |
| B26 | 3, 4 | Màn hình 3.1 | B | | | B13 (bước 1 đến 3), B25 (bước 4, 5) | Chưa làm |
| B27 | 4 | Màn hình 3.2 | D | | | B13, B25, B26 | Chưa làm |
| B28 | 4 | Màn hình 3.3 | E | | | B13, B32 | Chưa làm |
| B29 | 4 | Soát theo phiếu chấm | A, C | | | B26 đến B28 | Chưa làm |
| B30 | 2 đến 4 | Giải thích chéo và chuẩn bị phản biện | Cả nhóm | | | Cổng 1 (bước 1), Cổng 3 (bước 2 trở đi) | Chưa làm |
| B31 | 4 | Diễn tập demo | Cả nhóm | | | B29, B30 | Chưa làm |
| B32 | 3 | API thống kê và hàm | E | | | B12, B23, B24 | Chưa làm |
| B33 | 4 | Đóng gói và báo cáo BTL2 | A | | | B29, H1 | Chưa làm |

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
| 7 | Sau B03: lấy `ban-ghep/` trên Drive, tạo `btl2/.env` từ `btl2/.env.example`, chạy `python3 tools/chay_btl2.py dung` | Thoát 0 trên máy mình (một máy Windows trước Cổng 0, cả năm máy trước Cổng 1) |

### B03. Khung thư mục, công cụ chạy và harness test

Vai A. Đầu vào là mục 3, 4, 10 của đặc tả. Đầu ra là cây `btl2/`, `tools/chay_btl2.py`, `btl2/sql/tests/test-00-harness.sql`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Tạo cây thư mục ở mục 4; mỗi file SQL có ba dòng chú thích đầu file, rồi `SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;`, phần thân để trống; `00-database.sql` xóa rồi tạo lại `U0Learning` với `COLLATE SQL_Latin1_General_CP1_CI_AS`; tạo `btl2/.env.example` và `docs/btl2/hinh/` | Đủ file, đúng tên |
| 2 | Viết `tools/chay_btl2.py` với bốn chế độ `dung`, `test`, `dem`, `demo` như bảng ở mục 4; đọc `btl2/.env`; gọi sqlcmd với `-b -I`; truyền mật khẩu qua `SQLCMDPASSWORD`; thoát mã 1 khi có lỗi hoặc có dòng `FAIL:`; chạy được trên cả macOS lẫn Windows (đường dẫn bằng `pathlib`, không gọi lệnh shell riêng của hệ nào) | `python3 tools/chay_btl2.py dung` tạo database rỗng, thoát 0 |
| 3 | Viết `test.ExpectError` và `test.ExpectOk` theo mục 10 | File chạy sạch |
| 4 | Viết `tests/test-00-selftest.sql` với bốn case tự kiểm: ExpectError với `THROW 50001, 'x', 1` phải PASS; ExpectOk với `SELECT 1` phải PASS; ExpectError với một thủ tục tạm theo khung 5.5 (mở giao dịch, THROW 51001, CATCH thì ROLLBACK rồi THROW) phải PASS với số 51001; ExpectError chờ 50001 nhưng chạy `SELECT 1` phải in FAIL | Ba case đầu PASS; case thứ tư in FAIL và `test` thoát mã 1 |
| 5 | Xóa case thứ tư sau khi đã thấy nó FAIL | `test` thoát 0 |
| 6 | Thêm các lệnh của `chay_btl2.py` vào bảng Cách chạy trong `README.md` | README có bốn dòng mới |
| 7 | Đưa bản đầu tiên lên `ban-ghep/` trên Drive; nhờ một bạn Windows làm bước 7 của B02 | `dung` thoát 0 trên ít nhất một máy Windows |

## Sprint 1

### B04. Từ điển v1.4

Vai A, làm cùng Claude. Đầu vào là mục 5.2 và mục 6 của đặc tả. Đầu ra là `docs/design/data-dictionary.md` v1.4.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Chép bản v1.3 vào `docs/archive/data-dictionary-2026-11-03-truoc-btl2.md`, thêm một dòng vào `docs/archive/README.md` | Có bản lưu |
| 2 | Mục 6: cột Mapping của QUIZ_ATTEMPT.Score và QUIZ_ATTEMPT.Passed ghi "Stored column, computed by triggers (BTL2, 2.2.2)"; câu đầu mục và dòng 1 của bảng các điểm đã chốt ở G0 ghi ngoại lệ này | Hai dòng đổi, ba thuộc tính dẫn xuất còn lại giữ "View" |
| 3 | Mục 9: thay bảng C01 đến C15 bằng bảng R01 đến R25 với cột Enforcement lấy từ mục 6 của đặc tả; giữ nguyên tên các cột của bảng | 25 dòng |
| 4 | Thêm dòng v1.4 vào Changelog và sửa dòng phiên bản đầu file | Có dòng v1.4 |
| 5 | Chạy năm chế độ của `tools/kiem_tra_nhat_quan.py`. Nếu `rang-buoc` hỏng vì mục 9 đã đổi thì sửa chế độ này để soát `docs/report/1-3-semantic-constraints-group.md` với bảng R01 đến R25, và sửa đoạn "Bẫy đã gặp" trong `CLAUDE.md` | Cả năm chế độ thoát 0 |
| 6 | Chạy `python3 tools/xuat_tu_dien_html.py` | Trang HTML có v1.4 |

### B05. 25 bảng và ràng buộc khai báo

Vai A. Đầu vào là `docs/mapping/schema-check.sql`, mục 5 và cột "Khai báo" của mục 6 trong đặc tả. Đầu ra là `btl2/sql/01-tables.sql`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết 25 CREATE TABLE theo thứ tự của `schema-check.sql`, kiểu theo 5.1, tên ràng buộc theo 5.4 | File chạy được |
| 2 | Thêm thay đổi của 5.2 (Score, Passed, UQ_QUIZ_ATTEMPT_R23_AttemptQuiz, FK_SELECTS_QUIZ_ATTEMPT_R23) và hành vi xóa theo D9 | Có đủ |
| 3 | Thêm các CHECK, UNIQUE của 5.3 và các ràng buộc khai báo của mục 6: R01, R02, R10, R12, R17, R18, R19, R23 và phần khai báo của R03, R04, R08, R14, R15. Mục lọc duy nhất viết trong CREATE TABLE; nếu SQL Server báo lỗi cú pháp thì viết CREATE UNIQUE INDEX ngay sau bảng đó | Có đủ |
| 4 | Chạy `python3 tools/chay_btl2.py dung` | Thoát 0 |
| 5 | Chạy `SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'dbo' AND TABLE_TYPE = 'BASE TABLE'` và đếm tương tự trong `INFORMATION_SCHEMA.COLUMNS` | 25 bảng, 137 cột (135 của BTL1 cộng Score và Passed) |

### B06. Test ràng buộc khai báo

Vai E. Đầu vào là mục 5.3, mục 6 và mục 10 của đặc tả. Đầu ra là `btl2/sql/tests/test-01-tables.sql`. Dữ liệu dùng khóa ở bảng 7.2.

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
| B07 | E | `09-data-1-accounts.sql` | USER_ACCOUNT, ADMINISTRATOR, INSTRUCTOR, LEARNER, INSTRUCTOR_APPLICATION | User 5 vừa là admin vừa là giảng viên; đơn của user 5 do admin khác quyết định |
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

Vai E. Đầu vào là mục 9.1, 9.2, 9.6 của đặc tả. Đầu ra là `btl2/app/server/`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Khởi tạo dự án Node trong `btl2/app/server` với `express`, `mssql`, `dotenv`; lệnh `npm run dev` chạy máy chủ ở cổng 3001 | Máy chủ chạy |
| 2 | `src/db.js`: một pool kết nối đọc `btl2/.env`; `GET /api/health` chạy `SELECT 1` | `curl localhost:3001/api/health` trả 200 |
| 3 | `src/errors.js`: hàm `toHttpError(err)` đổi lỗi `mssql` thành `{ status, body: { code, message } }` theo bảng 9.6, có bảng tên ràng buộc sang câu dễ hiểu | Có hàm |
| 4 | Test bằng `node --test`: số 51002 ra 400 giữ nguyên thông báo; số 2627 với tên UQ_ENROLLMENT_R10_LearnerCourse ra 409 với câu trong bảng; lỗi kết nối ra 503; lỗi lạ ra 500 không lộ chi tiết | 4 test PASS |
| 5 | Viết bốn route tra cứu `/api/lookups/...` ở 9.2 | `curl localhost:3001/api/lookups/categories` trả 7 danh mục |

### B13. Khung giao diện React

Vai D. Đầu vào là mục 9 của đặc tả. Đầu ra là `btl2/app/web/`.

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

Vai B. Đầu vào là mục 8.1 của đặc tả. Đầu ra là `06-proc-2-1.sql`, `tests/test-06-proc-2-1.sql`, `demo/demo-2-1.sql`.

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

Vai C. Đầu vào là mục 8.3 của đặc tả. Đầu ra là `vw_AttemptQuestionResult` trong `02-view-2-2-2.sql`, năm trigger trong `05-trigger-2-2-2.sql`, `tests/test-05-score.sql`, `demo/demo-2-2-2.sql`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết view; kiểm từng câu của ba lần làm ở 7.3 | Kết quả từng câu khớp đáp án đã chọn |
| 2 | Viết test: sau `dung`, ba lần làm của practice test khóa 1 có (Score, Passed) là (6, 1), (4, 0), (2, NULL); lần làm quiz thường có Passed NULL | Các case FAIL |
| 3 | Thêm một case cho mỗi dòng của bảng DML ở 8.3, so Score và Passed sau thao tác; thêm case UPDATE PassingScore từ 70 xuống 60 làm lần làm 4 điểm thành Passed 1; thêm case một câu DELETE xóa nhiều dòng SELECTS; thêm case `UPDATE QUIZ_ATTEMPT SET Score = 100` và case INSERT QUIZ_ATTEMPT kèm Score = 5, cả hai phải ra Score tính từ lựa chọn | Có case |
| 4 | Viết năm trigger theo thứ tự tính ở 8.3 | `test` 0 FAIL |
| 5 | Viết demo theo đoạn Demo của 8.3, mỗi bước SELECT Score, Passed trước và sau | Chạy hết |
| 6 | Ghi bảng DML của 8.3 và câu giải thích thứ tự Score trước Passed thành chú thích đầu file | Có |

### B23. Hai thủ tục truy vấn (mục 2.3)

Vai D. Đầu vào là mục 8.4 của đặc tả. Đầu ra là `07-proc-2-3.sql`, `tests/test-07-proc-2-3.sql`, `demo/demo-2-3.sql`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết test lỗi: mỗi số 52001 đến 52013 một case | Các case FAIL |
| 2 | Viết test kết quả cho usp_Course_Search: từ khóa `SQL` có khóa 1; CategoryID 1 (Development) trả các khóa thuộc danh mục con của nó; SortBy Title ASC đúng thứ tự; từ khóa `50%` và `O'Brien` không lỗi và không trả dòng sai | Có case |
| 3 | Viết test kết quả cho usp_Course_Statistics: MinEnrollments 3 trả đúng khóa 1, 2, 3; thêm MinAvgRating loại bớt đúng khóa; ToDate là ngày của một ghi danh thì ghi danh đó được đếm | Có case |
| 4 | Viết hai thủ tục | `test` 0 FAIL |
| 5 | Viết demo: ba lần gọi mỗi thủ tục với tham số khác nhau cho thấy WHERE, HAVING và ORDER BY tác động | Chạy hết |

### B24. Hai hàm (mục 2.4)

Vai E. Đầu vào là mục 8.5 của đặc tả. Đầu ra là `08-func-2-4.sql`, `tests/test-08-func-2-4.sql`, `demo/demo-2-4.sql`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết test cho fn_LearningStreakDays: học viên 10 tính đến 30/10/2026 ra 4; học viên 11 tính đến 23/10/2026 ra 1 và tính đến 30/10/2026 ra 0; LearnerID không tồn tại ra -1; AsOfDate NULL ra -2 | Các case FAIL |
| 2 | Viết test cho fn_EnrollmentCompletionCheck: lần ghi danh đủ điều kiện bắt đầu bằng `Eligible: `; lần ghi danh thiếu bắt đầu bằng `Not eligible: ` và nêu đúng module thiếu; lần ghi danh Withdrawn bắt đầu bằng `Not eligible: `; số không tồn tại bắt đầu bằng `Invalid input: ` | Các case FAIL |
| 3 | Viết hai hàm, mỗi hàm một con trỏ theo thuật toán ở 8.5 | `test` 0 FAIL |
| 4 | Viết demo gọi mỗi hàm với các trường hợp ở bước 1 và 2 | Chạy hết |
| 5 | Ghi lý do dùng con trỏ (8.5) thành chú thích trên mỗi hàm | Có |

### B25. API khóa học

Vai C. Đầu vào là mục 9.2, 9.6 của đặc tả và chữ ký ở mục 8.1, 8.4. Đầu ra là route `/api/courses` trong `btl2/app/server/src/`. Route nào xong thì B26 dùng được ngay, không chờ cả task.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết sáu route khóa học ở bảng 9.2, gồm `PATCH /api/courses/:id/status` đọc dòng hiện tại rồi gọi usp_Course_Update với đủ cột; mọi giá trị đi qua `request.input` với kiểu đúng | Có route |
| 2 | Từ khóa truyền `sql.NVarChar`; actorInstructorId và ownerInstructorId truyền `sql.Int` | Có |
| 3 | Thử bằng curl: `POST /api/courses` với Title `abc` trả 400 và code 51002; `DELETE /api/courses/1?actorId=` với chủ khóa 1 trả 400 và code 51032; `GET /api/courses?keyword=50%25` trả 200; `PATCH /api/courses/5/status` đổi khóa 5 sang Live với chủ khóa 5 trả 200 và Description của khóa 5 còn nguyên | Bốn lệnh cho kết quả đúng |
| 4 | Ghi bốn lệnh curl ở bước 3 vào `btl2/app/server/README.md` | Có |

### B32. API thống kê và hàm

Vai E. Đầu vào là mục 9.2, 9.6 của đặc tả và chữ ký ở mục 8.4, 8.5. Đầu ra là route thống kê và hai hàm trong `btl2/app/server/src/`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết ba route `/api/statistics/courses`, `/api/learners/:id/streak`, `/api/enrollments/:id/completion-check` theo bảng 9.2; mọi giá trị đi qua `request.input` | Có route |
| 2 | Ngày nhận dạng chuỗi `YYYY-MM-DD` và truyền `sql.Date` nguyên chuỗi | Có |
| 3 | Thử bằng curl: `GET /api/statistics/courses?minEnrollments=3` trả ba khóa; `GET /api/statistics/courses?from=2026-10-20&to=2026-10-10` trả 400 và code 52011; `GET /api/learners/10/streak?asOf=2026-10-30` trả 4 | Ba lệnh cho kết quả đúng |
| 4 | Ghi ba lệnh curl ở bước 3 vào `btl2/app/server/README.md` | Có |

## Sprint 4

### B26. Màn hình 3.1: form khóa học

Vai B. Đầu vào là mục 9.3 của đặc tả. Đầu ra là `btl2/app/web/src/pages/CourseFormModal.jsx` và ô "Acting as instructor" ở thanh trên cùng. Bước 1 đến 3 làm từ Sprint 3, chỉ cần B13 và route tra cứu của B12; bước 4, 5 cần B25.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Ô "Acting as instructor" ở thanh trên cùng, dùng chung cho 3.1 và 3.2; hộp thoại dùng chung cho thêm và sửa với các trường và điều khiển ở bảng 9.3 | Mở được từ trang Courses; chưa chọn Acting as thì nút ghi bị khóa |
| 2 | Ô Status chỉ liệt kê trạng thái được phép theo 8.1.3; Owner lấy từ Acting as, hiện chỉ đọc khi thêm | Đúng |
| 3 | Kiểm tra phía giao diện theo cột cuối bảng 9.3; cố ý tắt kiểm tra Title một lần để thấy thông báo 51002 của thủ tục hiện trong hộp thoại, rồi bật lại | Cả hai đường báo lỗi đều hiện đúng |
| 4 | Nút Delete hỏi xác nhận có ghi luật xóa; Acting as là chủ khóa 1, xóa khóa 1 hiện thông báo 51032; Acting as là giảng viên khác, xóa khóa 8 hiện 51034 | Đúng |
| 5 | Chụp ảnh ba trạng thái: thêm thành công, lỗi kiểm tra, lỗi thủ tục | Có ba ảnh |

### B27. Màn hình 3.2: danh sách khóa học

Vai D. Đầu vào là mục 9.4 của đặc tả. Đầu ra là `btl2/app/web/src/pages/CourseListPage.jsx`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Thanh lọc và bảng theo 9.4; mỗi lần đổi lọc hoặc bấm tiêu đề cột thì gọi lại API với sortBy, sortDir | Đổi lọc, đổi sắp xếp thấy dữ liệu đổi theo |
| 2 | Nút New course và Edit mở hộp thoại của B26; ô Status đổi nhanh trên dòng gọi `PATCH /api/courses/:id/status` | Đúng; đổi Status của một khóa có Description xong, mở Edit thấy Description còn nguyên |
| 3 | Nút Delete hỏi xác nhận, hiện thông báo của thủ tục khi bị chặn | Acting as là chủ khóa tương ứng: xóa khóa 8 được, xóa khóa 1 hiện 51032 |
| 4 | Mở hai tab, xóa một khóa ở tab này rồi sửa nó ở tab kia | Tab kia hiện 51020 và tải lại danh sách |
| 5 | Có trạng thái đang tải và trạng thái không có kết quả | Thấy cả hai |

### B28. Màn hình 3.3: thống kê và tiến độ học viên

Vai E. Đầu vào là mục 9.5 của đặc tả. Đầu ra là `btl2/app/web/src/pages/StatisticsPage.jsx`.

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

Cả nhóm, bắt đầu từ Sprint 2 chứ không dồn vào tuần cuối. Đầu ra là `docs/btl2/giai-thich/` với mười một file (năm cụm ràng buộc, năm mục phần 2, một trang câu hỏi chung) và hai buổi trình bày.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Sau Cổng 1, mỗi vai viết một trang cho cụm ràng buộc của mình: vế nào khai báo, vế nào trigger và vì sao (mục 6 của đặc tả), thao tác DML được kiểm. Vai A viết thêm trang câu hỏi chung: vì sao SQL Server (D1), vì sao Score lưu thành cột (D3), vì sao không cài bằng trigger những vế khai báo được, cách đổi chủ khóa | Đủ sáu file |
| 2 | Sau Cổng 3, người đứng tên mỗi mục phần 2 viết một trang: mục đích nghiệp vụ, đối tượng SQL và bảng liên quan, thao tác DML ảnh hưởng (với trigger), cách chạy demo, ba câu giảng viên có thể hỏi kèm câu trả lời | Đủ năm file |
| 3 | Hai buổi trình bày (sau Cổng 2 cho ràng buộc, trong Sprint 4 cho phần 2): mỗi người trình bày cụm và mục của vai mình dự phòng, vai chính sửa chỗ sai | Năm người đều đã trình bày cả hai buổi |
| 4 | Mỗi người tự chạy được mọi file demo trên máy mình | Năm người xác nhận |

### B31. Diễn tập demo

Cả nhóm. Đầu ra là `docs/btl2/kich-ban-demo.md`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Viết kịch bản theo thứ tự phiếu chấm: dựng database, đếm dòng, demo ràng buộc, 2.1, 2.2.1, 2.2.2, 2.3, 2.4, ba màn hình; mỗi phần ghi người trình bày và số phút | Có kịch bản |
| 2 | Diễn tập trọn kịch bản trên máy demo, bấm giờ | Xong trong thời lượng cho phép |
| 3 | Chuẩn bị máy demo và máy dự phòng đã chốt ở H3, cả hai dựng từ cùng một bản `ban-ghep/` | Cả hai máy chạy được ba màn hình |
| 4 | Diễn tập lần hai sau khi sửa | Không vấp |

### B33. Đóng gói và báo cáo BTL2

Vai A, cả nhóm gửi ảnh. Đầu vào là ảnh trong `docs/btl2/hinh/`, bằng chứng của B29 bước 2, câu trả lời H1, phần BTL2 (mục 5, 6) của `materials/SAMPLE.pdf`.

| Bước | Việc | Xong khi |
| --- | --- | --- |
| 1 | Đối chiếu ảnh trong `docs/btl2/hinh/` với từng dòng phiếu chấm; dòng nào thiếu ảnh thì giao vai giữ dòng đó chụp bổ sung | Mỗi dòng phiếu chấm có ít nhất một ảnh |
| 2 | Gói bài: `btl2/sql/`, `btl2/app/` (bỏ `node_modules` và `.env`), `tools/chay_btl2.py`, một README tiếng Anh ghi cách dựng và chạy | Có gói, giải nén ra chạy được `dung` trên một máy sạch |
| 3 | Nếu H1 xác nhận phải nộp báo cáo: viết tiếng Anh theo dàn mục 5, 6 của bài mẫu (tạo bảng và ảnh kết quả, dữ liệu mẫu, từng đối tượng phần 2 kèm lệnh gọi và ảnh kết quả, ảnh ba giao diện), theo luật văn phong của báo cáo BTL1. Không phải nộp thì bỏ bước này | Có bản báo cáo, hoặc ghi rõ "không phải nộp" vào Nhật ký |

## Quyết định cần chốt

| Mã | Câu hỏi | Hạn | Đề xuất | Trạng thái |
| --- | --- | --- | --- | --- |
| D1 đến D11 | Mười một quyết định ở mục 2 của đặc tả | Thứ Hai 2/11 (B01) | Như đặc tả | Chốt 1/11, như đề xuất |
| H1 | Hạn nộp, ngày demo, có phải nộp file hay báo cáo không, demo bao lâu và trên máy nào | Thứ Sáu 6/11 (gia hạn từ 2/11) | Hỏi giảng viên | Chưa có |
| H2 | Ai giữ vai nào, ai dự phòng cho ai | Thứ Sáu 6/11 (gia hạn từ 2/11) | Vai A là anh; dự phòng theo cột Dự phòng | Chưa chốt |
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
