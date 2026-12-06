# Hệ cơ sở dữ liệu (CO2014), nhóm 5: Online Learning Platform

Hai bài tập lớn môn Hệ cơ sở dữ liệu, HCMUT, học kỳ 261, trên cùng một thiết kế tên U0: nền tảng học trực tuyến miễn phí sống nhờ quyên góp, theo cấu trúc của Udemy.

| Bài | Trạng thái | Ở đâu |
| --- | --- | --- |
| BTL1: khảo sát Udemy, mô tả hệ thống, 25 ràng buộc ngữ nghĩa, EERD, lược đồ quan hệ | Đã nộp (bản chính là dự án Overleaf 17 trang) | `btl1/` |
| BTL2: cài U0 trên SQL Server 2022, chín đối tượng SQL của phần 2, web app ba màn hình | Đang soát: mọi task đã lên `main` ngày 3/12/2026, hạn nộp 6/12/2026; tiến độ ở mục Tình hình hiện tại và bảng Tiến độ của `btl2/docs/ke-hoach-btl2.md` | `btl2/` |

## Bắt đầu

Bạn mới trong nhóm làm theo mục "Lần đầu trên một máy" của [AGENTS.md](AGENTS.md): cài SQL Server, go-sqlcmd, Node.js, Python, Git và GitHub CLI, đăng nhập `gh`, clone repo, tạo `btl2/.env`, chạy `python tools/chay_btl2.py dung`. Sau đó chỉ cần nói với agent của mình (Claude Code, Codex, Copilot, Cursor, Antigravity hay Gemini CLI): "soát phần của mình", "soát cụm Quiz", "soát mục 2.1", "chạy thử", "nộp bài". Từ 30/11/2026 vai A viết mọi task, vai B đến E soát cụm và mục của vai mình; từ 3/12/2026 mọi task đã lên `main` nên soát được ngay. Mỗi việc soát là một issue nhãn `soat` gán cho người soát, hạn mở pull request 12 giờ trưa thứ Bảy 5/12/2026; issue số 20 có bảng cả chín việc. Agent đọc `AGENTS.md` và tự lo nhánh, test, commit và pull request; không ai phải mở GitHub trên web. Bảng task, vai và file được sửa cũng nằm trong `AGENTS.md`.

## Cấu trúc thư mục

```
README.md            file này
AGENTS.md            luật và quy trình cho mọi agent: bản đồ, việc từng vai, bắt đầu, soát cụm, chạy thử, nộp bài, ghép bài
CLAUDE.md            phần riêng của người tích hợp cho Claude Code (nạp AGENTS.md)
GEMINI.md            cho Gemini CLI, chỉ trỏ về AGENTS.md
.github/             copilot-instructions.md cho Copilot, chỉ trỏ về AGENTS.md
btl2/                BTL2, đang soát
├── .env.example     mẫu thông tin kết nối; mỗi máy chép thành btl2/.env (không lên repo)
├── sql/             00 đến 09 chạy theo tên file; tests/ và demo/
├── app/server/      API Express, cổng 3001
├── app/web/         giao diện React, Vite, Ant Design, cổng 5173
└── docs/            dac-ta-btl2.md (đặc tả), ke-hoach-btl2.md (kế hoạch, Tiến độ, Nhật ký), hinh/ (ảnh kết quả)
design/              nguồn chung của hai bài
├── data-dictionary.md    từ điển dữ liệu, NGUỒN DUY NHẤT cho tên bảng, cột, quan hệ (v1.10)
├── data-dictionary.html  bản trang web của từ điển (sinh ra)
├── thiet-ke-U0.md        hồ sơ lý do thiết kế U0
└── rang-buoc-ngu-nghia.md  bảng lọc ứng viên ràng buộc của 1.3
btl1/                BTL1, đã nộp, chỉ đọc
├── ke-hoach-btl1.md kế hoạch, Tiến độ, Nhật ký của BTL1
├── eerd/            EERD (sinh bởi tools/ve_eerd.py), ky-hieu.md, export/
├── mapping/         mapping.md (Part 3), schema-check.sql, sample-data.sql, hình lược đồ, export/
├── report/          các phần markdown của báo cáo, figures/, overleaf/ (LaTeX sinh ra), draft/ (bản nháp cũ)
├── research/        khảo sát hệ thống tham khảo, bài học từ bài mẫu
├── on-tap/          khóa ôn tập phản biện, mở index.html (ghép bằng bash build.sh từ modules/)
└── slides/          slide phản biện và script cắt hình
tools/               chay_btl2.py cho BTL2; còn lại là script sinh hình, soát nhất quán, xuất LaTeX của BTL1
materials/           đề BTL1, đề BTL2 kèm phiếu chấm, bài mẫu 9 điểm SAMPLE.pdf; chỉ đọc
docs/
├── archive/         bản cũ đã bị thay thế (xem README trong đó)
└── superpowers/     thiết kế và kế hoạch của các việc lớn trên repo
outputs/             chỉ có trên máy người tích hợp (video ôn tập 250 MB), không lên repo
```

## Đổi chỗ ngày 29/11/2026

Ngày 29/11/2026 thư mục được tổ chức lại theo từng bài. Nhật ký trong hai kế hoạch, các file trong `docs/archive/`, `btl1/ke-hoach-btl1.md`, bản nháp cũ và bốn file LaTeX đã đẩy lên Overleaf vẫn ghi đường dẫn cũ vì đó là ghi chép lúc đó. Tra đường dẫn mới theo bảng sau.

| Đường dẫn cũ | Đường dẫn mới |
| --- | --- |
| `docs/btl2/` | `btl2/docs/` |
| `docs/design/` | `design/` |
| `docs/ke-hoach-btl1.md` | `btl1/ke-hoach-btl1.md` |
| `docs/eerd/`, `docs/mapping/`, `docs/report/`, `docs/research/`, `docs/on-tap/` | `btl1/eerd/`, `btl1/mapping/`, `btl1/report/`, `btl1/research/`, `btl1/on-tap/` |
| `outputs/slides/` | `btl1/slides/` |
| `docs/archive/`, `materials/`, `tools/`, `btl2/sql/`, `btl2/app/` | Không đổi |

## Quy tắc làm việc

| Quy tắc | Chi tiết |
| --- | --- |
| Một nguồn duy nhất | Mọi tên thực thể, thuộc tính, quan hệ và ràng buộc tham gia lấy từ `design/data-dictionary.md`. Muốn đổi thì sửa từ điển trước, tăng phiên bản, ghi Changelog, rồi chạy lại các script |
| File sinh ra không sửa tay | `btl1/eerd/eerd-u0.drawio`, `btl1/mapping/schema-u0.drawio`, mọi file trong hai thư mục `export/`, `btl1/report/draft/`, `btl1/report/overleaf/` và `design/data-dictionary.html` sẽ bị ghi đè khi chạy script. Muốn dời một hình trên EERD thì sửa vị trí trong `tools/ve_eerd.py`; muốn đổi bố cục lược đồ thì sửa BANDS trong `tools/ve_luoc_do.py` |
| Tài liệu được phát | Không sửa và không đổi tên file trong `materials/` |
| Bản cũ | Không xóa, dời vào `docs/archive/` và ghi một dòng vào README của thư mục đó |
| Văn phong | Báo cáo viết tiếng Anh, tài liệu làm việc viết tiếng Việt. Không em dash hay en dash, không bullet, hạn chế dấu gạch chen giữa câu |

## Cách chạy

Cần Python 3 có PyMuPDF (`fitz`) và `markdown`, draw.io desktop ở `/Applications/draw.io.app` và Google Chrome (để in bản nháp ghép). Chạy mọi lệnh từ thư mục gốc của dự án.

| Lệnh | Khi nào chạy | Kết quả |
| --- | --- | --- |
| `python3 tools/kiem_tra_nhat_quan.py tu-dien` | Sau khi sửa từ điển | Từ điển khớp U0 và đủ thành phần bắt buộc |
| `python3 tools/xuat_tu_dien_html.py` | Sau khi sửa từ điển | Dựng lại `data-dictionary.html` để đăng lại cho nhóm |
| `python3 tools/ve_eerd.py` | Sau khi sửa từ điển hoặc vị trí trong script | Sinh lại `eerd-u0.drawio`, báo số chỗ chồng lấn |
| `python3 tools/kiem_tra_nhat_quan.py eerd` | Sau khi sinh lại EERD | Hình khớp từ điển, đủ ký hiệu, không hình nào đè nhau |
| `python3 tools/xuat_eerd.py` | Sau khi EERD sạch | Xuất lại các file trong `btl1/eerd/export/` |
| `python3 tools/kiem_tra_nhat_quan.py van-ban` | Sau khi sửa văn bản 1.2 | Tên khớp từ điển, đủ thực thể, quan hệ, thuộc tính, không bullet hay dash |
| `python3 tools/kiem_tra_nhat_quan.py rang-buoc` | Sau khi sửa 1.3 hoặc mục 9 của từ điển | Mã R01 đến R25 của bản 1.3 đã nộp liền mạch và khớp mục 9 của từ điển, Elements khớp đoạn văn, Enforcement đủ, mỗi đoạn có must hoặc may, không dùng thuộc tính dẫn xuất; thuộc tính không đúng chủ chỉ là cảnh báo vì văn bản đã nộp |
| `python3 tools/ve_luoc_do.py` | Sau khi sửa `schema-check.sql` | Sinh lại `schema-u0.drawio` từ chính file SQL, báo số chỗ mũi tên cắt nhau |
| `python3 tools/kiem_tra_nhat_quan.py luoc-do` | Sau khi sửa từ điển, SQL, hình lược đồ hoặc `mapping.md` | Lược đồ khớp từ điển theo các bước ánh xạ, dữ liệu mẫu chèn được, câu sai bị chặn, hình và `mapping.md` khớp lược đồ |
| `python3 tools/xuat_luoc_do.py` | Sau khi lược đồ sạch | Xuất lại các file trong `btl1/mapping/export/` |
| `python3 tools/ghep_bao_cao.py` | Sau khi sửa bất kỳ phần nào của báo cáo hoặc xuất lại hình | Soát `0-front-matter.md`, `1-1-reference-systems.md` và `2-eerd.md` theo từ điển và danh mục nguồn, rồi dựng bản nháp ghép trong `btl1/report/draft/` (cần Google Chrome) |
| `python3 tools/xuat_latex.py` | Sau khi sửa `1-1-reference-systems.md`, `1-2-proposed-system.md`, `references.md`, `btl1/mapping/mapping.md`, hình lược đồ hoặc ảnh của 1.1 | Dựng lại `btl1/report/overleaf/` (`BTL/introduction.tex` từ phần sau bìa của `0-front-matter.md`, `BTL/semantic-constraints.tex` từ `1-3-semantic-constraints-group.md`, `BTL/part3-mapping.tex` từ `btl1/mapping/mapping.md` kèm `Pics/schema-u0-report.pdf` là bản chép hình lược đồ, và một file `BTL/content_updated.tex`, đúng tên file mà main.tex của nhóm \input, gồm Part 1 từ 1.1 tới 1.2.2, Part 2 chỉ có hình EERD và danh mục nguồn, kèm chỗ chờ tự nạp `BTL/semantic-constraints.tex` (1.3) và `BTL/part3-mapping.tex` (Part 3) nếu file đó có trên Overleaf; trong Pics/ có 7 ảnh của 1.1, `schema-u0-report.pdf` và `eerd-u0-report.pdf` là bản chép `eerd-u0.pdf`, đặt trên một trang ngang tự xoay đứng khi xem; mọi bảng kẻ khung đủ màu đen) để tải lên Overleaf |
| `~/.local/share/uv/tools/overleaf-sync/bin/python tools/day_len_overleaf.py --thu` rồi bỏ `--thu` | Sau khi chạy `xuat_latex.py` | Đẩy các file .tex và .png trong `btl1/report/overleaf/` lên dự án Overleaf CO2014_Assignment1_Group5. Chỉ thêm hoặc cập nhật, không xóa; file có người sửa thẳng trên Overleaf thì không ghi đè mà lưu bản đó vào `btl1/report/overleaf-tu-overleaf/`. `--thu` chỉ in kế hoạch |
| `python3 tools/chay_btl2.py dung` | BTL2: sau khi `git pull` bản `main` mới hoặc sửa bất kỳ file nào trong `btl2/sql/` | Xóa rồi dựng lại database `U0Learning`, chạy các file `00` đến `09` theo tên, dừng ở lỗi đầu tiên và thoát mã 1 |
| `python3 tools/chay_btl2.py test` (thêm tên một file để chỉ chạy file đó) | BTL2: trước khi mở pull request, và khi người tích hợp ghép bản mới | Với mỗi file trong `btl2/sql/tests/`: dựng lại database, nạp harness, chạy file; in tổng PASS và FAIL, thoát mã 1 khi có FAIL hoặc lỗi SQL |
| `python3 tools/chay_btl2.py dem` | BTL2: sau khi thêm dữ liệu mẫu | Số dòng của từng bảng; thoát mã 1 khi chưa đủ 25 bảng hoặc có bảng dưới 5 dòng |
| `python3 tools/chay_btl2.py demo <file>` | BTL2: khi diễn tập hoặc demo | Chạy một file trong `btl2/sql/demo/` trên database hiện có và in kết quả |
| `npm ci --prefix btl2/app/server` | BTL2: lần đầu, hoặc khi `package-lock.json` của máy chủ đổi; cài đúng bản đã khóa | Cài express, mssql, dotenv vào `btl2/app/server/node_modules` (thư mục này không đưa lên repo) |
| `npm run dev --prefix btl2/app/server` | BTL2: khi làm hoặc demo ứng dụng | Chạy API Express ở cổng 3001, tự khởi động lại khi sửa code; `http://localhost:3001/api/health` trả `{"status":"ok"}` khi nối được database |
| `npm test --prefix btl2/app/server` | BTL2: sau khi sửa `btl2/app/server/src/` | Chạy test `node --test` của máy chủ, không cần database |
| `npm ci --prefix btl2/app/web` | BTL2: lần đầu, hoặc khi `package-lock.json` của giao diện đổi; cài đúng bản đã khóa | Cài react, antd, dayjs, vite vào `btl2/app/web/node_modules` (không đưa lên repo) |
| `npm run dev --prefix btl2/app/web` | BTL2: khi làm hoặc demo ứng dụng, sau khi API đã chạy | Mở giao diện ở `http://localhost:5173`; mọi lời gọi `/api` được chuyển sang cổng 3001 |

Bốn lệnh `chay_btl2.py` của BTL2 cần SQL Server đang chạy, go-sqlcmd và file `btl2/.env` chép từ `btl2/.env.example` (mục 3 của `btl2/docs/dac-ta-btl2.md`). Trên Windows, nếu không có lệnh `python3` thì gõ `py` thay cho `python3`.

Lệnh đẩy lên Overleaf cần công cụ `ols` (overleaf-sync 1.2.0 ghép thêm hai bản vá chưa được merge là PR 85 và PR 87 của repo moritzgloeckl/overleaf-sync, vì bản trên PyPI không còn chạy với Overleaf), cài bằng `uv tool install`, và một lần đăng nhập `ols login --path ~/.config/overleaf-sync/btl1.olauth`: người dùng tự gõ mật khẩu trong cửa sổ hiện ra, phiên đăng nhập lưu ngoài thư mục dự án. Phiên hết hạn thì đăng nhập lại.

Chuỗi đầy đủ sau mỗi lần sửa từ điển:

```bash
python3 tools/kiem_tra_nhat_quan.py tu-dien && python3 tools/ve_eerd.py && python3 tools/kiem_tra_nhat_quan.py eerd && python3 tools/xuat_eerd.py && python3 tools/kiem_tra_nhat_quan.py van-ban && python3 tools/kiem_tra_nhat_quan.py rang-buoc && python3 tools/ve_luoc_do.py && python3 tools/kiem_tra_nhat_quan.py luoc-do && python3 tools/xuat_luoc_do.py && python3 tools/ghep_bao_cao.py
```
