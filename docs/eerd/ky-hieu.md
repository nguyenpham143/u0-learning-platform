# Bảng tra ký hiệu EERD

Kết quả bước 1 của T1, lập ngày 5/10/2026. Nguồn chuẩn là slide môn học trong `~/Study/HK261/Database System/Slides/` (2A_EntityRelationship Model.pdf và 2B_EERD.pdf) và giáo trình Elmasri, Navathe, *Fundamentals of Database Systems* trong thư mục `Textbook/` của cùng thư mục đó. Slide lấy hình từ giáo trình: trang 15 của 2A chính là Figure 3.2, trang 56 là Figure 3.14. Bài mẫu `materials/SAMPLE.pdf` (trang 13) cho biết giảng viên chấp nhận cách vẽ bằng draw.io. Style draw.io chép nguyên chuỗi từ `~/Downloads/lab2-eerd.drawio`, và `tools/ve_eerd.py` dùng đúng các chuỗi đó.

Mọi hình có chung phần đuôi `whiteSpace=wrap;html=1;fillColor=#FFFFFF;strokeColor=#000000;fontFamily=Helvetica;fontSize=12;fontColor=#000000;`, nên bảng dưới chỉ ghi phần khác nhau. Cột Mẫu lab2 ghi trang và id ô trong file lab2.

| Thành phần | Ký hiệu theo slide | Nguồn | Style draw.io | Mẫu lab2 |
| --- | --- | --- | --- | --- |
| Thực thể | Hình chữ nhật | 2A tr. 56 | `rounded=0`, cao 40, rộng tối thiểu 110 | Exercise 1 Library, `mat` |
| Thực thể yếu | Hình chữ nhật viền đôi | 2A tr. 48, 56 | `shape=ext;double=1;rounded=0` | Exercise 1 Library, `ed` |
| Quan hệ | Hình thoi | 2A tr. 56 | `rhombus`, cao 60, rộng xấp xỉ 9 × số ký tự + 40 | Exercise 1 Library, `pub` |
| Quan hệ định danh | Hình thoi viền đôi | 2A tr. 48, 56 | `rhombus` và `double=1` | Exercise 1 Library, `hased` |
| Thuộc tính đơn trị | Ellipse | 2A tr. 56 | `ellipse`, cao 32, rộng xấp xỉ 7.2 × số ký tự + 26, tối thiểu 70 | Exercise 1 Library, `a4` |
| Khóa thứ hai | Ellipse, tên gạch chân liền như khóa (Email) | 2A tr. 27, 29 (CAR có hai khóa, cả hai gạch chân) | như khóa | |
| Khóa | Ellipse, tên gạch chân liền | 2A tr. 28, 56 | `ellipse` và `fontStyle=4` | Exercise 1 Library, `a2` |
| Khóa riêng phần | Ellipse, tên gạch chân nét đứt | 2A tr. 15 (Name của DEPENDENT), tr. 48 | `ellipse`, nhãn bọc trong `<span style="text-decoration: underline dashed;">` | Exercise 1 Library, `a31` |
| Thuộc tính đa trị | Ellipse viền đôi | 2A tr. 56 | `ellipse` và `shape=doubleEllipse` | Exercise 1 Library, `a21` |
| Thuộc tính dẫn xuất | Ellipse nét đứt | 2A tr. 56 | `ellipse` và `dashed=1` | Exercise 1 Library, `a39` |
| Thuộc tính phức hợp | Ellipse nối với các ellipse thành phần | 2A tr. 56; 2B tr. 8 (Name gồm Fname, Minit, Lname) | ellipse thường, cạnh thường tới từng thành phần | Exercise 2 Hospital, `a26` nối `a28`, `a30` |
| Thuộc tính của quan hệ | Ellipse nối thẳng vào hình thoi | 2A tr. 15 (Hours của WORKS_ON, Start_date của MANAGES) | như thuộc tính đơn trị | |
| Tham gia bán phần | Một nét | 2A tr. 56 | `endArrow=none;startArrow=none;html=1;rounded=0;edgeStyle=none;strokeColor=#000000;` | Exercise 1 Library, `e3` |
| Tham gia toàn phần | Hai nét | 2A tr. 56 | cạnh trên thêm `shape=link;width=4;` | Exercise 1 Library, `e6` |
| Tỉ số 1, N, M | Chữ đặt sát hình thoi, mỗi cạnh một chữ | 2A tr. 15, 56 | nhãn `edgeLabel`, cỡ 13, là ô con của cạnh, cách mép hình thoi 24px | Exercise 1 Library, `c7` |
| Quan hệ đệ quy | Một hình thoi, hai cạnh thẳng từ thực thể tới hai góc hình thoi | 2A tr. 15 (SUPERVISION) | cạnh có `exitX/exitY` ở góc hình thoi và `entryX/entryY` trên thực thể | không có |
| Tên vai trò | Chữ thường (không nghiêng) đặt bên ngoài mỗi cạnh của quan hệ đệ quy | 2A tr. 15 (Supervisor, Supervisee) | style nhãn tỉ số, cỡ 12 | không có |
| Quan hệ 1:1 | Hình thoi thường, chữ 1 ở cả hai cạnh | 2A tr. 15 (MANAGES) | như quan hệ | không có |
| Vòng tròn chuyên biệt hóa | Vòng tròn chữ d (rời nhau) hoặc o (giao nhau) | 2B tr. 8, 32, 36 | `ellipse` và `fontStyle=1`, 30 × 30 | Exercise 1 Library, `d` |
| Chuyên biệt hóa toàn phần | Hai nét từ lớp cha tới vòng tròn | 2B tr. 8, 36 (PERSON tới o) | cạnh có `shape=link;width=4` | cạnh từ `d` tới `mat` |
| Ký hiệu tập con | Nửa vòng tròn nằm trên cạnh từ vòng tròn tới lớp con, miệng mở về phía vòng tròn (phía lớp cha) | 2B tr. 8, 32, 36; giáo trình mục 4.2 | `shape=requiredInterface;html=1;fillColor=none;strokeColor=#000000;strokeWidth=1.3;rotation=<góc>`, 9 × 18; góc là hướng từ vòng tròn tới lớp con; tâm ở giữa đoạn thấy được | Exercise 1 Library, `s18`, `s20` |

## Những chỗ chọn khác nguồn

| Điểm | Slide và giáo trình | SAMPLE | EERD của U0 | Lý do |
| --- | --- | --- | --- | --- |
| Màu nền hình | Thực thể và quan hệ tô xám | Trắng | Trắng | SAMPLE được 9 điểm với nền trắng, in đen trắng rõ hơn, và giống lab2 |
| Tên vai trò | Có, ở mọi quan hệ đệ quy | Không ghi (quan hệ "Is parent category of") | Có, ParentCategory và Subcategory | Theo slide; thiếu tên vai trò là chỗ dễ bị trừ điểm |
| Kiểu chữ tên vai trò | Giáo trình tr. 113 nói tên vai trò viết thường, nhưng chính Figure 3.2 viết hoa chữ đầu | | Giữ đúng tên trong từ điển | Tên vai trò còn dùng để đặt khóa ngoại ParentCategoryID, đổi thì phải sửa từ điển trước |
| Ký hiệu tập con | Nằm trên cạnh | Vẽ lệch ra ngoài cạnh | Nằm trên cạnh | Theo slide |
| Số trang | | Toàn bộ EERD kèm thuộc tính trong một hình dọc | Một trang cả sơ đồ đủ thuộc tính, thêm bốn trang góc phóng to (chốt ở bước 8 ngày 6/10) | Cả sơ đồ trên A4 chỉ còn chữ 3.3 pt; bốn góc đưa chữ lên khoảng 6.4 pt mà vẫn giữ một hình duy nhất như SAMPLE |
