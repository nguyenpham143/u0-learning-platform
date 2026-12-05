# Đặc tả Bài tập lớn 2 (Nhóm 5, Online Learning Platform)

Lập ngày 30/10/2026 từ đề `materials/Assignment 2.docx` (bản anh gửi, tên gốc "Introduction of Ass2.docx"). Sửa ngày 4/11/2026 theo review hai model ở [review-ke-hoach-2026-11-04.md](review-ke-hoach-2026-11-04.md); bản trước đó ở `docs/archive/dac-ta-btl2-2026-11-04-truoc-sua-theo-review.md`. Kế hoạch, phân công và tiến độ nằm ở [ke-hoach-btl2.md](ke-hoach-btl2.md).

**Sản phẩm:** cơ sở dữ liệu U0 chạy trên SQL Server 2022 (đủ 25 bảng, 25 ràng buộc ngữ nghĩa của mục 1.3, dữ liệu mẫu), chín đối tượng SQL của phần 2, và một ứng dụng web quản lý khóa học gồm ba màn hình gọi các đối tượng đó. Điểm chấm theo phiếu ở cuối đề, lúc demo và vấn đáp. Đề không nhắc tới báo cáo, nhưng phần BTL2 của bài mẫu 9 điểm có khoảng 30 trang báo cáo (mã, ảnh kết quả chạy, kịch bản thử trigger, ảnh giao diện). Có phải nộp báo cáo hay không còn chờ giảng viên (mục 12). Trong lúc chờ, mỗi task SQL và giao diện lưu ảnh kết quả vào `btl2/docs/hinh/` để dựng được báo cáo khi cần (task B33 của kế hoạch).

**Nguồn thiết kế:** `design/data-dictionary.md` vẫn là nguồn duy nhất cho tên bảng, tên cột, tập giá trị và ràng buộc tham gia. Đặc tả này chỉ thêm phần cài đặt vật lý và các quyết định riêng của BTL2. Mọi chỗ khác lược đồ BTL1 đều ghi ở mục 5.2 và phải đi kèm từ điển v1.4.

**Cách đọc:** người nhận một task trong kế hoạch chỉ cần đọc mục 2 (quyết định), mục 5 (quy ước chung) và mục của đặc tả mà task đó trỏ tới.

## 1. Đề đòi gì và mục nào trả lời

| Mục đề | Điểm | Đề đòi | Đặc tả |
| --- | --- | --- | --- |
| 1.1 Tạo bảng | 2 | Đủ bảng, kiểu dữ liệu đúng, khóa chính, khóa ngoại, ràng buộc dữ liệu và mọi ràng buộc ngữ nghĩa của BTL1. Ràng buộc khai báo được khi tạo bảng thì không cài bằng trigger | 5, 6 |
| 1.2 Dữ liệu mẫu | 1 | Mỗi bảng ít nhất 5 dòng, có nghĩa | 7 |
| 2.1 Thủ tục thêm, sửa, xóa | 1 | Một bảng. Kiểm tra mọi ràng buộc, thông báo lỗi nói rõ vấn đề. Nói rõ khi nào được xóa, khi nào không, và vì sao cần xóa | 8.1 |
| 2.2 Trigger | 1 | 2.2.1: một ràng buộc nghiệp vụ cần trigger, chỉ ra thao tác DML nào gây vi phạm. 2.2.2: một thuộc tính dẫn xuất, chỉ ra thao tác DML nào làm đổi giá trị; nếu A phụ thuộc thuộc tính dẫn xuất B thì tính B trước | 8.2, 8.3 |
| 2.3 Thủ tục truy vấn | 1 | Hai thủ tục chỉ có câu truy vấn, tham số dùng ở WHERE hoặc HAVING. Một cái nối từ hai bảng với WHERE và ORDER BY. Một cái nối từ hai bảng với hàm gộp, GROUP BY, HAVING, WHERE, ORDER BY. Ít nhất một cái lấy dữ liệu từ bảng của 2.1. Phiếu chấm ghi "> 2 bảng" nên cả hai nối từ ba bảng trở lên | 8.4 |
| 2.4 Hàm | 1 | Hai hàm có IF hoặc vòng lặp, dùng con trỏ, có câu truy vấn lấy dữ liệu để kiểm tra và tính toán, có tham số và kiểm tra tham số | 8.5 |
| 3.1 Màn hình thêm, sửa, xóa | 1 | Trên bảng của 2.1, mọi thao tác ghi gọi thủ tục 2.1 | 9.3 |
| 3.2 Màn hình danh sách | 1 | Danh sách lấy từ thủ tục 2.3, liên quan bảng của 2.1. Tìm kiếm, sắp xếp, lọc; sửa và xóa ngay trên danh sách; kiểm tra dữ liệu; thông báo lỗi cụ thể; điều khiển hợp lý | 9.4 |
| 3.3 Màn hình hàm hoặc thủ tục | 1 | Gọi thêm ít nhất một thủ tục 2.3 hoặc một hàm 2.4 | 9.5 |

Luật chung của đề: thành viên nào không viết ít nhất một mục của phần 2 (trigger, thủ tục hoặc hàm) thì không có điểm BTL2. Ứng dụng không nối CSDL thật thì mất cả phần 3. Các mức phạt và cách tránh ở mục 11.

## 2. Quyết định

Anh chốt cả mười một quyết định ngày 1/11/2026, đúng như phương án ở cột Chọn. Đổi một quyết định sau khi Sprint 1 bắt đầu thì phải sửa lại mọi mục ghi ở cột Ảnh hưởng.

| Mã | Quyết định | Chọn | Lý do | Ảnh hưởng | Trạng thái |
| --- | --- | --- | --- | --- | --- |
| D1 | Hệ quản trị | SQL Server 2022 bản Developer | Mục lọc duy nhất có điều kiện (filtered unique index) cài được ràng buộc 2, 3, 4, 14 ngay khi tạo bảng. Trigger chạy một lần mỗi câu lệnh với hai bảng inserted, deleted, nên kiểm được điều kiện "đúng một" sau khi chèn cả nhóm dòng. THROW cho số lỗi và thông báo riêng. Cái giá: trên macOS phải chạy qua Docker. Đổi sang MySQL 8 thì phải viết lại mục 3, 5.1, 5.5, mục 6 và mọi trigger (MySQL chỉ có trigger theo dòng) | 3, 5, 6, 8 | Chốt |
| D2 | Bảng của 2.1, 3.1, 3.2 | COURSE | Nhiều ràng buộc nhất, màn hình danh sách khóa học tự nhiên, luật xóa có lý do nghiệp vụ rõ (mục 8.1.4) | 8.1, 9 | Chốt |
| D3 | Thuộc tính dẫn xuất của 2.2.2 | QUIZ_ATTEMPT.Score, rồi QUIZ_ATTEMPT.Passed tính từ Score; cả hai lưu thành cột | Passed phụ thuộc Score, đúng tình huống đề nêu. Score phụ thuộc bốn bảng nên phần phân tích DML có nội dung. Quy tắc Q3 của BTL1 (không lưu cột dẫn xuất) được sửa riêng cho hai thuộc tính này ở từ điển v1.4; Age, AverageRating, ProgressPercentage vẫn tính khi truy vấn | 5.2, 8.3 | Chốt |
| D4 | Phạm vi của ràng buộc 6 | Điều kiện phải đúng suốt thời gian khóa ở In Review hoặc Live, không chỉ lúc gửi | Nếu chỉ kiểm lúc gửi thì xóa bài ngay sau khi gửi sẽ làm khóa đang duyệt mất điều kiện. 2.2.1 cũng đòi chỉ ra mọi thao tác có thể gây vi phạm | 8.2 | Chốt |
| D5 | Vế "chỉ giảng viên của khóa được chọn top answer" của ràng buộc 14 | Trigger lấy người đang thao tác từ `SESSION_CONTEXT(N'UserID')` | Lược đồ không có cột ghi ai chọn. Thêm cột là thêm quan hệ mới, kéo theo sửa EERD và lược đồ BTL1 vừa bảo vệ. Phương án khác: thêm cột TopAnswerMarkedByID trỏ tới INSTRUCTOR | 6 | Chốt |
| D6 | Ngôn ngữ thông báo lỗi và giao diện | Tiếng Anh | Trùng tên bảng, tên cột và báo cáo BTL1. Tên người có dấu tiếng Việt nên cột chữ dùng NVARCHAR | 5.1, 8, 9 | Chốt |
| D7 | Ứng dụng | Web. Máy chủ Node.js với Express và thư viện `mssql`; giao diện React dựng bằng Vite với bộ Ant Design | `mssql` viết bằng JavaScript nên chạy trên macOS và Windows mà không cần cài ODBC. Ant Design có sẵn bảng sắp xếp, ô chọn, lịch chọn ngày và kiểm tra form, đúng những thứ 3.2 chấm. Máy anh đã có Node 24 | 9 | Chốt |
| D8 | Khóa thay thế | `INT IDENTITY(1,1)`. Dữ liệu mẫu chèn khóa tường minh bằng `SET IDENTITY_INSERT` để test và demo gọi đúng số. Khóa riêng phần (ModuleNo, QuestionNo, OptionNo, ReplyNo, AttemptNo) do câu lệnh chèn tự cấp | Ứng dụng thêm khóa học không phải tự tìm số | 5.1, 7 | Chốt |
| D9 | Hành vi khóa ngoại khi xóa | NO ACTION, trừ bốn bảng chỉ phụ thuộc COURSE (COURSE_LEARNING_OUTCOME, COURSE_REQUIREMENT, TAGGED_WITH, TEACHES) dùng ON DELETE CASCADE | SQL Server từ chối khóa ngoại tạo nhiều đường cascade (lỗi 1785), mà SELECTS về được QUIZ qua hai đường. Bốn bảng kia chỉ có một đường nên cascade an toàn, và nhờ vậy usp_Course_Delete không vấp trigger của ràng buộc 3 | 5, 8.1 | Chốt |
| D10 | Dữ liệu mẫu và trigger | Dữ liệu mẫu chạy khi mọi ràng buộc và trigger đang bật | File dữ liệu chạy sạch là bằng chứng trigger không chặn nhầm nghiệp vụ hợp lệ. Tắt trigger để chèn thì dữ liệu có thể sai mà không ai biết | 7 | Chốt |
| D11 | Cách gom bài của năm người | Giữ Q4 của BTL1 (repo không dùng git). Mỗi người gửi file đúng tên ở mục 4 vào một thư mục Drive chung; người tích hợp chép vào repo, chạy `python3 tools/chay_btl2.py test` rồi báo kết quả | Không đổi cách làm việc giữa chừng | Kế hoạch | Thay bằng D13 ngày 29/11/2026 |
| D12 | Phong cách giao diện | Tham khảo cách bố trí, cách thao tác và phần nhìn của Udemy, hệ thống tham khảo của BTL1; không dùng logo, chữ thương hiệu, font hay ảnh của Udemy (thêm 29/11/2026) | Anh yêu cầu ngày 29/11/2026. Ứng dụng là phía giảng viên của một nền tảng theo cấu trúc Udemy nên người chấm nhận ra ngay sự nhất quán với BTL1 | 9.7, `btl2/app/web/src` | Chốt (anh duyệt bản nhìn và bảng thiết kế năm khung ngày 29/11/2026) |
| D13 | Cách gom bài của năm người (thay D11, thêm 29/11/2026) | Repo dùng git, remote là repo GitHub riêng tư `hcmut-database-system-hk261/group5-online-learning-platform`. Mỗi người làm trên nhánh riêng, chỉ sửa file của mình ở mục 4, rồi mở pull request; người tích hợp chạy `python3 tools/chay_btl2.py test` trước khi merge vào `main` | Anh quyết ngày 29/11/2026. Mỗi người lấy bản mới bằng `git pull` thay cho chép thư mục `ban-ghep/` trên Drive, và lịch sử từng file nằm sẵn trong git | Kế hoạch (Cách dùng kế hoạch, B02, B03), `.gitignore` | Chốt |

## 3. Môi trường

| Thành phần | macOS | Windows |
| --- | --- | --- |
| SQL Server 2022 Developer | OrbStack (`brew install --cask orbstack`, mở app một lần để cài xong), hoặc Docker Desktop bật "Use Rosetta for x86_64/amd64 emulation on Apple Silicon"; chạy image `mcr.microsoft.com/mssql/server:2022-latest` bằng lệnh dưới | Bộ cài Developer của Microsoft, chọn Custom thay vì Basic. Ở bước Database Engine Configuration chọn Mixed Mode và đặt mật khẩu sa. Cài xong mở SQL Server Configuration Manager, bật TCP/IP trong SQL Server Network Configuration, khởi động lại dịch vụ SQL Server |
| Công cụ viết truy vấn | VS Code với extension SQL Server (mssql) | SSMS hoặc VS Code |
| Dòng lệnh | go-sqlcmd (`brew install sqlcmd`) | go-sqlcmd (`winget install sqlcmd`). Bộ cài SQL Server có thể kèm sqlcmd bản ODBC cũ; `sqlcmd --version` in ra phiên bản 1.x là đúng go-sqlcmd, báo lỗi là đang gọi bản ODBC |
| Node.js | Bản 24 (máy anh đã có) | Bản 24 |
| Python | python3, chỉ để chạy `tools/chay_btl2.py` | python3 |

SQL Server không có bản cho macOS. Image của Microsoft chỉ có bản linux/amd64 (soát manifest ngày 1/11/2026: `2022-latest` là 16.0.4305.5, `2025-latest` là 17.0.5035.5), nên máy Mac chip Apple chạy nó qua Rosetta trong Docker; vì vậy lệnh dưới có `--platform linux/amd64`. OrbStack (`brew install --cask orbstack`) thay được Docker Desktop, nhẹ hơn và bật Rosetta sẵn; lệnh `docker` giữ nguyên.

Ba lệnh dưới đã chạy thật trên MacBook Air M4 ngày 4/11/2026 với OrbStack 2.2.5 và go-sqlcmd 1.10.0. Lệnh đầu nạp `btl2/.env` để có biến mật khẩu. Server sẵn sàng khoảng 10 giây sau khi container chạy; `SELECT @@VERSION` trả về 16.0.4305.5 Developer Edition, không cần cờ `-C`. Thử thêm trong một database tạm: mục lọc duy nhất chặn bằng lỗi 2601, trigger theo câu lệnh cho chèn cả nhóm dòng, THROW trả đúng số 50003, nên chạy qua Rosetta không làm mất tính năng nào mà D1 dựa vào.

```bash
set -a; source btl2/.env; set +a
docker run -d --name btl2-sql --platform linux/amd64 -e ACCEPT_EULA=Y -e MSSQL_SA_PASSWORD="$BTL2_DB_PASSWORD" -p 1433:1433 mcr.microsoft.com/mssql/server:2022-latest
SQLCMDPASSWORD="$BTL2_DB_PASSWORD" sqlcmd -S localhost,1433 -U sa -Q "SELECT @@VERSION"
```

Container giữ dữ liệu qua những lần tắt máy; mở lại thì chạy `docker start btl2-sql`.

Trên Windows, bản Developer cài kiểu Basic chỉ bật xác thực Windows và để TCP/IP tắt, nên đăng nhập sa và kết nối `localhost,1433` của ứng dụng đều hỏng; vì vậy phải cài Custom như bảng trên. Windows không cần dòng `source`: `tools/chay_btl2.py` và máy chủ Express tự đọc `btl2/.env`.

Thông tin kết nối nằm trong `btl2/.env`, mỗi máy một bản, không đưa lên repo (`.gitignore` đã chặn). `btl2/.env.example` chỉ ghi tên biến: `BTL2_DB_SERVER` (ví dụ `localhost,1433`), `BTL2_DB_NAME` (luôn là `U0Learning`), `BTL2_DB_USER`, `BTL2_DB_PASSWORD`. Mật khẩu SA của SQL Server phải dài ít nhất 8 ký tự và có đủ ba trong bốn loại: chữ hoa, chữ thường, số, ký hiệu.

Database tên `U0Learning`, tạo với `COLLATE SQL_Latin1_General_CP1_CI_AS` ghi thẳng trong `00-database.sql`. Đó là collation mặc định của image Docker; bộ cài Windows chọn collation server theo vùng của Windows nên có thể khác, và ghi rõ ở database làm mọi máy so sánh chữ giống nhau. Tùy chọn `RECURSIVE_TRIGGERS` để OFF và tùy chọn server `nested triggers` để bật; cả hai là mặc định và mục 8.3 dựa vào chúng.

Mục lọc có điều kiện (ràng buộc 2, 3, 4, 14) đòi `QUOTED_IDENTIFIER ON` cho mọi câu ghi lên bảng có mục lọc, nếu không SQL Server báo lỗi 1934. Thủ tục và trigger lại lưu thiết lập này từ lúc được tạo. go-sqlcmd luôn bật nó, nhưng sqlcmd bản ODBC mặc định tắt. Vì vậy mỗi file SQL mở đầu bằng `SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;` ngay sau ba dòng chú thích, và `chay_btl2.py` gọi sqlcmd với cờ `-I`.

## 4. Cấu trúc thư mục và thứ tự chạy

```
btl2/
├── .env.example
├── sql/
│   ├── 00-database.sql              xóa rồi tạo lại database U0Learning
│   ├── 01-tables.sql                25 bảng: kiểu, PK, FK, CHECK, UNIQUE, mục lọc có điều kiện
│   ├── 02-view-2-2-1.sql            vw_CoursePublicationCheck (vai A, B19)
│   ├── 02-view-2-2-2.sql            vw_AttemptQuestionResult (vai C, B22)
│   ├── 03-triggers-accounts.sql     cụm Tài khoản: ràng buộc 7, 16
│   ├── 03-triggers-courses.sql      cụm Khóa học: 3, 4, 5, 20
│   ├── 03-triggers-interaction.sql  cụm Tương tác: 13, 14, 25 và trigger giữ khóa của COURSE_QUESTION
│   ├── 03-triggers-learning.sql     cụm Học tập: 11, 21, 22 và ba trigger giữ khóa
│   ├── 03-triggers-quizzes.sql      cụm Quiz: 8, 9, 15, 24
│   ├── 04-trigger-2-2-1.sql         ràng buộc 6 (mục 2.2.1)
│   ├── 05-trigger-2-2-2.sql         Score và Passed (mục 2.2.2)
│   ├── 06-proc-2-1.sql              usp_Course_Insert, usp_Course_Update, usp_Course_Delete
│   ├── 07-proc-2-3.sql              usp_Course_Search, usp_Course_Statistics
│   ├── 08-func-2-4.sql              fn_LearningStreakDays, fn_EnrollmentCompletionCheck
│   ├── 09-data-1-accounts.sql       dữ liệu mẫu, chạy theo số thứ tự
│   ├── 09-data-2-courses.sql
│   ├── 09-data-3-quizzes.sql
│   ├── 09-data-4-learning.sql
│   ├── 09-data-5-attempts.sql
│   ├── 09-data-6-interaction.sql
│   ├── tests/                       test-00-harness.sql, rồi một file test cho mỗi file ở trên
│   └── demo/                        một file demo cho mỗi mục 2.1, 2.2.1, 2.2.2, 2.3, 2.4 và một file cho ràng buộc 1.3
└── app/
    ├── server/                      Express API (mục 9.2)
    └── web/                         React, Vite, Ant Design (mục 9.3 đến 9.5)
tools/chay_btl2.py                   dựng database, chạy test, đếm dòng
```

Script chạy theo thứ tự tên file. Dữ liệu mẫu đứng sau mọi trigger (D10). Thủ tục và hàm đứng trước dữ liệu nhưng không phụ thuộc dữ liệu. Mỗi file chỉ một người sửa; hai view của phần 2 vì vậy nằm ở hai file riêng.

Ảnh kết quả chạy và ảnh màn hình lưu ở `btl2/docs/hinh/`, tên theo dạng `Bnn-m-mo-ta.png` (số task, số thứ tự, vài chữ mô tả không dấu).

`tools/chay_btl2.py` gọi `sqlcmd` với cờ `-b` (dừng ở lỗi đầu tiên), cờ `-I` (bật QUOTED_IDENTIFIER, mục 3) và cờ `-C` (tin chứng chỉ của server cục bộ, phòng khi kết nối có mã hóa), lấy mật khẩu qua biến `SQLCMDPASSWORD` chứ không đặt trên dòng lệnh, và thoát mã 1 khi có lỗi, giống `kiem_tra_nhat_quan.py`.

| Chế độ | Việc |
| --- | --- |
| `dung` | Chạy `00` đến `09` trong `btl2/sql/` theo tên file |
| `test [file]` | Với mỗi file trong `tests/` (trừ harness), hoặc chỉ file được nêu tên: dựng lại database, nạp harness, chạy file; in tổng PASS và FAIL |
| `dem` | Đếm dòng của 25 bảng, báo bảng dưới 5 dòng; thoát mã 1 khi chưa đủ 25 bảng hoặc có bảng dưới 5 dòng |
| `demo <file>` | Chạy một file trong `demo/` và in kết quả |

## 5. Lược đồ vật lý

### 5.1 Kiểu dữ liệu

Tên bảng, tên cột, NULL hay NOT NULL và tập giá trị lấy nguyên từ từ điển và `btl1/mapping/schema-check.sql`. Chỉ kiểu dữ liệu đổi theo bảng sau.

| Kiểu ở BTL1 | Kiểu SQL Server | Cột | Lý do |
| --- | --- | --- | --- |
| INT (khóa thay thế) | `INT IDENTITY(1,1)` | UserID của USER_ACCOUNT, ApplicationID, CategoryID, TopicID, CourseID, PublicationReviewID, LessonID, QuizID, EnrollmentID, AttemptID, QuestionID, ReviewID | D8. UserID của ba bảng lớp con là khóa ngoại nên không IDENTITY |
| VARCHAR(n), chữ người viết | `NVARCHAR(n)` | Mọi Title, Subtitle, Name, FirstName, LastName, Headline, JobTitle, Language, PreferredLanguage, LearningGoal, LearningOutcome, Requirement, OptionText | Có dấu tiếng Việt |
| VARCHAR(n), mã máy | `VARCHAR(n)` | Email, PasswordHash, ResourceURL, EmployeeCode, mọi cột Status, Level, ContentType, QuizType, QuestionType, Decision, CompletionStatus | Chỉ chữ ASCII |
| TEXT | `NVARCHAR(MAX)` | Description, Biography, Notes, Feedback, Prompt, Explanation, Body, Comment | TEXT đã lỗi thời |
| TIMESTAMP | `DATETIME2(0)` | Mọi cột kết thúc bằng At | Trong SQL Server, TIMESTAMP là rowversion chứ không phải ngày giờ |
| BOOLEAN | `BIT` | Mọi cột bắt đầu bằng Is | SQL Server không có BOOLEAN |
| DATE, SMALLINT, DECIMAL(2,1) | Giữ nguyên | DateOfBirth; các cột No, DisplayOrder, Points; Rating | |

### 5.2 Khác lược đồ BTL1

| Bảng | Thay đổi | Lý do | Từ điển v1.4 |
| --- | --- | --- | --- |
| QUIZ_ATTEMPT | Thêm `Score INT NOT NULL` mặc định 0, `CHECK (Score >= 0)`; thêm `Passed BIT NULL` | D3 | Mục 6 ghi Score và Passed lưu thành cột, trigger tính |
| QUIZ_ATTEMPT | Thêm `UNIQUE (AttemptID, QuizID)` | Để SELECTS trỏ khóa ngoại ghép, cài ràng buộc 23 bằng khai báo | Mục 9 |
| SELECTS | Khóa ngoại tới QUIZ_ATTEMPT thành `(AttemptID, QuizID)` | Như trên | Mục 9 |
| 12 bảng có khóa thay thế | IDENTITY | D8 | Không ghi (chi tiết vật lý) |

`btl1/mapping/schema-check.sql` giữ nguyên làm lược đồ của BTL1, vì chế độ `luoc-do` của `kiem_tra_nhat_quan.py` dựng nó trên SQLite.

### 5.3 Ràng buộc dữ liệu

Rubric 1.1 chấm "Ràng buộc", không chỉ ràng buộc ngữ nghĩa. Ngoài các CHECK tập giá trị đã có trong `schema-check.sql` và các ràng buộc ở mục 6, `01-tables.sql` khai báo thêm những ràng buộc sau. Đặc tả này là nơi duy nhất ghi chúng. CHECK cho qua khi biểu thức ra UNKNOWN, nên vế nào so sánh một cột được NULL phải ghi kèm `IS NOT NULL` cho cột đó (bài học của B06: R18 và R19 từng thiếu).

| Bảng | Tên | Điều kiện |
| --- | --- | --- |
| USER_ACCOUNT | CK_USER_ACCOUNT_Email | `Email LIKE '%_@_%._%' AND Email NOT LIKE '% %'` |
| USER_ACCOUNT | CK_USER_ACCOUNT_DateOfBirth | `DateOfBirth < CAST(CreatedAt AS DATE)` |
| CATEGORY | CK_CATEGORY_NotOwnParent | `ParentCategoryID IS NULL OR ParentCategoryID <> CategoryID` |
| COURSE | CK_COURSE_TitleNotBlank | `LEN(TRIM(Title)) > 0` |
| COURSE | CK_COURSE_PublishedAt | `PublishedAt IS NULL OR PublishedAt >= CreatedAt` |
| COURSE | CK_COURSE_LivePublishedAt | `(Status IN ('Live', 'Unpublished') AND PublishedAt IS NOT NULL) OR (Status NOT IN ('Live', 'Unpublished') AND PublishedAt IS NULL)`: PublishedAt có giá trị khi và chỉ khi khóa đã Live, để ràng buộc 5 không lọt khi Status được đổi bằng tay (từ điển v1.8, thêm 1/12/2026 ở B29, anh duyệt) |
| MODULE | UQ_MODULE_Order | `UNIQUE (CourseID, DisplayOrder)` |
| MODULE, LESSON, QUIZ | CK_MODULE_DisplayOrder và tương tự | `DisplayOrder > 0` |
| MODULE, QUIZ_QUESTION, QUESTION_REPLY | CK_MODULE_ModuleNo, CK_QUIZ_QUESTION_QuestionNo, CK_QUESTION_REPLY_ReplyNo | `ModuleNo > 0`, `QuestionNo > 0`, `ReplyNo > 0`: từ điển ghi ba khóa riêng phần này là số nguyên dương (thêm 1/12/2026 ở B29; OptionNo đã có CK_ANSWER_OPTION_R08_MaxFive) |
| LESSON | CK_LESSON_Duration | `DurationMinutes >= 0` (từ điển cho phép 0) |
| QUIZ_QUESTION | CK_QUIZ_QUESTION_Points | `Points > 0` |
| ANSWER_OPTION | CK_ANSWER_OPTION_R08_MaxFive | `OptionNo BETWEEN 1 AND 5`. Cùng khóa chính (QuizID, QuestionNo, OptionNo), nó cài trọn vế "tối đa 5 lựa chọn" của ràng buộc 8 (mục 6) |
| ENROLLMENT | CK_ENROLLMENT_Completed | `(Status = 'Completed' AND CompletedAt IS NOT NULL AND CompletedAt >= EnrolledAt) OR (Status <> 'Completed' AND CompletedAt IS NULL)` (ứng viên C30 của từ điển) |
| LESSON_PROGRESS | CK_LESSON_PROGRESS_Completed | Cùng dạng với ENROLLMENT, theo CompletionStatus |
| LESSON_PROGRESS | CK_LESSON_PROGRESS_Position | `LastPositionSeconds >= 0` |
| QUIZ_ATTEMPT | CK_QUIZ_ATTEMPT_Times | `SubmittedAt IS NULL OR SubmittedAt >= StartedAt` |
| QUIZ_ATTEMPT | CK_QUIZ_ATTEMPT_AttemptNo, UQ_QUIZ_ATTEMPT_No | `AttemptNo > 0`; `UNIQUE (EnrollmentID, QuizID, AttemptNo)` |
| COURSE_REVIEW | CK_COURSE_REVIEW_UpdatedAt | `UpdatedAt IS NULL OR UpdatedAt >= CreatedAt` |

### 5.4 Quy ước đặt tên và số lỗi

Ràng buộc của mục 1.3 gọi theo số của báo cáo, viết R01 đến R25 để khỏi lẫn với mã C01 đến C15 cũ trong từ điển.

| Loại | Mẫu | Ví dụ |
| --- | --- | --- |
| Khóa chính | PK_BẢNG | PK_COURSE |
| Khóa ngoại | FK_BẢNG_BẢNGĐÍCH, thêm vai trò khi có | FK_INSTRUCTOR_APPLICATION_ADMINISTRATOR_Decider |
| UNIQUE | UQ_BẢNG_NộiDung | UQ_ENROLLMENT_R10_LearnerCourse |
| CHECK | CK_BẢNG_NộiDung | CK_QUIZ_R19_PracticeTestFields |
| Mục lọc duy nhất | UX_BẢNG_NộiDung | UX_TEACHES_R03_OneOwner |
| DEFAULT | DF_BẢNG_Cột | DF_QUIZ_ATTEMPT_Score |
| View | vw_NộiDung | vw_CoursePublicationCheck |
| Trigger | trg_BẢNG_NộiDung, có Rnn nếu cài ràng buộc 1.3 | trg_TEACHES_R03_OwnerRequired |
| Thủ tục | usp_Bảng_Việc | usp_Course_Insert |
| Hàm | fn_NộiDung | fn_LearningStreakDays |

| Số lỗi | Dùng cho | Thông báo bắt đầu bằng |
| --- | --- | --- |
| 50001 đến 50025 | Trigger cài ràng buộc Rnn, số lỗi là 50000 cộng nn | `Rnn: ` |
| 50099 | Bốn trigger giữ khóa (mục 6) | `R21 to R25: ` cho LESSON, QUIZ, ENROLLMENT; `R13, R14, R25: ` cho COURSE_QUESTION |
| 51001 đến 51099 | Ba thủ tục của 2.1 | Không tiền tố |
| 52001 đến 52099 | Hai thủ tục của 2.3 | Không tiền tố |

Ràng buộc khai báo vi phạm thì SQL Server tự báo lỗi 547 (CHECK, FOREIGN KEY) hoặc 2601, 2627 (UNIQUE) kèm tên ràng buộc; máy chủ ứng dụng đổi tên đó thành câu dễ hiểu (mục 9.6). Hàm không THROW được nên báo lỗi bằng giá trị trả về (mục 8.5).

### 5.5 Mẫu viết trigger và thủ tục

Trigger nào cũng theo năm luật. Dùng AFTER. Xử lý theo tập, vì một câu UPDATE có thể chạm nhiều dòng. Không dùng con trỏ. Không ROLLBACK trong trigger mà chỉ THROW, vì trigger chạy với XACT_ABORT nên giao dịch tự hủy. Thông báo nêu dòng vi phạm đầu tiên kèm số liệu cụ thể.

```sql
CREATE OR ALTER TRIGGER dbo.trg_TEACHES_R03_OwnerRequired ON dbo.TEACHES AFTER UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @CourseID INT;
    SELECT TOP (1) @CourseID = d.CourseID
    FROM deleted AS d
    WHERE EXISTS (SELECT 1 FROM dbo.COURSE AS c WHERE c.CourseID = d.CourseID)
      AND NOT EXISTS (SELECT 1 FROM dbo.TEACHES AS t WHERE t.CourseID = d.CourseID AND t.IsOwner = 1);
    IF @CourseID IS NOT NULL
    BEGIN
        DECLARE @Msg NVARCHAR(2048) = CONCAT(N'R03: Course ', @CourseID, N' would have no owner. To change the owner, set the new owner and clear the old one in a single UPDATE.');
        THROW 50003, @Msg, 1;
    END
END;
```

Thủ tục ghi dữ liệu theo khung: `SET NOCOUNT ON; SET XACT_ABORT ON;`, kiểm tra hết tham số và THROW trước khi mở giao dịch, rồi `BEGIN TRY BEGIN TRANSACTION ... COMMIT END TRY BEGIN CATCH IF @@TRANCOUNT > 0 ROLLBACK; THROW; END CATCH`. Tham số chữ khai báo `NVARCHAR(4000)` dù cột ngắn hơn, vì tham số `NVARCHAR(120)` sẽ cắt im lặng chuỗi dài hơn và thủ tục không bao giờ thấy lỗi độ dài.

## 6. Cài 25 ràng buộc của mục 1.3

Văn bản của từng ràng buộc ở `btl1/report/1-3-semantic-constraints-group.md`. Tám ràng buộc cài trọn bằng khai báo (1, 2, 10, 12, 17, 18, 19, 23). Sáu ràng buộc cài một phần bằng khai báo, phần còn lại bằng trigger (3, 4, 5, 8, 14, 15). Mười một ràng buộc chỉ cài được bằng trigger. Ràng buộc 5 vào nhóm chia đôi từ v1.8 của từ điển, khi CHECK CK_COURSE_LivePublishedAt được thêm để giữ dấu PublishedAt.

Nguyên tắc chia: vế nào khai báo được (CHECK, UNIQUE, mục lọc có điều kiện, khóa ngoại) thì khai báo, đúng lưu ý của đề; trigger chỉ giữ phần còn lại. Ràng buộc 23 khai báo được vì SELECTS đã có QuizID trong khóa chính, chỉ cần thêm UNIQUE (AttemptID, QuizID) ở QUIZ_ATTEMPT để trỏ khóa ngoại ghép. Ràng buộc 21, 22, 24, 25 cùng dạng "hai đường tới một khóa học", nhưng muốn khai báo thì phải thêm cột CourseID dư vào bảng con, làm lệch lược đồ BTL1, nên dùng trigger.

Vế "ít nhất một" của ràng buộc 4 và 8 kiểm được vì trigger SQL Server chạy sau cả câu lệnh: dữ liệu mẫu và thủ tục chèn mọi topic của một khóa, mọi lựa chọn của một câu hỏi, trong một câu INSERT. Ràng buộc 3 dính hai bảng tham chiếu vòng nhau nên khác: usp_Course_Insert thêm COURSE và dòng TEACHES chủ trong cùng giao dịch, trigger chặn mọi thao tác làm khóa mất chủ, và khóa chỉ rời Draft khi đã có chủ.

Đổi chủ khóa (ràng buộc 3) hay đổi topic chính (ràng buộc 4) phải làm trong một câu UPDATE chạm cả hai dòng, ví dụ `UPDATE dbo.TEACHES SET IsOwner = CASE WHEN InstructorID = @New THEN 1 ELSE 0 END WHERE CourseID = @C AND InstructorID IN (@Old, @New);` với @New đã có dòng TEACHES của khóa. Tách thành hai câu thì thứ tự nào cũng bị chặn: đặt chủ mới trước vi phạm UX_TEACHES_R03_OneOwner (lỗi 2601), bỏ chủ cũ trước vi phạm trg_TEACHES_R03_OwnerRequired. SQL Server kiểm mục lọc duy nhất sau cả câu lệnh nên câu gộp đi qua. Ứng dụng không có chức năng đổi chủ; đây là câu trả lời khi vấn đáp và là một case ExpectOk của B15.

| R | Nội dung ngắn | Cách cài | Đối tượng | Thao tác được kiểm | Cụm |
| --- | --- | --- | --- | --- | --- |
| 1 | Admin không quyết định đơn của chính mình | CHECK | CK_INSTRUCTOR_APPLICATION_R01_NotSelfDecided: `DeciderID IS NULL OR DeciderID <> ApplicantID` | INSERT, UPDATE | Khai báo |
| 2 | Tối đa một đơn Pending mỗi tài khoản | Mục lọc duy nhất | UX_INSTRUCTOR_APPLICATION_R02_OnePending trên (ApplicantID) với `WHERE Status = 'Pending'` | INSERT, UPDATE | Khai báo |
| 3 | Mỗi khóa đúng một chủ | Mục lọc cho "nhiều nhất một", trigger cho "ít nhất một" | UX_TEACHES_R03_OneOwner trên (CourseID) với `WHERE IsOwner = 1`; trg_TEACHES_R03_OwnerRequired; trg_COURSE_R03_OwnerBeforeSubmit | UPDATE, DELETE trên TEACHES khi COURSE còn tồn tại; INSERT COURSE với Status khác Draft (lúc đó khóa chưa thể có chủ, nên khóa chỉ được thêm ở Draft) và UPDATE Status của COURSE sang khác Draft | Khóa học |
| 4 | Có topic thì đúng một topic chính | Mục lọc cho "nhiều nhất một", trigger cho "ít nhất một" | UX_TAGGED_WITH_R04_OnePrimary trên (CourseID) với `WHERE IsPrimary = 1`; trg_TAGGED_WITH_R04_PrimaryRequired | INSERT, UPDATE, DELETE trên TAGGED_WITH; khóa còn ít nhất một topic thì phải có đúng một topic chính | Khóa học |
| 5 | Không đổi topic sau khi khóa đã Live | Trigger, kèm CHECK CK_COURSE_LivePublishedAt (mục 5.3) giữ cho dấu PublishedAt luôn đúng | trg_TAGGED_WITH_R05_LockedAfterLive; trg_COURSE_R05_KeepPublishedAt | INSERT, UPDATE, DELETE trên TAGGED_WITH của khóa có PublishedAt khác NULL (đã từng Live); UPDATE COURSE làm PublishedAt đã có giá trị thành NULL hoặc đổi ngày (từ 2/12/2026, từ điển v1.10), nên khóa đã Live không thể về Draft để sửa topic | Khóa học |
| 6 | Điều kiện gửi duyệt | Trigger, là mục 2.2.1 | Mục 8.2 | Mục 8.2 | 2.2.1 |
| 7 | Admin không duyệt khóa mình dạy | Trigger | trg_PUBLICATION_REVIEW_R07_ReviewerNotTeaching; trg_TEACHES_R07_NotReviewer | INSERT, UPDATE ReviewerID hoặc CourseID trên PUBLICATION_REVIEW; INSERT, UPDATE trên TEACHES khi giảng viên đó đã duyệt một lần gửi của khóa | Tài khoản |
| 8 | Tối đa 5 lựa chọn; Multiple Choice đúng một đáp án đúng; Multiple Selection ít nhất hai | Khóa chính và CHECK cho "tối đa 5", trigger cho số đáp án đúng | Khai báo: PK_ANSWER_OPTION (QuizID, QuestionNo, OptionNo) và CK_ANSWER_OPTION_R08_MaxFive (mục 5.3). Trigger: trg_ANSWER_OPTION_R08_OptionRules; trg_QUIZ_QUESTION_R08_TypeChange | Khai báo: INSERT, UPDATE OptionNo. Trigger: INSERT, UPDATE IsCorrect hoặc cột khóa (chuyển lựa chọn sang câu hỏi khác), DELETE trên ANSWER_OPTION; UPDATE QuestionType. Trigger chỉ kiểm số đáp án đúng theo QuestionType, ở câu hỏi đã có ít nhất một lựa chọn, giữ tham gia bán phần của HAS_OPTION như ghi chú C09 của từ điển | Quiz |
| 9 | Câu Multiple Choice chỉ chọn một lựa chọn trong một lần làm | Trigger | trg_SELECTS_R09_SingleChoice; trg_QUIZ_QUESTION_R09_TypeChange | INSERT, UPDATE trên SELECTS; UPDATE QuestionType sang Multiple Choice khi đã có lần làm chọn nhiều | Quiz |
| 10 | Một học viên một lần ghi danh mỗi khóa | UNIQUE | UQ_ENROLLMENT_R10_LearnerCourse (LearnerID, CourseID) | INSERT, UPDATE | Khai báo |
| 11 | Chỉ đánh giá khi đã bắt đầu học | Trigger | trg_COURSE_REVIEW_R11_Started; trg_LESSON_PROGRESS_R11_KeepStarted | INSERT, UPDATE EnrollmentID trên COURSE_REVIEW; DELETE dòng LESSON_PROGRESS cuối cùng của lần ghi danh đã có đánh giá, hoặc UPDATE chuyển nó sang lần ghi danh khác | Học tập |
| 12 | Rating thuộc chín mức | CHECK | CK_COURSE_REVIEW_R12_Rating (đã có trong schema-check.sql, đổi tên) | INSERT, UPDATE | Khai báo |
| 13 | Người trả lời là học viên của khóa hoặc giảng viên hiển thị | Trigger | trg_QUESTION_REPLY_R13_AuthorEligible | INSERT, UPDATE AuthorID hoặc QuestionID (chuyển câu trả lời sang câu hỏi khác tính như viết lại ở đó). Chỉ kiểm lúc viết, như ghi chú C15 của từ điển. Câu hỏi không đổi khóa (hàng giữ khóa cuối bảng) | Tương tác |
| 14 | Mỗi câu hỏi tối đa một top answer; chỉ giảng viên của khóa được chọn | Mục lọc cho vế đầu, trigger cho vế sau | UX_QUESTION_REPLY_R14_OneTop trên (QuestionID) với `WHERE IsTopAnswer = 1`; trg_QUESTION_REPLY_R14_MarkedByInstructor | INSERT có IsTopAnswer = 1, UPDATE IsTopAnswer từ 0 sang 1 và UPDATE QuestionID chuyển một top answer sang câu hỏi khác: `SESSION_CONTEXT(N'UserID')` phải là InstructorID của một dòng TEACHES cùng khóa (D5) | Tương tác |
| 15 | DisplayOrder không trùng giữa LESSON và QUIZ trong một module | UNIQUE trong từng bảng, trigger giữa hai bảng | UQ_LESSON_R15_Order, UQ_QUIZ_R15_Order trên (CourseID, ModuleNo, DisplayOrder); trg_LESSON_R15_OrderVsQuiz; trg_QUIZ_R15_OrderVsLesson | INSERT, UPDATE | Quiz |
| 16 | Giảng viên phải có đơn Approved | Trigger | trg_INSTRUCTOR_R16_Approved; trg_INSTRUCTOR_APPLICATION_R16_KeepApproved | INSERT, UPDATE UserID trên INSTRUCTOR; UPDATE Status, ApplicantID và DELETE trên INSTRUCTOR_APPLICATION nếu làm giảng viên mất đơn Approved cuối cùng | Tài khoản |
| 17 | Trạng thái đơn khớp DecisionAt và người quyết định | CHECK | CK_INSTRUCTOR_APPLICATION_R17_Decision: `(Status = 'Pending' AND DecisionAt IS NULL AND DeciderID IS NULL) OR (Status IN ('Approved','Rejected') AND DecisionAt IS NOT NULL AND DeciderID IS NOT NULL AND DecisionAt > SubmittedAt)` | INSERT, UPDATE | Khai báo |
| 18 | Lần duyệt chưa xử lý thì chưa có người duyệt | CHECK | CK_PUBLICATION_REVIEW_R18_Processed: `(Decision IS NULL AND ReviewerID IS NULL AND ReviewedAt IS NULL) OR (Decision IS NOT NULL AND ReviewerID IS NOT NULL AND ReviewedAt IS NOT NULL AND ReviewedAt > SubmittedAt)` | INSERT, UPDATE | Khai báo |
| 19 | Trường của practice test | CHECK | CK_QUIZ_R19_PracticeTestFields: `(QuizType = 'Quiz' AND PassingScore IS NULL AND TimeLimitMinutes IS NULL) OR (QuizType = 'Practice Test' AND PassingScore IS NOT NULL AND TimeLimitMinutes IS NOT NULL AND PassingScore BETWEEN 0 AND 100 AND TimeLimitMinutes > 0)` | INSERT, UPDATE | Khai báo |
| 20 | Khóa Live khi lần duyệt gần nhất là Approved | Trigger | trg_COURSE_R20_LiveNeedsApproval; trg_PUBLICATION_REVIEW_R20_KeepApproval | INSERT hoặc UPDATE COURSE làm Status thành Live; INSERT, UPDATE, DELETE trên PUBLICATION_REVIEW của khóa đang Live. Lần gần nhất là SubmittedAt lớn nhất, hòa thì PublicationReviewID lớn nhất | Khóa học |
| 21 | Bài trong LESSON_PROGRESS thuộc khóa của lần ghi danh | Trigger | trg_LESSON_PROGRESS_R21_SameCourse | INSERT, UPDATE | Học tập |
| 22 | Quiz của lần làm thuộc khóa đã ghi danh | Trigger | trg_QUIZ_ATTEMPT_R22_SameCourse | INSERT, UPDATE | Học tập |
| 23 | Lựa chọn được chọn thuộc quiz của lần làm | Khóa ngoại ghép | UQ_QUIZ_ATTEMPT_R23_AttemptQuiz (AttemptID, QuizID); FK_SELECTS_QUIZ_ATTEMPT_R23 (AttemptID, QuizID) | INSERT, UPDATE | Khai báo |
| 24 | Bài liên quan của câu hỏi quiz cùng khóa với quiz | Trigger | trg_QUIZ_QUESTION_R24_RelatedLesson | INSERT, UPDATE RelatedLessonID, QuizID | Quiz |
| 25 | Bài mà câu hỏi Q&A nhắc tới cùng khóa với lần ghi danh | Trigger | trg_COURSE_QUESTION_R25_SameCourse | INSERT, UPDATE LessonID, EnrollmentID | Tương tác |
| 21 đến 25, phía còn lại | Không chuyển bài, quiz, lần ghi danh sang khóa khác | Trigger, lỗi 50099 | trg_LESSON_KeepCourse, trg_QUIZ_KeepCourse, trg_ENROLLMENT_KeepCourse | UPDATE CourseID của LESSON, QUIZ, ENROLLMENT; UPDATE LearnerID của ENROLLMENT. Chuyển giữa các module của cùng một khóa vẫn được | Học tập |
| 13, 14, 25, phía câu hỏi | Không chuyển câu hỏi Q&A sang khóa khác | Trigger, lỗi 50099 | trg_COURSE_QUESTION_KeepCourse | UPDATE EnrollmentID của COURSE_QUESTION sang lần ghi danh của khóa khác, vì các câu trả lời con sẽ theo sang khóa mà người viết hay người chọn top answer không thuộc về. Đổi sang lần ghi danh khác cùng khóa vẫn được (từ 2/12/2026, từ điển v1.10) | Tương tác |

## 7. Dữ liệu mẫu

### 7.1 Luật

Mọi ngày giờ nằm trong khoảng 1/9/2026 đến 31/10/2026 và viết cố định, không dùng `GETDATE()`, để test và demo cho cùng kết quả mỗi lần dựng lại. Mốc cuối nằm trước mọi ngày chạy thật, nên dòng do thủ tục ghi bằng thời điểm hiện tại (CreatedAt của khóa mới, SubmittedAt của lần gửi lại) luôn mới hơn dữ liệu mẫu. Nội dung khóa học viết tiếng Anh, tên người có dấu tiếng Việt viết dạng `N'...'`. Email dùng tên miền `example.com`. PasswordHash là chuỗi giả theo dạng bcrypt (`$2b$12$` cộng 53 ký tự), không phải mật khẩu thật. Khóa thay thế chèn tường minh theo bảng 7.2 (D8). Mọi topic của một khóa chèn trong một câu INSERT, mọi lựa chọn của một câu hỏi cũng vậy (mục 6). Khóa học đi đúng vòng đời thật: chèn ở Draft, thêm nội dung và topic, sửa sang In Review kèm một PUBLICATION_REVIEW chưa xử lý, sửa lần duyệt thành Approved, rồi sửa khóa sang Live kèm PublishedAt. Thứ tự chèn trong một file theo trigger, không theo thứ tự dòng của bảng 7.2: ở 09-data-1, INSTRUCTOR_APPLICATION (kèm đơn Approved) chèn trước INSTRUCTOR vì ràng buộc 16; ở 09-data-2, TEACHES chủ chèn trước khi khóa rời Draft vì ràng buộc 3. Dữ liệu sai cố ý không nằm ở đây mà ở `tests/`.

### 7.2 Số dòng và khóa

| Bảng | Tối thiểu | Khóa dành sẵn | File |
| --- | --- | --- | --- |
| USER_ACCOUNT | 18 | UserID 1 đến 18 | 09-data-1 |
| ADMINISTRATOR | 5 | 1 đến 5 | 09-data-1 |
| INSTRUCTOR | 5 | 5 đến 9 (5 vừa là admin vừa là giảng viên) | 09-data-1 |
| LEARNER | 10 | 9 đến 18 (9 vừa là giảng viên vừa là học viên) | 09-data-1 |
| INSTRUCTOR_APPLICATION | 9 | 1 đến 9: một đơn Approved cho mỗi giảng viên 5 đến 9; user 6 có thêm một đơn Rejected trước đó; user 10, 11 bị Rejected; user 12 đang Pending | 09-data-1 |
| CATEGORY | 7 | 1, 2 cấp trên (Development, Business); 3 đến 7 cấp dưới (Web Development, Data Science, Databases, Mobile Development, Project Management) | 09-data-2 |
| TOPIC | 10 | 1 đến 10 | 09-data-2 |
| COURSE | 8 | 1 đến 8, theo bảng 7.3 | 09-data-2 |
| COURSE_LEARNING_OUTCOME | 28 | Ít nhất 4 cho mỗi khóa 1 đến 7; khóa 8 chỉ có 2 | 09-data-2 |
| COURSE_REQUIREMENT | 8 | | 09-data-2 |
| TAGGED_WITH | 14 | Mỗi khóa 1 đến 3 topic, đúng một topic chính | 09-data-2 |
| TEACHES | 10 | Mỗi khóa một chủ; user 5 đồng giảng dạy khóa 3; user 9 đồng giảng dạy khóa 2 | 09-data-2 |
| PUBLICATION_REVIEW | 10 | 1 đến 10 | 09-data-2 |
| MODULE | 16 | ModuleNo đánh từ 1 trong từng khóa | 09-data-2 |
| LESSON | 40 | 1 đến 40 trở lên; mỗi khóa 1 đến 7 ít nhất 5 bài và 15 phút video | 09-data-2 |
| QUIZ | 8 | 1 đến 8 trở lên; ít nhất 3 practice test | 09-data-3 |
| QUIZ_QUESTION | 20 | QuestionNo đánh từ 1 trong từng quiz | 09-data-3 |
| ANSWER_OPTION | 70 | OptionNo 1 đến 5 | 09-data-3 |
| ENROLLMENT | 17 | 1 đến 17: khóa 1 đến 5 lần lượt có 6, 5, 3, 1, 2 ghi danh; chỉ vào khóa Live hoặc đã từng Live | 09-data-4 |
| LESSON_PROGRESS | 60 | | 09-data-4 |
| COURSE_REVIEW | 10 | Một dòng ẩn (Hidden) | 09-data-4 |
| QUIZ_ATTEMPT | 12 | 1 đến 12 trở lên; không chèn Score, Passed (trigger tính) | 09-data-5 |
| SELECTS | 35 | | 09-data-5 |
| COURSE_QUESTION | 6 | 1 đến 6 | 09-data-6 |
| QUESTION_REPLY | 9 | Ít nhất hai top answer, chèn sau `sp_set_session_context` với UserID của giảng viên khóa đó | 09-data-6 |

### 7.3 Dữ liệu demo cần có

| Cần cho | Dữ liệu |
| --- | --- |
| Tám khóa học | Khóa 1 SQL Server for Beginners (Live, 6 ghi danh, rating cao, có practice test). Khóa 2 Python Data Analysis (Live, 5 ghi danh). Khóa 3 React Web Apps (Live, 3 ghi danh, từng Needs Fixes rồi Approved). Khóa 4 Agile with Scrum (Live, 1 ghi danh). Khóa 5 Node.js REST APIs (Unpublished, đã từng Live, 2 ghi danh). Khóa 6 Machine Learning Basics (In Review). Khóa 7 Mobile Apps with Flutter (Needs Fixes, nội dung nay đã đủ điều kiện). Khóa 8 Intro to Project Management (Draft, 3 bài, 2 learning outcome, không ghi danh) |
| 2.1 | Chủ khóa 8 xóa khóa 8 thành công; giảng viên khác xóa khóa 8 bị chặn (51034); chủ khóa 1 xóa khóa 1 bị chặn vì có ghi danh (51032); chủ khóa 7 xóa khóa 7 bị chặn vì đã có hồ sơ duyệt (51033); một giảng viên không dạy khóa 1 sửa khóa 1 bị chặn (51012); sửa khóa 6 bị chặn vì đang In Review (51021); khóa 5 chuyển Unpublished sang Live được |
| 2.2.1 | Gửi duyệt khóa 8 bị chặn (thiếu bài, thiếu outcome); gửi lại khóa 7 thành công. Khóa 4 đang Live có đúng 5 bài và 16 phút video, trong đó có một bài Video 5 phút, để demo xóa bài và đổi Video thành Article bị chặn. Bài dùng để demo xóa (bài 24 trong `09-data-2-courses.sql`) không được dòng nào trỏ tới: không LESSON_PROGRESS, không QUIZ_QUESTION.RelatedLessonID, không COURSE_QUESTION.LessonID; nếu có, khóa ngoại chặn trước và demo ra lỗi 547 thay vì 50006 |
| 2.2.2 | Practice test của khóa 1 có PassingScore 70 và bốn câu với Points 1, 1, 2, 2. Một lần làm đạt 6 điểm (Passed 1), một lần đạt 4 điểm (66,7%, Passed 0), một lần chưa nộp đã chọn đúng hai câu đầu (Score 2, Passed NULL). Lần làm quiz thường có Passed NULL |
| 2.3 | Khóa 1 đến 5 có số ghi danh và rating khác nhau để HAVING loại bớt thấy được; ghi danh rải từ tháng 9 đến tháng 10 để lọc theo ngày thấy được |
| 2.4 | Học viên 10 hoàn thành bài vào các ngày 26, 27, 28, 29/10/2026 (chuỗi 4 ngày tính đến 30/10). Học viên 11 hoàn thành vào 20, 21 rồi 23/10 (chuỗi gãy). Một lần ghi danh khóa 1 đủ điều kiện hoàn thành, một lần thiếu hai bài và trượt practice test, một lần Withdrawn |
| Ràng buộc 7 | User 5 là admin và đồng giảng dạy khóa 3, nên không được duyệt khóa 3 |

## 8. Phần 2

### 8.1 Thủ tục thêm, sửa, xóa COURSE (mục 2.1)

#### 8.1.1 Chữ ký

```sql
CREATE OR ALTER PROCEDURE dbo.usp_Course_Insert
    @Title NVARCHAR(4000), @Subtitle NVARCHAR(4000) = NULL, @Description NVARCHAR(MAX) = NULL,
    @Level VARCHAR(50) = NULL, @Language NVARCHAR(4000), @CategoryID INT,
    @OwnerInstructorID INT, @NewCourseID INT OUTPUT;

CREATE OR ALTER PROCEDURE dbo.usp_Course_Update
    @CourseID INT, @ActorInstructorID INT, @Title NVARCHAR(4000), @Subtitle NVARCHAR(4000) = NULL,
    @Description NVARCHAR(MAX) = NULL, @Level VARCHAR(50) = NULL, @Language NVARCHAR(4000),
    @CategoryID INT, @Status VARCHAR(50);

CREATE OR ALTER PROCEDURE dbo.usp_Course_Delete @CourseID INT, @ActorInstructorID INT;
```

usp_Course_Insert tạo khóa ở Draft với CreatedAt là thời điểm hiện tại, và thêm dòng TEACHES (IsOwner 1, IsVisible 1) cho người tạo trong cùng giao dịch. usp_Course_Update ghi đè mọi cột được truyền; cột cho phép NULL nhận NULL thì xóa giá trị.

Bảy kiểm tra chung của Insert và Update (51001 đến 51007) nằm trong một thủ tục phụ `usp_Course_CheckFields`, để hai thủ tục luôn áp cùng một luật (thêm 30/11/2026 ở B21). Thủ tục phụ cũng làm sạch giá trị trước khi lưu: Title và Language cắt khoảng trắng hai đầu, và 51002, 51008 tính trên bản đã cắt; Subtitle hay Description chỉ có khoảng trắng thì lưu NULL; Level và Status lưu theo đúng cách viết hoa của tập giá trị dù người gọi viết khác. Gọi Update với Status trùng giá trị hiện tại không phải là đổi trạng thái, nên giảng viên đồng dạy làm được và không sinh PUBLICATION_REVIEW. Tham số bắt buộc nào là NULL thì thủ tục báo riêng là thiếu tham số đó (ví dụ `Course category is required. Choose a subcategory.`) thay vì in `(none)` trong thông báo; Language rỗng và Language quá dài cũng tách thành hai câu (sửa 1/12/2026 ở B29, vì đề đòi thông báo nói rõ vấn đề).

@ActorInstructorID là giảng viên đang thao tác. Ứng dụng không có đăng nhập vì đề không đòi; nó lấy giảng viên này từ ô "Acting as instructor" (mục 9.3) và gửi kèm mọi lệnh sửa, xóa. Luật quyền: giảng viên nào dạy khóa (có dòng TEACHES) thì sửa được nội dung; chỉ chủ khóa được đổi Status và được xóa. Bài mẫu 9 điểm cũng kiểm quyền sở hữu ở thủ tục sửa và xóa. Khi @ActorInstructorID là NULL, Update báo `An acting instructor is required to edit course {id}.` (51012), còn Delete báo 51034 như với người không phải chủ (sửa 1/12/2026 ở B29).

#### 8.1.2 Kiểm tra và thông báo

Kiểm theo thứ tự trong bảng, dừng ở lỗi đầu tiên. Trong thông báo, phần trong ngoặc nhọn thay bằng giá trị thật.

| Số lỗi | Thủ tục | Điều kiện lỗi | Thông báo |
| --- | --- | --- | --- |
| 51020 | Update | CourseID NULL; CourseID không tồn tại | `Course ID is required.`; `Course {id} does not exist.` |
| 51012 | Update | @ActorInstructorID NULL; không có dòng TEACHES của khóa | `An acting instructor is required to edit course {id}.`; `Instructor {actor} does not teach course {id}.` |
| 51021 | Update | Khóa đang In Review | `Course {id} is in review and cannot be edited until an administrator decides.` |
| 51001 | Insert, Update | Title NULL hoặc chỉ có khoảng trắng | `Course title is required.` |
| 51002 | Insert, Update | Title sau khi cắt khoảng trắng ngắn hơn 5 hoặc dài hơn 120 ký tự | `Course title must be 5 to 120 characters (got {n}).` |
| 51003 | Insert, Update | Subtitle dài hơn 160 ký tự | `Course subtitle must be at most 160 characters (got {n}).` |
| 51004 | Insert, Update | Level khác NULL và ngoài tập giá trị | `Level '{v}' is not valid. Use Beginner, Intermediate, Expert or All Levels.` |
| 51005 | Insert, Update | Language NULL hoặc rỗng; dài hơn 40 ký tự | `Course language is required.`; `Course language must be at most 40 characters (got {n}).` |
| 51006 | Insert, Update | CategoryID NULL; không tồn tại | `Course category is required. Choose a subcategory.`; `Category {id} does not exist.` |
| 51007 | Insert, Update | Danh mục là cấp trên (ứng viên C29 của từ điển) | `Category '{name}' is a top-level category. Choose one of its subcategories.` |
| 51010 | Insert | OwnerInstructorID NULL; không có trong INSTRUCTOR | `Course owner is required.`; `User {id} is not an instructor.` |
| 51011 | Insert | Tài khoản giảng viên không Active | `Instructor {id} cannot create courses while the account is {status}.` |
| 51008 | Insert, Update | Chủ khóa đã có khóa khác cùng tiêu đề (không phân biệt hoa thường) | `Instructor {id} already owns a course titled '{title}'.` |
| 51022 | Update | Status NULL; ngoài tập giá trị | `Course status is required.`; `Status '{v}' is not valid. Use Draft, In Review, Needs Fixes, Live or Unpublished.` |
| 51013 | Update | Status khác giá trị hiện tại mà người thao tác không phải chủ khóa | `Only the owner of course {id} can change its status.` |
| 51023 | Update | Chuyển trạng thái không có trong bảng 8.1.3 | `Course {id} cannot move from {old} to {new}. Allowed: {list}.` |

Lỗi của trigger (ràng buộc 3, 6, 20) đi xuyên qua thủ tục nhờ `THROW;` trong khối CATCH, nên ứng dụng nhận đúng số lỗi 5000n.

#### 8.1.3 Chuyển trạng thái qua usp_Course_Update

| Từ | Sang được | Thủ tục làm thêm |
| --- | --- | --- |
| Draft | Draft, In Review | Sang In Review: thêm PUBLICATION_REVIEW mới (SubmittedAt hiện tại, Decision, ReviewerID, ReviewedAt rỗng) |
| Needs Fixes | Needs Fixes, In Review | Như trên (gửi lại) |
| In Review | Không sửa được (51021) | |
| Live | Live, Unpublished | |
| Unpublished | Unpublished, Live | Trigger R20 kiểm lần duyệt gần nhất là Approved; PublishedAt giữ ngày Live đầu tiên |

Sang Live từ Draft, Needs Fixes hay In Review chỉ xảy ra khi admin duyệt; việc đó ngoài phạm vi ứng dụng, dữ liệu mẫu làm bằng câu UPDATE.

#### 8.1.4 Khi nào được xóa

Kiểm theo thứ tự trong bảng, dừng ở lỗi đầu tiên. Hai lý do nghiệp vụ (có học viên, có hồ sơ duyệt) đứng trước trạng thái để thông báo nói đúng lý do gốc. Theo luồng của thủ tục, khóa rời Draft luôn kèm một PUBLICATION_REVIEW, nên 51031 chỉ bắt dòng sửa thẳng không qua thủ tục; test của nó thêm một khóa Draft có chủ rồi đổi sang Unpublished bằng câu UPDATE trong giao dịch của case (từ 2/12/2026 trigger R03 không cho INSERT thẳng một khóa khác Draft).

| Số lỗi | Điều kiện chặn | Thông báo | Dữ liệu mẫu chạm tới |
| --- | --- | --- | --- |
| 51030 | CourseID NULL; không tồn tại | `Course ID is required.`; `Course {id} does not exist.` | Khóa NULL; khóa 99 |
| 51034 | @ActorInstructorID không phải chủ khóa | `Only the owner of course {id} can delete it.` | Giảng viên khác xóa khóa 8 |
| 51032 | Có ENROLLMENT | `Course {id} has {n} enrollments. A course with learners cannot be deleted.` | Khóa 1 đến 5 |
| 51033 | Có PUBLICATION_REVIEW | `Course {id} has {n} publication reviews in its history and cannot be deleted.` | Khóa 6, 7 |
| 51031 | Status khác Draft | `Course {id} is {status}. Only Draft courses can be deleted; unpublish a Live course instead.` | Chỉ trong test |

Mục đích: giảng viên dọn khóa nháp bỏ dở hoặc tạo nhầm, để danh mục và bảng quản lý không đầy khóa rác. Khóa đã có học viên giữ lịch sử học tập, đánh giá và hỏi đáp của người khác; khóa đã gửi duyệt giữ hồ sơ duyệt của admin. Hai loại này không được xóa; giảng viên chuyển khóa Live sang Unpublished để gỡ khỏi danh mục mà vẫn giữ dữ liệu. Đây cũng là cách Udemy làm.

Khi được xóa, thủ tục xóa trong một giao dịch theo thứ tự: ANSWER_OPTION, QUIZ_QUESTION, QUIZ, LESSON, MODULE của khóa, rồi COURSE. Bốn bảng COURSE_LEARNING_OUTCOME, COURSE_REQUIREMENT, TAGGED_WITH, TEACHES tự xóa theo (D9). Khóa Draft chưa có ghi danh nên không có dữ liệu học tập nào phải xóa.

### 8.2 Trigger ràng buộc 6 (mục 2.2.1)

Ràng buộc: khóa gửi duyệt phải có ít nhất 5 LESSON trong các MODULE của nó, tổng DurationMinutes của các bài Video ít nhất 15, và ít nhất 4 LearningOutcome. Theo D4, điều kiện này phải đúng suốt thời gian khóa có Status là In Review hoặc Live.

View `vw_CoursePublicationCheck(CourseID, LessonCount, VideoMinutes, OutcomeCount, MeetsRequirements)` tính một lần cho mọi trigger dưới đây. Thông báo chung: `R06: Course {id} '{title}' does not meet the publication requirements: {n} lessons (minimum 5), {m} video minutes (minimum 15), {k} learning outcomes (minimum 4).`

| Bảng | Thao tác | Vì sao có thể vi phạm | Trigger |
| --- | --- | --- | --- |
| COURSE | UPDATE Status sang In Review hoặc Live; INSERT với Status đó | Khóa chưa đủ điều kiện mà vào trạng thái cần điều kiện | trg_COURSE_R06_PublicationRequirements (AFTER INSERT, UPDATE) |
| PUBLICATION_REVIEW | INSERT; UPDATE CourseID | Gửi duyệt khóa chưa đủ điều kiện, hoặc chuyển một lần gửi sang khóa chưa đủ điều kiện (thêm 27/11/2026 ở B19) | trg_PUBLICATION_REVIEW_R06_PublicationRequirements (AFTER INSERT, UPDATE) |
| LESSON | DELETE | Khóa đang In Review hoặc Live tụt dưới 5 bài hoặc dưới 15 phút video | trg_LESSON_R06_PublicationRequirements (AFTER UPDATE, DELETE) |
| LESSON | UPDATE DurationMinutes, ContentType, CourseID, ModuleNo | Giảm phút video, đổi Video thành Article, chuyển bài đi | Như trên |
| COURSE_LEARNING_OUTCOME | DELETE, UPDATE | Tụt dưới 4 outcome | trg_COURSE_LEARNING_OUTCOME_R06_PublicationRequirements |

Không cần kiểm: INSERT LESSON và INSERT outcome chỉ làm số tăng; DELETE MODULE bị khóa ngoại chặn khi module còn bài; UPDATE các cột khác của COURSE không đổi ba con số.

Demo: gửi duyệt khóa 8 bị chặn với đủ ba con số trong thông báo; thêm bài và outcome cho khóa 8 rồi gửi lại thành công; gửi lại khóa 7 thành công; xóa một bài của khóa 4 bị chặn; đổi bài Video 5 phút của khóa 4 thành Article bị chặn vì tụt còn 11 phút.

### 8.3 Trigger tính Score và Passed (mục 2.2.2)

Công thức theo mục 6 của từ điển. Score là tổng Points của các câu hỏi mà tập lựa chọn đã chọn trong lần làm trùng khớp tập lựa chọn có IsCorrect = 1; câu không chọn gì được 0 điểm. Passed chỉ có giá trị khi quiz là Practice Test và lần làm đã nộp (SubmittedAt khác NULL): bằng 1 khi `100 * Score >= PassingScore * TổngPoints`, ngược lại bằng 0. Quiz thường, lần làm chưa nộp, hoặc quiz chưa có câu hỏi nào thì Passed là NULL.

View `vw_AttemptQuestionResult(AttemptID, QuizID, QuestionNo, Points, IsCorrectlyAnswered)` tính từng câu của từng lần làm; các trigger Score chỉ cộng từ view này cho các lần làm bị ảnh hưởng.

Passed phụ thuộc Score nên Score phải tính trước. Thứ tự đó do cấu trúc trigger bảo đảm: trigger trên SELECTS, ANSWER_OPTION, QUIZ_QUESTION chỉ ghi Score; câu UPDATE Score đó kích hoạt trigger lồng trg_QUIZ_ATTEMPT_ScorePassed. Trigger này làm hai bước theo đúng thứ tự B trước A: tính lại Score của các dòng bị chạm từ view (ra đúng giá trị vừa ghi), rồi tính Passed từ Score đó. Câu INSERT QUIZ_ATTEMPT và mọi câu UPDATE QUIZ_ATTEMPT, kể cả câu ghi tay Score hay Passed, cũng đi qua trigger này, nên hai cột không bao giờ giữ giá trị nhập tay và Passed không bao giờ tính từ điểm giả. `RECURSIVE_TRIGGERS OFF` làm câu ghi Score, Passed bên trong trigger không kích hoạt lại chính nó. Trigger này chạy ở mọi câu UPDATE, không lọc theo cột, nên Passed vẫn được tính lại khi trigger khác ghi Score mà giá trị không đổi, ví dụ khi chỉ tổng điểm của quiz thay đổi.

Ba trigger trên ANSWER_OPTION, QUIZ_QUESTION và QUIZ_ATTEMPT chạy ở mọi câu UPDATE chứ không lọc bằng `UPDATE()` theo cột, và mọi trigger tính lại cho các lần làm lấy từ cả inserted lẫn deleted (thêm 30/11/2026). Lý do là đổi khóa cũng làm đổi giá trị dẫn xuất, và chạy thử trong một giao dịch rồi hủy cho thấy R08, R24 và khóa ngoại đều cho ba câu sau đi qua. Câu thứ nhất chỉ đổi QuestionNo để chuyển một lựa chọn đúng chưa ai chọn sang câu hỏi khác, không chạm IsCorrect, nên tập đáp án đúng của cả hai câu đổi. Câu thứ hai chuyển một câu hỏi chưa có lựa chọn sang quiz khác, làm đổi tổng điểm của cả hai quiz. Câu thứ ba ghi tay Passed, cột sẽ giữ giá trị giả nếu trigger chỉ chạy khi Score, SubmittedAt hoặc QuizID đổi. Cách này giống quyết định ngày 28/11 cho R08: trg_ANSWER_OPTION_R08_OptionRules cũng kiểm mọi UPDATE.

| Bảng | Thao tác | Ảnh hưởng | Trigger |
| --- | --- | --- | --- |
| SELECTS | INSERT, UPDATE, DELETE | Score của lần làm ở cả dòng mới lẫn dòng cũ (UPDATE AttemptID chuyển lựa chọn giữa hai lần làm), kéo theo Passed | trg_SELECTS_Score |
| ANSWER_OPTION | INSERT (thêm đáp án đúng làm câu từng đúng thành sai), UPDATE IsCorrect, UPDATE cột khóa (chuyển lựa chọn sang câu hỏi khác, kể cả lựa chọn đúng chưa ai chọn), DELETE | Score của mọi lần làm ở quiz cũ và quiz mới | trg_ANSWER_OPTION_Score |
| QUIZ_QUESTION | INSERT, DELETE (đổi tổng điểm), UPDATE Points, UPDATE cột khóa (chuyển câu hỏi chưa có lựa chọn sang quiz khác) | Score và tổng điểm của quiz cũ và quiz mới, kéo theo Passed | trg_QUIZ_QUESTION_Score |
| QUIZ_ATTEMPT | INSERT; mọi UPDATE, gồm câu ghi tay Score hay Passed, đổi SubmittedAt, đổi QuizID | Score của chính dòng đó, tính lại từ view và ghi đè giá trị nhập tay, rồi Passed tính từ Score đó | trg_QUIZ_ATTEMPT_ScorePassed |
| QUIZ | UPDATE PassingScore, QuizType | Passed của mọi lần làm quiz đó | trg_QUIZ_Passed |

DELETE trên QUIZ_ATTEMPT không cần xử lý vì dòng chứa giá trị dẫn xuất đã mất.

Demo: chọn thêm một đáp án làm Score đổi; đổi IsCorrect của một lựa chọn làm Score mọi lần làm đổi theo; hạ PassingScore từ 70 xuống 60 làm lần làm 4 điểm thành Passed 1; nộp lần làm đang dở làm Passed từ NULL thành giá trị; ghi tay Score = 100 cho một lần làm thì Score trở về giá trị tính; ghi tay Passed = 1 cho lần làm 4 điểm thì Passed trở về 0; một câu UPDATE chạm nhiều dòng SELECTS cho kết quả đúng.

### 8.4 Thủ tục truy vấn (mục 2.3)

```sql
CREATE OR ALTER PROCEDURE dbo.usp_Course_Search
    @Keyword NVARCHAR(4000) = NULL, @CategoryID INT = NULL, @Level VARCHAR(50) = NULL,
    @Status VARCHAR(50) = NULL, @SortBy VARCHAR(20) = 'CreatedAt', @SortDir VARCHAR(20) = 'DESC';

CREATE OR ALTER PROCEDURE dbo.usp_Course_Statistics
    @CategoryID INT = NULL, @FromDate DATE = NULL, @ToDate DATE = NULL,
    @MinEnrollments INT = 1, @MinAvgRating DECIMAL(38,2) = NULL;
```

usp_Course_Search là nguồn của màn hình 3.2. Nó nối COURSE, CATEGORY (danh mục của khóa), CATEGORY lần nữa (danh mục cấp trên, LEFT JOIN), TEACHES (dòng chủ) và USER_ACCOUNT (tên chủ khóa). WHERE gồm bốn điều kiện tùy chọn: từ khóa có trong Title hoặc Subtitle; CategoryID là danh mục của khóa hoặc danh mục cấp trên của nó; Level; Status. Ký tự `%`, `_`, `[` trong từ khóa được thoát trước khi đưa vào LIKE. @Keyword là NVARCHAR(4000) như mọi tham số chữ khác, để từ khóa dài không bị cắt im lặng rồi tìm ra khóa chỉ chứa phần đầu của nó (trước là NVARCHAR(100); sửa 5/12/2026 theo bài soát mục 2.3 của vai D). Từ khóa dài hơn 1000 ký tự trả về danh sách rỗng mà không chạy LIKE: cột dài nhất được tìm là Subtitle 160 ký tự, và LIKE từ chối mẫu dài hơn 4000 ký tự bằng lỗi 8152. ORDER BY theo @SortBy (Title, CreatedAt, PublishedAt, Level, Status) và @SortDir (ASC, DESC), cột phụ là CourseID. Cột trả về: CourseID, Title, Subtitle, Level, Language, Status, CategoryID, CategoryName, ParentCategoryName, OwnerID, OwnerName, CreatedAt, PublishedAt.

Cách viết ORDER BY: ASC hay DESC không truyền bằng tham số được, và một biểu thức CASE gộp cột chữ với cột ngày sẽ lỗi đổi kiểu. Vì vậy mỗi cặp cột và chiều là một biểu thức riêng, không dùng SQL động:

```sql
ORDER BY
    CASE WHEN @SortBy = 'Title'       AND @SortDir = 'ASC'  THEN c.Title       END ASC,
    CASE WHEN @SortBy = 'Title'       AND @SortDir = 'DESC' THEN c.Title       END DESC,
    CASE WHEN @SortBy = 'CreatedAt'   AND @SortDir = 'ASC'  THEN c.CreatedAt   END ASC,
    CASE WHEN @SortBy = 'CreatedAt'   AND @SortDir = 'DESC' THEN c.CreatedAt   END DESC,
    -- same pattern for PublishedAt, Level, Status
    c.CourseID;
```

usp_Course_Statistics là nguồn của màn hình 3.3 và là nơi tính COURSE.AverageRating. Nó nối COURSE, CATEGORY, ENROLLMENT và COURSE_REVIEW (LEFT JOIN, chỉ đánh giá Visible; quan hệ 1:1 với ENROLLMENT nên không nhân dòng). WHERE: khóa Live hoặc Unpublished; EnrolledAt từ @FromDate đến hết ngày @ToDate; danh mục như usp_Course_Search. GROUP BY khóa. HAVING: số ghi danh ít nhất @MinEnrollments, và nếu @MinAvgRating khác NULL thì điểm trung bình ít nhất bằng nó; điểm trung bình đem so là bản làm tròn một chữ số như cột AverageRating, để khóa hiện 4.8 qua được mức 4.8 (sửa 1/12/2026 ở B29). ORDER BY điểm trung bình đã làm tròn giảm dần (NULL cuối), số ghi danh giảm dần, Title, CourseID; sắp theo bản làm tròn để hai khóa cùng hiện 4.8 xếp theo số ghi danh (sửa 2/12/2026 theo lượt rà soát), CourseID tách hòa khi hai khóa của hai giảng viên trùng Title (sửa 3/12/2026, mã L2). Vế @ToDate so ngày của EnrolledAt với @ToDate thay cho cộng một ngày, để @ToDate 9999-12-31 không tràn DATETIME2 (sửa 3/12/2026, mã L4). @MinAvgRating là DECIMAL(38,2), rộng hơn hẳn khoảng 1.0 đến 5.0 nó cho phép, để giá trị ngoài khoảng tới được phép kiểm 52013: với DECIMAL(2,1) trước đây, số 10 dừng ở lỗi đổi kiểu 8114 và 5.01 bị làm tròn thành 5.0 rồi được nhận (sửa 5/12/2026 theo bài soát mục 2.3 của vai D). Cột trả về: CourseID, Title, CategoryName, Status, EnrollmentCount, CompletedCount, CompletionRate (phần trăm, một chữ số thập phân), ReviewCount, AverageRating (một chữ số thập phân).

Thêm 30/11/2026 ở B23. `@SortDir` khai báo VARCHAR(20) chứ không phải VARCHAR(4), vì tham số 4 ký tự sẽ cắt im lặng `DESCENDING` thành `DESC` và nhận giá trị sai. `@SortBy`, `@SortDir` nhận NULL thì dùng mặc định; `@MinEnrollments` nhận NULL thì là 1, nhận 0 thì cho kết quả như 1 vì ENROLLMENT nối bằng INNER JOIN. Từ khóa rỗng hoặc chỉ có khoảng trắng không lọc; ký tự `\` cũng được thoát cùng `%`, `_`, `[`. usp_Course_Search nối TEACHES và USER_ACCOUNT bằng LEFT JOIN, để một khóa Draft chưa có dòng chủ vẫn hiện với OwnerID rỗng. usp_Course_Statistics làm SQL Server in cảnh báo "Null value is eliminated by an aggregate": đó là các lần ghi danh chưa có đánh giá Visible mà COUNT và AVG phải bỏ qua, không phải lỗi.

| Số lỗi | Thủ tục | Điều kiện | Thông báo |
| --- | --- | --- | --- |
| 52001 | Search | @SortBy ngoài năm giá trị | `SortBy must be one of Title, CreatedAt, PublishedAt, Level, Status.` |
| 52002 | Search | @SortDir khác ASC, DESC | `SortDir must be ASC or DESC.` |
| 52003 | Search | @Level ngoài tập giá trị | Như 51004 |
| 52004 | Search | @Status ngoài tập giá trị | `Status '{v}' is not valid. Use Draft, In Review, Needs Fixes, Live or Unpublished.` |
| 52005 | Cả hai | @CategoryID không tồn tại | `Category {id} does not exist.` |
| 52011 | Statistics | @FromDate sau @ToDate | `FromDate {from} is after ToDate {to}.` |
| 52012 | Statistics | @MinEnrollments âm | `MinEnrollments cannot be negative.` |
| 52013 | Statistics | @MinAvgRating ngoài 1.0 đến 5.0 | `MinAvgRating must be between 1.0 and 5.0.` |

### 8.5 Hàm (mục 2.4)

SQL Server không cho THROW trong hàm, nên hàm kiểm tra tham số và báo lỗi bằng giá trị trả về đã quy ước dưới đây. Màn hình 3.3 đổi giá trị đó thành thông báo.

```sql
CREATE OR ALTER FUNCTION dbo.fn_LearningStreakDays (@LearnerID INT, @AsOfDate DATE) RETURNS INT;
CREATE OR ALTER FUNCTION dbo.fn_EnrollmentCompletionCheck (@EnrollmentID INT) RETURNS NVARCHAR(1000);
```

**fn_LearningStreakDays** trả số ngày liên tiếp gần nhất, tính đến @AsOfDate, mà học viên hoàn thành ít nhất một bài. Trả -1 khi @LearnerID NULL hoặc không có trong LEARNER, -2 khi @AsOfDate NULL. Con trỏ duyệt các ngày khác nhau có LESSON_PROGRESS Completed của học viên (qua mọi lần ghi danh), từ @AsOfDate lùi về, giảm dần. Ngày đầu tiên đọc được cũ hơn @AsOfDate trừ 1 thì chuỗi đã gãy, trả 0 (chưa học hôm nay thì chuỗi của hôm qua vẫn còn). Ngược lại đếm khi ngày kế tiếp đúng bằng ngày trước trừ 1, gặp chỗ hở thì dừng. Con trỏ có lý do ở đây: bài toán là so từng ngày với ngày liền trước, một câu SUM hay COUNT không làm được.

**fn_EnrollmentCompletionCheck** cho biết lần ghi danh đã đủ điều kiện chuyển Completed chưa, và nếu chưa thì thiếu gì ở module nào. Kết quả bắt đầu bằng một trong ba tiền tố để màn hình tô màu. `Invalid input: ` khi @EnrollmentID NULL hoặc không tồn tại. `Not eligible: ` khi lần ghi danh Withdrawn, khi khóa không có bài nào, hoặc khi còn thiếu, kèm từng module thiếu theo dạng `Module {DisplayOrder} '{Title}': {done}/{total} lessons, {passed}/{tests} practice tests passed; `. `Eligible: ` kèm tổng số bài và practice test đã qua. Con trỏ duyệt MODULE của khóa theo DisplayOrder; mỗi vòng đếm bài, bài Completed của lần ghi danh này, practice test, và practice test có ít nhất một lần làm Passed = 1, rồi IF quyết định có ghi module đó vào kết quả không. Hàm này đọc Passed do 2.2.2 lưu, nên không lặp lại logic tính điểm.

Thêm 30/11/2026 ở B24. fn_LearningStreakDays kiểm @LearnerID trước @AsOfDate, nên cả hai NULL thì trả -1; học viên chưa hoàn thành bài nào, ngày trước bài đầu tiên hay ngày ở tương lai xa đều trả 0. Câu chữ của fn_EnrollmentCompletionCheck: `Invalid input: EnrollmentID is required.`, `Invalid input: enrollment {id} does not exist.`, `Not eligible: enrollment {id} is Withdrawn.`, `Not eligible: course {id} has no lessons.` và `Eligible: {done}/{total} lessons completed, {passed}/{tests} practice tests passed.`. Lần ghi danh đã Completed mà vẫn đủ điều kiện thì trả `Eligible: ` như thường. Kết quả dài hơn 1000 ký tự bị cắt ở 1000.

## 9. Ứng dụng

### 9.1 Kiến trúc

Tên hiển thị của ứng dụng là HCMUT Learning (anh đề xuất 27/11/2026, duyệt 28/11/2026; đổi ở `btl2/app/web/src/App.jsx` và `btl2/app/web/index.html`); database vẫn tên `U0Learning`. Trình duyệt mở giao diện React (máy chủ dev của Vite, chuyển tiếp `/api` sang Express). Express giữ một pool kết nối `mssql` tới U0Learning và chỉ gọi thủ tục, hàm, hoặc câu SELECT tra cứu. Mọi thêm, sửa, xóa COURSE đi qua thủ tục 2.1; danh sách khóa học đi qua usp_Course_Search. Mọi giá trị người dùng nhập đều đi qua tham số (`request.input` với kiểu `sql.NVarChar`, `sql.Int`, `sql.Date`), không bao giờ ghép chuỗi SQL. Ngày gửi từ giao diện dạng chuỗi `YYYY-MM-DD` để không bị lệch múi giờ khi đổi sang `Date` của JavaScript.

### 9.2 API

| Phương thức và đường dẫn | Gọi | Dùng ở |
| --- | --- | --- |
| `GET /api/courses` với keyword, categoryId, level, status, sortBy, sortDir | usp_Course_Search | 3.2 |
| `GET /api/courses/:id` | SELECT một dòng COURSE kèm chủ khóa | 3.1 (mở form sửa) |
| `POST /api/courses`, thân có ownerInstructorId là giảng viên ở ô Acting as | usp_Course_Insert | 3.1, 3.2 |
| `PUT /api/courses/:id`, thân có actorInstructorId | usp_Course_Update | 3.1 |
| `PATCH /api/courses/:id/status`, thân có status và actorInstructorId | Máy chủ đọc dòng COURSE hiện tại, rồi gọi usp_Course_Update với mọi cột đọc được, chỉ thay Status | 3.2 (đổi Status nhanh) |
| `DELETE /api/courses/:id?actorId=` | usp_Course_Delete | 3.1, 3.2 |
| `GET /api/statistics/courses` với categoryId, from, to, minEnrollments, minAvgRating | usp_Course_Statistics | 3.3 |
| `GET /api/learners/:id/streak?asOf=YYYY-MM-DD` | fn_LearningStreakDays | 3.3 |
| `GET /api/enrollments/:id/completion-check` | fn_EnrollmentCompletionCheck | 3.3 |
| `GET /api/lookups/categories`, `/instructors`, `/learners`, `/learners/:id/enrollments` | SELECT tra cứu | Ô chọn ở mọi màn hình |

Thân yêu cầu dùng tên camelCase: `POST /api/courses` nhận title, subtitle, description, level, language, categoryId, ownerInstructorId; `PUT /api/courses/:id` nhận cùng các trường trừ ownerInstructorId, cộng status và actorInstructorId; `GET /api/courses/:id` trả các cột của COURSE cộng OwnerInstructorID và OwnerFullName của chủ khóa (thêm 28/11/2026 ở B26). OwnerFullName ghép LastName rồi FirstName như các route tra cứu, để hộp thoại sửa và ô Acting as viết tên cùng một kiểu (thêm 29/11/2026 ở B26).

Mọi route trả JSON với tên khóa đúng tên cột mà câu SELECT hoặc thủ tục trả về (CourseID, Title, FullName), không đổi sang camelCase. Cột ngày giờ trả dạng chuỗi `YYYY-MM-DDTHH:mm:ss` không có múi giờ, đúng giờ đã lưu; giao diện hiện chuỗi đó như giờ địa phương nên không lệch bảy tiếng (thêm 27/11/2026 ở B12).

Thêm 1/12/2026 ở B25. `POST /api/courses` trả 201 kèm dòng vừa tạo, đọc lại bằng cùng câu SELECT của `GET /api/courses/:id`, để giao diện thấy tiêu đề đã cắt khoảng trắng và trạng thái Draft do thủ tục đặt. `PUT` và `PATCH` trả 200 kèm dòng sau khi sửa; `DELETE` trả 204 không có thân. Khóa không tồn tại thì `GET /api/courses/:id` trả 404 NOT_FOUND, còn `PUT` và `PATCH` để thủ tục báo 51020 (400), vì `PATCH` gửi các cột rỗng xuống usp_Course_Update khi không đọc được dòng nào. Thân yêu cầu phải là một đối tượng JSON; thiếu thân thì coi như đối tượng rỗng và mọi trường xuống thủ tục là NULL. Trường chữ (title, subtitle, description, level, language, status) nhận chuỗi hoặc null, kiểu khác trả 400 `Field {name} must be text.`; chuỗi trắng xuống thủ tục nguyên dạng để thủ tục quyết theo 8.1.1. Mã trong thân hay chuỗi truy vấn chỉ nhận chuỗi hoặc số rồi mới qua `positiveId`, nên `[5]` hay `true` bị từ chối. Trong chuỗi truy vấn của `GET /api/courses` và `DELETE`, giá trị rỗng nghĩa là bỏ điều kiện lọc và xuống thủ tục là NULL; một khóa lặp hai lần trả 400 `Query parameter {name} must be given only once.`

Thêm 1/12/2026 ở B32. Ba route của 3.3 nằm trong `routes/statistics.js` gắn ở `/api`; phần kiểm chuỗi truy vấn dùng chung với B25 ở `src/params.js`. Ngày nhận đúng chuỗi `YYYY-MM-DD` của một ngày có thật (30/2 hay tháng 13 trả 400 `Query parameter {name} must be a date written YYYY-MM-DD.`) và truyền nguyên chuỗi xuống `sql.Date`; thử với máy chủ đặt múi giờ UTC−8 thì ranh giới ngày và chuỗi ngày học không đổi. `minEnrollments` nhận số nguyên trong tầm INT kể cả số âm, để thủ tục tự báo 52012; `minAvgRating` nhận dạng một chữ số trước dấu chấm và tối đa một chữ số sau (vừa DECIMAL(2,1)), giá trị ngoài 1.0 đến 5.0 để thủ tục báo 52013. Hai route hàm trả `{ "Value": ... }` với tên cột `Value` của câu `SELECT dbo.fn_...(...) AS Value`, luôn 200 kể cả khi hàm báo đầu vào sai bằng giá trị của nó (-1 khi học viên không có, -2 khi thiếu `asOf`, `Invalid input: ` khi lần ghi danh không có), vì hàm không THROW được; màn hình 3.3 đổi các giá trị đó thành câu. Thiếu `asOf` thì truyền NULL và hàm trả -2.

### 9.3 Màn hình 3.1: form khóa học

Một hộp thoại dùng chung cho thêm và sửa, mở từ nút "New course" và nút "Edit" của từng dòng ở 3.2.

Thanh trên cùng của ứng dụng có ô chọn "Acting as instructor" (danh sách từ `/api/lookups/instructors`), dùng chung cho 3.1 và 3.2. Mọi lệnh thêm, sửa, xóa, đổi Status gửi kèm giảng viên này để thủ tục kiểm quyền (51012, 51013, 51034). Chưa chọn thì các nút ghi bị khóa và hiện gợi ý chọn trước.

| Trường | Điều khiển | Kiểm tra phía giao diện |
| --- | --- | --- |
| Title | Ô chữ có đếm ký tự | Bắt buộc, 5 đến 120 ký tự |
| Subtitle | Ô chữ có đếm ký tự | Tối đa 160 |
| Description | Ô nhiều dòng | |
| Level | Ô chọn bốn giá trị, có thể để trống | |
| Language | Ô chọn có gõ tìm (English, Vietnamese và vài ngôn ngữ khác) | Bắt buộc |
| Category | Cây danh mục, chỉ chọn được danh mục cấp dưới | Bắt buộc |
| Owner | Lấy từ ô Acting as, hiện dạng chỉ đọc khi thêm | Phải chọn Acting as trước |
| Status | Ô chọn chỉ liệt kê các trạng thái được phép theo bảng 8.1.3, chỉ hiện khi sửa | |

Kiểm tra phía giao diện chỉ để báo sớm; thủ tục vẫn là nơi quyết định. Lỗi thủ tục trả về hiện ngay trong hộp thoại, đúng thông báo của SQL Server. Nút Delete trong hộp thoại sửa hỏi xác nhận, ghi rõ luật xóa ở mục 8.1.4.

### 9.4 Màn hình 3.2: danh sách khóa học

Thanh lọc gồm ô tìm theo từ khóa, cây danh mục (chọn danh mục cấp trên thì lấy cả các danh mục con), ô chọn Level, ô chọn Status và nút xóa lọc. Mỗi lần đổi lọc hoặc bấm tiêu đề cột để sắp xếp, giao diện gọi lại `GET /api/courses` với sortBy, sortDir tương ứng, vì ORDER BY nằm trong thủ tục. Bảng có phân trang phía giao diện, trạng thái đang tải và trạng thái không có kết quả. Mỗi dòng có nút Edit (mở 3.1), nút Delete (hỏi xác nhận rồi gọi usp_Course_Delete) và ô chọn Status đổi nhanh. Ô đổi nhanh gọi `PATCH /api/courses/:id/status` chứ không gửi lại dòng của danh sách, vì usp_Course_Update ghi đè mọi cột mà usp_Course_Search không trả Description; máy chủ đọc dòng đầy đủ rồi mới gọi thủ tục, nên Description không bị xóa. Thao tác thất bại thì hiện thông báo của thủ tục và tải lại dòng đó; thao tác thành công thì tải lại danh sách.

Thêm 1/12/2026 ở B27. Ô từ khóa gọi lại API sau khi ngừng gõ 300 ms. Bấm tiêu đề cột lần thứ ba thì đảo chiều chứ không bỏ sắp xếp, vì thủ tục luôn sắp theo một cột (mặc định CreatedAt giảm dần); thứ tự trên bảng vì vậy luôn đúng thứ tự thủ tục trả về. Ô đổi Status nhanh chỉ liệt kê các bước khác trạng thái hiện tại theo bảng 8.1.3, khóa In Review không có ô này. Danh mục và chủ khóa hiện thành dòng chữ nhỏ dưới tiêu đề trong cột Course, như thẻ khóa học của Udemy, để bảng vừa 1200 px. Thao tác thất bại (đổi Status, xóa, mở Edit trên khóa đã mất) hiện thông báo kèm số lỗi rồi tải lại cả danh sách thay vì riêng một dòng, vì thủ tục danh sách không lấy được một dòng lẻ. Lỗi khi lưu trong hộp thoại hiện trong hộp thoại và danh sách phía sau cũng tải lại, nên khóa đã bị xóa ở tab khác biến khỏi danh sách khi Save ra 51020.

### 9.5 Màn hình 3.3: thống kê và tiến độ học viên

Phần thống kê có cây danh mục, ô chọn khoảng ngày, ô số "Min enrollments" và ô chọn "Min rating" (1.0 đến 5.0, bước 0.5), gọi usp_Course_Statistics và hiện bảng kết quả. Giao diện chặn ngày bắt đầu sau ngày kết thúc trước khi gọi. Phần tiến độ học viên có ô chọn học viên có gõ tìm và ô chọn ngày "As of", hiện chuỗi ngày học từ fn_LearningStreakDays; kèm ô chọn một lần ghi danh của học viên đó, hiện kết quả fn_EnrollmentCompletionCheck thành hộp màu xanh (Eligible), vàng (Not eligible) hoặc đỏ (Invalid input).

Thêm 1/12/2026 ở B28. Mọi ngày dựng bằng `format('YYYY-MM-DD')` của dayjs rồi gửi nguyên chuỗi, kể cả ngày As of mặc định là hôm nay. Ô khoảng ngày cho để trống một đầu, và tắt việc antd tự đảo hai đầu (`order={false}`): ngày bắt đầu sau ngày kết thúc thì trang hiện lỗi đỏ và không gọi API, thay vì đảo ngầm. Bảng thống kê không có sắp xếp hay phân trang phía giao diện vì thủ tục đã ORDER BY và số dòng nhỏ; AverageRating null hiện "No ratings", có điểm thì kèm sao màu `#c4710d`. Chuỗi ngày học hiện thành câu: -1 là "This learner does not exist.", -2 (ô As of bị xóa) là lời nhắc chọn ngày, 0 là "No streak". Kết quả kiểm hoàn thành tách tiền tố làm tiêu đề hộp màu, phần Not eligible mỗi module một dòng. Đổi học viên thì xóa lựa chọn lần ghi danh và kết quả cũ.

### 9.6 Xử lý lỗi

| Lỗi từ SQL Server | HTTP | Giao diện hiện |
| --- | --- | --- |
| 50001 đến 52099 (THROW của nhóm) | 400 | Nguyên văn thông báo |
| 547, 2601, 2627 (vi phạm ràng buộc khai báo) | 409 | Câu tra theo tên ràng buộc trong một bảng ở `app/server`; tên chưa có trong bảng thì hiện "This change violates rule {tên ràng buộc}." |
| Không kết nối được database | 503 | `Cannot connect to the database. Check that SQL Server is running.` |
| Lỗi khác | 500 | `Unexpected database error.`, chi tiết chỉ ghi ở log máy chủ |

Lỗi do Express báo trước khi route chạy không đến từ SQL Server: thân yêu cầu không phải JSON hợp lệ trả 400 `BAD_REQUEST` (`The request body is not valid JSON.`); thân lớn hơn 100 kB, giới hạn mặc định của `express.json()`, trả 413 `PAYLOAD_TOO_LARGE`; thân khai charset khác UTF-8 hoặc Content-Encoding mà `express.json()` không nhận trả 415 `BAD_REQUEST` (`The request body must be JSON in UTF-8, without a content encoding the server does not accept.`, thêm 3/12/2026, mã L5); lỗi 4xx khác mà Express gắn sẵn, như đường dẫn có mã phần trăm hỏng, trả đúng mã đó với `The address of the request is not valid.` (thêm 2/12/2026 theo lượt rà soát; trước đó hai trường hợp sau ra 500).

Mã trên đường dẫn (`:id` của khóa, học viên, lần ghi danh) luôn được kiểm bằng `positiveId` trong `app/server/src/ids.js` trước khi chạm database: chỉ nhận chữ số không có số 0 đứng đầu, tối đa 2147483647, sai thì trả 400 BAD_REQUEST. Mã trong chuỗi truy vấn hay thân yêu cầu (`categoryId`, `actorId`, `actorInstructorId`, `ownerInstructorId`) chỉ được kiểm như vậy khi có mặt; thiếu thì máy chủ truyền NULL xuống thủ tục, để thủ tục tự báo lỗi nghiệp vụ (ví dụ 51012 hay 51034 khi thiếu người thao tác, mục 8.1.1) hoặc bỏ điều kiện lọc. Không dùng `Number()` vì nó nhận `1e3` thành 1000 và để số vượt tầm INT xuống SQL Server thành lỗi 500 (thêm 30/11/2026). Thân phản hồi lỗi luôn là `{ code, message }`. `code` là số lỗi SQL Server khi lỗi đến từ SQL Server, ngược lại là một trong BAD_REQUEST, NOT_FOUND, PAYLOAD_TOO_LARGE, DB_UNAVAILABLE, INTERNAL (thêm 27/11/2026 ở B12; PAYLOAD_TOO_LARGE thêm 2/12/2026 cùng mã 413 ở trên).


### 9.7 Giao diện tham khảo Udemy

Thêm ngày 29/11/2026 theo yêu cầu của anh. Udemy là hệ thống tham khảo của BTL1 (mục 1.1), nên ứng dụng mượn cách bố trí, cách thao tác và phần nhìn của Udemy. Chỉ mượn kiểu, không dùng logo, chữ thương hiệu, font hay ảnh của Udemy. Màu tím, màu chữ đậm, màu nhãn Live và màu sao đo trên ảnh Udemy đã chụp cho báo cáo BTL1 ở `btl1/report/figures/`; các màu xám và các nhãn còn lại do nhóm chọn cho hợp với chúng. Bảng điều khiển và hành vi ở các mục 9.3 đến 9.5 giữ nguyên; mục này chỉ quy định cách trình bày. Ba ảnh tham khảo đều là trang phía học viên. Nhóm chưa có ảnh trang quản lý của giảng viên trên Udemy, nên không dựng lại trang đó theo trí nhớ.

| Thành phần | Kiểu dùng | Cài ở |
| --- | --- | --- |
| Màu chính | Tím `#6d28d2` cho nút chính, liên kết và mục menu đang chọn; tím đậm `#5022c3` khi rê chuột | `src/theme.js` |
| Chữ | `#16161d` cho tiêu đề và thân, `#595c73` cho chữ phụ; tiêu đề đậm 800, nhãn form đậm 700 | `src/theme.js`, `src/app.css` |
| Font | Font hệ thống của máy, vì máy demo (H3) có thể không có mạng | Mặc định của antd |
| Thanh trên | Nền trắng, bóng nhẹ, dính ở đầu trang khi cuộn (màn hình dưới 768 px thì không dính); tên HCMUT Learning bên trái với chữ HCMUT màu tím, menu chữ, ô Acting as bên phải có tiền tố "Acting as" | `src/App.jsx`, `src/ActingAs.jsx` |
| Nút | Nút chính tím đặc, nút phụ viền tím chữ tím, cả hai chữ đậm và không đổ bóng; nút nguy hiểm và chữ báo lỗi màu đỏ `#cf1322`, đậm hơn đỏ mặc định của antd để đủ tương phản (anh duyệt 29/11/2026) | `src/theme.js` |
| Ô nhập | Viền `#9194ac`, bo góc 8 px, cao 40 px | `src/theme.js` |
| Nhãn trạng thái | Nhãn phẳng, góc gần vuông, chữ đậm như nhãn "Bestseller" của Udemy: Live xanh ngọc `#c2e9eb` chữ `#1e616e`, Draft xám, In Review tím nhạt, Needs Fixes cam nhạt, Unpublished nền trắng viền xám | `src/components/StatusBadge.jsx`, hằng `STATUS_BADGE` |
| Bảng | Dòng tiêu đề nền `#f7f9fa`, đường kẻ `#d1d2e0` | `src/theme.js` |
| Danh mục | Viết dạng breadcrumb, ví dụ "Development › Web Development" | Hộp thoại 3.1 |

Màn hình 3.1 (B26, đã làm) chia hộp thoại thành ba phần do nhóm tự gom, mỗi phần có tên in đậm. Phần Course details gồm Title, Subtitle, Description. Phần Basic info xếp Language và Level trên một hàng, Category bên dưới. Phần Ownership có Owner, khi sửa thì thêm Status. Tiêu đề hộp thoại sửa kèm nhãn trạng thái hiện tại.

Màn hình 3.2 (B27, vai D) làm thanh lọc theo trang kết quả tìm kiếm của Udemy. Ô tìm từ khóa bo tròn hẳn (`borderRadius: 999`). Các ô lọc Category, Level, Status cũng bo tròn, có viền, xếp một hàng. Nút xóa lọc là nút chữ màu tím. Nút New course tím đặc nằm bên phải tiêu đề trang như hiện nay. Danh sách vẫn là bảng sắp xếp theo cột, vì phiếu chấm 3.2 chấm việc đó; không đổi sang lưới thẻ khóa học. Cột Status hiện `StatusBadge`, ô chọn đổi nhanh của 9.4 đặt cạnh nhãn.

Màn hình 3.3 (B28, vai E) đặt thanh lọc bo tròn giống 3.2 phía trên bảng thống kê. Điểm đánh giá trung bình hiện kèm sao màu `#c4710d` như trên thẻ khóa học của Udemy. Hộp kết quả fn_EnrollmentCompletionCheck giữ ba màu của 9.5, dùng Alert loại success, warning, error của antd.

Màn hình 3.2 và 3.3 nhận màu, nút, ô nhập và bảng qua `ConfigProvider` trong `src/main.jsx`, không phải nhập gì thêm. Chỉ nhãn trạng thái và các ô bo tròn là phải tự dùng.

## 10. Kiểm thử và demo

`tests/test-00-harness.sql` tạo schema `test` với hai thủ tục. `test.ExpectError @Case NVARCHAR(200), @Sql NVARCHAR(MAX), @ErrorNumber INT` chạy @Sql trong một giao dịch, bắt lỗi, rồi hủy giao dịch; in `PASS: {case}` khi số lỗi đúng, ngược lại in `FAIL: {case} (expected {n}, got {m}: {message})`. Tham số tùy chọn `@MessageContains NVARCHAR(400)` (thêm 27/11/2026) đòi thêm thông báo lỗi phải chứa chuỗi đó, thường là tên ràng buộc, vì mọi CHECK và FOREIGN KEY cùng báo số 547; case bị chặn của ràng buộc khai báo nên truyền tham số này. `test.ExpectOk @Case, @Sql` làm tương tự và PASS khi không có lỗi. Cả hai luôn hủy giao dịch nên các case không ảnh hưởng nhau. Chế độ `test` của `chay_btl2.py` đếm dòng `FAIL:`.

Khóa từ 9001 trở lên dành cho dữ liệu mà file test tự dựng ở đầu file; dữ liệu mẫu không dùng dải này. Mỗi ràng buộc ở mục 6 có ít nhất một case bị chặn và một case cho qua. Mỗi trigger có một case câu lệnh chạm nhiều dòng. Mỗi số lỗi ở mục 8 có một case. File demo trong `demo/` khác file test: chạy thật để người xem thấy dữ liệu trước và sau, in tiêu đề từng bước bằng PRINT, và kết thúc bằng ROLLBACK để chạy lại được.

## 11. Phạt và cách tránh

| Đề phạt khi | Cách tránh |
| --- | --- |
| Hai đối tượng logic gần giống nhau | Hai thủ tục 2.3 khác hẳn loại (danh sách có lọc, thống kê có gộp). Hai hàm 2.4 khác hẳn bài toán (chuỗi ngày, điều kiện hoàn thành). Hàm 2.4 đọc Passed của 2.2.2 thay vì tính lại điểm. AverageRating chỉ tính trong usp_Course_Statistics, không có trigger riêng |
| Dữ liệu mẫu thiếu hoặc vô nghĩa | Bảng 7.2 và 7.3; chế độ `dem` chặn bảng dưới 5 dòng |
| Thành viên không hiểu mục của người khác | Task giải thích chéo trong kế hoạch: mỗi người viết một trang giải thích mục của mình, rồi trình bày một mục không phải của mình |
| Thành viên không đóng góp | Mỗi người đứng tên ít nhất một mục phần 2 ngay ở bảng phân công |
| Ứng dụng không nối CSDL thật | Demo chạy trên database dựng từ `chay_btl2.py dung`, không dùng dữ liệu giả trong JavaScript |

## 12. Câu hỏi còn mở

| Câu hỏi | Hỏi ai | Ảnh hưởng |
| --- | --- | --- |
| Hạn nộp và ngày demo BTL2 | Giảng viên, LMS | Lịch sprint trong kế hoạch |
| Có phải nộp file nào không (script SQL, mã nguồn, báo cáo); bài mẫu 9 điểm có khoảng 30 trang báo cáo cho BTL2 | Giảng viên | Phạm vi của B33 (đóng gói và báo cáo) |
| Demo bao lâu, trên máy cá nhân hay máy phòng lab | Giảng viên | Máy demo (H3), kịch bản của B31 |
| Lớp thực hành dùng SQL Server hay MySQL | Đã rõ 4/11: đề ghi được chọn MS SQL Server hoặc MySQL; phần BTL2 của bài mẫu 9 điểm dùng MySQL 8.0 | D1 giữ SQL Server |
| Mấy bạn dùng macOS, mấy bạn dùng Windows | Đã rõ 4/11: chỉ anh dùng Mac (M4), bốn bạn dùng Windows x86 | Hướng dẫn cài ở B02 |
