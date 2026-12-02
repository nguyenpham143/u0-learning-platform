# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

@AGENTS.md

Luật chung cho mọi agent (bản đồ thư mục, việc của từng vai, luật cứng, năm việc bắt đầu, soát cụm, chạy thử, nộp bài, ghép bài) nằm ở `AGENTS.md`, nạp ở dòng trên. Phần dưới đây là phần riêng của người tích hợp: anh (vai A, xưng anh gọi em), BTL1, Overleaf và máy của anh. Khi người dùng là một bạn khác trong nhóm thì chỉ theo `AGENTS.md`.

## Dự án này là gì

Repo chứa cả hai bài tập lớn môn Hệ cơ sở dữ liệu (HCMUT, nhóm 5, đề Online Learning Platform). BTL1 nằm ở `btl1/`, đã nộp: sản phẩm là một file PDF tiếng Anh gồm khảo sát Udemy (1.1), mô tả hệ thống đề xuất (1.2.1, 1.2.2), ràng buộc ngữ nghĩa (1.3), EERD (Part 2) và lược đồ quan hệ sau ánh xạ (Part 3). Thiết kế đã duyệt tên là U0: nền tảng học miễn phí sống nhờ quyên góp, theo cấu trúc Udemy, gồm 19 thực thể, 25 quan hệ, 25 bảng trong đó 24 được tính. BTL2 sau này là ứng dụng CRUD chạy trên chính lược đồ này, nên mọi thay đổi thiết kế phải cài được bằng SQL thật (khóa thay thế, CHECK, UNIQUE, trigger).

Phía BTL1, code là các script Python ở `tools/`, dùng để sinh hình, soát nhất quán và xuất LaTeX; "chạy test" nghĩa là chạy `tools/kiem_tra_nhat_quan.py` với từng chế độ, mỗi chế độ thoát mã 1 khi có lỗi. Phía BTL2, code nằm ở `btl2/` và test chạy bằng `tools/chay_btl2.py test` cùng `npm test`.

Đầu mỗi phiên, đọc mục "Tình hình hiện tại", bảng "Tiến độ" và mấy dòng cuối của "Nhật ký thực hiện" trong `btl1/ke-hoach-btl1.md`. Thông tin ở đó mới hơn README. Tính đến 18/10/2026 bản chính là dự án Overleaf CO2014_Assignment1_Group5 (17 trang), chỉ còn đề xuất 5 (thêm ràng buộc 26, 27) chưa làm.

Từ 30/10/2026 repo có thêm BTL2 (cài U0 trên SQL Server, chín đối tượng SQL, ứng dụng web ba màn hình). Đề ở `materials/Assignment 2.docx`; đặc tả ở `btl2/docs/dac-ta-btl2.md`; kế hoạch, phân vai, Tiến độ và Nhật ký BTL2 ở `btl2/docs/ke-hoach-btl2.md`. Việc BTL2 thì đọc mục "Tình hình hiện tại", bảng "Tiến độ" và mấy dòng cuối "Nhật ký thực hiện" của kế hoạch BTL2 thay vì kế hoạch BTL1. Lược đồ BTL2 khác BTL1 ở mục 5.2 của đặc tả; `schema-check.sql` vẫn là lược đồ của BTL1. Tính đến 27/11/2026 BTL2 có đủ 25 bảng và dữ liệu mẫu, trigger R06, R07, R16, API Express và khung giao diện; phần 2 mới có mục 2.2.1.

## Lệnh thường dùng

Chạy mọi lệnh từ thư mục gốc. Cần Python 3 có PyMuPDF (`fitz`) và `markdown`, draw.io desktop ở `/Applications/draw.io.app`, Google Chrome (chỉ cho bản nháp ghép). Bảng lệnh đầy đủ kèm thời điểm chạy nằm trong README.

| Việc | Lệnh |
| --- | --- |
| Soát một khía cạnh | `python3 tools/kiem_tra_nhat_quan.py <che-do>` với chế độ là `tu-dien`, `eerd`, `van-ban`, `rang-buoc` hoặc `luoc-do`; `eerd`, `van-ban`, `rang-buoc` nhận thêm đường dẫn file để soát file khác mặc định |
| Sinh lại EERD rồi xuất hình | `python3 tools/ve_eerd.py` rồi `python3 tools/xuat_eerd.py` |
| Sinh lại hình lược đồ rồi xuất hình | `python3 tools/ve_luoc_do.py` rồi `python3 tools/xuat_luoc_do.py` |
| Dựng trang HTML của từ điển | `python3 tools/xuat_tu_dien_html.py` |
| Dựng bản LaTeX cho Overleaf | `python3 tools/xuat_latex.py` |
| Đẩy lên Overleaf | `~/.local/share/uv/tools/overleaf-sync/bin/python tools/day_len_overleaf.py --thu` để xem kế hoạch, bỏ `--thu` để đẩy thật (mất vài phút, nên chạy nền) |
| BTL2: dựng database, chạy test, đếm dòng, chạy demo | `python3 tools/chay_btl2.py dung`, `test [file]`, `dem`, `demo <file>`; cần container `btl2-sql` đang chạy và `btl2/.env` |
| BTL2: chạy ứng dụng | `npm run dev --prefix btl2/app/server` (API, cổng 3001) rồi `npm run dev --prefix btl2/app/web` (giao diện, cổng 5173); `npm test --prefix btl2/app/server` cho test máy chủ |

Chuỗi đầy đủ sau mỗi lần sửa từ điển:

```bash
python3 tools/kiem_tra_nhat_quan.py tu-dien && python3 tools/ve_eerd.py && python3 tools/kiem_tra_nhat_quan.py eerd && python3 tools/xuat_eerd.py && python3 tools/kiem_tra_nhat_quan.py van-ban && python3 tools/kiem_tra_nhat_quan.py rang-buoc && python3 tools/ve_luoc_do.py && python3 tools/kiem_tra_nhat_quan.py luoc-do && python3 tools/xuat_luoc_do.py && python3 tools/ghep_bao_cao.py
```

## Kiến trúc: một nguồn, nhiều cách trình bày

`design/data-dictionary.md` (hiện v1.10) là nguồn duy nhất cho tên thực thể, thuộc tính, quan hệ, tỉ số, ràng buộc tham gia và tập giá trị. EERD, văn xuôi 1.2.2, lược đồ SQL và văn bản Part 3 chỉ là bốn cách trình bày của cùng nội dung đó, và các script đối chiếu chúng với nhau. Muốn đổi bất cứ thứ gì thì sửa từ điển trước, tăng phiên bản, ghi Changelog cuối file, rồi chạy lại chuỗi lệnh ở trên.

Script đọc từ điển bằng cách quét bảng markdown theo dòng tiêu đề cột (`load_dict` trong `kiem_tra_nhat_quan.py`, `ve_eerd.py` cũng nhập hàm này). Bảng thực thể nhận ra nhờ header `# | Entity`, bảng quan hệ nhờ `# | Relationship`, bảng thuộc tính nhờ cột đầu `Attribute` có cột `Kind`, bảng tập giá trị nhờ cột `Values`, bảng chuyên biệt hóa nhờ cột đầu `Superclass`. Thực thể chủ của một bảng thuộc tính là chữ đầu tiên của tiêu đề gần nhất phía trên (ví dụ `#### COURSE`). Đổi tên cột, đổi tiêu đề hay chèn chữ trước tên thực thể trong tiêu đề sẽ làm script hiểu sai mà không báo rõ. Chế độ `tu-dien` còn so từ điển với các bảng trong `design/thiet-ke-U0.md` và với các con số viết cứng trong hằng `EXPECTED`.

| Đầu vào | Script | Đầu ra (sinh ra, không sửa tay) |
| --- | --- | --- |
| Từ điển, vị trí hình viết trong script | `ve_eerd.py` (hình học chống chồng lấn ở `hinh_hoc.py`) | `btl1/eerd/eerd-u0.drawio` |
| `eerd-u0.drawio` | `xuat_eerd.py` (gọi draw.io CLI, cắt bằng PyMuPDF) | `btl1/eerd/export/` |
| `btl1/mapping/schema-check.sql` (qua SQLite), bố cục ở `BANDS` | `ve_luoc_do.py` | `btl1/mapping/schema-u0.drawio` |
| `schema-u0.drawio` | `xuat_luoc_do.py` | `btl1/mapping/export/` |
| Từ điển | `xuat_tu_dien_html.py` | `design/data-dictionary.html` |
| Markdown trong `btl1/report/`, `btl1/mapping/mapping.md`, hai file PDF trong `export/` | `xuat_latex.py` | `btl1/report/overleaf/BTL/*.tex` và `Pics/` |
| Các phần markdown của báo cáo | `ghep_bao_cao.py` | `btl1/report/draft/` (bản nháp cũ, không còn là bản chính) |

Hình lược đồ sinh từ file SQL chứ không từ từ điển. Chế độ `luoc-do` là nơi hai phía gặp nhau: nó tự suy lược đồ mong đợi từ từ điển theo các bước ánh xạ của slide 3A (thuộc tính dẫn xuất không thành cột, chuyên biệt hóa theo cách 8A), so với lược đồ SQLite dựng từ `schema-check.sql`, rồi nạp `sample-data.sql` khi bật khóa ngoại. Phần đầu file dữ liệu mẫu phải chèn được, còn mỗi câu sau dòng `-- CÁC CÂU DƯỚI ĐÂY PHẢI BỊ TỪ CHỐI` phải bị chặn. Cuối cùng nó soát hình lược đồ và bảng đếm bảng, bảng cột được NULL trong `mapping.md`.

## Đường đi lên Overleaf

`main.tex` của nhóm nằm trên Overleaf, không có trong repo và Claude không sửa (trừ khi anh cho phép từng dòng). Nó chỉ `\input{BTL/content_updated}`, nên `xuat_latex.py` sinh đúng các file sau.

| File trong `btl1/report/overleaf/` | Nguồn |
| --- | --- |
| `BTL/content_updated.tex` | `1-1-reference-systems.md`, `1-2-proposed-system.md`, hình EERD và `references.md`; có các chỗ chờ `\IfFileExists` nạp ba file dưới |
| `BTL/introduction.tex` | Phần sau bìa của `0-front-matter.md` |
| `BTL/semantic-constraints.tex` | `1-3-semantic-constraints-group.md` |
| `BTL/part3-mapping.tex` | `btl1/mapping/mapping.md` và hình lược đồ |
| `Pics/` | Ảnh Udemy mà 1.1 trích, `eerd-u0-report.pdf`, `schema-u0-report.pdf` |

`xuat_latex.py` xóa mọi file trong `BTL/` và `Pics/` không nằm trong danh sách nó sinh. Một số chữ và thông số viết cứng trong script chứ không nằm trong markdown: chú thích hình EERD (có trích [14] và [15]), độ rộng cột ở `TABLE_WIDTHS`, `\uchyph=0` và emergencystretch 4em. main.tex của nhóm không có longtable và có `\arrayrulecolor` toàn cục ở bìa, nên mỗi bảng tự đặt lại màu đen và mỗi dòng bảng là một tabular riêng xếp sát nhau.

`day_len_overleaf.py` chỉ thêm hoặc cập nhật, không bao giờ xóa. Mã băm bản đã đẩy ghi ở `btl1/report/overleaf/.da-day.json`. Nếu nhóm đã sửa thẳng file trên Overleaf, script không ghi đè mà lưu bản đó vào `btl1/report/overleaf-tu-overleaf/`; khi đó dừng lại, chép phần nhóm sửa vào markdown, chạy `xuat_latex.py`, so với bản Overleaf, ghi băm bản Overleaf vào `.da-day.json` rồi mới đẩy. Không dùng `ols -l` vì nó hỏi xóa file của nhóm. Đăng nhập `ols login --path ~/.config/overleaf-sync/btl1.olauth` do anh tự gõ mật khẩu; Claude không nhập mật khẩu.

## Bẫy đã gặp

Chế độ `rang-buoc` mặc định soát `btl1/report/1-3-semantic-constraints-group.md`, bản 1.3 chính thức (25 ràng buộc đánh số 1 đến 25, chép từ Google Doc của nhóm phụ trách), với bảng R01 đến R25 ở mục 9 của từ điển v1.4. Văn bản đó đã nộp nên lỗi thuộc tính không đúng chủ chỉ là cảnh báo (R04 nhắc IsPrimary mà không gọi tên TAGGED_WITH). Bản cũ C01 đến C15 (`1-3-semantic-constraints.md`) không còn khớp mục 9, chỉ giữ cho bản nháp cũ của `ghep_bao_cao.py`.

draw.io CLI đánh số trang từ 1 (`-p 1`), và xuất PNG ở `--scale 3` bị cụt nửa dưới, nên PNG được dựng lại từ PDF bằng PyMuPDF. Chrome headless trên macOS in xong không tự thoát. pandoc trong `/opt/anaconda3` là bản x86, không chạy trên máy này.

## Quy tắc làm việc

Không sửa tay file sinh ra trong bảng trên. Muốn dời một hình trên EERD thì sửa vị trí trong `tools/ve_eerd.py`, đổi ký hiệu thì sửa script rồi ghi vào `btl1/eerd/ky-hieu.md`; muốn đổi bố cục lược đồ thì sửa `BANDS` trong `tools/ve_luoc_do.py`. Không sửa và không đổi tên file trong `materials/` (đề bài `Assignment 1.docx` và bài mẫu 9 điểm `SAMPLE.pdf`).

Từ 29/11/2026 repo dùng git (quyết định D13 của đặc tả BTL2 thay Q4 cũ), remote là repo riêng tư `hcmut-database-system-hk261/group5-online-learning-platform` trên GitHub, nhánh `main`; cách cả nhóm làm việc qua nhánh và pull request ghi ở `AGENTS.md`. Cũng ngày đó thư mục được tổ chức lại (`btl1/`, `btl2/docs/`, `design/`); bảng đường dẫn cũ sang mới nằm trong README. Commit và push chỉ khi anh bảo. Sandbox của Claude chặn ghi `.git`, nên lệnh git ghi (add, commit, push) và `gh` chạy qua tab terminal; lệnh đó chỉ nhận chữ ASCII nên message tiếng Việt viết vào file trong scratchpad rồi `git commit -F`. Lịch sử vẫn giữ thêm bằng ba cách cũ: Changelog của từ điển, Nhật ký trong kế hoạch, và bản cũ chép vào `docs/archive/` với hậu tố ngày và lý do (ví dụ `mapping-2026-10-17-truoc-them-bang-null.md`) trước mỗi lần sửa lớn, kèm một dòng trong `docs/archive/README.md`. Không xóa bản cũ. Làm xong việc nào thì cập nhật Tình hình, Tiến độ và thêm một dòng Nhật ký; làm khác kế hoạch thì ghi "Lệch kế hoạch".

Không sửa thẳng Google Doc hay Overleaf. Mọi bản mới viết ra file trong repo để anh duyệt, rồi đưa lên Overleaf bằng script. Phần của bạn khác (1.3, Part 3) chỉ chép lại khi anh báo nhóm đã chốt.

Báo cáo viết tiếng Anh, tài liệu làm việc viết tiếng Việt. Cả hai không dùng em dash hay en dash, không bullet (đề cấm bullet ở cả 1.2.1 lẫn 1.2.2, chế độ `van-ban` soát việc này), hạn chế dấu gạch chen giữa câu. Văn bản báo cáo giữ mọi câu tối đa 35 từ, tiêu đề viết hoa kiểu câu, bảng kẻ khung đủ và màu đen (không kiểu booktabs), Part 2 và Part 3 mỗi phần đúng một hình, độ dài gần bài mẫu. Không thêm phần đề không đòi; muốn thêm gì thì chỉ ra dòng rubric nó phục vụ. Không mở lại chuyện thanh toán hay thêm hệ thống tham khảo khác ngoài Udemy.
