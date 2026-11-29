# Kế hoạch thực hiện: repo thân thiện với người và agent

> **Cho agent thực hiện:** dùng superpowers:executing-plans. Anh duyệt thiết kế và bảo "làm đi" ngày 29/11/2026, nên kế hoạch này chạy luôn, không chờ duyệt lại.

**Mục tiêu:** bốn bạn clone repo về là agent của họ làm được bốn việc bắt đầu, chạy thử, nộp bài, ghép bài bằng git và `gh`, không ai mở GitHub trên web.

**Cách làm:** hướng A, chỉ tài liệu: `AGENTS.md` là cửa vào chung, `CLAUDE.md` nạp nó, `README.md` cho người, `.gitattributes` cho máy Windows.

**Thiết kế:** `docs/superpowers/specs/2026-11-29-quy-trinh-agent-design.md`.

## Ràng buộc chung

Mọi văn bản viết tiếng Việt, không em dash hay en dash, không bullet (dùng bảng hoặc đoạn văn), hạn chế dấu gạch chen giữa câu. Không sửa file sinh ra, `materials/`, nội dung BTL1. Lệnh phải chạy được trên PowerShell (Windows, `python`) và zsh (macOS, `python3`). Không dời thư mục.

## Điểm cần soát kỹ

Lệnh `gh` ghi sai cờ thì agent của các bạn sẽ chạy hỏng ngay lần đầu, nên mọi cờ phải soát với `gh <lệnh> --help`. Tên file của task phải trùng file thật trong repo hoặc đầu ra ghi ở kế hoạch BTL2. Một bạn chưa đăng nhập `gh` hay chưa đặt `git config user.name` thì bước nộp bài hỏng, nên `AGENTS.md` phải có bước kiểm trước. `btl2/.env` lỡ bị `git add` thì lộ mật khẩu, nên quy trình nộp phải kiểm `git status` trước khi commit. Xung đột khi `git pull` hoặc khi ghép phải có cách xử lý ghi sẵn.

## Task 1: `.gitattributes`

Tạo file: `* text=auto eol=lf`, cùng `*.pdf *.png *.jpg *.docx *.zip *.drawio.png binary`. Kiểm: `git add --renormalize .` rồi `git status --short` không đổi file nào ngoài `.gitattributes` (nếu đổi thì ghi lại là file nào).

## Task 2: `AGENTS.md`

Các phần theo thứ tự: repo là gì; bản đồ thư mục (bảng); việc đầu tiên khi mới clone (cài đặt, `gh auth login`, `git config`, `btl2/.env`, `dung`); bảng task, vai, file được sửa, mục đặc tả, file test; luật cứng; bốn quy trình (bảng lệnh); mẫu tiêu đề và thân pull request; xử lý test đỏ, xung đột, quên nhánh; luật viết. Kiểm: mọi đường dẫn nêu trong file tồn tại hoặc là đầu ra ghi trong kế hoạch BTL2; mọi cờ `gh` có trong `--help`; không em dash, không dòng bắt đầu bằng `- ` hay `* ` ngoài khối code.

## Task 3: `CLAUDE.md` và `README.md`

`CLAUDE.md`: thêm `@AGENTS.md` ngay dưới tiêu đề, bỏ đoạn trùng (cách dùng git), giữ phần BTL1 và Overleaf. `README.md`: viết lại phần đầu và cây thư mục cho cả hai BTL, thêm mục Bắt đầu trỏ sang `AGENTS.md`, giữ bảng lệnh và quy tắc. Kiểm như Task 2.

## Task 4: Ghi lại

Thêm một dòng Nhật ký vào kế hoạch BTL2, sửa memory. Commit và đẩy chỉ khi anh bảo.
