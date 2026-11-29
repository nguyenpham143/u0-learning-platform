# Bài tập lớn 1 Hệ cơ sở dữ liệu, Nhóm 5: Online Learning Platform

Thiết kế cơ sở dữ liệu cho một nền tảng học trực tuyến miễn phí theo mô hình từ thiện, bám cấu trúc của Udemy (thiết kế U0). Sản phẩm nộp là một file PDF tiếng Anh gồm khảo sát hệ thống tham khảo (1.1), mô tả hệ thống đề xuất (1.2.1, 1.2.2), ràng buộc ngữ nghĩa (1.3), sơ đồ EERD và lược đồ quan hệ sau ánh xạ. Hạn nộp trên LMS là 18/10/2026, nhóm nhắm nộp ngày 17/10.

Tiến độ, phân công và nhật ký nằm ở [docs/ke-hoach-btl1.md](docs/ke-hoach-btl1.md). Đầu mỗi buổi làm việc, đọc bảng Tiến độ trong file đó trước.

## Cấu trúc thư mục

```
Assignment_1_Database/
├── README.md                    file này
├── materials/                   tài liệu được phát, chỉ đọc
│   ├── Assignment 1.docx        đề bài và rubric
│   ├── Assignment 2.docx        đề BTL2 và phiếu chấm (bản anh gửi 30/10, tên gốc "Introduction of Ass2.docx")
│   └── SAMPLE.pdf               bài mẫu Shopee 9 điểm của cùng giảng viên
├── docs/
│   ├── ke-hoach-btl1.md         kế hoạch, bảng Tiến độ, nhật ký
│   ├── btl2/
│   │   ├── dac-ta-btl2.md       đặc tả BTL2: quyết định, lược đồ SQL Server, 25 ràng buộc, phần 2, ứng dụng
│   │   └── ke-hoach-btl2.md     kế hoạch BTL2: 5 sprint, 31 task, phân vai, Tiến độ, nhật ký
│   ├── design/
│   │   ├── data-dictionary.md   từ điển dữ liệu, NGUỒN DUY NHẤT (v1.3; v1.0 đóng băng từ 5/10)
│   │   ├── data-dictionary.html bản trang web của từ điển (sinh ra)
│   │   ├── rang-buoc-ngu-nghia.md  bảng lọc 32 ứng viên thành 15 ràng buộc của 1.3
│   │   └── thiet-ke-U0.md       hồ sơ lý do thiết kế U0
│   ├── eerd/
│   │   ├── eerd-u0.drawio       EERD (sinh ra bởi tools/ve_eerd.py)
│   │   ├── ky-hieu.md           bảng tra ký hiệu theo slide 2A, 2B
│   │   └── export/              SVG, PDF, PNG và bản A4 của EERD (sinh ra)
│   ├── mapping/
│   │   ├── mapping.md           Part 3 tiếng Anh: đoạn đọc hình, biện luận đếm bảng, hình lược đồ
│   │   ├── schema-check.sql     CREATE TABLE cho 25 bảng, thử trên SQLite
│   │   ├── sample-data.sql      dữ liệu mẫu hợp lệ và các câu sai phải bị từ chối
│   │   ├── schema-u0.drawio     hình lược đồ (sinh ra bởi tools/ve_luoc_do.py)
│   │   └── export/              SVG, PDF, PNG và bản A4 của lược đồ (sinh ra)
│   ├── report/
│   │   ├── 0-front-matter.md    bìa và Introduction tiếng Anh
│   │   ├── 1-1-reference-systems.md  mục 1.1 tiếng Anh (Udemy)
│   │   ├── 1-2-proposed-system.md   mục 1.2.1 và 1.2.2 tiếng Anh
│   │   ├── 1-3-semantic-constraints.md  bản cũ của 1.3 (C01 đến C15), chỉ còn để tham khảo
│   │   ├── 1-3-semantic-constraints-group.md  1.3 chính thức, chép từ Google Doc của nhóm phụ trách (25 ràng buộc)
│   │   ├── 2-eerd.md            Part 2 tiếng Anh: ký hiệu, thành phần bắt buộc, các trang hình
│   │   ├── references.md        danh mục 15 nguồn của cả báo cáo
│   │   ├── draft/               bản nháp ghép HTML và PDF (sinh ra bởi tools/ghep_bao_cao.py)
│   │   ├── overleaf/            bản LaTeX của 1.1, 1.2.1, 1.2.2 cho Overleaf: BTL/ và Pics/ (sinh ra bởi tools/xuat_latex.py)
│   │   └── figures/             ảnh chụp Udemy cho mục 1.1 (ảnh freeCodeCamp đã dời vào archive ngày 16/10)
│   ├── research/                khảo sát hệ thống tham khảo, bài học từ bài mẫu
│   ├── on-tap/                  khóa ôn tập bảo vệ U0, mở index.html (ghép bằng bash build.sh từ modules/)
│   └── archive/                 bản cũ đã bị thay thế (xem README trong đó)
└── tools/                       script Python sinh hình và soát nhất quán
```

Các mục sẽ thêm theo kế hoạch: ảnh chụp khi đăng nhập cho 1.1 (bước 5 của T3) và file PDF nộp trong `docs/report/` (T8).

## Quy tắc làm việc

| Quy tắc | Chi tiết |
| --- | --- |
| Một nguồn duy nhất | Mọi tên thực thể, thuộc tính, quan hệ và ràng buộc tham gia lấy từ `docs/design/data-dictionary.md`. Muốn đổi thì sửa từ điển trước, tăng phiên bản, ghi Changelog, rồi chạy lại các script |
| File sinh ra không sửa tay | `docs/eerd/eerd-u0.drawio`, `docs/mapping/schema-u0.drawio`, mọi file trong hai thư mục `export/`, `docs/report/draft/`, `docs/report/overleaf/` và `docs/design/data-dictionary.html` sẽ bị ghi đè khi chạy script. Muốn dời một hình trên EERD thì sửa vị trí trong `tools/ve_eerd.py`; muốn đổi bố cục lược đồ thì sửa BANDS trong `tools/ve_luoc_do.py` |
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
| `python3 tools/xuat_eerd.py` | Sau khi EERD sạch | Xuất lại các file trong `docs/eerd/export/` |
| `python3 tools/kiem_tra_nhat_quan.py van-ban` | Sau khi sửa văn bản 1.2 | Tên khớp từ điển, đủ thực thể, quan hệ, thuộc tính, không bullet hay dash |
| `python3 tools/kiem_tra_nhat_quan.py rang-buoc` | Sau khi sửa 1.3 hoặc mục 9 của từ điển | Mã R01 đến R25 của bản 1.3 đã nộp liền mạch và khớp mục 9 của từ điển, Elements khớp đoạn văn, Enforcement đủ, mỗi đoạn có must hoặc may, không dùng thuộc tính dẫn xuất; thuộc tính không đúng chủ chỉ là cảnh báo vì văn bản đã nộp |
| `python3 tools/ve_luoc_do.py` | Sau khi sửa `schema-check.sql` | Sinh lại `schema-u0.drawio` từ chính file SQL, báo số chỗ mũi tên cắt nhau |
| `python3 tools/kiem_tra_nhat_quan.py luoc-do` | Sau khi sửa từ điển, SQL, hình lược đồ hoặc `mapping.md` | Lược đồ khớp từ điển theo các bước ánh xạ, dữ liệu mẫu chèn được, câu sai bị chặn, hình và `mapping.md` khớp lược đồ |
| `python3 tools/xuat_luoc_do.py` | Sau khi lược đồ sạch | Xuất lại các file trong `docs/mapping/export/` |
| `python3 tools/ghep_bao_cao.py` | Sau khi sửa bất kỳ phần nào của báo cáo hoặc xuất lại hình | Soát `0-front-matter.md`, `1-1-reference-systems.md` và `2-eerd.md` theo từ điển và danh mục nguồn, rồi dựng bản nháp ghép trong `docs/report/draft/` (cần Google Chrome) |
| `python3 tools/xuat_latex.py` | Sau khi sửa `1-1-reference-systems.md`, `1-2-proposed-system.md`, `references.md`, `docs/mapping/mapping.md`, hình lược đồ hoặc ảnh của 1.1 | Dựng lại `docs/report/overleaf/` (`BTL/introduction.tex` từ phần sau bìa của `0-front-matter.md`, `BTL/semantic-constraints.tex` từ `1-3-semantic-constraints-group.md`, `BTL/part3-mapping.tex` từ `docs/mapping/mapping.md` kèm `Pics/schema-u0-report.pdf` là bản chép hình lược đồ, và một file `BTL/content_updated.tex`, đúng tên file mà main.tex của nhóm \input, gồm Part 1 từ 1.1 tới 1.2.2, Part 2 chỉ có hình EERD và danh mục nguồn, kèm chỗ chờ tự nạp `BTL/semantic-constraints.tex` (1.3) và `BTL/part3-mapping.tex` (Part 3) nếu file đó có trên Overleaf; trong Pics/ có 7 ảnh của 1.1, `schema-u0-report.pdf` và `eerd-u0-report.pdf` là bản chép `eerd-u0.pdf`, đặt trên một trang ngang tự xoay đứng khi xem; mọi bảng kẻ khung đủ màu đen) để tải lên Overleaf |
| `~/.local/share/uv/tools/overleaf-sync/bin/python tools/day_len_overleaf.py --thu` rồi bỏ `--thu` | Sau khi chạy `xuat_latex.py` | Đẩy các file .tex và .png trong `docs/report/overleaf/` lên dự án Overleaf CO2014_Assignment1_Group5. Chỉ thêm hoặc cập nhật, không xóa; file có người sửa thẳng trên Overleaf thì không ghi đè mà lưu bản đó vào `docs/report/overleaf-tu-overleaf/`. `--thu` chỉ in kế hoạch |
| `python3 tools/chay_btl2.py dung` | BTL2: sau khi `git pull` bản `main` mới hoặc sửa bất kỳ file nào trong `btl2/sql/` | Xóa rồi dựng lại database `U0Learning`, chạy các file `00` đến `09` theo tên, dừng ở lỗi đầu tiên và thoát mã 1 |
| `python3 tools/chay_btl2.py test` (thêm tên một file để chỉ chạy file đó) | BTL2: trước khi mở pull request, và khi người tích hợp ghép bản mới | Với mỗi file trong `btl2/sql/tests/`: dựng lại database, nạp harness, chạy file; in tổng PASS và FAIL, thoát mã 1 khi có FAIL hoặc lỗi SQL |
| `python3 tools/chay_btl2.py dem` | BTL2: sau khi thêm dữ liệu mẫu | Số dòng của từng bảng; thoát mã 1 khi chưa đủ 25 bảng hoặc có bảng dưới 5 dòng |
| `python3 tools/chay_btl2.py demo <file>` | BTL2: khi diễn tập hoặc demo | Chạy một file trong `btl2/sql/demo/` trên database hiện có và in kết quả |
| `npm install --prefix btl2/app/server` | BTL2: lần đầu, hoặc khi `package.json` của máy chủ đổi | Cài express, mssql, dotenv vào `btl2/app/server/node_modules` (thư mục này không đưa lên repo) |
| `npm run dev --prefix btl2/app/server` | BTL2: khi làm hoặc demo ứng dụng | Chạy API Express ở cổng 3001, tự khởi động lại khi sửa code; `http://localhost:3001/api/health` trả `{"status":"ok"}` khi nối được database |
| `npm test --prefix btl2/app/server` | BTL2: sau khi sửa `btl2/app/server/src/` | Chạy test `node --test` của máy chủ, không cần database |
| `npm install --prefix btl2/app/web` | BTL2: lần đầu, hoặc khi `package.json` của giao diện đổi | Cài react, antd, dayjs, vite vào `btl2/app/web/node_modules` (không đưa lên repo) |
| `npm run dev --prefix btl2/app/web` | BTL2: khi làm hoặc demo ứng dụng, sau khi API đã chạy | Mở giao diện ở `http://localhost:5173`; mọi lời gọi `/api` được chuyển sang cổng 3001 |

Bốn lệnh `chay_btl2.py` của BTL2 cần SQL Server đang chạy, go-sqlcmd và file `btl2/.env` chép từ `btl2/.env.example` (mục 3 của `docs/btl2/dac-ta-btl2.md`). Trên Windows, nếu không có lệnh `python3` thì gõ `py` thay cho `python3`.

Lệnh đẩy lên Overleaf cần công cụ `ols` (overleaf-sync 1.2.0 ghép thêm hai bản vá chưa được merge là PR 85 và PR 87 của repo moritzgloeckl/overleaf-sync, vì bản trên PyPI không còn chạy với Overleaf), cài bằng `uv tool install`, và một lần đăng nhập `ols login --path ~/.config/overleaf-sync/btl1.olauth`: người dùng tự gõ mật khẩu trong cửa sổ hiện ra, phiên đăng nhập lưu ngoài thư mục dự án. Phiên hết hạn thì đăng nhập lại.

Chuỗi đầy đủ sau mỗi lần sửa từ điển:

```bash
python3 tools/kiem_tra_nhat_quan.py tu-dien && python3 tools/ve_eerd.py && python3 tools/kiem_tra_nhat_quan.py eerd && python3 tools/xuat_eerd.py && python3 tools/kiem_tra_nhat_quan.py van-ban && python3 tools/kiem_tra_nhat_quan.py rang-buoc && python3 tools/ve_luoc_do.py && python3 tools/kiem_tra_nhat_quan.py luoc-do && python3 tools/xuat_luoc_do.py && python3 tools/ghep_bao_cao.py
```
