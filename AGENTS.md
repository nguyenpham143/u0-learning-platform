# AGENTS.md

Hướng dẫn chung cho mọi agent lập trình (Claude Code, Codex, Copilot, Cursor, Antigravity, Gemini CLI) làm việc trong repo này. Codex, Cursor và Antigravity đọc thẳng file này; Claude Code đọc qua `CLAUDE.md`, Gemini CLI qua `GEMINI.md`, Copilot qua `.github/copilot-instructions.md`, và ba file đó chỉ trỏ về đây. Người dùng của agent là một trong năm thành viên nhóm 5. Đọc hết file này trước khi sửa gì. Từ 30/11/2026 người tích hợp (vai A) cùng agent của mình làm mọi task; bốn thành viên còn lại chỉ soát. Người dùng chỉ nói việc bằng lời ("soát cụm Quiz", "soát mục 2.1", "chạy thử", "nộp bài"; riêng người tích hợp có thêm "bắt đầu B22" và "ghép bài"); agent tự lo git và GitHub theo các bảng dưới đây, không bắt người dùng mở GitHub trên web.

## Repo này là gì

Bài tập lớn môn Hệ cơ sở dữ liệu (CO2014, HCMUT, học kỳ 261) của nhóm 5, đề Online Learning Platform. BTL1 đã nộp: thiết kế cơ sở dữ liệu U0 (EERD, lược đồ quan hệ, 25 ràng buộc ngữ nghĩa). BTL2 đang làm: cài U0 trên SQL Server 2022, viết chín đối tượng SQL của phần 2 và một web app ba màn hình nối cơ sở dữ liệu thật. Từ 3/12/2026 mọi task viết của BTL2 đã lên `main` và nhóm đang ở giai đoạn soát (B30); hạn nộp là Chủ Nhật 6/12/2026, nên bài soát cần lên pull request trước 12 giờ trưa thứ Bảy 5/12 để người tích hợp kịp sửa lỗi tìm ra. Mỗi việc soát là một issue nhãn `soat` trên GitHub gán cho người soát; issue số 20 theo dõi chung cả chín việc.

## Bản đồ thư mục

| Đường dẫn | Chứa gì | Ai được sửa |
| --- | --- | --- |
| `btl2/sql/` | Script SQL của BTL2, chạy theo thứ tự tên file từ `00` đến `09`; `tests/` và `demo/` bên trong | Vai A viết mọi file. Vai B đến E chỉ sửa file test của cụm và mục mình soát (cột File được sửa của hai bảng Soát); các file còn lại chỉ được đọc |
| `btl2/app/server/` | API Express, cổng 3001 | Vai A |
| `btl2/app/web/` | Giao diện React, Vite, Ant Design, cổng 5173 | Vai A |
| `btl2/docs/dac-ta-btl2.md` | Đặc tả BTL2: quyết định, quy ước tên, số lỗi, mẫu viết trigger và thủ tục, yêu cầu từng mục | Người tích hợp |
| `btl2/docs/ke-hoach-btl2.md` | Kế hoạch BTL2: phân vai, bảng Tiến độ, các bước của từng task, Nhật ký | Người tích hợp |
| `btl2/docs/hinh/` | Ảnh kết quả chạy và ảnh màn hình, tên dạng `Bnn-m-mo-ta.png` | Vai A; người soát thêm ảnh minh họa lỗi mình tìm ra |
| `btl2/docs/bao-cao/` | Bản markdown tiếng Anh của báo cáo BTL2 (B33) | Người tích hợp |
| `btl2/docs/giai-thich/` | Trang giải thích từng cụm ràng buộc và từng mục phần 2 (B30), kèm kết quả soát | Người soát cụm hoặc mục đó; vai A với cụm Tài khoản, câu hỏi chung và mục 2.2.1 |
| `design/` | Từ điển dữ liệu U0, nguồn duy nhất của mọi tên bảng, cột, quan hệ; hồ sơ thiết kế | Người tích hợp |
| `tools/chay_btl2.py` | Dựng database, chạy test, đếm dòng, chạy demo | Người tích hợp |
| `tools/theo_doi_github.py` | Người tích hợp xem pull request nào của các bạn mới mở hay vừa đổi, issue nào vừa bị đóng, và chạy `test` trên một nhánh mà không đụng thư mục làm việc | Người tích hợp |
| `.github/workflows/btl2-test.yml` | GitHub Actions tự dựng SQL Server 2022, chạy `dung`, `test`, `npm test` và build giao diện cho mỗi pull request vào `main` | Người tích hợp |
| `tools/` (các file còn lại) | Script sinh hình và soát nhất quán của BTL1 | Không sửa |
| `btl1/` | Toàn bộ BTL1 đã nộp: kế hoạch, EERD, lược đồ, báo cáo, tài liệu ôn tập, slide | Không sửa |
| `materials/` | Đề BTL1, đề BTL2 kèm phiếu chấm, bài mẫu 9 điểm | Không sửa |
| `docs/archive/` | Bản cũ đã bị thay thế, chỉ để tra lịch sử | Không sửa |
| `docs/superpowers/` | Thiết kế và kế hoạch của các việc lớn trên repo | Người tích hợp |

Gặp đường dẫn kiểu `docs/btl2/...` hay `docs/design/...` trong Nhật ký hoặc file cũ thì tra bảng "Đổi chỗ ngày 29/11/2026" trong `README.md`.

## Lần đầu trên một máy

| Bước | Ai làm | Việc | Đúng khi |
| --- | --- | --- | --- |
| 1 | Người dùng | Cài SQL Server 2022 Developer, go-sqlcmd, Node.js 24, Python 3 theo mục 3 của `btl2/docs/dac-ta-btl2.md` | `sqlcmd --version` in bản 1.x, `node --version` in v24 |
| 2 | Người dùng | Cài Git và GitHub CLI: `winget install --id Git.Git` và `winget install --id GitHub.cli` (macOS: `brew install gh`) | `gh --version` chạy được |
| 3 | Người dùng | `gh auth login` (chọn GitHub.com, HTTPS, đăng nhập bằng trình duyệt), rồi `gh auth setup-git`. Agent không nhập mật khẩu hay mã xác thực thay người dùng | `gh auth status` báo Logged in |
| 4 | Agent | `git config --global user.name "Họ Tên"` và `git config --global user.email "email@..."` với tên và email người dùng đưa | `git config user.name` in đúng tên |
| 5 | Agent | `gh repo clone hcmut-database-system-hk261/group5-online-learning-platform` rồi vào thư mục đó | Có thư mục `btl2/` |
| 6 | Agent rồi người dùng | `Copy-Item btl2/.env.example btl2/.env` (macOS: `cp`), rồi người dùng tự điền mật khẩu sa vào `btl2/.env`. Agent không đọc, không in mật khẩu | File `btl2/.env` có đủ bốn biến |
| 7 | Agent | `python tools/chay_btl2.py dung` | In `dung: 20 files ran without error.` |
| 8 | Agent, chỉ khi chạy ứng dụng (làm task ứng dụng hoặc soát màn hình) | `npm ci --prefix btl2/app/server` và `npm ci --prefix btl2/app/web` (cài đúng bản trong `package-lock.json`, không sửa file đó) | Không báo lỗi |

Mọi lệnh chạy từ thư mục gốc của repo. Lệnh ghi `python` là cho Windows; macOS gõ `python3`; Windows không có `python` thì gõ `py`. Đầu mỗi phiên, agent kiểm nhanh `gh auth status`, `git status` và `git branch --show-current`.

## Việc của từng người

Vai nào là ai thì tra bảng phân vai ở mục Vai và phân công gợi ý của `btl2/docs/ke-hoach-btl2.md` (chốt 30/11/2026), rồi hỏi người dùng để xác nhận.

Từ 30/11/2026 người tích hợp (vai A) cùng agent của mình làm mọi task của BTL2 từ đầu đến cuối, kể cả năm mục phần 2, API và ba màn hình. Vai B đến E không viết task nào. Việc của họ là soát thật phần vai A đã viết: cụm ràng buộc của vai mình (bảng Soát phần viết trước), rồi mục phần 2 và phần ứng dụng đi kèm (bảng Soát mục phần 2). Người dùng là vai B đến E mà nói "bắt đầu B22" thì agent không tạo nhánh task và không viết file của task; agent báo cách chia việc này rồi hỏi họ có muốn soát mục đó không.

Bảng dưới là của người tích hợp. Đường dẫn SQL tính từ `btl2/sql/`. Trước khi viết, đọc mục `### Bnn` của task trong `btl2/docs/ke-hoach-btl2.md` (bảng các bước và cột "Xong khi") và các mục đặc tả ghi trong bảng. File vai A viết cho một task vốn của vai khác ghi `written ahead by role A` ở dòng Author đầu file, như các file trigger cụm.

| Task | Mục của đề | File của task | Đọc trong đặc tả | Cần xong trước | Vai soát |
| --- | --- | --- | --- | --- | --- |
| B21 | 2.1 | `06-proc-2-1.sql`, `tests/test-06-proc-2-1.sql`, `demo/demo-2-1.sql` | 8.1, 5.4, 5.5 | Không | B |
| B22 | 2.2.2 | `02-view-2-2-2.sql`, `05-trigger-2-2-2.sql`, `tests/test-05-score.sql`, `demo/demo-2-2-2.sql` | 8.3, 5.4, 5.5 | Không | C |
| B23 | 2.3 | `07-proc-2-3.sql`, `tests/test-07-proc-2-3.sql`, `demo/demo-2-3.sql` | 8.4, 5.4, 5.5 | Không | D |
| B24 | 2.4 | `08-func-2-4.sql`, `tests/test-08-func-2-4.sql`, `demo/demo-2-4.sql` | 8.5, 5.4 | B22 | E |
| B25 | 3 (API) | `btl2/app/server/src/routes/courses.js` | 9.2, 9.6 | B21, B23 | C |
| B26 | 3.1 | `btl2/app/web/src/pages/CourseFormModal.jsx` | 9.3, 9.7 | B25 | B |
| B27 | 3.2 | `btl2/app/web/src/pages/CourseListPage.jsx` (tạo mới) | 9.4, 9.7 | B25, B26 | D |
| B28 | 3.3 | `btl2/app/web/src/pages/StatisticsPage.jsx` | 9.5, 9.7 | B32 | E |
| B32 | 3.3 (API) | Một file route thống kê mới trong `btl2/app/server/src/routes/` | 9.2, 9.6 | B23, B24 | E |

File dùng chung gồm `btl2/app/web/src/App.jsx`, `btl2/app/web/src/api.js`, `btl2/app/web/src/app.css` và `btl2/app/server/src/app.js` (trang tạm `CoursesPage.jsx` đã bỏ ngày 1/12/2026 khi B27 thay nó bằng `CourseListPage.jsx`). Mỗi task chỉ thêm phần của nó vào đó (một route, một mục menu, một hàm gọi API), không sửa hay xóa phần của task khác.

### Soát phần viết trước (B30 bước 1)

Người tích hợp cùng Claude viết dữ liệu mẫu và trigger cụm của vai B đến E (ngày 27 và 28/11); đầu các file đó ghi `written ahead by role A`. Mọi test đang xanh, nhưng trigger và test do cùng một người viết, nên một chỗ hiểu sai ràng buộc sẽ nằm ở cả hai mà test vẫn xanh. Vì vậy người đứng tên mỗi cụm phải soát thật phần đó, không chỉ đọc để hiểu. Cụm Tài khoản của vai A do vai B soát (vai B là dự phòng của A). Việc này làm ngay, không chờ B21 đến B24, theo các bước ở mục Soát cụm bên dưới.

Mọi người soát đọc thêm câu chữ ràng buộc trong `btl1/report/1-3-semantic-constraints-group.md` (ràng buộc số n là Rnn), mục 6 (vế nào khai báo, vế nào trigger), mục 7 và mục 10 của đặc tả, vế khai báo của các ràng buộc đó trong `01-tables.sql` và các case đã có của vế khai báo trong `tests/test-01-tables.sql`. Tám ràng buộc chỉ cài bằng khai báo (R01, R02, R10, R12, R17, R18, R19, R23) chia cho cụm có bảng mà chúng chạm tới, để cả 25 ràng buộc đều có người soát. Case mới cho vế khai báo cũng thêm vào file test cụm của mình, không sửa `tests/test-01-tables.sql`.

| Cụm | Người soát | Ràng buộc | Đọc | File được sửa |
| --- | --- | --- | --- | --- |
| Tài khoản | Vai B | R06 (mục 2.2.1), R07, R16; khai báo R01, R02, R17 | `03-triggers-accounts.sql`, `02-view-2-2-1.sql`, `04-trigger-2-2-1.sql`, `09-data-1-accounts.sql`, hai file test bên phải | `tests/test-03-accounts.sql`, `tests/test-04-r06.sql` |
| Khóa học | Vai B | R03, R04, R05, R20; khai báo R18 | `03-triggers-courses.sql`, `09-data-2-courses.sql`, file test bên phải | `tests/test-03-courses.sql`, `btl2/docs/giai-thich/cum-khoa-hoc.md` |
| Quiz | Vai C | R08, R09, R15, R24; khai báo R19, R23 | `03-triggers-quizzes.sql`, `09-data-3-quizzes.sql`, `09-data-5-attempts.sql`, file test bên phải | `tests/test-03-quizzes.sql`, `btl2/docs/giai-thich/cum-quiz.md` |
| Học tập | Vai D | R11, R21, R22, ba trigger giữ khóa; khai báo R10, R12 | `03-triggers-learning.sql`, `09-data-4-learning.sql`, file test bên phải | `tests/test-03-learning.sql`, `btl2/docs/giai-thich/cum-hoc-tap.md` |
| Tương tác | Vai E | R13, R14, R25, trigger giữ khóa của COURSE_QUESTION | `03-triggers-interaction.sql`, `09-data-6-interaction.sql`, file test bên phải | `tests/test-03-interaction.sql`, `btl2/docs/giai-thich/cum-tuong-tac.md` |

Khi soát, file trigger và file dữ liệu mẫu chỉ được đọc. Thấy sai thì ghi lại bằng case test và nhận xét, không tự sửa; người tích hợp quyết cách sửa và giao ai sửa. Trang `cum-tai-khoan.md` do vai A viết, nên vai B ghi kết quả soát cụm Tài khoản vào thân pull request.

### Soát mục phần 2 và phần ứng dụng đi kèm (B30 bước 2)

Mỗi mục phần 2 do vai A viết, và người soát của mục đó soát theo cùng lý do với cụm ràng buộc: mã và test do cùng một nơi viết. Mục 2.2.1 đã nằm trong dòng cụm Tài khoản ở bảng trên. Soát một mục khi task của nó đã lên `main`; file SQL của mục còn chỉ có mấy dòng đầu thì chưa soát được.

| Mục | Người soát | Task phải có trên `main` | Đọc | File được sửa |
| --- | --- | --- | --- | --- |
| 2.1 và màn hình 3.1 | Vai B | B21; thêm B25, B26 cho màn hình | Mục 8.1 và 9.3 của đặc tả; `06-proc-2-1.sql`, `demo/demo-2-1.sql`, `btl2/app/web/src/pages/CourseFormModal.jsx` | `tests/test-06-proc-2-1.sql`, `btl2/docs/giai-thich/muc-2-1.md` |
| 2.2.2 và API khóa học | Vai C | B22; thêm B25 cho API | Mục 8.3, 9.2 và 9.6; `02-view-2-2-2.sql`, `05-trigger-2-2-2.sql`, `demo/demo-2-2-2.sql`, `btl2/app/server/src/routes/courses.js` | `tests/test-05-score.sql`, `btl2/docs/giai-thich/muc-2-2-2.md` |
| 2.3 và màn hình 3.2 | Vai D | B23; thêm B27 cho màn hình | Mục 8.4 và 9.4; `07-proc-2-3.sql`, `demo/demo-2-3.sql`, `btl2/app/web/src/pages/CourseListPage.jsx` | `tests/test-07-proc-2-3.sql`, `btl2/docs/giai-thich/muc-2-3.md` |
| 2.4, API thống kê và màn hình 3.3 | Vai E | B24; thêm B32, B28 cho API và màn hình | Mục 8.5 và 9.5; `08-func-2-4.sql`, `demo/demo-2-4.sql`, file route thống kê, `btl2/app/web/src/pages/StatisticsPage.jsx` | `tests/test-08-func-2-4.sql`, `btl2/docs/giai-thich/muc-2-4.md` |

Phần ứng dụng chỉ được đọc và chạy thử. Chỗ sai của màn hình hay API ghi vào mục "Kết quả soát" của trang giải thích, kèm ảnh trong `btl2/docs/hinh/` nếu cần; người tích hợp sửa mã.

## Luật cứng

| Luật | Vì sao |
| --- | --- |
| Không commit hay push lên `main`. Mọi thay đổi đi qua nhánh riêng và pull request. Riêng người tích hợp được đẩy thẳng `main` khi cập nhật kế hoạch sau lúc ghép | `main` là bản đã chạy xanh mà cả nhóm kéo về; GitHub bản miễn phí không khóa được `main` nên chỉ trông vào luật này |
| Vai B đến E chỉ sửa file ở cột File được sửa của hai bảng Soát. File của task (bảng Việc của từng người), file trigger và dữ liệu mẫu chỉ được đọc, trừ khi người tích hợp giao sửa | Mã chỉ một nơi viết thì không xung đột; điều người soát tìm ra nằm ở case test và trang giải thích nên thấy rõ ai tìm ra gì |
| Test đỏ vì file của người khác thì dừng lại, báo người dùng, không tự sửa file đó | Như trên |
| Không đưa `btl2/.env` lên repo, không đọc hay in mật khẩu trong đó, không nhập mật khẩu hay mã xác thực thay người dùng | Mật khẩu sa là của từng máy |
| Không sửa `btl1/`, `materials/`, `docs/archive/`, `tools/`, `btl2/docs/` (trừ ảnh của phần mình soát trong `btl2/docs/hinh/` và trang của mình trong `btl2/docs/giai-thich/`), `design/` và `btl2/sql/tests/test-00-harness.sql`. Thấy đặc tả sai hay thiếu thì báo người dùng để hỏi người tích hợp | Các file này là của người tích hợp hoặc đã nộp |
| Muốn đổi tên bảng, cột hay ràng buộc thì báo người tích hợp; từ điển `design/data-dictionary.md` phải đổi trước | Một nguồn duy nhất cho mọi tên |
| Chạy `test` thoát 0 trước khi nộp. Ngoại lệ duy nhất: pull request soát được FAIL ở đúng những case mới thêm đã kể tên trong thân pull request, mọi case khác vẫn PASS | Người tích hợp chạy lại đúng lệnh đó trước khi ghép; case FAIL của bài soát là bằng chứng lỗi, không phải lỗi của người soát |
| Commit và pull request không thêm dòng `Co-Authored-By` của AI hay chữ "Generated with" | Luật của nhóm; việc dùng AI khai riêng khi làm báo cáo |
| Không tự chạy `git reset --hard`, `git push --force`, không xóa nhánh của người khác; không chắc thì hỏi người dùng trước | Các lệnh này làm mất việc không lấy lại được |

## Năm việc

### Bắt đầu task (chỉ người tích hợp, nói "bắt đầu B22")

Người dùng là vai B đến E nói câu này thì agent không làm các bước dưới, mà chuyển sang Soát cụm hoặc soát mục (mục Việc của từng người).

| Bước | Lệnh | Đúng khi |
| --- | --- | --- |
| 1 | `git switch main` rồi `git pull` | Kéo được bản mới hoặc báo Already up to date |
| 2 | `git switch -c b22-score-passed` (mã task viết thường, thêm vài chữ không dấu). Nhánh đã có thì `git switch b22-score-passed` rồi `git merge main` | `git branch --show-current` in tên nhánh |
| 3 | `python tools/chay_btl2.py dung` | In `dung: 20 files ran without error.` |
| 4 | Đọc mục `### B22` của kế hoạch và các mục đặc tả trong bảng task, rồi mở file của task | Biết các bước và điều kiện Xong khi |

### Soát cụm hoặc soát mục (người dùng nói "soát cụm Quiz", "soát mục 2.1" hoặc "soát phần của mình")

| Bước | Việc | Đúng khi |
| --- | --- | --- |
| 1 | Tìm vai của người dùng: lấy tài khoản GitHub bằng `gh api user --jq .login`, dò bảng tài khoản ở mục Vai và phân công gợi ý của `btl2/docs/ke-hoach-btl2.md`, rồi hỏi người dùng xác nhận. Tra bảng Soát để biết cụm. Tìm issue soát của dòng đó bằng `gh issue list --label soat --assignee @me` (issue chưa gán ai thì bỏ `--assignee @me` và tìm theo tên cụm trong tiêu đề), rồi `gh issue view <số>` để đọc phạm vi, các phát hiện cũ chạm phần đó và điều kiện Xong khi. `git switch main`, `git pull`, `git switch -c soat-cum-quiz` (tên cụm không dấu như tên trang trong bảng; cụm Tài khoản dùng `soat-cum-tai-khoan`), rồi `python tools/chay_btl2.py dung` | Biết số issue, đang ở nhánh soát, `dung` chạy sạch |
| 2 | Đọc trước bảng phát hiện và phần xử lý của hai bản rà soát dự án (mục 3 và 8 của `btl2/docs/ra-soat-du-an-2026-12-01.md`, mục 3 và 6 của `btl2/docs/ra-soat-du-an-2026-12-03.md`): lỗi đã sửa thì chỉ kiểm lại xem đã hết chưa, không báo lại như lỗi mới. Rồi với từng ràng buộc của cụm, đặt câu chữ 1.3 cạnh mục 6 của đặc tả, vế khai báo trong `01-tables.sql` và trigger. Ghi lại chỗ cài đặt chặn ít hơn câu chữ (để lọt) hoặc chặn nhiều hơn (chặn điều 1.3 cho phép) | Mỗi ràng buộc có nhận xét khớp hoặc lệch |
| 3 | Tìm thao tác lọt: với mỗi bảng mà ràng buộc chạm tới, xét INSERT, UPDATE (kể cả đổi khóa ngoại sang dòng khác), DELETE ở bảng cha lẫn bảng con, và câu lệnh chạm nhiều dòng; so với các case đã có trong file test | Có danh sách thao tác chưa có case |
| 4 | Biến mỗi chỗ lệch ở bước 2 và mỗi thao tác ở bước 3 thành một case ở cuối file test cụm, trước dòng `GO` cuối, theo mẫu các case sẵn có: dòng tự dựng thêm dùng khóa từ 9001 trở lên mà file chưa dùng, case chặn truyền `@MessageContains`, và mỗi case chặn chỉ phạm đúng một ràng buộc vì nhiều trigger trên một bảng chạy không theo thứ tự nào (chú thích đầu file test giải thích thêm) | `python tools/chay_btl2.py test test-03-quizzes.sql` chạy hết, không có lỗi SQL |
| 5 | Case mới FAIL thì kiểm lại: case chỉ phạm đúng một ràng buộc, dữ liệu đúng như mình nghĩ. Vẫn FAIL thì đó là lỗi thật: giữ case, không sửa trigger | Mỗi case FAIL có một câu giải thích |
| 6 | Soát dữ liệu mẫu của cụm: dòng nào vô lý so với nghiệp vụ, thiếu gì cho demo mục phần 2 mình soát | Có nhận xét |
| 7 | Viết trang giải thích của cụm (tên ở bảng Soát), theo dàn mục của trang mẫu `btl2/docs/giai-thich/cum-tai-khoan.md`: vế nào khai báo, vế nào trigger và vì sao, thao tác DML được kiểm, rồi mục "Kết quả soát" gom nhận xét của bước 2, 3, 5, 6. Soát cụm Tài khoản thì bỏ bước này | Trang đủ các phần |
| 8 | Nộp như mục Nộp bài, commit và tiêu đề dạng "Soát cụm Quiz: <một câu>". Dòng Test của thân pull request ghi dòng kết quả cuối và tên từng case FAIL kèm một câu lý do; soát cụm Tài khoản thì chép nhận xét vào dòng "Còn dở hoặc cần hỏi". Dòng cuối của thân là `Closes #<số issue>` để issue tự đóng khi pull request được ghép | Có link pull request, issue hiện pull request đó |

Soát mục phần 2 đi đúng tám bước trên, chỉ khác ở các bước sau.

| Bước | Khác với soát cụm |
| --- | --- |
| 1 | Tra bảng Soát mục phần 2. Kiểm task của mục đã lên `main`: file SQL của mục có mã thật, không chỉ mấy dòng đầu; chưa có thì báo người dùng và dừng. Nhánh tên `soat-muc-2-1` (số mục thay dấu chấm bằng gạch nối) |
| 2 | Thay câu chữ 1.3 bằng yêu cầu của mục đó trong đề (bảng ở mục 1 của đặc tả, đề ở `materials/Assignment 2.docx`) và mục 8.x của đặc tả. Ghi chỗ mã làm ít hơn hoặc khác đặc tả, điều đề đòi mà thiếu, thông báo lỗi không nói rõ vấn đề |
| 3 | Tìm đầu vào chưa có case: tham số NULL, giá trị biên, mã không tồn tại, từng số lỗi của mục ở 5.4 và 8.x. Mục có trigger thì xét thêm các thao tác DML như soát cụm |
| 4 | Case thêm vào cuối file test của mục (cột File được sửa) |
| 6 | Chạy file demo của mục và đọc kết quả có đúng nghiệp vụ không. Mục có phần ứng dụng đi kèm đã lên `main` thì chạy ứng dụng (mục Chạy thử), thử các thao tác ở mục 9.x của đặc tả và các tình huống của bảng Điểm dễ hỏng cần chặn trong kế hoạch |
| 7 | Viết trang `muc-2-x.md` theo bước 2 của B30 trong kế hoạch và dàn mục của trang mẫu `btl2/docs/giai-thich/muc-2-2-1.md` (mục đích nghiệp vụ, đối tượng SQL và bảng liên quan, thao tác DML ảnh hưởng, cách chạy demo, ba câu giảng viên có thể hỏi kèm câu trả lời), rồi mục "Kết quả soát" |
| 8 | Commit và tiêu đề dạng "Soát mục 2.1: <một câu>" |

Mỗi dòng của hai bảng Soát có một issue nhãn `soat` gán cho người soát, cùng milestone "B30: soát BTL2" (hạn mở pull request 12 giờ trưa thứ Bảy 5/12/2026); issue số 20 có bảng cả chín issue. Người dùng nói "soát phần của mình" thì agent làm lần lượt mọi dòng của vai đó trong hai bảng Soát, cụm trước rồi tới mục. Vai B có ba dòng (cụm Tài khoản kèm R06, cụm Khóa học, mục 2.1 cùng màn hình 3.1); vai C, D, E mỗi vai hai dòng. Mỗi dòng đi tám bước trên với một nhánh và một pull request riêng; xong dòng nào thì báo link pull request của dòng đó rồi mới quay về bước 1 cho dòng sau.

### Chạy thử (người dùng nói "chạy thử")

| Loại task | Lệnh | Đúng khi |
| --- | --- | --- |
| SQL, cả bộ | `python tools/chay_btl2.py test` | Dòng cuối `test: N files, X PASS, 0 FAIL, 0 with SQL errors.` |
| SQL, một file | `python tools/chay_btl2.py test test-05-score.sql` | Như trên |
| Demo | `python tools/chay_btl2.py demo demo-2-2-2.sql` | In kết quả từng bước |
| Ứng dụng | `npm test --prefix btl2/app/server` và `npm run build --prefix btl2/app/web` | 0 fail, build xanh |
| Xem ứng dụng | `npm run dev --prefix btl2/app/server` và `npm run dev --prefix btl2/app/web` ở hai cửa sổ terminal, mở `http://localhost:5173` | Trang hiện dữ liệu từ database |

Viết test trước, thấy FAIL rồi mới viết code (mục 10 của đặc tả). Test đỏ thì sửa trong file của task. Chế độ `test` để lại dữ liệu của file test cuối, nên chạy `dung` sau khi test xong để database về dữ liệu mẫu sạch.

### Nộp bài (người dùng nói "nộp bài")

| Bước | Lệnh | Đúng khi |
| --- | --- | --- |
| 1 | `git branch --show-current` | Không phải `main` |
| 2 | `git fetch origin` rồi `git merge origin/main` | Không xung đột; có thì xem mục Sự cố |
| 3 | `python tools/chay_btl2.py test` (task ứng dụng chạy thêm hai lệnh npm ở trên) | 0 FAIL; bài soát chỉ FAIL ở case mới đã kể tên |
| 4 | `git status --short` | Chỉ có file của task (hoặc file được sửa ở bảng Soát) và phần đã khai trong file dùng chung; không có `.env` |
| 5 | `git add` từng file một, không dùng `git add -A` hay `git add .` | `git status --short` chỉ còn file đã chọn |
| 6 | `git commit -m "Soát mục 2.2.2: <một câu tiếng Việt nói làm gì>"` (task của vai A: `"B22: ..."`) | Có commit mới |
| 7 | `git push -u origin HEAD` | Đẩy được nhánh |
| 8 | `gh pr view` để xem nhánh đã có pull request chưa. Chưa có thì viết thân theo mẫu dưới vào một file tạm ngoài repo rồi `gh pr create --base main --title "Soát mục 2.2.2: <một câu>" --body-file <file tạm>` | In link pull request |
| 9 | Báo link cho người dùng | Lần sửa sau chỉ commit rồi `git push`, pull request tự cập nhật, không tạo cái mới |

Mẫu thân pull request:

```text
Việc: soát mục 2.2.2, vai C
File: btl2/sql/tests/test-05-score.sql, btl2/docs/giai-thich/muc-2-2-2.md
File dùng chung đã đụng: không
Test: test: 9 files, 345 PASS, 1 FAIL, 0 with SQL errors. FAIL: "<tên case>", vì <một câu>
Còn dở hoặc cần hỏi: không
Closes #15
```

Dòng `Closes` trỏ về issue soát của dòng đó trong bảng Soát; task của vai A không có issue thì bỏ dòng này.

Từ 5/12/2026 mỗi pull request vào `main` được GitHub Actions tự kiểm (workflow `BTL2 test`): mỗi lần mở hay đẩy thêm commit, nó dựng database trên một SQL Server mới rồi chạy `dung`, `test`, `npm test` của máy chủ và build giao diện, mất khoảng hai phút. Xem kết quả bằng `gh pr checks`. Bài soát có case FAIL đã khai thì dấu kiểm đỏ là đúng: phần tóm tắt của lần chạy liệt kê từng dòng FAIL để so với tên case trong thân pull request. Dấu đỏ vì lý do khác thì sửa rồi đẩy lại. Việc này không thay bước 3: vẫn chạy `test` trên máy mình trước khi nộp.

### Ghép bài (chỉ người tích hợp, vai A, nói "ghép bài B22")

| Bước | Lệnh | Đúng khi |
| --- | --- | --- |
| 1 | `gh pr list`, rồi `gh pr checks <số>` để xem kết quả GitHub Actions | Thấy pull request của task; dấu kiểm xanh, hoặc đỏ đúng ở các case FAIL đã khai |
| 2 | `gh pr checkout <số>` | Đang ở nhánh của task |
| 3 | `gh pr diff <số> --name-only` | Chỉ có file của task (hoặc của dòng Soát) và phần dùng chung đã khai |
| 4 | `python3 tools/chay_btl2.py dung` rồi `python3 tools/chay_btl2.py test`; task ứng dụng chạy thêm hai lệnh npm | 0 FAIL; bài soát chỉ FAIL ở case mới đã kể tên |
| 5 | Xanh: `gh pr merge <số> --squash --delete-branch`. Đỏ: `gh pr comment <số> --body "<case FAIL và lý do>"`, không merge. Bài soát có case FAIL đã khai: xem đoạn dưới bảng | Merge xong, hoặc người nộp nhận được lời nhắn |
| 6 | `git switch main`, `git pull`, rồi `python3 tools/chay_btl2.py dung` | `main` mới nhất dựng sạch |
| 7 | Cập nhật bảng Tiến độ và thêm một dòng Nhật ký trong `btl2/docs/ke-hoach-btl2.md`, commit "Ghép B22", `git push` | `main` có dòng ghi việc ghép |

Bài soát có case FAIL đã khai thì không merge ngay. Người tích hợp đọc từng case FAIL rồi quyết. Nếu cài đặt sai thì sửa trigger hoặc dữ liệu ngay trên nhánh đó (người tích hợp sửa), cập nhật từ điển và đặc tả nếu cách hiểu ràng buộc đổi, test xanh mới merge. Nếu giữ cách hiểu hiện tại thì `gh pr comment` nhờ người soát đổi case cho khớp và ghi lý do vào trang giải thích.

## Sự cố thường gặp

| Tình huống | Làm gì |
| --- | --- |
| Xung đột khi `git merge origin/main` | Xung đột trong file của mình: sửa, `git add`, `git commit`. Xung đột trong file của người khác hoặc file dùng chung: `git merge --abort` rồi báo người dùng |
| Lỡ sửa trên `main`, chưa commit | `git switch -c bnn-...` mang thay đổi sang nhánh mới |
| Lỡ commit trên `main`, chưa push | Báo người dùng. Họ đồng ý thì `git branch bnn-...`, `git reset --hard origin/main`, `git switch bnn-...` |
| `git push` bị từ chối | `git pull` trên nhánh của mình rồi push lại; không dùng `--force` |
| `dung` báo không nối được `localhost,1433` | SQL Server chưa chạy hoặc `btl2/.env` sai; báo người dùng |
| `gh` báo chưa đăng nhập | Người dùng tự chạy `gh auth login` |

## Luật viết

Tài liệu, commit message và thân pull request viết tiếng Việt. Tên đối tượng SQL, thông báo lỗi, chữ trên giao diện viết tiếng Anh (quyết định D6 của đặc tả); comment trong code cũng viết tiếng Anh như code hiện có. Không dùng em dash hay en dash, không gạch đầu dòng (dùng bảng hoặc đoạn văn), hạn chế dấu gạch chen giữa câu. Quy ước tên và số lỗi ở mục 5.4 của đặc tả, mẫu viết trigger và thủ tục ở mục 5.5.
