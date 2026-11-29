# Thiết kế ngắn: repo thân thiện với người và agent (29/11/2026)

## Mục đích

Bốn bạn sắp clone repo `hcmut-database-system-hk261/group5-online-learning-platform` về máy Windows để làm B21 đến B24 và phần ứng dụng. Anh muốn mỗi bạn làm trọn một vòng việc chỉ bằng cách nói với agent của mình (bắt đầu task, chạy thử, nộp bài), còn anh nói với agent của anh để ghép bài; không ai phải mở GitHub trên web để tạo hay merge pull request. Repo hiện chưa giúp được việc đó: README vẫn là của BTL1, chỉ có CLAUDE.md cho agent, chưa có `.gitattributes` cho máy Windows.

## Cách làm đã chọn

| Hướng | Nội dung | Kết quả |
| --- | --- | --- |
| A. Chỉ tài liệu | `AGENTS.md` ghi từng bước bằng lệnh git và `gh`, agent tự gõ | Anh chọn |
| B. Script điều phối | `tools/nhom.py` với năm lệnh, tự chặn lỗi rồi gọi git và `gh` | Không làm: anh chọn A |
| C. B cộng GitHub Actions | Mỗi pull request tự dựng SQL Server và chạy test | Không làm: tốn công cấu hình sát ngày demo |

Vì luật chỉ nằm trong lời, `AGENTS.md` phải ngắn, rõ, và ghi lệnh chép chạy được ngay. GitHub bản miễn phí không khóa được nhánh `main` của repo riêng tư, nên việc "không đẩy thẳng lên main" chỉ dựa vào agent làm theo `AGENTS.md`.

## Sẽ làm

| File | Nội dung |
| --- | --- |
| `AGENTS.md` (mới) | Cửa vào cho mọi agent (Claude Code, Codex, Copilot, Cursor). Gồm: repo là gì trong ba câu; bản đồ thư mục; bảng task, file được sửa và vai (B21 `06-proc-2-1.sql` vai B, B22 `05-trigger-2-2-2.sql` vai C, B23 `07-proc-2-3.sql` vai D, B24 `08-func-2-4.sql` vai E, cùng các task ứng dụng B25 đến B28, B32); luật cứng; bốn quy trình bằng lệnh cụ thể chạy được trên PowerShell lẫn zsh; cách xử lý test đỏ và xung đột; luật viết của repo |
| `CLAUDE.md` | Thêm dòng `@AGENTS.md` ở đầu để Claude Code nạp chung luật; giữ phần riêng của BTL1 và Overleaf; bỏ đoạn trùng với `AGENTS.md` |
| `README.md` | Viết lại cho người: tiêu đề cả hai BTL, trạng thái hiện tại, mục "Bắt đầu" cho bạn mới (cài đặt, `gh auth login`, clone, tạo `btl2/.env`, chạy `dung`), bản đồ thư mục có `btl2/` và `outputs/`, giữ bảng lệnh, trỏ sang `AGENTS.md` |
| `.gitattributes` (mới) | File chữ giữ xuống dòng LF trên mọi máy; pdf, png, docx, zip đánh dấu nhị phân |

Bốn quy trình trong `AGENTS.md`:

| Khi người dùng nói | Agent làm |
| --- | --- |
| "bắt đầu B22" | `git switch main`, `git pull`, tạo nhánh `b22-<tên-ngắn>`, mở đúng file của task, chỉ mục đặc tả liên quan (8.3 cho B22) |
| "chạy thử" | `python tools/chay_btl2.py dung` rồi `test`, báo PASS và FAIL; đỏ thì sửa trong file của task, không sửa test hay file khác |
| "nộp bài" | Chạy `test` lần cuối, kiểm `git status` chỉ có file của task, commit, `git push -u`, `gh pr create` với tiêu đề và thân theo mẫu (task, file, kết quả test), báo link |
| "ghép bài B22" (chỉ người tích hợp) | `gh pr checkout`, `dung` và `test`, xanh thì `gh pr merge --squash --delete-branch`, quay về `main`, cập nhật Tiến độ và Nhật ký trong kế hoạch BTL2, commit và đẩy; đỏ thì `gh pr comment` báo lỗi cho người nộp |

Luật cứng: không đẩy thẳng lên `main` (trừ người tích hợp khi cập nhật kế hoạch); chỉ sửa file của task mình; không đưa `btl2/.env` lên repo; không sửa file sinh ra, `materials/` hay kế hoạch BTL2 (của người tích hợp); không nhập mật khẩu thay người dùng; không chắc thì hỏi người dùng trước khi làm.

## Bổ sung: dời thư mục (anh thêm yêu cầu và duyệt cách A cùng ngày)

Gom theo từng bài: `btl1/` cho BTL1 đã nộp (kế hoạch, eerd, mapping, report, research, on-tap, slides), `btl2/docs/` cho đặc tả và kế hoạch BTL2, `design/` ở gốc cho từ điển dùng chung, `docs/` chỉ còn `archive/` và `superpowers/`, `outputs/` chỉ còn trên máy. Giữ nguyên `tools/`, `materials/`, `btl2/sql/`, `btl2/app/` vì 42 file (kể cả đầu mọi file SQL) ghi đường dẫn `tools/chay_btl2.py`. Cách B (chỉ gom BTL1 vào `docs/btl1/`) ít đổi hơn nhưng thư mục gốc vẫn trộn hai bài nên không chọn. Sửa đường dẫn ở script và tài liệu đang dùng; Nhật ký, archive, kế hoạch BTL1, bản nháp cũ và LaTeX đã đẩy lên Overleaf giữ đường dẫn cũ, README có bảng tra. Kiểm bằng năm chế độ `kiem_tra_nhat_quan.py` so với kết quả trước khi dời, sinh lại hai hình so từng byte, `dung`, `test`, `npm test`, build.

## Không làm

Không viết script, không CI, không sửa nội dung BTL1, không chép lại đặc tả mà chỉ trỏ tới mục cần đọc.

## Quyết định của em (anh sửa nếu không hợp)

Merge kiểu squash, để mỗi task là một commit trên `main` mà tên tác giả vẫn là bạn nộp. `AGENTS.md` viết tiếng Việt vì cả nhóm là người Việt. Lệnh ghi `python` (Windows) kèm chú thích `python3` cho macOS. Mẫu thân pull request nằm ngay trong `AGENTS.md`, không thêm `.github/`.
