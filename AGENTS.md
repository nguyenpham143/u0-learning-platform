# AGENTS.md

Hướng dẫn chung cho mọi agent lập trình (Claude Code, Codex, Copilot, Cursor) làm việc trong repo này. Người dùng của agent là một trong năm thành viên nhóm 5. Đọc hết file này trước khi sửa gì. Người dùng chỉ nói việc bằng lời ("bắt đầu B22", "chạy thử", "nộp bài"); agent tự lo git và GitHub theo các bảng dưới đây, không bắt người dùng mở GitHub trên web.

## Repo này là gì

Bài tập lớn môn Hệ cơ sở dữ liệu (CO2014, HCMUT, học kỳ 261) của nhóm 5, đề Online Learning Platform. BTL1 đã nộp: thiết kế cơ sở dữ liệu U0 (EERD, lược đồ quan hệ, 25 ràng buộc ngữ nghĩa). BTL2 đang làm: cài U0 trên SQL Server 2022, viết chín đối tượng SQL của phần 2 và một web app ba màn hình nối cơ sở dữ liệu thật.

## Bản đồ thư mục

| Đường dẫn | Chứa gì | Ai được sửa |
| --- | --- | --- |
| `btl2/sql/` | Script SQL của BTL2, chạy theo thứ tự tên file từ `00` đến `09`; `tests/` và `demo/` bên trong | Mỗi file một vai, ghi ở ba dòng chú thích đầu file |
| `btl2/app/server/` | API Express, cổng 3001 | Theo task |
| `btl2/app/web/` | Giao diện React, Vite, Ant Design, cổng 5173 | Theo task |
| `btl2/docs/dac-ta-btl2.md` | Đặc tả BTL2: quyết định, quy ước tên, số lỗi, mẫu viết trigger và thủ tục, yêu cầu từng mục | Người tích hợp |
| `btl2/docs/ke-hoach-btl2.md` | Kế hoạch BTL2: phân vai, bảng Tiến độ, các bước của từng task, Nhật ký | Người tích hợp |
| `btl2/docs/hinh/` | Ảnh kết quả chạy và ảnh màn hình, tên dạng `Bnn-m-mo-ta.png` | Người làm task đó |
| `design/` | Từ điển dữ liệu U0, nguồn duy nhất của mọi tên bảng, cột, quan hệ; hồ sơ thiết kế | Người tích hợp |
| `tools/chay_btl2.py` | Dựng database, chạy test, đếm dòng, chạy demo | Người tích hợp |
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
| 8 | Agent, chỉ khi làm task ứng dụng | `npm install --prefix btl2/app/server` và `npm install --prefix btl2/app/web` | Không báo lỗi |

Mọi lệnh chạy từ thư mục gốc của repo. Lệnh ghi `python` là cho Windows; macOS gõ `python3`; Windows không có `python` thì gõ `py`. Đầu mỗi phiên, agent kiểm nhanh `gh auth status`, `git status` và `git branch --show-current`.

## Việc của từng người

Vai nào là ai thì hỏi người dùng. Đường dẫn SQL tính từ `btl2/sql/`. Trước khi viết, đọc mục `### Bnn` của task trong `btl2/docs/ke-hoach-btl2.md` (bảng các bước và cột "Xong khi") và các mục đặc tả ghi trong bảng.

| Task | Vai | Mục của đề | File được sửa | Đọc trong đặc tả | Cần xong trước |
| --- | --- | --- | --- | --- | --- |
| B21 | B | 2.1 | `06-proc-2-1.sql`, `tests/test-06-proc-2-1.sql`, `demo/demo-2-1.sql` | 8.1, 5.4, 5.5 | Không |
| B22 | C | 2.2.2 | `02-view-2-2-2.sql`, `05-trigger-2-2-2.sql`, `tests/test-05-score.sql`, `demo/demo-2-2-2.sql` | 8.3, 5.4, 5.5 | Không |
| B23 | D | 2.3 | `07-proc-2-3.sql`, `tests/test-07-proc-2-3.sql`, `demo/demo-2-3.sql` | 8.4, 5.4, 5.5 | Không |
| B24 | E | 2.4 | `08-func-2-4.sql`, `tests/test-08-func-2-4.sql`, `demo/demo-2-4.sql` | 8.5, 5.4 | B22 |
| B25 | C | 3 (API) | `btl2/app/server/src/routes/courses.js` | 9.2, 9.6 | B21, B23 |
| B26 | B | 3.1 | `btl2/app/web/src/pages/CourseFormModal.jsx` | 9.3, 9.7 | B25 |
| B27 | D | 3.2 | `btl2/app/web/src/pages/CourseListPage.jsx` (tạo mới) | 9.4, 9.7 | B25, B26 |
| B28 | E | 3.3 | `btl2/app/web/src/pages/StatisticsPage.jsx` | 9.5, 9.7 | B32 |
| B32 | E | 3.3 (API) | Một file route thống kê mới trong `btl2/app/server/src/routes/` | 9.2, 9.6 | B23, B24 |

File dùng chung gồm `btl2/app/web/src/App.jsx`, `btl2/app/web/src/api.js`, `btl2/app/web/src/pages/CoursesPage.jsx` và `btl2/app/server/src/app.js`. Agent chỉ thêm phần của task mình vào đó (một route, một mục menu, một hàm gọi API), không sửa hay xóa phần đã có, và ghi tên file dùng chung đã đụng vào thân pull request.

## Luật cứng

| Luật | Vì sao |
| --- | --- |
| Không commit hay push lên `main`. Mọi thay đổi đi qua nhánh riêng và pull request. Riêng người tích hợp được đẩy thẳng `main` khi cập nhật kế hoạch sau lúc ghép | `main` là bản đã chạy xanh mà cả nhóm kéo về; GitHub bản miễn phí không khóa được `main` nên chỉ trông vào luật này |
| Chỉ sửa file của task mình (bảng trên) và phần của mình trong file dùng chung | Mỗi mục phần 2 là điểm riêng của một người; sửa file của người khác làm mất bằng chứng ai làm gì và gây xung đột |
| Test đỏ vì file của người khác thì dừng lại, báo người dùng, không tự sửa file đó | Như trên |
| Không đưa `btl2/.env` lên repo, không đọc hay in mật khẩu trong đó, không nhập mật khẩu hay mã xác thực thay người dùng | Mật khẩu sa là của từng máy |
| Không sửa `btl1/`, `materials/`, `docs/archive/`, `tools/`, `btl2/docs/`, `design/` và `btl2/sql/tests/test-00-harness.sql`. Thấy đặc tả sai hay thiếu thì báo người dùng để hỏi người tích hợp | Các file này là của người tích hợp hoặc đã nộp |
| Muốn đổi tên bảng, cột hay ràng buộc thì báo người tích hợp; từ điển `design/data-dictionary.md` phải đổi trước | Một nguồn duy nhất cho mọi tên |
| Chạy `test` thoát 0 trước khi nộp | Người tích hợp chạy lại đúng lệnh đó trước khi ghép |
| Commit và pull request không thêm dòng `Co-Authored-By` của AI hay chữ "Generated with" | Luật của nhóm; việc dùng AI khai riêng khi làm báo cáo |
| Không tự chạy `git reset --hard`, `git push --force`, không xóa nhánh của người khác; không chắc thì hỏi người dùng trước | Các lệnh này làm mất việc không lấy lại được |

## Bốn việc

### Bắt đầu task (người dùng nói "bắt đầu B22")

| Bước | Lệnh | Đúng khi |
| --- | --- | --- |
| 1 | `git switch main` rồi `git pull` | Kéo được bản mới hoặc báo Already up to date |
| 2 | `git switch -c b22-score-passed` (mã task viết thường, thêm vài chữ không dấu). Nhánh đã có thì `git switch b22-score-passed` rồi `git merge main` | `git branch --show-current` in tên nhánh |
| 3 | `python tools/chay_btl2.py dung` | In `dung: 20 files ran without error.` |
| 4 | Đọc mục `### B22` của kế hoạch và các mục đặc tả trong bảng task, rồi mở file của task | Biết các bước và điều kiện Xong khi |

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
| 3 | `python tools/chay_btl2.py test` (task ứng dụng chạy thêm hai lệnh npm ở trên) | 0 FAIL |
| 4 | `git status --short` | Chỉ có file của task và phần đã khai trong file dùng chung; không có `.env` |
| 5 | `git add` từng file một, không dùng `git add -A` hay `git add .` | `git status --short` chỉ còn file đã chọn |
| 6 | `git commit -m "B22: <một câu tiếng Việt nói làm gì>"` | Có commit mới |
| 7 | `git push -u origin HEAD` | Đẩy được nhánh |
| 8 | `gh pr view` để xem nhánh đã có pull request chưa. Chưa có thì viết thân theo mẫu dưới vào một file tạm ngoài repo rồi `gh pr create --base main --title "B22: Trigger tính Score và Passed" --body-file <file tạm>` | In link pull request |
| 9 | Báo link cho người dùng | Lần sửa sau chỉ commit rồi `git push`, pull request tự cập nhật, không tạo cái mới |

Mẫu thân pull request:

```text
Task: B22, vai C, mục 2.2.2 của đề
File: btl2/sql/02-view-2-2-2.sql, btl2/sql/05-trigger-2-2-2.sql, btl2/sql/tests/test-05-score.sql, btl2/sql/demo/demo-2-2-2.sql
File dùng chung đã đụng: không
Test: test: 9 files, 340 PASS, 0 FAIL, 0 with SQL errors.
Còn dở hoặc cần hỏi: không
```

### Ghép bài (chỉ người tích hợp, vai A, nói "ghép bài B22")

| Bước | Lệnh | Đúng khi |
| --- | --- | --- |
| 1 | `gh pr list` | Thấy pull request của task |
| 2 | `gh pr checkout <số>` | Đang ở nhánh của task |
| 3 | `gh pr diff <số> --name-only` | Chỉ có file của task và phần dùng chung đã khai |
| 4 | `python3 tools/chay_btl2.py dung` rồi `python3 tools/chay_btl2.py test`; task ứng dụng chạy thêm hai lệnh npm | 0 FAIL |
| 5 | Xanh: `gh pr merge <số> --squash --delete-branch`. Đỏ: `gh pr comment <số> --body "<case FAIL và lý do>"`, không merge | Merge xong, hoặc người nộp nhận được lời nhắn |
| 6 | `git switch main`, `git pull`, rồi `python3 tools/chay_btl2.py dung` | `main` mới nhất dựng sạch |
| 7 | Cập nhật bảng Tiến độ và thêm một dòng Nhật ký trong `btl2/docs/ke-hoach-btl2.md`, commit "Ghép B22", `git push` | `main` có dòng ghi việc ghép |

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
