# Review kế hoạch và đặc tả BTL2 (4/11/2026)

Theo yêu cầu của anh, kế hoạch [ke-hoach-btl2.md](ke-hoach-btl2.md) và đặc tả [dac-ta-btl2.md](dac-ta-btl2.md) được review bằng một luồng tám agent. Opus 5.5 và Fable 5.1 mỗi bên có ba reviewer đọc độc lập theo ba góc nhìn: đúng đề và đủ điểm (`rubric`), đúng kỹ thuật trên SQL Server 2022 (`ky-thuat`), kế hoạch có chạy được không (`tien-do`). Không reviewer nào được xem nhận định của Claude hay của model kia. Sau đó hai bên kiểm chéo: Fable soát từng phát hiện của Opus, Opus soát từng phát hiện của Fable, mỗi phát hiện nhận một phán quyết xác nhận, đúng một phần hoặc bác bỏ, kèm mức độ đặt lại.

Đầu vào gồm đề BTL2 kèm phiếu chấm (trích văn bản từ `materials/Assignment 2.docx`), kế hoạch, đặc tả, từ điển, `schema-check.sql`, `sample-data.sql`, 25 ràng buộc ở `1-3-semantic-constraints-group.md` và phần BTL2 của bài mẫu 9 điểm. Luồng chạy khoảng 14 phút và tốn khoảng 1,39 triệu token. Kết quả: 60 phát hiện, 41 được bên kia xác nhận trọn, 19 đúng một phần, không phát hiện nào bị bác bỏ. Các phát hiện "đúng một phần" phần lớn bị hạ mức độ chứ không sai về sự thật. Claude đã tự mở lại đặc tả để soát bốn điểm nặng nhất về nội dung (R08, thứ tự kiểm khi xóa, Description khi đổi Status nhanh, Score nhập tay) và thấy đúng như mô tả.

Cập nhật cùng ngày: anh duyệt sửa cả 15 việc. Kế hoạch và đặc tả đã sửa theo cột "Hướng sửa" dưới đây, kèm ba việc mức thấp nêu ngay dưới bảng; dòng Nhật ký ngày 4/11 của kế hoạch ghi chi tiết. Hai việc vẫn chờ anh: hỏi giảng viên (H1) và gán vai (H2), cả hai hạn Thứ Sáu 6/11.

## Việc nên sửa, gộp theo chủ đề

Mức độ là mức sau kiểm chéo. Cột "Nguồn" dùng mã ở phụ lục: chữ O là Opus 5.5, chữ F là Fable 5.1.

| # | Vấn đề | Mức | Nguồn | Hướng sửa |
| --- | --- | --- | --- | --- |
| 1 | Sprint 0 quá hạn 2/11 mà Cổng 0 chưa qua, chưa ai được gán vai, cột Người làm trống. Luật cổng ở dòng 9 của kế hoạch nói sprint sau chưa được bắt đầu, nên theo đúng chữ thì Sprint 1 đang bị chặn. Luật "ai không viết mục nào ở phần 2 thì mất điểm" chỉ được bảo đảm khi có phân vai | Cao | O-tien-do-1, O-rubric-7, F-rubric-2, F-tien-do-1 | Chốt H2 trong tuần này. Tách Cổng 0 thành phần chặn (phân vai, B03, máy anh) và phần làm song song (bốn máy Windows phải xong trước Cổng 1). Dời lịch các sprint sau theo ngày qua cổng thật |
| 2 | Đặc tả khẳng định đề không đòi báo cáo, nên kế hoạch không có task báo cáo hay đóng gói bài nộp. Trong khi đó phần BTL2 của bài mẫu 9 điểm dài khoảng 30 trang: mã tạo bảng, ảnh kết quả chạy, kịch bản thử trigger, ảnh ba giao diện. Câu hỏi H1 (có phải nộp file không) vẫn chưa hỏi | Cao | O-rubric-1, O-tien-do-7, F-rubric-1, F-tien-do-3 | Hỏi giảng viên ngay. Đổi câu ở dòng 5 của đặc tả thành "chưa rõ, chờ H1". Thêm task "Đóng gói và báo cáo BTL2" ở Sprint 4. Thêm vào "Xong khi" của các task SQL và giao diện việc chụp ảnh kết quả vào `docs/btl2/hinh/`, để có sẵn nếu phải viết báo cáo |
| 3 | Đường găng Sprint 1 là chuỗi nối tiếp B03, B04, B05, B07 (cả bốn của vai A) rồi B08, B10, B11, B09, B06, mỗi mắt xích chờ A chạy lại. Phụ thuộc B04 trước B05 là giả, vì B05 lấy đầu vào từ `schema-check.sql` và mục 5, 6 của đặc tả. Bảng 7.2 có khóa dành sẵn nên các file dữ liệu viết song song được | Cao | O-tien-do-4, O-tien-do-8, F-tien-do-2 | Bỏ B04 khỏi cột Cần trước của B05. Cho B07 đến B11 viết song song ngay khi có B05, chỉ chạy thử theo thứ tự. Ghi rõ việc nào của A có người dự phòng |
| 4 | Không có phương án khi hạn thật sớm hơn 30/11. Ba màn hình (3 điểm) dồn vào tuần cuối không có ngày dự trữ, và B25 của vai C chặn cả ba màn hình | Cao | O-tien-do-5, O-tien-do-6, F-tien-do-4, F-tien-do-5 | Thêm bảng phạm vi tối thiểu theo phiếu chấm (làm gì trước nếu hạn còn hai tuần). Tách B25 theo màn hình để B26 chạy được khi mới có route khóa học. Kéo khung màn hình 3.1 lên Sprint 3 |
| 5 | Đường cài trên Windows chưa ai thử. Bộ cài Developer mặc định chỉ bật xác thực Windows và tắt TCP/IP, nên đăng nhập sa và cổng 1433 đều hỏng. sqlcmd bản ODBC đi kèm bộ cài mặc định QUOTED_IDENTIFIER OFF, làm mọi câu ghi lên bảng có mục lọc có điều kiện lỗi 1934, và thủ tục, trigger lưu luôn thiết lập sai lúc tạo | Cao | O-tien-do-2, O-ky-thuat-1, F-tien-do-6 | Mục 3 của đặc tả thêm bước bật Mixed Mode và TCP 1433. `chay_btl2.py` gọi sqlcmd với `-I`, mỗi file SQL mở đầu bằng `SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;`. Cổng 0 đòi chạy `dung` thành công trên ít nhất một máy Windows |
| 6 | Thủ tục xóa của 2.1 kiểm theo thứ tự và dừng ở lỗi đầu, mà 51031 (khác Draft) đứng trước 51032 (có ghi danh). Khóa 1 đang Live nên nhận 51031, không phải 51032 như mục 7.3 và ba task B25, B26, B27 mong đợi. Khóa Draft cũng gần như không thể có ghi danh hay lần duyệt, nên 51032 và 51033 không bao giờ chạm tới, làm luật xóa yếu ở dòng "Xóa: phù hợp nghiệp vụ" của phiếu chấm | Cao | O-rubric-2 | Chọn một: kiểm 51032, 51033 trước 51031; hoặc cho xóa cả khóa Needs Fixes, Unpublished chưa có học viên. Ghi ở 7.3 khóa nào minh họa số lỗi nào |
| 7 | Tích hợp qua Drive chỉ có chiều đi lên. Thành viên không có chỗ lấy bản đã ghép mới nhất, `02-views.sql` do cả A và C cùng sửa, và không có hạn gửi nội bộ trước ngày đóng sprint | Cao | O-tien-do-3, F-tien-do-8, F-tien-do-10 | Thêm thư mục bản đã ghép trên Drive, A cập nhật sau mỗi lần test xanh. Mỗi view một file riêng. Hạn gửi file là Thứ Sáu của mỗi sprint |
| 8 | Vế "tối đa 5 lựa chọn" của R08 đã được khai báo trọn (khóa chính QuizID, QuestionNo, OptionNo cộng CHECK OptionNo từ 1 đến 5), vậy mà mục 6 vẫn xếp R08 vào nhóm chỉ cài bằng trigger. Đề cấm cài bằng trigger những gì khai báo được | Trung bình | O-rubric-5, O-ky-thuat-6, F-rubric-4, F-ky-thuat-5 | Chuyển R08 sang nhóm cài một phần bằng khai báo, trigger chỉ kiểm số đáp án đúng theo QuestionType. Sửa số đếm ở mục 6 thành tám, năm, mười hai |
| 9 | usp_Course_Update và usp_Course_Delete không có tham số người thao tác, nên ai cũng sửa, gửi duyệt hay xóa được khóa của giảng viên khác. Bài mẫu 9 điểm có kiểm quyền sở hữu ở cả hai thủ tục | Trung bình | O-rubric-4 | Thêm `@ActorInstructorID` và một số lỗi riêng; màn hình có ô "Acting as instructor", không cần đăng nhập |
| 10 | Score là cột lưu nhưng không trigger nào tính lại khi chính dòng QUIZ_ATTEMPT được chèn hoặc sửa Score, nên `UPDATE QUIZ_ATTEMPT SET Score = 100` được chấp nhận và Passed tính từ điểm giả. Giảng viên chấm "Hợp lý" dễ thử đúng thao tác này | Trung bình | O-rubric-6 | Thêm vào bảng 8.3 dòng QUIZ_ATTEMPT INSERT, UPDATE Score: tính lại Score từ view. Thêm case vào B22 |
| 11 | Ô đổi Status nhanh trên 3.2 gọi usp_Course_Update "với các cột còn lại giữ nguyên", nhưng thủ tục ghi đè mọi cột còn usp_Course_Search không trả Description. Nếu giao diện gửi thẳng dòng của danh sách thì mô tả khóa bị xóa | Trung bình | F-ky-thuat-2, O-rubric-3 | Ghi rõ ở 9.4 là API đọc `GET /api/courses/:id` trước khi gửi. Thêm case vào B27: đổi Status xong Description vẫn còn |
| 12 | Đổi chủ khóa (R03) hay đổi topic chính (R04) bằng hai câu UPDATE là bất khả: mục lọc duy nhất chặn hai chủ cùng lúc, trigger chặn bỏ cờ chủ trước. Thông báo "Assign another owner first." khuyên một bước không làm được | Trung bình | F-ky-thuat-1 | Ghi ở mục 6 cách đổi bằng một câu UPDATE chạm cả hai dòng, sửa lại thông báo. Ứng dụng không có chức năng này nên chỉ cần đúng khi vấn đáp |
| 13 | Dữ liệu mẫu dùng ngày cố định kéo tới 20/11/2026, trong khi thủ tục ghi thời điểm hiện tại. Chạy hay demo trước 20/11 sẽ có ghi danh ở tương lai và lần gửi duyệt mới sớm hơn lần cũ | Trung bình | O-rubric-9, O-ky-thuat-4 | Lùi mọi mốc của dữ liệu mẫu về trước 1/11/2026 |
| 14 | usp_Course_Search sắp xếp theo `@SortBy`, `@SortDir` mà đặc tả không nói cách cài. ASC, DESC không truyền bằng tham số được, và gộp cột chữ với cột ngày trong một biểu thức CASE gây lỗi đổi kiểu | Trung bình | O-ky-thuat-7, F-rubric-3 | Ghi mẫu ORDER BY gồm nhiều biểu thức CASE tách theo cột và theo chiều |
| 15 | Tải và độ khó lệch giữa năm vai: C giữ 2.2.2 (mục khó nhất), toàn bộ API, khung Express và hai file dữ liệu; E nhẹ ở Sprint 1. Máy demo chưa chốt. Chuẩn bị phản biện chỉ phủ phần 2 và bắt đầu sau Cổng 3 | Trung bình | O-tien-do-9, O-tien-do-10, O-tien-do-11, F-tien-do-7, F-tien-do-9 | Chuyển bớt việc của C (khung Express hoặc 09-data-5) sang người nhẹ hơn. Chốt máy demo ở B01. Kéo B30 lên sớm và phủ cả mục 1.1 |

Hai mươi ba phát hiện mức thấp còn lại nằm ở phụ lục. Đáng sửa kèm khi đụng tới mục liên quan có: CHECK `DurationMinutes > 0` lệch từ điển (từ điển cho phép 0, cả hai model cùng nêu), file dữ liệu cụm Tài khoản phải chèn INSTRUCTOR_APPLICATION trước INSTRUCTOR vì R16, và demo xóa bài của khóa 4 phải chọn bài chưa có tiến độ để khóa ngoại không chặn trước trigger R06.

## Hai model khác nhau ở đâu

| | Opus 5.5 | Fable 5.1 |
| --- | --- | --- |
| Số phát hiện | 31 | 29 |
| Bên kia xác nhận trọn | 28 | 13 |
| Bên kia cho đúng một phần | 3 | 16 |
| Bị bác bỏ | 0 | 0 |
| Phát hiện riêng đáng giá nhất | Thứ tự kiểm khi xóa (số 6), Score nhập tay (số 10), thiếu người thao tác (số 9), QUOTED_IDENTIFIER (số 5) | R03 và R04 không đổi được chủ (số 12), `02-views.sql` dùng chung và thiếu hạn gửi nội bộ (số 7) |

Hai model trùng nhau ở mọi vấn đề lớn về lịch, phân vai, báo cáo và R08, nên những vấn đề đó gần như chắc chắn có thật. Mỗi bên lại bắt được vài lỗi đặc tả mà bên kia sót; phát hiện riêng nặng nhất là số 6 của Opus.

Tỉ lệ xác nhận không đo thẳng được model nào giỏi hơn, vì nó đo cả độ khắt khe của người soát. Opus soát Fable khắt khe hơn hẳn, và mười sáu phán quyết "đúng một phần" của Opus chủ yếu là hạ mức độ (ví dụ "nghiêm trọng" xuống "cao") chứ không phải bác sự thật. Một lần chạy không đủ để kết luận model nào lập kế hoạch tốt hơn. Điều rút ra được là dùng hai model khác nhau thì phủ rộng hơn một model.

## Phụ lục: toàn bộ 60 phát hiện

Văn bản do các agent viết, giữ nguyên, chỉ thêm tiền tố model vào mã.

### Phát hiện của Opus 5.5, do Fable 5.1 kiểm chéo

**Nhận xét chung, góc đúng đề và đủ điểm:** Đặc tả phủ được từng dòng phiếu chấm, và cách hiểu các ý khó của đề (số bảng ở 2.3, B trước A ở 2.2.2, chọn đối tượng cho màn hình 3.3) đều đúng. Chỗ hở lớn nhất nằm ở hai nơi. Kế hoạch không có task báo cáo nào, trong khi bài mẫu 9 điểm nộp hơn 30 trang báo cáo cho BTL2. Phần xóa của 2.1 có thứ tự kiểm tự mâu thuẫn với kịch bản demo. Ngoài ra còn vài chỗ dễ bị trừ khi vấn đáp: sửa nhanh trên danh sách làm mất Description, thủ tục không kiểm ai được sửa hay xóa khóa, và một vế của R08 khai báo được nhưng lại xếp vào trigger.

#### O-rubric-1 (mức gốc cao; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Dòng 5, mục 12 dòng 519; ke-hoach-btl2.md B01 bước 1 (dòng 111), H1 (dòng 405)

**Vấn đề:** Đặc tả khẳng định đề không đòi báo cáo, nên kế hoạch không có task viết báo cáo hay đóng gói bài nộp. Bài mẫu 9 điểm cùng giảng viên thì có hẳn phần BTL2 viết thành báo cáo. Câu hỏi về việc có phải nộp file hay không vẫn chưa được hỏi, dù hạn H1 là 2/11 đã qua.

**Bằng chứng:** Đặc tả dòng 5: "Đề không đòi báo cáo; điểm chấm theo phiếu ở cuối đề". Mục 12 vẫn để mở câu "Có phải nộp file nào không (script SQL, mã nguồn, báo cáo ngắn)", và H1 ở trạng thái "Chưa có". Trong materials/SAMPLE.pdf, các trang có chân trang "Assignment 2 for Database Systems" từ 14/46 đến 45/46 gồm: mục 5 (CREATE TABLE, Figure 11 kết quả chạy, dữ liệu mẫu, ba thủ tục 5.3 kèm giải thích, trigger kèm "Trigger Testing Scenarios" và Figure 13 đến 15, thủ tục và hàm kèm lệnh gọi và ảnh kết quả Figure 16, 17) và mục 6 (ảnh ba giao diện, Figure 18 đến 25). Trong 31 task chỉ B26 bước 5 có chụp ảnh, ba ảnh cho màn hình 3.1.

**Đề xuất:** Hỏi giảng viên ngay tuần này. Trong lúc chờ, thêm một task Sprint 4 tên "Đóng gói và báo cáo BTL2", dàn theo mục 5, 6 của bài mẫu. Thêm vào dòng "Xong khi" của B05, B07 đến B11, B19, B21 đến B24, B26 đến B28 việc chụp ảnh kết quả chạy hoặc ảnh màn hình, lưu vào docs/btl2/hinh/, để nếu phải nộp báo cáo thì không phải dựng lại cảnh demo.

**Kiểm chéo:** Đặc tả dòng 5 ghi "Đề không đòi báo cáo"; mục 12 dòng 519 vẫn để mở câu nộp file; H1 dòng 405 "Chưa có". Văn bản đề (de-btl2.txt) quả thật không có chữ report, nhưng materials/SAMPLE.pdf có chân trang "Assignment 2 for Database Systems" trên mọi trang từ 3/46 đến 46/46 (không chỉ 14 đến 45 như reviewer ghi), tức toàn bộ 46 trang là báo cáo nộp cho BTL2, gồm mục 5 (CREATE TABLE, Figure 11, ba thủ tục, Trigger Testing Scenarios trang 26, Figure 13 đến 17) và mục 6 (Figure 18 đến 25 giao diện). Kế hoạch chỉ có B26 bước 5 (dòng 343) chụp ảnh. Nghi vấn có cơ sở mạnh, cần hỏi giảng viên và dự phòng task đóng gói.

#### O-rubric-2 (mức gốc cao; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 8.1.2 dòng 320, mục 8.1.4 dòng 355 đến 360, mục 8.1.3 dòng 343 đến 349, bảng 7.3 dòng 290; ke-hoach-btl2.md B25 bước 3 (dòng 328), B26 bước 4 (dòng 342), B27 bước 3 (dòng 353)

**Vấn đề:** Thủ tục xóa kiểm theo thứ tự và dừng ở lỗi đầu tiên, mà 51031 (Status khác Draft) đứng trước 51032 (có ghi danh). Khóa 1 đang Live nên sẽ nhận 51031, không phải 51032 như demo và ba task mong đợi. Thêm nữa, 51032 và 51033 gần như không bao giờ xảy ra. Bảng 8.1.3 không có đường nào đưa khóa về Draft, nên khóa Draft không thể có PUBLICATION_REVIEW. Việc chỉ ghi danh vào khóa Live cũng chỉ là quy ước của dữ liệu mẫu. Vậy luật xóa thực chất chỉ còn một điều kiện ("chỉ Draft"), yếu ở dòng "Xóa: kiểm tra các ràng buộc, phù hợp nghiệp vụ" của phiếu chấm.

**Bằng chứng:** Đặc tả dòng 320: "Kiểm theo thứ tự trong bảng, dừng ở lỗi đầu tiên". Dòng 290: "xóa khóa 1 bị chặn vì có ghi danh". B25 bước 3: "DELETE /api/courses/1 trả 400 và code 51032". B26 bước 4 và B27 bước 3: "xóa khóa 1 hiện 51032". Bảng 8.1.3 chỉ cho Draft đi sang Draft hoặc In Review.

**Đề xuất:** Chọn một trong hai cách rồi sửa đồng bộ 7.3, 8.1.4 và ba dòng Xong khi. Cách thứ nhất: kiểm 51032, 51033 trước 51031, để khóa 1 báo đúng lý do có học viên. Cách thứ hai: cho xóa cả khóa Needs Fixes, Unpublished chưa có ghi danh, để mỗi số lỗi đều có một khóa thật trong dữ liệu mẫu chạm tới. Ghi vào 7.3 khóa nào minh họa số lỗi nào.

**Kiểm chéo:** Bảng 8.1.4 (dòng 355 đến 360) xếp 51031 (Status khác Draft) trước 51032 (có ENROLLMENT); câu "Kiểm theo thứ tự trong bảng, dừng ở lỗi đầu tiên" ở dòng 320 nằm dưới 8.1.2 nhưng người viết thủ tục sẽ áp cho 8.1.4 theo cùng mẫu. Khóa 1 Live nên nhận 51031, trái với dòng 290 "xóa khóa 1 bị chặn vì có ghi danh", B25 bước 3 dòng 328, B26 bước 4 dòng 342, B27 bước 3 dòng 353 đều chờ 51032. Bảng 8.1.3 (dòng 345 đến 349) không có đường về Draft, 7.1 dòng 253 chèn khóa ở Draft trước khi có PUBLICATION_REVIEW, và mục 6 không có ràng buộc nào cấm ghi danh vào khóa Draft (dòng 277 chỉ là quy ước dữ liệu mẫu), nên 51032, 51033 không bao giờ chạm tới khi kiểm sau 51031. Ba dòng Xong khi sẽ sai ngay khi test.

#### O-rubric-3 (mức gốc trung bình; kiểm chéo: đúng một phần, mức thấp)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 8.1.1 dòng 316, mục 8.4 dòng 416, mục 9.4 dòng 483

**Vấn đề:** Ô đổi nhanh Status trên danh sách 3.2 gọi usp_Course_Update "với các cột còn lại giữ nguyên". Nhưng thủ tục ghi đè mọi cột và nhận NULL là xóa giá trị, còn usp_Course_Search lại không trả cột Description. Màn hình vì thế không có Description để gửi lại, nên đổi Status trên danh sách sẽ xóa im lặng mô tả khóa học. Lỗi này rơi đúng vào thao tác sửa trên danh sách mà phiếu 3.2 chấm.

**Bằng chứng:** Dòng 316: "usp_Course_Update ghi đè mọi cột được truyền; cột cho phép NULL nhận NULL thì xóa giá trị". Dòng 416 liệt kê cột trả về của Search: CourseID, Title, Subtitle, Level, Language, Status, CategoryID, CategoryName, ParentCategoryName, OwnerID, OwnerName, CreatedAt, PublishedAt (không có Description). Dòng 483: "ô chọn Status đổi nhanh (gọi usp_Course_Update với các cột còn lại giữ nguyên)".

**Đề xuất:** Chọn một cách và ghi vào 9.4. Cách thứ nhất: khi đổi Status nhanh, API đọc GET /api/courses/:id trước rồi gửi đủ cột. Cách thứ hai: thêm Description vào cột trả về của usp_Course_Search. Thêm vào B27 một case: đổi Status của khóa có Description, sau đó Description vẫn còn.

**Kiểm chéo:** Dòng 316 (Update ghi đè mọi cột, NULL xóa giá trị), dòng 416 (Search không trả Description) và dòng 483 (ô Status đổi nhanh gọi Update "với các cột còn lại giữ nguyên") đều đúng như trích. Nhưng bảng 9.2 dòng 455 đã có GET /api/courses/:id trả một dòng COURSE, nên giao diện có sẵn đường lấy Description trước khi gọi Update; kết luận "sẽ xóa im lặng" là thổi phồng. Vấn đề thật là 9.4 không nói cách lấy các cột còn lại và B27 không có case kiểm Description còn nguyên sau khi đổi Status nhanh.

#### O-rubric-4 (mức gốc trung bình; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 8.1.1 dòng 309 đến 313, mục 8.1.4 dòng 362, D5 dòng 37

**Vấn đề:** Thủ tục sửa và xóa COURSE không có tham số người thao tác, nên ai cũng sửa, gửi duyệt hay xóa được khóa của giảng viên khác. Điều này đi ngược chính lý do xóa ở 8.1.4 ("giảng viên dọn khóa nháp"). Phiếu chấm có dòng "Phù hợp nghiệp vụ" cho cả Sửa lẫn Xóa, và bài mẫu 9 điểm đã kiểm quyền sở hữu ở cả hai thủ tục này. Ở R14 (D5), đặc tả đã quan tâm ai là người thao tác, còn ở 2.1 thì không.

**Bằng chứng:** Chữ ký dòng 309 đến 313 chỉ có @CourseID và các cột, không có người thao tác. Dòng 362: "giảng viên dọn khóa nháp bỏ dở hoặc tạo nhầm". SAMPLE.pdf trang 23 và 24/46, UpdateProductInfo và DeleteProduct nhận p_seller_account_id rồi báo "Permission Error: You can only modify products that belong to your own store!".

**Đề xuất:** Thêm @ActorInstructorID vào usp_Course_Update và usp_Course_Delete, kèm số lỗi riêng như 51012 "Instructor {id} does not teach course {cid}.". Giới hạn chỉ chủ khóa được xóa hoặc gửi duyệt. Màn hình 3.1, 3.2 thêm ô chọn "Acting as instructor" (không cần đăng nhập). Bổ sung case vào B21 bước 1.

**Kiểm chéo:** Chữ ký ở dòng 309 đến 313 của usp_Course_Update và usp_Course_Delete chỉ có @CourseID và các cột, không có người thao tác; dòng 362 nêu lý do xóa là "giảng viên dọn khóa nháp". SAMPLE.pdf trang in 23/46 (trang PDF 24): UpdateProductInfo và DeleteProduct nhận p_seller_account_id và THROW "Permission Error: You can only modify products that belong to your own store!". D5 dòng 37 dùng SESSION_CONTEXT cho người thao tác ở R14 nhưng 8.1 không. Phiếu chấm có "Phù hợp nghiệp vụ" cho Sửa và Xóa. Khoảng trống thiết kế có thật.

#### O-rubric-5 (mức gốc trung bình; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 6 dòng 216 và dòng 229 (R08); mục 5.3 dòng 157

**Vấn đề:** Vế "tối đa 5 lựa chọn" của R08 đã được cài trọn bằng khai báo. ANSWER_OPTION có khóa chính (QuizID, QuestionNo, OptionNo) và CK_ANSWER_OPTION_OptionNo giữ OptionNo trong khoảng 1 đến 5. Vậy mà mục 6 vẫn xếp R08 vào nhóm chỉ cài bằng trigger, và trg_ANSWER_OPTION_R08_OptionRules được giao kiểm cả vế này. Làm vậy là vi phạm lưu ý của đề, và giảng viên dễ hỏi đúng chỗ này.

**Bằng chứng:** Đề: "Constraints that can be enforced directly within table creation statements should not be implemented using triggers." Dòng 157: CK_ANSWER_OPTION_OptionNo `OptionNo BETWEEN 1 AND 5`. schema-check.sql: ANSWER_OPTION có PRIMARY KEY (QuizID, QuestionNo, OptionNo). Dòng 216 xếp R08 vào nhóm mười ba ràng buộc chỉ cài được bằng trigger. Dòng 229 ghi R08 "Tối đa 5 lựa chọn ..." cài bằng trigger.

**Đề xuất:** Chuyển R08 sang nhóm cài một phần bằng khai báo. Đổi CK_ANSWER_OPTION_OptionNo thành CK_ANSWER_OPTION_R08_MaxFive. Trigger chỉ kiểm số đáp án đúng theo QuestionType. Sửa lại số đếm ở dòng 216 thành tám khai báo trọn, năm một phần, mười hai chỉ trigger. Thêm R08 vào danh sách khai báo của B05 bước 3 và B06 bước 1.

**Kiểm chéo:** Dòng 157: CK_ANSWER_OPTION_OptionNo `OptionNo BETWEEN 1 AND 5`; schema-check.sql dòng 216: PRIMARY KEY (QuizID, QuestionNo, OptionNo). Hai thứ này cộng lại đã bảo đảm mỗi câu tối đa 5 lựa chọn. Vậy mà dòng 216 của đặc tả đếm R08 trong "Mười ba ràng buộc chỉ cài được bằng trigger" và dòng 229 ghi Cách cài là "Trigger" cho cả vế "Tối đa 5 lựa chọn". Đề dòng 4 và 15 cấm dùng trigger cho ràng buộc khai báo được. Lỗi phân loại dễ bị hỏi ở rubric 1.1; trùng với ky-thuat-6.

#### O-rubric-6 (mức gốc trung bình; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 8.3 dòng 390 và 397; bảng 7.2 dòng 280

**Vấn đề:** Score và Passed là cột lưu, nhưng không trigger nào tính lại Score khi chính dòng QUIZ_ATTEMPT được chèn hoặc sửa. Hệ quả là câu INSERT kèm Score = 5, hay câu UPDATE QUIZ_ATTEMPT SET Score = 100, đều được chấp nhận, và Passed bị tính từ điểm giả. Giảng viên chấm "Hợp lý" cho trigger dẫn xuất dễ thử đúng thao tác này. Ngoài ra, bảng DML của 8.3 cũng chưa trả lời câu hỏi ai được ghi tay vào Score.

**Bằng chứng:** Dòng 397: trg_QUIZ_ATTEMPT_Passed chạy khi INSERT và khi UPDATE Score, SubmittedAt, QuizID, nhưng chỉ ghi "Passed của chính dòng đó". Dòng 280: "không chèn Score, Passed (trigger tính)" mới chỉ là quy ước của dữ liệu mẫu.

**Đề xuất:** Cho trigger trên QUIZ_ATTEMPT (INSERT và UPDATE) tính lại Score từ vw_AttemptQuestionResult trước rồi mới tính Passed. Như vậy giá trị ghi tay luôn bị ghi đè, và thứ tự Score trước Passed vẫn được giữ. Ghi việc này vào bảng DML 8.3, và thêm vào B22 bước 3 một case UPDATE Score trực tiếp, sau đó Score về đúng giá trị tính được.

**Kiểm chéo:** Dòng 397: trg_QUIZ_ATTEMPT_Passed chạy khi INSERT và UPDATE Score, SubmittedAt, QuizID nhưng chỉ tính "Passed của chính dòng đó"; bảng 8.3 (dòng 392 đến 398) không có trigger nào tính lại Score khi chính QUIZ_ATTEMPT bị chèn hay sửa. Dòng 135: Score NOT NULL mặc định 0 với CHECK (Score >= 0), nên INSERT kèm Score = 5 hay UPDATE Score = 100 được chấp nhận và Passed tính từ giá trị giả. Dòng 280 "không chèn Score, Passed" chỉ là quy ước dữ liệu mẫu. B22 bước 3 (dòng 291) không có case này.

#### O-rubric-7 (mức gốc trung bình; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Dòng 3, Lịch sprint dòng 61 đến 65, bảng Tiến độ dòng 71 đến 101, H1 và H2 dòng 405, 406

**Vấn đề:** Luật "ai không viết mục nào ở phần 2 thì mất điểm BTL2" được bảo đảm bằng cách gán vai. Thế nhưng đến 4/11 chưa ai được gán vai, cột Người làm còn trống, Sprint 1 đã bắt đầu từ 3/11, và hạn H2 là 2/11 đã qua. Lịch lại giả định demo sau 30/11, dồn cả ba điểm phần 3 và task giải thích chéo B30 (để tránh án phạt không hiểu mục của người khác) vào sprint cuối. Nếu ngày demo sớm hơn thì phần mất trước tiên là phần nhiều điểm và nhiều rủi ro phạt nhất.

**Bằng chứng:** Dòng 3: "lịch dưới giả định demo sau Thứ Hai 30/11/2026". Dòng 406: H2 "Ai giữ vai nào ... Chưa chốt". Mọi dòng Tiến độ đều trống cột Người làm. B26 đến B28 và B30 nằm ở Sprint 4 (24/11 đến 30/11).

**Đề xuất:** Chốt H2 và điền cột Người làm ngay. Ghi sẵn một phương án khi hạn sớm: dựng khung ba màn hình gọi được thủ tục giả lập ngay ở Sprint 2, và để mỗi người viết trang giải thích (B30 bước 1) ngay khi xong mục phần 2 của mình, không chờ Sprint 4.

**Kiểm chéo:** Kế hoạch dòng 3 giả định demo sau 30/11; dòng 406 H2 "Chưa chốt"; cột Người làm của B01 đến B31 (dòng 71 đến 101) trống hết; B26, B27, B28, B30 ở Sprint 4 (dòng 96 đến 100, lịch dòng 65). Đề dòng 44 phạt thành viên không viết mục phần 2, dòng 54 phạt không hiểu mục của người khác. Hôm nay 4/11 chưa ai có vai. Trùng nội dung với tien-do-1 và tien-do-6.

#### O-rubric-8 (mức gốc thấp; kiểm chéo: xác nhận, mức thấp)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 8.1.2 dòng 330, 331

**Vấn đề:** Hai thông báo gộp hai lỗi khác nhau vào một câu, trong khi đề nhấn mạnh thông báo phải chỉ đúng vấn đề. Với 51006, khi CategoryID là NULL thì câu thành "Category  does not exist." và mất số. Với 51005, câu gộp cả trường hợp bỏ trống lẫn quá 40 ký tự mà không nói độ dài thật, khác cách 51002, 51003 đã làm.

**Bằng chứng:** Dòng 330: 51005 "Language rỗng hoặc dài hơn 40 ký tự" dùng chung câu "Course language is required and must be at most 40 characters.". Dòng 331: 51006 "CategoryID NULL hoặc không tồn tại" dùng câu `Category {id} does not exist.`. Đề: "Provide meaningful error messages that clearly indicate the specific issue".

**Đề xuất:** Tách mỗi lỗi thành hai số. Ví dụ: "Course category is required." và "Category {id} does not exist."; "Course language is required." và "Course language must be at most 40 characters (got {n}).". Sửa B21 bước 1 theo.

**Kiểm chéo:** Dòng 330: 51005 gộp "Language rỗng hoặc dài hơn 40 ký tự" vào một câu không nêu độ dài thật, khác 51002, 51003 (dòng 327, 328) có "(got {n})". Dòng 331: 51006 gộp "CategoryID NULL hoặc không tồn tại" vào `Category {id} does not exist.`; CONCAT trong SQL Server coi NULL là chuỗi rỗng nên câu thành "Category  does not exist.". Đề dòng 9 đòi thông báo chỉ đúng vấn đề.

#### O-rubric-9 (mức gốc thấp; kiểm chéo: xác nhận, mức thấp)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 7.1 dòng 253, bảng 7.3 dòng 294

**Vấn đề:** Ngày giờ của dữ liệu mẫu kéo đến 20/11/2026, trong khi ngày demo chưa biết. Nếu demo trước 20/11, dữ liệu sẽ có ghi danh, bài hoàn thành và đánh giá nằm ở tương lai. Khóa mới tạo qua usp_Course_Insert lấy giờ hiện tại nên lại trông cũ hơn dữ liệu sẵn có. Như vậy dễ bị chấm "dữ liệu vô nghĩa" ở dòng 1.2 của phiếu chấm.

**Bằng chứng:** Dòng 253: "Mọi ngày giờ nằm trong khoảng 1/9/2026 đến 20/11/2026". Dòng 294: học viên 10 hoàn thành bài các ngày 16 đến 19/11, tính chuỗi đến 20/11. Dòng 316: usp_Course_Insert đặt CreatedAt là thời điểm hiện tại.

**Đề xuất:** Dời mốc cuối của dữ liệu về trước ngày demo sớm nhất có thể, ví dụ đến 4/11/2026, rồi dời theo các ngày ở 7.3 và các con số mong đợi ở B23, B24, B25, B28. Hoặc ghi rõ rằng mốc này phải chỉnh khi biết H1.

**Kiểm chéo:** Dòng 253: ngày giờ dữ liệu mẫu tới 20/11/2026; dòng 294: học viên 10 hoàn thành bài 16 đến 19/11; dòng 316: usp_Course_Insert lấy thời điểm hiện tại; kế hoạch dòng 3 và mục 12 xác nhận ngày demo chưa biết. Nếu demo trước 20/11 thì dữ liệu nằm ở tương lai. Trùng gốc với ky-thuat-4.

**Nhận xét chung, góc đúng kỹ thuật:** Phần cài ràng buộc trên SQL Server nhìn chung được tính kỹ: dùng mục lọc duy nhất đúng chỗ, R23 làm bằng khóa ngoại ghép, chuỗi trigger lồng Score rồi Passed đúng với RECURSIVE_TRIGGERS OFF, và cascade của D9 không vướng trigger R03. Lỗ hổng chính nằm ở chỗ giáp ranh: tùy chọn SET khi tạo đối tượng trên máy Windows, thứ tự chèn dữ liệu mẫu so với trigger, việc trộn ngày cố định với giờ hiện tại, và vài thao tác UPDATE cột khóa chưa được liệt kê. Hai chỗ có thể bị hỏi khi vấn đáp: R08 xếp sai nhóm khai báo, và demo xóa bài của 2.2.1 có thể ra lỗi khóa ngoại thay vì lỗi R06.

#### O-ky-thuat-1 (mức gốc cao; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 3 (dòng 51), mục 4 (dòng 106), mục 6 (R02, R03, R04, R14), mục 8.1.1 (dòng 316)

**Vấn đề:** Đây là nghi vấn có cơ sở. Đặc tả không ép QUOTED_IDENTIFIER ON khi chạy script. Bộ cài SQL Server trên Windows thường cài kèm sqlcmd bản ODBC, và bản này mặc định QUOTED_IDENTIFIER OFF. Nếu nó đứng trước go-sqlcmd trong PATH, mọi thủ tục và trigger sẽ lưu QI OFF lúc tạo. Từ đó mọi câu ghi vào bảng có mục lọc duy nhất (INSTRUCTOR_APPLICATION, TEACHES, TAGGED_WITH, QUESTION_REPLY) đều hỏng với lỗi 1934. usp_Course_Insert cũng hỏng vì nó chèn TEACHES. Trên máy Mac thì không sao, vì go-sqlcmd luôn bật QI (đã thử `sqlcmd -?`: "Quoted identifiers are always enabled").

**Bằng chứng:** Mục 3 chỉ ghi "go-sqlcmd (winget install sqlcmd)" cho Windows. Mục 4 ghi chay_btl2.py "gọi sqlcmd với cờ -b". Mục 6 khai báo UX_INSTRUCTOR_APPLICATION_R02_OnePending, UX_TEACHES_R03_OneOwner, UX_TAGGED_WITH_R04_OnePrimary, UX_QUESTION_REPLY_R14_OneTop đều có WHERE. Mục 8.1.1: usp_Course_Insert "thêm dòng TEACHES (IsOwner 1, IsVisible 1)". Toàn đặc tả không có chữ QUOTED_IDENTIFIER hay ANSI_NULLS.

**Đề xuất:** Ghi vào mục 5.5 luật: mỗi file SQL mở đầu bằng `SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON;` và đặt lại trước mỗi lô CREATE PROCEDURE hay CREATE TRIGGER. chay_btl2.py truyền thêm cờ -I. Harness test soát OBJECTPROPERTY(id, 'ExecIsQuotedIdentOn') = 1 cho mọi thủ tục và trigger. Ở B02, mỗi máy Windows chạy `where sqlcmd` để biết đang dùng bản nào.

**Kiểm chéo:** grep QUOTED_IDENTIFIER, ANSI_NULLS và cờ -I trên cả đặc tả lẫn kế hoạch không ra dòng nào. Mục 6 có bốn mục lọc có điều kiện (dòng 223, 224, 225, 235) và SQL Server đòi QUOTED_IDENTIFIER ON cho mọi DML lên bảng có mục lọc (lỗi 1934); thủ tục và trigger lưu QI lúc tạo. Mục 3 dòng 51 chỉ định go-sqlcmd (luôn bật QI) cho Windows, nhưng bộ cài SQL Server Windows kèm sqlcmd ODBC (mặc định QI OFF) và thứ tự PATH quyết định bản nào chạy. Hạ xuống trung bình vì lỗi này nổ to ngay ở lần chạy `dung` đầu tiên trên máy Windows (cả 09-data chèn TEACHES cũng hỏng), không âm thầm tới demo, và sửa chỉ cần hai dòng SET cộng cờ -I.

#### O-ky-thuat-2 (mức gốc trung bình; kiểm chéo: đúng một phần, mức thấp)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 7.2 (dòng 259 đến 273); kế hoạch B07, B08 (ke-hoach-btl2.md dòng 187, 188)

**Vấn đề:** Bảng 7.2 và hai task B07, B08 liệt kê bảng theo thứ tự ngược với thứ tự trigger đòi khi chạy với mọi trigger bật (D10). Ở 09-data-1, INSTRUCTOR đứng trước INSTRUCTOR_APPLICATION, nên trg_INSTRUCTOR_R16_Approved chặn ngay. Ở 09-data-2, PUBLICATION_REVIEW đứng trước MODULE và LESSON, nên trg_PUBLICATION_REVIEW_R06 chặn vì khóa chưa có bài. Dữ liệu viết ở Sprint 1 khi chưa có trigger, nên lỗi chỉ lộ ra ở B20 và phải viết lại.

**Bằng chứng:** Dòng 261 và 263: INSTRUCTOR rồi mới INSTRUCTOR_APPLICATION, cùng file 09-data-1. Dòng 271 đến 273: PUBLICATION_REVIEW, MODULE, LESSON, cùng file 09-data-2. Kế hoạch dòng 188 lặp đúng thứ tự đó. Mục 6, R16: trigger chạy khi "INSERT trên INSTRUCTOR". Mục 8.2: PUBLICATION_REVIEW INSERT bị kiểm điều kiện gửi duyệt.

**Đề xuất:** Thêm cột Thứ tự chèn vào bảng 7.2, hoặc một đoạn ghi rõ thứ tự. 09-data-1 chèn USER_ACCOUNT, ADMINISTRATOR, LEARNER, INSTRUCTOR_APPLICATION rồi mới INSTRUCTOR. 09-data-2 chèn COURSE ở Draft, MODULE, LESSON, outcome, TAGGED_WITH, TEACHES, rồi mới UPDATE sang In Review kèm PUBLICATION_REVIEW như mục 7.1 đã tả. Sửa thứ tự ở B07, B08 cho khớp.

**Kiểm chéo:** Bảng 7.2 dòng 261, 263 và B07 dòng 187 liệt kê INSTRUCTOR trước INSTRUCTOR_APPLICATION, và R16 (dòng 237) chặn INSERT INSTRUCTOR chưa có đơn Approved; không chỗ nào ghi thứ tự chèn cho cụm Tài khoản, nên phần này đúng. Phần Khóa học thì đặc tả đã xử lý: 7.1 dòng 253 ghi rõ "chèn ở Draft, thêm nội dung và topic, sửa sang In Review kèm một PUBLICATION_REVIEW", và B07 đến B11 bước 1 (dòng 195) bắt "Khóa học đi đúng vòng đời ở 7.1 dù Sprint 1 chưa có trigger". Bảng 7.2 là bảng đếm dòng và khóa, không phải thứ tự chèn. Chỉ còn thiếu một câu cho 09-data-1.

#### O-ky-thuat-3 (mức gốc trung bình; kiểm chéo: xác nhận, mức thấp)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 7.3 dòng 291, mục 8.2 dòng 376 và 382

**Vấn đề:** Demo "xóa một bài của khóa 4 bị chặn" có thể không ra thông báo R06. SQL Server kiểm khóa ngoại trước. Nếu ràng buộc khai báo vi phạm thì trigger AFTER không chạy. Khóa 4 có một ghi danh, nên bài bị xóa rất có thể đã có dòng LESSON_PROGRESS. Bài đó cũng có thể là RelatedLessonID của một câu hỏi quiz, hoặc LessonID của một COURSE_QUESTION. Khi đó lệnh DELETE trả lỗi 547 của khóa ngoại chứ không phải lỗi 50006. Demo 2.2.1 hỏng đúng lúc giảng viên chấm.

**Bằng chứng:** Dòng 291: "Khóa 4 đang Live có đúng 5 bài ... để demo xóa bài". Dòng 277: khóa 4 có 1 ghi danh. Dòng 278: LESSON_PROGRESS có 60 dòng. Mục 2 D9: khóa ngoại là NO ACTION trừ bốn bảng.

**Đề xuất:** Ghi rõ trong 7.3 bài nào của khóa 4 dùng cho demo xóa: bài đó không có LESSON_PROGRESS, không là RelatedLessonID, không có COURSE_QUESTION trỏ tới. Thêm một câu vào 8.2 giải thích rằng xóa bài đã có tiến độ học bị khóa ngoại chặn trước trigger, để trả lời khi vấn đáp.

**Kiểm chéo:** Dòng 291 chỉ nói khóa 4 có 5 bài để demo xóa bài, không nói bài nào; dòng 277 khóa 4 có 1 ghi danh; dòng 278 LESSON_PROGRESS 60 dòng; D9 dòng 41 khóa ngoại NO ACTION. schema-check.sql dòng 244: LESSON_PROGRESS tham chiếu LESSON. SQL Server kiểm khóa ngoại trước và không chạy trigger AFTER khi ràng buộc vi phạm, nên bài có tiến độ sẽ ra lỗi 547 thay vì 50006. Hạ xuống thấp vì B19 bước 4 (dòng 253) bắt chạy demo "in đủ năm bước" nên người viết sẽ phát hiện và chọn bài khác trước demo; chỉ cần ghi rõ ở 7.3.

#### O-ky-thuat-4 (mức gốc trung bình; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 7.1 dòng 253, mục 8.1.1 dòng 316, mục 8.1.3 dòng 345, mục 6 dòng 241 (R20), mục 5.1 dòng 127

**Vấn đề:** Dữ liệu mẫu dùng ngày cố định tới 20/11/2026, nhưng thủ tục ghi thời điểm hiện tại. Nếu chạy trước 20/11 (cả Sprint 2 và 3), lệnh gửi lại khóa 7 tạo một PUBLICATION_REVIEW có SubmittedAt sớm hơn lần duyệt cũ trong dữ liệu mẫu. R20 lấy "lần gần nhất là SubmittedAt lớn nhất", nên sẽ coi lần cũ (Needs Fixes) là lần gần nhất. Khi đó test duyệt rồi cho Live bị chặn sai, và kết quả test đổi theo ngày chạy. Ngược lại, sau 20/11, nếu test đặt ReviewedAt bằng ngày cố định thì vi phạm CHECK R18 `ReviewedAt > SubmittedAt`. Thêm nữa, với DATETIME2(0), gửi và duyệt trong cùng một giây cũng vi phạm phép so sánh chặt.

**Bằng chứng:** Dòng 253: "Mọi ngày giờ nằm trong khoảng 1/9/2026 đến 20/11/2026 ... không dùng GETDATE()". Dòng 316: "CreatedAt là thời điểm hiện tại". Dòng 345: "thêm PUBLICATION_REVIEW mới (SubmittedAt hiện tại ...)". Dòng 241: "Lần gần nhất là SubmittedAt lớn nhất, hòa thì PublicationReviewID lớn nhất". Hôm nay là 4/11/2026.

**Đề xuất:** Cho R20 xác định lần gần nhất bằng PublicationReviewID lớn nhất. Cột này là IDENTITY nên luôn tăng, và dữ liệu mẫu chèn khóa tăng dần. Hoặc dời mọi ngày của dữ liệu mẫu về trước 4/11/2026. Test của R18 và R20 dùng ngày lấy từ dòng vừa tạo (DATEADD trên SubmittedAt) chứ không viết ngày cứng.

**Kiểm chéo:** Dòng 253 (ngày cố định tới 20/11, không GETDATE), dòng 316 (CreatedAt hiện tại), dòng 345 (PUBLICATION_REVIEW mới SubmittedAt hiện tại), dòng 241 (R20 lấy SubmittedAt lớn nhất, hòa thì ID lớn nhất) đều đúng như trích. Đặc tả không chốt ngày của lần duyệt Needs Fixes của khóa 7, nên nếu ngày đó nằm sau ngày chạy test thì lần gửi lại qua thủ tục có SubmittedAt nhỏ hơn và R20 chọn sai lần gần nhất; kết quả test đổi theo ngày chạy. CHECK R18 dòng 239 so sánh chặt `ReviewedAt > SubmittedAt` trên DATETIME2(0) (dòng 127) nên gửi và duyệt trong cùng giây bị chặn. Đề xuất dùng PublicationReviewID lớn nhất là hợp lý vì cột này IDENTITY (dòng 123).

#### O-ky-thuat-5 (mức gốc trung bình; kiểm chéo: đúng một phần, mức thấp)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 6, các dòng R03 (224), R06 (375), R11 (232), R13 (234), R14 (235), R16 (237)

**Vấn đề:** Cột "Thao tác được kiểm" sót vài câu UPDATE cột khóa mà SQL Server vẫn cho chạy, vì không có khóa ngoại nào trỏ tới các cột đó. Ở LESSON_PROGRESS, UPDATE EnrollmentID đưa dòng tiến độ cuối cùng của một lần ghi danh đã có đánh giá sang chỗ khác, làm sai R11. Ở QUESTION_REPLY, UPDATE QuestionID chuyển câu trả lời sang câu hỏi của khóa khác, vượt qua R13; nếu dòng đó có IsTopAnswer = 1 thì còn vượt qua vế "giảng viên chọn" của R14. Ở INSTRUCTOR, UPDATE UserID của giảng viên chưa có TEACHES vượt qua R16. Ở PUBLICATION_REVIEW, UPDATE CourseID vượt qua R06. Cuối cùng, INSERT COURSE trực tiếp với Status Needs Fixes hoặc Unpublished tạo khóa không chủ, vì R03 chỉ kiểm UPDATE Status.

**Bằng chứng:** R11 chỉ kiểm "DELETE dòng LESSON_PROGRESS cuối cùng". R13 chỉ kiểm "INSERT, UPDATE AuthorID". R14 chỉ kiểm "UPDATE IsTopAnswer từ 0 sang 1". R16 chỉ kiểm "INSERT trên INSTRUCTOR". Dòng 375: R06 trên PUBLICATION_REVIEW chỉ kiểm INSERT. R03 chỉ kiểm "UPDATE Status của COURSE sang khác Draft". Đề 2.2.1 đòi chỉ ra mọi thao tác DML có thể gây vi phạm.

**Đề xuất:** Cách gọn nhất là mở rộng nhóm trigger giữ khóa (lỗi 50099), chặn UPDATE các cột LESSON_PROGRESS.EnrollmentID, QUESTION_REPLY.QuestionID, INSTRUCTOR.UserID, PUBLICATION_REVIEW.CourseID. Cho trg_COURSE_R03_OwnerBeforeSubmit chạy cả khi INSERT. Ghi các thao tác này vào bảng mục 6 để trả lời khi vấn đáp.

**Kiểm chéo:** Đúng cho bốn trường hợp: R11 dòng 232 chỉ kiểm DELETE LESSON_PROGRESS (không ai tham chiếu LESSON_PROGRESS nên UPDATE EnrollmentID chạy được); R13 dòng 234 chỉ kiểm UPDATE AuthorID (schema-check.sql không có bảng nào REFERENCES QUESTION_REPLY nên UPDATE QuestionID chạy được); R16 dòng 237 chỉ kiểm INSERT INSTRUCTOR (chỉ TEACHES dòng 134 tham chiếu INSTRUCTOR); R03 dòng 224 chỉ kiểm UPDATE Status nên INSERT COURSE thẳng với Needs Fixes hay Unpublished không bị chặn. Không đồng ý với vế PUBLICATION_REVIEW: theo D4 dòng 36, R06 là điều kiện của khóa đang In Review hoặc Live, và UPDATE CourseID của một dòng duyệt không đổi Status khóa nào; đây là chuyện của R20 (đã kiểm UPDATE trên PUBLICATION_REVIEW của khóa Live, dòng 241) hơn là R06. Toàn bộ là DML hiếm, rủi ro chấm thấp; đáng ghi vào bảng mục 6 để trả lời vấn đáp.

#### O-ky-thuat-6 (mức gốc trung bình; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 6 dòng 216 và dòng R08 (229); mục 5.3 dòng 157

**Vấn đề:** Vế "tối đa 5 lựa chọn" của R08 đã được bảo đảm bằng khai báo. CK_ANSWER_OPTION_OptionNo giữ OptionNo trong khoảng 1 đến 5, và khóa chính (QuizID, QuestionNo, OptionNo) làm mỗi câu có tối đa 5 dòng. Vậy mà đặc tả vẫn cài vế này bằng trigger và xếp R08 vào nhóm "chỉ cài được bằng trigger". Đề cấm dùng trigger cho ràng buộc khai báo được, và cách đếm 8, 4, 13 ở dòng 216 sai.

**Bằng chứng:** Dòng 157: `OptionNo BETWEEN 1 AND 5`. Dòng 229: R08 "Tối đa 5 lựa chọn; ...", cột Cách cài ghi "Trigger". Dòng 216: "Mười ba ràng buộc chỉ cài được bằng trigger". Đề dòng 4: "Constraints that can be enforced directly within table creation statements should not be implemented using triggers".

**Đề xuất:** Chuyển R08 sang nhóm cài một phần bằng khai báo: CHECK cộng khóa chính lo vế tối đa 5, trigger chỉ lo số đáp án đúng theo loại câu hỏi. Sửa câu đếm thành 8, 5, 12, và đặt tên CHECK theo mẫu có R08.

**Kiểm chéo:** Trùng hoàn toàn với rubric-5. Dòng 157 CHECK `OptionNo BETWEEN 1 AND 5` cộng khóa chính (QuizID, QuestionNo, OptionNo) ở schema-check.sql dòng 216 đã cài vế "không quá 5" của ràng buộc 8 (1-3-semantic-constraints-group.md dòng 17). Dòng 216 và 229 của đặc tả vẫn xếp R08 vào nhóm chỉ trigger. Cách đếm đúng phải là 8, 5, 12.

#### O-ky-thuat-7 (mức gốc trung bình; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 8.4 dòng 409 và 416

**Vấn đề:** usp_Course_Search sắp xếp theo @SortBy và @SortDir nhưng đặc tả không nói cách viết. Có ba bẫy của SQL Server. ASC hay DESC không truyền bằng tham số được. Nếu gộp năm cột vào một biểu thức CASE thì kết quả nhận kiểu ưu tiên cao nhất (DATETIME2), và Title, Level, Status bị đổi sang ngày giờ, gây lỗi 241 lúc chạy. Kế hoạch lại cấm ghép chuỗi SQL, nên không dùng SQL động để né được.

**Bằng chứng:** Dòng 416: "ORDER BY theo @SortBy (Title, CreatedAt, PublishedAt, Level, Status) và @SortDir (ASC, DESC), cột phụ là CourseID". Kế hoạch, điểm dễ hỏng số 2: "không ghép chuỗi SQL".

**Đề xuất:** Ghi mẫu vào 8.4. Mỗi cặp cột và chiều có một biểu thức CASE riêng, mỗi biểu thức chỉ một kiểu. Ví dụ `CASE WHEN @SortBy='Title' AND @SortDir='ASC' THEN Title END ASC, CASE WHEN @SortBy='Title' AND @SortDir='DESC' THEN Title END DESC`, lặp cho đủ năm cột, rồi CourseID. Ghi thêm PublishedAt NULL đứng ở đâu.

**Kiểm chéo:** Dòng 416 chỉ ghi "ORDER BY theo @SortBy (Title, CreatedAt, PublishedAt, Level, Status) và @SortDir (ASC, DESC)" mà không có mẫu viết. Trong SQL Server, chiều sắp xếp không nhận từ tham số, và một biểu thức CASE gộp cột NVARCHAR với DATETIME2 lấy kiểu ưu tiên cao hơn là DATETIME2, gây lỗi 241 khi chuyển Title. Mục 9.1 dòng 448 và kế hoạch dòng 50 đều cấm ghép chuỗi SQL. Đây là bẫy thật cho vai D ở B23; cần một mẫu trong 8.4.

#### O-ky-thuat-8 (mức gốc thấp; kiểm chéo: xác nhận, mức thấp)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 6 dòng R08 (229) và R09 (230), dòng 218

**Vấn đề:** Khi câu hỏi đã có lựa chọn, không có câu lệnh hợp lệ nào đổi được QuestionType giữa Multiple Choice và Multiple Selection. Trigger AFTER kiểm sau từng câu lệnh, và một câu lệnh chỉ sửa được một bảng. Sửa ANSWER_OPTION trước thì câu MC có hai đáp án đúng, trigger chặn. Sửa QuestionType trước thì câu MS chỉ có một đáp án đúng, trigger chặn. Lối duy nhất là xóa hết lựa chọn rồi chèn lại, nhưng khóa ngoại từ SELECTS chặn việc xóa khi đã có lần làm. Trigger trg_QUIZ_QUESTION_R08_TypeChange vì vậy chỉ có tác dụng chặn hoàn toàn.

**Bằng chứng:** Dòng 218 dựa vào việc chèn cả nhóm trong "một câu INSERT". R08 kiểm "INSERT, UPDATE, DELETE trên ANSWER_OPTION; UPDATE QuestionType". SQL Server không có ràng buộc hoãn tới lúc COMMIT.

**Đề xuất:** Ghi rõ vào mục 6 rằng muốn đổi loại câu hỏi thì phải xóa và chèn lại bộ lựa chọn, và việc này bị chặn khi đã có lần làm. Chuẩn bị sẵn câu trả lời cho vấn đáp. Không cần sửa code.

**Kiểm chéo:** Dòng 229: R08 kiểm INSERT, UPDATE, DELETE trên ANSWER_OPTION và UPDATE QuestionType, chỉ với câu đã có lựa chọn. Trigger AFTER kiểm sau từng câu lệnh và một câu lệnh chỉ đổi một bảng, SQL Server không có ràng buộc hoãn tới COMMIT, nên đổi loại câu hỏi khi đã có lựa chọn bị chặn ở cả hai thứ tự. Lối ra là xóa hết lựa chọn (được vì chỉ kiểm câu có lựa chọn) rồi chèn lại, nhưng schema-check.sql dòng 271 có SELECTS tham chiếu ANSWER_OPTION nên bị khóa ngoại chặn khi đã có lần làm. Đúng là chỉ cần ghi chú để trả lời vấn đáp.

#### O-ky-thuat-9 (mức gốc thấp; kiểm chéo: xác nhận, mức thấp)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 5.3 dòng 155; data-dictionary.md dòng 192

**Vấn đề:** CHECK của đặc tả lệch từ điển. Đặc tả đòi DurationMinutes > 0, còn từ điển cho phép từ 0 trở lên. Mục 5.1 lại nói tập giá trị lấy nguyên từ từ điển.

**Bằng chứng:** Đặc tả dòng 155: "CK_LESSON_Duration | `DurationMinutes > 0`". Từ điển dòng 192: "DurationMinutes | simple | Integer of at least 0".

**Đề xuất:** Hoặc đổi CHECK thành `DurationMinutes >= 0`, hoặc sửa miền giá trị trong từ điển v1.4 (B04) thành số nguyên dương kèm lý do.

**Kiểm chéo:** Đặc tả dòng 155: CK_LESSON_Duration `DurationMinutes > 0`. Từ điển dòng 192: DurationMinutes "Integer of at least 0". Đặc tả dòng 119 nói tập giá trị lấy nguyên từ từ điển. Lệch có thật, sửa một phía là xong.

#### O-ky-thuat-10 (mức gốc thấp; kiểm chéo: xác nhận, mức thấp)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 8.5 dòng 437 và 442

**Vấn đề:** fn_EnrollmentCompletionCheck trả về NVARCHAR(1000) nhưng nối chuỗi theo từng module thiếu. Mỗi đoạn có Title tới 120 ký tự, cộng phần chữ cố định nên dài khoảng 200 ký tự. Khóa có từ năm, sáu module thiếu trở lên sẽ bị SQL Server cắt chuỗi khi gán vào biến, không báo lỗi. Màn hình 3.3 khi đó hiện thông báo cụt.

**Bằng chứng:** Dòng 437: `RETURNS NVARCHAR(1000)`. Dòng 442: mỗi module thiếu ghi theo dạng `Module {DisplayOrder} '{Title}': {done}/{total} lessons, {passed}/{tests} practice tests passed; `.

**Đề xuất:** Khai báo kết quả và biến tích lũy là NVARCHAR(4000) hoặc NVARCHAR(MAX).

**Kiểm chéo:** Dòng 437: RETURNS NVARCHAR(1000). Dòng 442: mỗi module thiếu ghi `Module {DisplayOrder} '{Title}': {done}/{total} lessons, {passed}/{tests} practice tests passed; `, với Title tới 120 ký tự (từ điển MODULE Title) nên mỗi đoạn khoảng 170 ký tự; từ sáu module thiếu trở lên là quá 1000. SQL Server cắt im lặng khi gán chuỗi dài vào biến ngắn. Dữ liệu mẫu (16 module cho 8 khóa, dòng 272) không chạm ngưỡng nên chỉ là phòng xa.

**Nhận xét chung, góc kế hoạch chạy được không:** Kế hoạch chi tiết và có cổng rõ, nhưng tới 4/11 nó chưa chạy được: Cổng 0 chưa qua, chưa ai ngoài anh có vai, và chính luật cổng chặn Sprint 1. Đường găng dồn qua vai A và qua chuỗi file dữ liệu nối tiếp. Ứng dụng (3 điểm) bị đẩy hết vào tuần cuối. Kế hoạch cũng thiếu ba thứ: phương án khi hạn sớm, đường đưa bản tích hợp ngược về bốn máy Windows, và việc viết báo cáo mà bài mẫu 9 điểm có.

#### O-tien-do-1 (mức gốc nghiêm trọng; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Dòng 9 (luật cổng), dòng 61 (Cổng 0), dòng 71 đến 73 và cột Người làm của bảng Tiến độ, dòng 405 đến 406 (H1, H2), dòng 416 (Nhật ký 4/11)

**Vấn đề:** Sprint 0 đã hết hạn từ 2/11 mà Cổng 0 chưa qua. Mới một trong năm máy chạy được SELECT @@VERSION, B03 chưa làm nên chưa có chay_btl2.py dung, và H2 (phân vai) vẫn Chưa chốt. Theo luật của chính kế hoạch thì Sprint 1 (3/11 đến 9/11) chưa được bắt đầu. Bốn bạn còn lại chưa có vai, nên tới 4/11 vẫn chưa nhận được task nào. Sprint 1 đã mất hai trong bảy ngày.

**Bằng chứng:** Dòng 9 ghi "chưa qua cổng thì sprint sau chưa bắt đầu". Dòng 61 đặt cổng là "năm máy chạy được SELECT @@VERSION; chay_btl2.py dung tạo được database rỗng". Dòng 73 ghi B03 "Chưa làm". Dòng 406 ghi H2 "Chưa chốt". Cột Người làm của B01 đến B31 đều trống. Dòng 416 ghi "Còn bước 3, 4, 6 trên máy anh và cả B02 trên bốn máy Windows".

**Đề xuất:** Hôm nay gán vai, điền cột Người làm và gửi task cho bốn bạn. Tách cổng: Cổng 0 chỉ đòi máy anh qua và có chay_btl2.py. Bốn máy Windows có hạn riêng, ví dụ 6/11, và được làm song song với Sprint 1. Dời cả lịch sprint thêm khoảng một tuần, ghi "Lệch kế hoạch" vào Nhật ký, thay vì giữ ngày cũ trên giấy.

**Kiểm chéo:** Dòng 9: "chưa qua cổng thì sprint sau chưa bắt đầu". Dòng 61: Cổng 0 đòi năm máy chạy SELECT @@VERSION và chay_btl2.py dung. Dòng 73: B03 "Chưa làm". Dòng 72: B02 mới xong trên máy anh. Dòng 406: H2 "Chưa chốt". Cột Người làm trống ở mọi dòng 71 đến 101. Dòng 416 xác nhận còn B02 trên bốn máy Windows. Mọi dữ kiện đúng. Hạ từ nghiêm trọng xuống cao vì cách chữa là một buổi gán vai và tách cổng, chưa mất đầu ra nào; mức nghiêm trọng nên dành cho việc không cứu được trước demo.

#### O-tien-do-2 (mức gốc cao; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, B02 dòng 119, 123, 124; đặc tả docs/btl2/dac-ta-btl2.md mục 3 dòng 49, 67, 69

**Vấn đề:** Đường cài trên Windows chưa ai thử, và cấu hình mặc định của bản Developer sẽ làm hỏng chính bước kiểm của B02. Bộ cài Developer mặc định chỉ bật xác thực Windows, nên login sa bị tắt. TCP/IP cũng tắt mặc định ở bản Developer, nên lệnh sqlcmd -S localhost,1433 -U sa và thư viện mssql của Express đều không kết nối được. Collation lấy theo vùng của Windows, máy để vùng Việt Nam có thể ra Vietnamese_CI_AS, làm kết quả sắp xếp và so khớp không phân biệt hoa thường (ví dụ 51008) khác máy Mac. Thêm một điểm (nghi vấn, tùy máy): lệnh python3 trên Windows thường trỏ tới cửa hàng Microsoft thay vì Python thật.

**Bằng chứng:** Dòng 119 chỉ ghi "Bốn bạn còn lại dùng Windows x86 nên cài trực tiếp". Bước 5 của B02 (dòng 127) chỉ yêu cầu kiểm lại lệnh cho macOS. Đặc tả dòng 49 ghi "Bộ cài Developer của Microsoft", không có bước chọn Mixed Mode hay bật TCP/IP. Dòng 69 thừa nhận "Bộ cài Windows chọn collation theo vùng của Windows nên có thể khác" và để database "dùng collation mặc định của server".

**Đề xuất:** Viết vào mục 3 một danh sách kiểm cho Windows: cài kiểu Custom, chọn Mixed Mode và đặt mật khẩu sa, dùng default instance MSSQLSERVER, bật TCP/IP trong SQL Server Configuration Manager rồi khởi động lại dịch vụ. Một phương án khác đơn giản hơn: chạy Docker Desktop với WSL2 dùng đúng image của máy Mac, thì năm máy giống hệt nhau. 00-database.sql nên ghi CREATE DATABASE U0Learning COLLATE SQL_Latin1_General_CP1_CI_AS. chay_btl2.py nên ghi rõ cách gọi trên Windows (py hoặc python). Nên nhờ một bạn Windows cài thử trước rồi mới phát hướng dẫn cho ba bạn còn lại.

**Kiểm chéo:** Kế hoạch dòng 119 chỉ ghi "Bốn bạn còn lại dùng Windows x86 nên cài trực tiếp"; bước 5 dòng 127 chỉ kiểm lại lệnh macOS; đặc tả dòng 49 chỉ ghi "Bộ cài Developer của Microsoft"; dòng 69 thừa nhận collation Windows có thể khác. Bộ cài Developer kiểu Basic mặc định chỉ bật xác thực Windows (sa bị tắt) và TCP/IP tắt ở bản Developer, nên lệnh ở B02 bước 2 (dòng 124) `sqlcmd -S localhost,1433 -U sa` không chạy được nếu không chỉnh. Vùng Việt Nam cho Vietnamese_CI_AS. Chỉ một điểm hơi quá: cả hai collation đều CI nên so khớp 51008 vẫn không phân biệt hoa thường, chỉ thứ tự sắp xếp khác. Bốn trên năm máy đi đường này mà chưa ai thử, mức cao là đúng.

#### O-tien-do-3 (mức gốc cao; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Dòng 15 (cách gom bài), dòng 39 (mỗi người chỉ sửa file của mình), dòng 242 (demo-constraints), dòng 246 và 285 (02-views.sql); đặc tả D11 dòng 43, dòng 111

**Vấn đề:** Tích hợp qua Drive chỉ có chiều đi lên, không có chiều về. Mỗi lần test lại dựng toàn bộ database từ file của cả năm người. Vậy mà kế hoạch không nói thành viên lấy bản tích hợp mới nhất ở đâu, nên họ không tự chạy được "test 0 FAIL" trên máy mình. Thêm nữa, có file nhiều người cùng sửa, trái luật "mỗi người chỉ sửa file của mình": 02-views.sql có view của A (B19) lẫn view của C (B22); demo/demo-constraints.sql do cả năm người viết (B14 đến B18 bước 5); dự án web chung một package.json và menu cho ba người làm ba màn hình. Kế hoạch cũng không có bước sao lưu nào, trong khi repo không dùng git và chỉ nằm trên một máy Mac.

**Bằng chứng:** Dòng 15 ghi "Người làm gửi file ... vào thư mục Drive chung; người tích hợp chép vào repo, chạy ... test, rồi đổi Trạng thái" và không nói gì về chiều ngược lại. Đặc tả dòng 111 ghi chế độ test "dựng lại database, nạp harness, chạy file". Dòng 246 ghi B19 tạo "vw_CoursePublicationCheck trong 02-views.sql", còn dòng 285 ghi B22 tạo "vw_AttemptQuestionResult trong 02-views.sql". Dòng 242 ghi "Thêm vào demo/demo-constraints.sql một đoạn cho cụm".

**Đề xuất:** Thêm một thư mục ban-chuan trên Drive. Sau mỗi lần tích hợp, người tích hợp đặt vào đó một bản nén btl2/ có ghi ngày (bỏ .env và node_modules), và mọi người làm việc trên bản đó. Tách 02-views.sql thành hai file theo người, tách demo-constraints thành năm file theo cụm. Ở web, giao App.jsx, menu và package.json cho một người giữ (D); người khác chỉ gửi file trang của mình. Bản nén ở thư mục ban-chuan cũng được tính là bản sao lưu.

**Kiểm chéo:** Dòng 15 chỉ tả chiều người làm gửi lên Drive và người tích hợp chép vào repo, không có chiều ngược lại; chế độ test (đặc tả dòng 111) dựng lại cả database từ mọi file nên thành viên không tự chạy được trên máy mình. Dòng 39 "mỗi người chỉ sửa file của mình" bị chính kế hoạch vi phạm: B19 dòng 246 và B22 dòng 285 cùng ghi vào 02-views.sql (A và C); B14 đến B18 bước 5 dòng 242 cả năm người ghi vào demo/demo-constraints.sql; B12, B13, B26 đến B28 chung một dự án web. Repo không git (D11 dòng 43) và chỉ nằm trên máy Mac, kế hoạch không có bước sao lưu.

#### O-tien-do-4 (mức gốc cao; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Bảng Tiến độ dòng 74 đến 81, Cổng 1 dòng 62, B04 bước 5 dòng 155, B05 dòng 160

**Vấn đề:** Đường găng của Sprint 1 là một chuỗi nối tiếp dài: B03, B04, B05, B07 (cả bốn của A), rồi B08 (B), B10 (D), B11 (E), B09 (C), cuối cùng B06 (E). Mỗi mắt xích phải qua Drive và chờ người tích hợp chạy lại. B04 (từ điển v1.4) chặn B05 dù B05 lấy đầu vào từ schema-check.sql và mục 5 của đặc tả, không cần từ điển. Bước 5 của B04 còn có thể phải viết lại chế độ rang-buoc của công cụ BTL1. Cổng 1 lại đòi năm chế độ kiem_tra_nhat_quan.py sạch, một việc không ăn điểm nào trong phiếu chấm mà vẫn nằm trên đường găng. Các file dữ liệu cũng không cần viết nối tiếp, vì khóa của mọi bảng đã dành sẵn ở bảng 7.2.

**Bằng chứng:** Dòng 75 ghi B05 Cần trước "B03, B04". Dòng 78 đến 81: B08 cần "B05, B07", B09 cần "B08, B10", B10 cần "B08", B11 cần "B10". Dòng 76 ghi B06 cần "B05, B07 đến B11". Dòng 155: "Nếu rang-buoc hỏng vì mục 9 đã đổi thì sửa chế độ này". Dòng 62: Cổng 1 có "năm chế độ của kiem_tra_nhat_quan.py sạch". Đặc tả bảng 7.2 ghi khóa dành sẵn cho từng bảng.

**Đề xuất:** Bỏ B04 khỏi Cần trước của B05 và bỏ điều kiện kiem_tra_nhat_quan khỏi Cổng 1; làm B04 lúc rảnh trong Sprint 2. Đổi Cần trước của B08 đến B11 thành chỉ B05, để năm người viết dữ liệu song song theo khóa của 7.2 và chỉ ghép theo thứ tự lúc tích hợp. Cho B06 viết case ràng buộc khai báo ngay sau B05, dùng dữ liệu tối thiểu chèn trong chính case.

**Kiểm chéo:** Dòng 75: B05 cần B03, B04, nhưng B05 (dòng 160) lấy đầu vào từ schema-check.sql và mục 5, 6 của đặc tả, còn mục 5.2 đã ghi sẵn Score, Passed nên không cần chờ từ điển. Dòng 78 đến 81 xâu chuỗi B08 cần B07, B09 cần B08 và B10, B10 cần B08, B11 cần B10, trong khi bảng 7.2 (dòng 257 đến 283) đã dành khóa cho từng bảng để viết song song. Dòng 76: B06 chờ cả B07 đến B11. Dòng 155: bước 5 của B04 có thể phải sửa chế độ rang-buoc. Dòng 62: Cổng 1 đòi năm chế độ kiem_tra_nhat_quan.py sạch, việc không có trong phiếu chấm. Đường găng Sprint 1 dài không cần thiết.

#### O-tien-do-5 (mức gốc cao; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Bảng Tiến độ dòng 94 đến 101, Lịch sprint dòng 64 đến 65, B29 dòng 377, B31 dòng 398

**Vấn đề:** Ba màn hình (3 điểm) bị dồn vào một tuần cuối và nằm sau một chuỗi nối tiếp dài: B22 (C), B24 (E, cần B22), B25 (C, cần B21, B23, B24), rồi B26 (B), B27 (D, cần cả B26), B29, B30, B31. C có mặt trên đường găng hai lần trong Sprint 3. B25 phải chờ mọi đối tượng SQL xong mới viết được route nào. Tuần 24/11 đến 30/11 phải chứa ba màn hình, soát phiếu chấm, một ngày sửa lỗi, giải thích chéo và hai lần diễn tập. Chậm một ngày ở bất kỳ đâu là mất diễn tập.

**Bằng chứng:** Dòng 94: B24 cần "Cổng 2, B22". Dòng 95: B25 cần "B12, B21, B23, B24". Dòng 97: B27 cần "B13, B25, B26". Dòng 65: Sprint 4 từ 24/11 đến 30/11 gồm "Ba màn hình, soát theo phiếu chấm, giải thích chéo, diễn tập". Dòng 377: "Lỗi tìm thấy giao lại cho vai giữ file, hạn một ngày". Dòng 398: "Diễn tập lần hai sau khi sửa".

**Đề xuất:** Tách B25 thành ba task theo màn hình, mỗi task chỉ chờ đúng thủ tục nó gọi. Tốt hơn nữa là để người làm màn hình tự viết route của mình (xem phát hiện về tải của C). Cho màn hình bắt đầu từ Sprint 3, dựa trên chữ ký đã cố định ở mục 8. Bỏ phụ thuộc B27 vào B26: danh sách làm trước được, hộp thoại gắn vào sau. Dành hẳn hai ngày cuối cho sửa lỗi và diễn tập.

**Kiểm chéo:** Dòng 94: B24 cần B22. Dòng 95: B25 cần B12, B21, B23, B24, tức mọi đối tượng phần 2 xong mới có route nào. Dòng 97: B27 cần cả B26. Dòng 65: Sprint 4 (24 đến 30/11) chứa ba màn hình, soát phiếu chấm, giải thích chéo, diễn tập. Dòng 377 hạn sửa lỗi một ngày; dòng 398 diễn tập lần hai. C đứng tên B22 và B25 cùng sprint (dòng 92, 95). Ba điểm phần 3 dồn vào tuần cuối sau chuỗi nối tiếp là đúng như mô tả.

#### O-tien-do-6 (mức gốc cao; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Dòng 3, dòng 9, Lịch sprint dòng 63 đến 64, B21 bước 3 dòng 277, H1 dòng 405

**Vấn đề:** Kế hoạch không có phương án khi hạn thật sớm hơn 30/11, chỉ có một câu ở dòng 3, và câu đó vừa mâu thuẫn với luật cổng vừa dựa trên một giả định sai. Luật cổng ở dòng 9 cấm chạy chồng sprint. Câu "các cụm không phụ thuộc nhau" cũng không đúng: test của B21 cần trigger R06 của B19 và R03 của B15; B24 cần B22; B23 cần dữ liệu mẫu. H1 vẫn "Chưa có" dù hạn hỏi là 2/11. Kế hoạch còn đặt toàn bộ trigger của 24 ràng buộc còn lại (một phần của mục 1.1, 2 điểm) trước bảy đối tượng phần 2 và ba màn hình (7 điểm). Nếu hạn rơi vào khoảng 16/11 đến 23/11 thì nhóm sẽ đến buổi demo khi phần nhiều điểm nhất còn chưa có.

**Bằng chứng:** Dòng 3: "hạn sớm hơn thì Sprint 2 và Sprint 3 chạy chồng lên nhau được, vì các cụm không phụ thuộc nhau". Dòng 277: "khóa 8 sang In Review bị trigger chặn với số 50006". Dòng 405: H1 hạn "Thứ Hai 2/11", trạng thái "Chưa có". Phiếu chấm trong de-btl2.txt: 1.1 được 2 điểm; mục 2 và 3 cộng lại 7 điểm.

**Đề xuất:** Viết một bảng cắt giảm theo điểm. Thứ tự gợi ý: bảng và dữ liệu; chín đối tượng phần 2 kèm các trigger mà chúng dựa vào (R03, R06, R20); ba màn hình; sau cùng mới tới trigger các ràng buộc còn lại. Đặt một ngày chốt giả định, ví dụ nếu tới 6/11 chưa có hạn thì lấy demo 23/11 làm mốc. Ghi rõ những phụ thuộc thật giữa các cụm để khi cần chạy chồng sprint thì biết task nào được làm sớm.

**Kiểm chéo:** Dòng 3 cho phép chồng Sprint 2 và 3 "vì các cụm không phụ thuộc nhau" trong khi dòng 9 cấm sprint sau bắt đầu khi chưa qua cổng. Câu không phụ thuộc sai: B21 bước 3 dòng 277 chờ trigger R06 (B19) chặn khóa 8 với số 50006; dòng 94 B24 cần B22; B23 cần dữ liệu mẫu. Dòng 405 H1 hạn 2/11 vẫn "Chưa có". Lịch dòng 63, 64 đặt toàn bộ trigger (phần của 1.1, 2 điểm theo phiếu chấm) trước bảy đối tượng phần 2 và ba màn hình (7 điểm). Không có bảng cắt giảm theo điểm.

#### O-tien-do-7 (mức gốc cao; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Dòng 5, mục 12 dòng 519; kế hoạch docs/btl2/ke-hoach-btl2.md B26 bước 5 dòng 343; materials/SAMPLE.pdf trang 15 đến 46

**Vấn đề:** Kế hoạch không có task báo cáo hay đóng gói bài nộp. Đặc tả khẳng định đề không đòi báo cáo, nhưng phần BTL2 của bài mẫu 9 điểm cùng giảng viên là khoảng 30 trang. Trong đó có mã tạo bảng, ảnh chạy, mã các đối tượng và ảnh từng giao diện. Nếu giảng viên cũng chờ một bản như vậy thì việc viết sẽ chen vào tuần cuối vốn đã chật, trong khi suốt các sprint không ai lưu ảnh kết quả, chỉ có ba ảnh ở B26. Đây là nghi vấn vì đề chưa nói rõ (câu hỏi ở mục 12 còn mở), nhưng bài mẫu là chỉ dấu mạnh.

**Bằng chứng:** Đặc tả dòng 5: "Đề không đòi báo cáo; điểm chấm theo phiếu ở cuối đề, lúc demo và vấn đáp". Dòng 519 để ngỏ câu "Có phải nộp file nào không (script SQL, mã nguồn, báo cáo ngắn)" với ảnh hưởng "Thêm task đóng gói". SAMPLE.pdf trang 15: "5 PHYSICAL DATABASE DESIGN ... implementation ... using MySQL"; trang 45: "Figure 25: Estimate Shipping Fee Interface demonstrating fn_CalculateShippingFee". Kế hoạch dòng 343 là chỗ duy nhất có chụp ảnh.

**Đề xuất:** Thêm một task giữ chỗ cho báo cáo và đóng gói, kích hoạt khi H1 có câu trả lời. Ngay từ bây giờ, thêm vào "Xong khi" của B05, B14 đến B28 một dòng lưu ảnh kết quả chạy vào docs/btl2/anh/, để có sẵn nguyên liệu nếu cần viết báo cáo. Khi hỏi giảng viên ở H1, hỏi thẳng có cần nộp báo cáo như bài mẫu không.

**Kiểm chéo:** Trùng với rubric-1. Đặc tả dòng 5 và mục 12 dòng 519 đúng như trích; kế hoạch chỉ có B26 bước 5 dòng 343 chụp ảnh. SAMPLE.pdf mang chân trang "Assignment 2 for Database Systems" từ trang 3 đến 46, trang 15 mở mục 5 Physical Database Design, trang 26 có Trigger Testing Scenarios, trang 41 đến 45 có Figure 18 đến 25 là ảnh giao diện. Chưa có bằng chứng đề đòi nộp, nhưng bài mẫu là chỉ dấu mạnh và việc lưu ảnh kết quả trong lúc làm gần như không tốn công.

#### O-tien-do-8 (mức gốc cao; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Bảng vai dòng 21 đến 27, dòng 13, các task của A ở bảng Tiến độ (B01, B03, B04, B05, B07, B14, B19, B20, B29)

**Vấn đề:** Vai A vừa là người tích hợp mọi task vừa làm chín task, trong đó có toàn bộ khung (B03), 25 bảng (B05) và mục 2.2.1. Không task nào được tính là xong khi A chưa chạy lại trên máy mình. Máy của A cũng là máy duy nhất có môi trường đã kiểm. A ốm hay bận vài ngày là cả nhóm đứng. Kế hoạch không có người tích hợp dự phòng.

**Bằng chứng:** Dòng 13: "Một task xong khi mọi dòng Xong khi của nó đúng và người tích hợp đã chạy lại trên máy mình". Dòng 23: vai A gồm "Khung và công cụ chạy, từ điển v1.4, 01-tables.sql, tích hợp mỗi sprint, soát cuối" cùng R07, R16, 2.2.1 và 09-data-1.

**Đề xuất:** Chỉ định một người tích hợp phó, ví dụ C hoặc một bạn Windows làm xong B02 sớm, để chạy chay_btl2.py trên bản ở thư mục ban-chuan khi A vắng. Chuyển B07 hoặc B14 cho vai khác. Cho task được tính là xong khi người làm đã chạy test sạch trên bản ở thư mục ban-chuan; A chỉ chạy lại ở các cổng.

**Kiểm chéo:** Dòng 13: task chỉ xong khi người tích hợp chạy lại trên máy mình. Dòng 23: vai A giữ khung và công cụ chạy, từ điển v1.4, 01-tables.sql, tích hợp mỗi sprint, soát cuối, cộng R07, R16, 2.2.1, 09-data-1. Bảng Tiến độ gán A cho B01, B03, B04, B05, B07, B14, B19, B20, B29 (chín task), trong đó B03 và B05 là nền của mọi task khác. Dòng 416 xác nhận chỉ máy A đã kiểm môi trường. Không có người tích hợp dự phòng.

#### O-tien-do-9 (mức gốc trung bình; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Bảng vai dòng 23 đến 27; B09, B12, B16, B22, B25, B29

**Vấn đề:** Tải và độ khó lệch nhiều giữa các vai. C giữ mục phần 2 khó nhất (2.2.2: năm trigger, trigger lồng, một view), bốn ràng buộc Quiz, hai file dữ liệu, khung Express, toàn bộ API và một nửa B29. Trong Sprint 3, C phải làm B22 và B25 cùng lúc. Ngược lại, B, D, E viết màn hình mà không viết API của màn hình đó. Hậu quả là lúc vấn đáp họ khó giải thích dữ liệu đi từ giao diện tới thủ tục ra sao, đúng loại lỗi đề phạt từng người.

**Bằng chứng:** Dòng 25: vai C gồm "R08, R09, R15, R24", "2.2.2 (Score, Passed)", "09-data-3, 09-data-5", "Máy chủ Express và API". Dòng 92 và 95: B22 và B25 cùng thuộc C trong Sprint 3. Đề (de-btl2.txt dòng 54) phạt "Team members who do not understand the purpose and content of each function/procedure ... or cannot perform required operations during the presentation".

**Đề xuất:** C giữ khung Express, db.js và errors.js (B12). Mỗi người làm màn hình tự viết route của mình: B viết route khóa học cho 3.1, D viết route danh sách, E viết route thống kê và hàm. Chuyển một file dữ liệu của C (09-data-5) cho vai nhẹ hơn ở Sprint 1.

**Kiểm chéo:** Dòng 25: vai C giữ R08, R09, R15, R24, mục 2.2.2, hai file dữ liệu 09-data-3 và 09-data-5, máy chủ Express và API. Dòng 92 và 95: B22 và B25 cùng là C trong Sprint 3; dòng 99: B29 có C. Dòng 24, 26, 27: B, D, E làm màn hình 3.1, 3.2, 3.3 nhưng route của màn hình do C viết ở B25 (dòng 320). Đề dòng 54 phạt người không thao tác hay giải thích được. Lệch tải và lệch quyền sở hữu là có thật.

#### O-tien-do-10 (mức gốc trung bình; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, B29 bước 1 dòng 374, B31 bước 3 dòng 397; đặc tả mục 9.1 dòng 448

**Vấn đề:** Chưa chốt máy demo. B29 và B31 nhắc "máy demo" và "máy thứ hai" nhưng không nói máy nào, ai mang, cần chuẩn bị gì. Máy duy nhất đã kiểm là Mac M4 chạy SQL Server qua Rosetta, cùng lúc gánh Vite dev server, Express và trình duyệt. Chưa ai thử dựng lại trọn bộ trên Windows trước tuần cuối. Ứng dụng chạy bằng máy chủ dev của Vite, cần npm install có mạng, dễ vấp ở phòng demo.

**Bằng chứng:** Dòng 374: "Dựng lại từ đầu trên máy demo". Dòng 397: "Chuẩn bị máy thứ hai đã dựng sẵn database và ứng dụng làm dự phòng". Đặc tả dòng 448: "Trình duyệt mở giao diện React (máy chủ dev của Vite, chuyển tiếp /api sang Express)".

**Đề xuất:** Chốt ngay máy demo chính (Mac của A) và máy dự phòng (một máy Windows). Thêm vào Cổng 2 điều kiện máy dự phòng chạy được dung và test sạch. Trước demo, chạy npm run build và để Express phục vụ thư mục build, để không phụ thuộc mạng. Mang theo bản nén ở thư mục ban-chuan.

**Kiểm chéo:** Dòng 374: "Dựng lại từ đầu trên máy demo"; dòng 397: "Chuẩn bị máy thứ hai"; không dòng nào nói máy nào, ai mang. Đặc tả dòng 448 chạy giao diện bằng máy chủ dev của Vite, tức cần node_modules và npm install có mạng. Máy duy nhất đã kiểm là Mac M4 qua Rosetta (dòng 416). Chưa chốt máy demo và chưa có bước build tĩnh.

#### O-tien-do-11 (mức gốc trung bình; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, B30 dòng 381 đến 387, Cần trước của B30 dòng 100

**Vấn đề:** Chuẩn bị phản biện hẹp và đến muộn. B30 chỉ phủ năm mục phần 2, bắt đầu sau Cổng 3 trong tuần cuối. Kế hoạch không chuẩn bị câu hỏi cho mục 1.1 (vì sao ràng buộc này dùng CHECK, ràng buộc kia dùng trigger), cho các quyết định dễ bị hỏi (chọn SQL Server trong khi bài mẫu dùng MySQL, lưu Score trái quy tắc Q3 của BTL1, SESSION_CONTEXT cho R14, cascade theo D9), hay cho phần 3 (ứng dụng gọi thủ tục và chống ghép chuỗi SQL ra sao). Bước 3 của B30 chỉ đòi mỗi người chạy được file demo, chưa đòi tự thao tác trên ba màn hình, trong khi đề phạt cả trường hợp không thực hiện được thao tác khi trình bày.

**Bằng chứng:** Dòng 381: "năm file, mỗi mục phần 2 một file". Dòng 387: "Mỗi người tự chạy được mọi file demo trên máy mình". Dòng 100: B30 cần "Cổng 3". Đặc tả D1, D3, D5, D9 ở dòng 33 đến 41 chứa các lựa chọn dễ bị hỏi.

**Đề xuất:** Thêm vào "Xong khi" của mỗi task phần 2 một dòng: người làm viết trang giải thích ngay khi xong, không đợi Sprint 4. Lập một ngân hàng câu hỏi chung cho 1.1, 1.2, các quyết định D1 đến D11 và ba màn hình. Thêm một bước: mỗi người tự thao tác thêm, sửa, xóa và tìm kiếm trên ứng dụng trong buổi diễn tập.

**Kiểm chéo:** Dòng 381: B30 chỉ có năm file cho năm mục phần 2; dòng 100: B30 cần Cổng 3 nên chỉ bắt đầu ở tuần cuối; dòng 387: bước 3 chỉ đòi chạy file demo, không đòi tự thao tác trên ba màn hình. Không có ngân hàng câu hỏi cho 1.1 (vì sao CHECK hay trigger), cho D1, D3, D5, D9 (dòng 33 đến 41 của đặc tả) hay cho phần 3. Đề dòng 54 phạt cả "cannot perform required operations during the presentation".

#### O-tien-do-12 (mức gốc thấp; kiểm chéo: xác nhận, mức thấp)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, B12 dòng 82 và bước 5 dòng 209; B13 dòng 83 và bước 4 dòng 220; Cổng 1 dòng 62

**Vấn đề:** Cột Cần trước của B12 và B13 thiếu phụ thuộc thật. Bước cuối của hai task đòi trả về và hiện 7 danh mục, tức là cần bảng của B05, dữ liệu CATEGORY của B08 và công cụ dựng của B03. Cột Cần trước lại chỉ ghi B02 và B12. Người làm có thể tưởng task xong sớm, rồi kẹt ở bước cuối cho tới khi B08 về. Cổng 1 vì vậy cũng phụ thuộc ngầm vào B08.

**Bằng chứng:** Dòng 82: B12 cần "B02". Dòng 209: "curl localhost:3001/api/lookups/categories trả 7 danh mục". Dòng 83: B13 cần "B12". Dòng 220: "Trang Courses tạm hiện danh sách danh mục ... Trang hiện 7 danh mục". Đặc tả 7.2 ghi CATEGORY thuộc 09-data-2.

**Đề xuất:** Ghi thêm B05 và B08 vào Cần trước của bước cuối B12 và B13. Hoặc cho phép kiểm bước đó bằng một database chỉ có bảng CATEGORY chèn tay, để C và D không phải chờ chuỗi dữ liệu.

**Kiểm chéo:** Dòng 82: B12 cần B02; dòng 209: bước 5 đòi trả 7 danh mục. Dòng 83: B13 cần B12; dòng 220: trang hiện 7 danh mục. Đặc tả 7.2 dòng 264: CATEGORY ở 09-data-2, tức B08, và cần bảng của B05 cùng công cụ của B03. Cột Cần trước thiếu phụ thuộc thật ở bước cuối; Cổng 1 vì vậy phụ thuộc ngầm vào B08.

### Phát hiện của Fable 5.1, do Opus 5.5 kiểm chéo

**Nhận xét chung, góc đúng đề và đủ điểm:** Đặc tả bám đề khá sát: bảng mục 1 trả lời đủ chín dòng phiếu chấm, 25 ràng buộc đều có cách cài, mỗi vai đứng tên một mục phần 2, và đặc tả đã hiểu đúng các chỗ dễ hiểu hẹp (ba bảng trở lên ở 2.3, Passed tính sau Score, luật xóa có lý do nghiệp vụ). Hai rủi ro lớn nhất không nằm ở nội dung kỹ thuật mà ở việc chưa biết phải nộp gì (bài mẫu 9 điểm có hẳn báo cáo PDF cho phần BTL2 còn kế hoạch không có task nào) và ở tiến độ: Sprint 0 chưa qua cổng, vai chưa gán tên, hạn chưa hỏi, trong khi lịch ghi Sprint 1 đã bắt đầu từ 3/11. Các phát hiện còn lại là những chỗ đặc tả nói chưa đủ rõ để người làm task tránh vi phạm lưu ý của đề (ràng buộc khai báo được mà cài trigger, thủ tục 2.3 chỉ chứa câu truy vấn).

#### F-rubric-1 (mức gốc cao; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Dòng 5 (đoạn Sản phẩm) và mục 12 dòng 519; kế hoạch docs/btl2/ke-hoach-btl2.md bảng Tiến độ dòng 69 đến 101

**Vấn đề:** Nghi vấn, chưa chắc. Đặc tả khẳng định đề không đòi báo cáo và kế hoạch không có task đóng gói hay báo cáo nào, nhưng bài mẫu 9 điểm cùng giảng viên nộp một PDF 46 trang mà phần BTL2 (mục 5 và 6) có listing từng đối tượng SQL, kịch bản test với START TRANSACTION và ROLLBACK, ảnh kết quả chạy, ảnh từng màn hình và bảng phân công (1.3 Task Assignment). Mục 12 vẫn để mở câu hỏi có phải nộp file gì không. Nếu lớp vẫn phải nộp PDF thì nhóm phát hiện ra khi đã sát hạn và không có chỗ nào trong lịch để viết.

**Bằng chứng:** Đặc tả dòng 5: "Đề không đòi báo cáo; điểm chấm theo phiếu ở cuối đề, lúc demo và vấn đáp." Mục 12 dòng 519: "Có phải nộp file nào không (script SQL, mã nguồn, báo cáo ngắn) | Giảng viên | Thêm task đóng gói". SAMPLE.pdf trang 2 mục lục: "5 PHYSICAL DATABASE DESIGN ... 5.3 Data Manipulation Procedures ... 5.4 Triggers ... 6 APPLICATION IMPLEMENTATION", mỗi trang có chân trang "Assignment 2 for Database Systems year 2025 - 2026"; trang 25 đến 27 có "Trigger Testing Scenarios" và "Figure 13", "Figure 14".

**Đề xuất:** Hỏi giảng viên ngay trong B01 bước 1 câu nộp gì. Dù chưa có câu trả lời, thêm một task B32 ở Sprint 4 (vai A, C) dựng báo cáo BTL2 bằng markdown rồi xuất LaTeX như BTL1, cấu trúc theo bài mẫu: mỗi đối tượng phần 2 một mục gồm mục đích, listing, kịch bản test và ảnh kết quả; ba màn hình mỗi cái một ảnh; bảng phân công ghi rõ ai viết mục nào của phần 2. Năm trang giải thích của B30 có thể tái dùng làm nội dung.

**Kiểm chéo:** Đặc tả dòng 5 ghi "Đề không đòi báo cáo", mục 12 dòng 519 vẫn để mở câu "Có phải nộp file nào không", bảng Tiến độ (kế hoạch dòng 71 đến 101) không có task báo cáo hay đóng gói. Đề (de-btl2.txt) đúng là không nhắc báo cáo, nhưng SAMPLE.pdf có 47 trang, mục lục trang 2 có 5 PHYSICAL DATABASE DESIGN (5.1 đến 5.6), 6 APPLICATION IMPLEMENTATION, 7 CONCLUSION, chân trang "Assignment 2 for Database Systems year 2025 - 2026", trang 4 có bảng Task Assignment ghi Contribution 20%. Câu khẳng định ở dòng 5 nói chắc hơn bằng chứng, và lịch không có chỗ dự phòng. Trùng với tien-do-3.

#### F-rubric-2 (mức gốc cao; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Lịch sprint dòng 61 đến 62, Tiến độ dòng 71 đến 72, Quyết định cần chốt dòng 405 đến 406

**Vấn đề:** Cổng Sprint 0 chưa qua (chỉ máy anh chạy được SELECT @@VERSION, bốn máy Windows chưa cài), B01 còn bước 1, 3, 4, 5, cột Người làm của mọi task đều trống, H1 (hạn nộp) và H2 (ai giữ vai nào) chưa chốt, nhưng lịch ghi Sprint 1 bắt đầu từ 3/11 và luật của kế hoạch là chưa qua cổng thì sprint sau chưa bắt đầu. Hôm nay 4/11 nên lịch đã trượt ngay từ đầu, và luật của đề về việc mỗi thành viên phải viết ít nhất một mục phần 2 chưa gắn được với tên người thật.

**Bằng chứng:** Kế hoạch dòng 9: "Cuối mỗi sprint có một cổng; chưa qua cổng thì sprint sau chưa bắt đầu." Dòng 61: cổng Sprint 0 đòi "năm máy chạy được SELECT @@VERSION". Dòng 72: "B02 | Đang làm (máy anh xong bước 1, 2, 5 ngày 4/11)". Dòng 405: "H1 | Hạn nộp, ngày demo ... | Chưa có". Dòng 406: "H2 | Ai giữ vai nào ... | Chưa chốt". Đề dòng 44: "All group members MUST write at least one item in section 2 ... Anyone who does not contribute will receive no score".

**Đề xuất:** Trong hôm nay gán tên năm vai vào cột Người làm, gửi đặc tả và kế hoạch cho nhóm, hỏi giảng viên hạn nộp và ngày demo. Nới cổng Sprint 0: B03, B04, B05 chỉ cần máy của vai A nên cho chạy ngay, bốn máy Windows chỉ cần xong trước khi B07 đến B11 bắt đầu. Ghi vào Nhật ký dòng Lệch kế hoạch cho việc này.

**Kiểm chéo:** Kế hoạch dòng 9 có luật "chưa qua cổng thì sprint sau chưa bắt đầu"; dòng 61 cổng Sprint 0 đòi năm máy chạy SELECT @@VERSION và chay_btl2.py dung; dòng 62 ghi Sprint 1 từ 3/11; dòng 72 B02 mới xong trên máy anh; dòng 73 B03 Chưa làm; dòng 405, 406 H1, H2 chưa có; cột Người làm dòng 71 đến 101 trống hết. Nhật ký 1/11 ghi B01 còn bước 1, 3, 4, 5. Thư mục btl2/ chỉ có .env. Trùng với tien-do-1.

#### F-rubric-3 (mức gốc trung bình; kiểm chéo: đúng một phần, mức thấp)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 8.4 dòng 416, mục 9.1 dòng 448; kế hoạch B23 dòng 296 đến 307

**Vấn đề:** usp_Course_Search nhận @SortBy và @SortDir để ORDER BY theo tham số, nhưng đặc tả không nói cài bằng cách nào. Đề đòi thủ tục 2.3 chỉ chứa câu truy vấn và tham số ứng với WHERE hoặc HAVING; mục 9.1 cam kết không bao giờ ghép chuỗi SQL. Nếu người làm B23 dùng sp_executesql để ghép ORDER BY thì thủ tục không còn chỉ là câu truy vấn và lời cam kết ở 9.1 sai; nếu dùng CASE trong ORDER BY thì phải tách theo kiểu dữ liệu (Title là NVARCHAR, CreatedAt và PublishedAt là DATETIME2, PublishedAt có NULL) và B23 không có bước nào cho việc đó.

**Bằng chứng:** Đặc tả dòng 416: "ORDER BY theo @SortBy (Title, CreatedAt, PublishedAt, Level, Status) và @SortDir (ASC, DESC), cột phụ là CourseID." Đề dòng 22: "Write 2 stored procedures that only contain query statements for data retrieval. The input parameters should correspond to values used in the WHERE and/or HAVING clauses". Đặc tả dòng 448: "không bao giờ ghép chuỗi SQL".

**Đề xuất:** Ghi vào 8.4 cách cài: ORDER BY bằng các biểu thức CASE tách theo kiểu, mỗi kiểu một cặp cho ASC và DESC, không dùng sp_executesql. Thêm vào B23 bước 2 case SortBy PublishedAt với khóa có PublishedAt NULL và case SortDir DESC. Khi demo, nếu giảng viên hỏi thì giải thích hai tham số sắp xếp là thêm vào ngoài bốn tham số WHERE để màn hình 3.2 sắp xếp trong thủ tục.

**Kiểm chéo:** Đúng là mục 8.4 dòng 416 chỉ ghi ORDER BY theo @SortBy, @SortDir mà không nói cách cài; nếu viết CASE gộp Title (NVARCHAR) với CreatedAt (DATETIME2) trong một biểu thức thì SQL Server báo lỗi đổi kiểu, nên ghi cách cài là có ích. Nhưng câu "không bao giờ ghép chuỗi SQL" ở 9.1 dòng 448 nói về tầng Express (request.input), không ràng buộc thủ tục, nên không có cam kết nào bị sai. Đề dòng 22 dùng "should correspond", và thủ tục vốn đã có IF và THROW cho 52001 đến 52005, nên lý lẽ "chỉ là câu truy vấn" không riêng gì phần sắp xếp. NULL của PublishedAt chỉ xếp đầu khi ASC, không gây lỗi.

#### F-rubric-4 (mức gốc trung bình; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 6 dòng 216 và dòng 229 (hàng R08); mục 5.3 dòng 157

**Vấn đề:** Vế đầu của ràng buộc 8 (mỗi câu hỏi tối đa 5 lựa chọn) đã được cài khai báo bởi CK_ANSWER_OPTION_OptionNo (OptionNo BETWEEN 1 AND 5) cộng khóa chính (QuizID, QuestionNo, OptionNo) ở mục 5.3, nhưng hàng R08 của mục 6 ghi cả ba vế cài bằng trigger và câu tổng kết ghi R08 thuộc nhóm chỉ cài được bằng trigger. Đề và phiếu nhắc hai lần rằng ràng buộc khai báo được thì không cài bằng trigger; người làm B16 đọc hàng R08 sẽ viết trigger đếm số lựa chọn, tức là lặp lại một ràng buộc khai báo.

**Bằng chứng:** Đặc tả dòng 157: "ANSWER_OPTION | CK_ANSWER_OPTION_OptionNo | OptionNo BETWEEN 1 AND 5". Dòng 229: "8 | Tối đa 5 lựa chọn; Multiple Choice đúng một đáp án đúng; Multiple Selection ít nhất hai | Trigger | trg_ANSWER_OPTION_R08_OptionRules". Đề dòng 4: "Constraints that can be enforced directly within table creation statements should not be implemented using triggers."

**Đề xuất:** Sửa hàng R08 theo mẫu của R03, R04, R14, R15: cột Cách cài ghi "CHECK và PK cho tối đa 5, trigger cho số đáp án đúng", cột Đối tượng ghi thêm CK_ANSWER_OPTION_OptionNo. Sửa câu tổng kết ở dòng 216 thành năm ràng buộc cài một phần bằng khai báo và mười hai ràng buộc chỉ bằng trigger. Thêm vào B06 một case ExpectError cho OptionNo 6 và bỏ việc đếm số lựa chọn ra khỏi B16.

**Kiểm chéo:** schema-check.sql dòng 216 khóa chính ANSWER_OPTION là (QuizID, QuestionNo, OptionNo), đặc tả dòng 157 có CK_ANSWER_OPTION_OptionNo OptionNo BETWEEN 1 AND 5, nên mỗi câu hỏi không thể có lựa chọn thứ sáu, tức vế tối đa 5 đã được khai báo. Hàng R08 dòng 229 vẫn ghi Cách cài là "Trigger" cho cả ba vế, và câu dòng 216 xếp R08 vào nhóm mười ba ràng buộc chỉ cài bằng trigger. Đề dòng 4 và 15 cấm cài bằng trigger ràng buộc khai báo được. Trùng với ky-thuat-5.

#### F-rubric-5 (mức gốc trung bình; kiểm chéo: đúng một phần, mức thấp)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 6 dòng 216, các hàng R21, R22, R24, R25 dòng 242 đến 246; mục 5.2 dòng 136 đến 137

**Vấn đề:** Nghi vấn. Đặc tả xếp R21, R22, R24, R25 vào nhóm chỉ cài được bằng trigger, nhưng R23 cùng dạng (hai đường dẫn tới cùng một khóa) lại được cài khai báo bằng cách thêm UNIQUE (AttemptID, QuizID) và đổi khóa ngoại của SELECTS thành ghép. Bốn ràng buộc kia cũng cài khai báo được theo đúng cách đó nếu thêm cột CourseID dư vào LESSON_PROGRESS, QUIZ_ATTEMPT, QUIZ_QUESTION, COURSE_QUESTION kèm UNIQUE (EnrollmentID, CourseID) trên ENROLLMENT và UNIQUE (LessonID, CourseID) trên LESSON. Đặc tả chưa nêu nguyên tắc vì sao R23 thì khai báo còn bốn cái kia thì trigger, nên khi giảng viên hỏi, nhóm không có câu trả lời thống nhất và có thể bị xem là vi phạm lưu ý của đề.

**Bằng chứng:** Đặc tả dòng 216: "Mười ba ràng buộc chỉ cài được bằng trigger." Dòng 136 đến 137: QUIZ_ATTEMPT thêm UNIQUE (AttemptID, QuizID) "Để SELECTS trỏ khóa ngoại ghép, cài ràng buộc 23 bằng khai báo". schema-check.sql dòng 236 đến 245 (LESSON_PROGRESS) và 249 đến 259 (QUIZ_ATTEMPT) không có cột CourseID.

**Đề xuất:** Không cần đổi cách cài, vì thêm cột dư là đổi lược đồ BTL1 vừa bảo vệ và gây trùng lặp dữ liệu. Nhưng ghi nguyên tắc vào mục 6: ràng buộc hai đường dẫn cài khai báo khi các cột cần cho khóa ngoại ghép đã có sẵn (R23), còn khi phải thêm cột dư thì giữ lược đồ chuẩn và dùng trigger (R21, R22, R24, R25). Đưa câu này vào trang giải thích của vai D và E ở B30.

**Kiểm chéo:** Đúng là mục 6 không nêu nguyên tắc vì sao R23 khai báo còn R21, R22, R24, R25 dùng trigger. Nhưng có lý do khách quan nằm sẵn trong lược đồ: SELECTS đã có cột QuizID trong khóa chính (schema-check.sql dòng 266, 269), nên khóa ngoại ghép chỉ cần thêm UNIQUE; còn LESSON_PROGRESS (dòng 236 đến 245) và QUIZ_ATTEMPT (dòng 249 đến 259) không có CourseID, muốn khai báo phải thêm cột dư. Đây là thiếu một câu giải thích, không phải vi phạm lưu ý của đề, nên mức độ thấp hơn.

#### F-rubric-6 (mức gốc trung bình; kiểm chéo: đúng một phần, mức thấp)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, B06 dòng 170 đến 179; B14 đến B18 bước 5 dòng 242; B31 bước 1 dòng 395

**Vấn đề:** Phiếu chấm 1.1 chấm "Ràng buộc" với 2 điểm, là mục nặng nhất, nhưng kế hoạch chỉ có demo cho ràng buộc cài bằng trigger (mỗi cụm hai thao tác bị chặn và một được phép, tức khoảng 10 ràng buộc trong 25) còn tám ràng buộc khai báo và các CHECK ở 5.3 chỉ có test tự động của B06, không có đoạn demo nào. Kịch bản B31 ghi "demo ràng buộc" mà không nói demo bao nhiêu và cái nào. Khi giảng viên chỉ một ràng buộc bất kỳ trong 1.3 và bảo cho xem nó bị chặn, nhóm phải gõ tay tại chỗ.

**Bằng chứng:** Kế hoạch dòng 242: "Thêm vào demo/demo-constraints.sql một đoạn cho cụm: hai thao tác bị chặn và một thao tác được phép". B06 bốn bước dòng 176 đến 179 chỉ có ExpectError và ExpectOk, không có bước demo. Dòng 395: "Viết kịch bản theo thứ tự phiếu chấm: dựng database, đếm dòng, demo ràng buộc, 2.1, ...". Phiếu chấm: "1.1 Tạo bảng (2đ) ... Ràng buộc".

**Đề xuất:** Thêm vào B06 bước 5: ghi vào demo-constraints.sql một đoạn cho mỗi ràng buộc khai báo (R01, R02, R10, R12, R17, R18, R19, R23) gồm một câu bị chặn in ra tên ràng buộc. Đổi B14 đến B18 bước 5 thành mỗi ràng buộc Rnn của cụm một đoạn, không phải mỗi cụm. Khi đó demo-constraints.sql có đủ 25 đoạn đánh số theo 1.3 và B31 chỉ cần ghi chạy đoạn nào theo yêu cầu của giảng viên.

**Kiểm chéo:** Kế hoạch dòng 242 đúng là chỉ đòi mỗi cụm hai thao tác bị chặn và một được phép, B06 (dòng 176 đến 179) không có bước demo, B31 dòng 395 chỉ ghi "demo ràng buộc". Nhưng nói nhóm phải gõ tay tại chỗ là thổi phồng: mục 10 dòng 502 đòi mỗi ràng buộc ở mục 6 có case chặn và case cho qua, B20 bước 3 đếm đủ 25 dòng, nên mọi ràng buộc đều có câu lệnh viết sẵn trong tests/ để chép ra chạy. Điểm yếu thật là harness chỉ in PASS hoặc FAIL chứ không in thông báo lỗi, nên đem ra demo kém thuyết phục.

#### F-rubric-7 (mức gốc thấp; kiểm chéo: đúng một phần, mức thấp)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, D5 dòng 37, hàng R14 dòng 235, mục 9.3 dòng 476

**Vấn đề:** Vế hai của ràng buộc 14 dựa vào SESSION_CONTEXT(N'UserID'), nhưng ứng dụng ở mục 9 không có khái niệm người đang thao tác: ô Owner ở 3.1 cho chọn bất kỳ giảng viên nào và không route nào gọi sp_set_session_context. Bài mẫu có màn hình đăng nhập và thủ tục 2.1 nhận p_seller_account_id để kiểm quyền. Giảng viên có thể hỏi "ai đang tạo khóa này" hoặc "SESSION_CONTEXT ai cũng đặt được thì ràng buộc 14 chặn được gì", và nhóm chưa có câu trả lời ghi sẵn.

**Bằng chứng:** Đặc tả dòng 37: "Trigger lấy người đang thao tác từ SESSION_CONTEXT(N'UserID')". Dòng 476: "Owner | Ô chọn giảng viên, chỉ hiện khi thêm". SAMPLE.pdf trang 40: "Figure 18: Login Interface"; trang 23 UpdateProductInfo có tham số p_seller_account_id và thông báo "Permission Error: You can only modify products that belong to your own store!".

**Đề xuất:** Không cần đăng nhập thật. Thêm một ô chọn "Acting as" ở đầu trang web (danh sách giảng viên), máy chủ gọi sp_set_session_context N'UserID' ở đầu mỗi yêu cầu ghi; ô Owner của 3.1 lấy từ đó. Ghi vào trang giải thích của vai E câu trả lời: SESSION_CONTEXT là cách mang danh tính từ tầng ứng dụng xuống trigger khi lược đồ không có cột ghi người chọn, và chỉ máy chủ ứng dụng được đặt nó.

**Kiểm chéo:** Câu hỏi vấn đáp "ai cũng đặt được SESSION_CONTEXT" là hợp lý, D5 dòng 37 chưa có câu trả lời ghi sẵn (có thể dùng @read_only = 1 của sp_set_session_context). Nhưng gắn chuyện này vào ứng dụng là sai: ứng dụng chỉ thao tác COURSE (9.2 dòng 452 đến 462), không có route nào ghi QUESTION_REPLY, nên trigger R14 không bao giờ chạy từ ứng dụng; ô Owner ở 3.1 dòng 476 thuộc usp_Course_Insert, không liên quan R14. Đề không đòi đăng nhập; bài mẫu có màn hình đăng nhập là lựa chọn riêng. Đề xuất thêm ô "Acting as" không cần thiết.

#### F-rubric-8 (mức gốc thấp; kiểm chéo: xác nhận, mức thấp)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Mục 8.3 bảng DML dòng 394; kế hoạch B22 bước 3 dòng 291

**Vấn đề:** Hàng SELECTS của bảng DML ghi ảnh hưởng là "Score của lần làm đó", nhưng một câu UPDATE đổi AttemptID của dòng SELECTS làm đổi Score của hai lần làm (lần cũ mất lựa chọn, lần mới thêm lựa chọn). Đề 2.2.2 chấm việc chỉ ra đủ thao tác DML làm đổi giá trị; người làm B22 đọc hàng này dễ chỉ lấy khóa từ bảng inserted và bỏ sót bảng deleted, và B22 bước 3 không có case cho tình huống đó.

**Bằng chứng:** Đặc tả dòng 394: "SELECTS | INSERT, UPDATE, DELETE | Score của lần làm đó, kéo theo Passed | trg_SELECTS_Score". Đề dòng 17: "Identify which DML operations affect the value of this derived attribute."

**Đề xuất:** Sửa hàng SELECTS thành "Score của mọi lần làm có trong inserted hoặc deleted". Thêm vào B22 bước 3 một case UPDATE SELECTS đổi AttemptID và so Score của cả hai lần làm. Áp cùng nguyên tắc cho hàng QUIZ_QUESTION (UPDATE QuizID) nếu đặc tả cho phép thao tác đó.

**Kiểm chéo:** Đặc tả dòng 394 ghi ảnh hưởng của SELECTS là "Score của lần làm đó". UPDATE đổi AttemptID (cột trong khóa chính, schema-check.sql dòng 269) làm đổi Score của cả lần làm cũ và lần làm mới, nên trigger phải lấy khóa từ cả inserted lẫn deleted. B22 bước 3 dòng 291 chỉ đòi một case cho mỗi dòng bảng DML, không nói tới tình huống đổi AttemptID. Riêng UPDATE QuizID của QUIZ_QUESTION bị khóa ngoại NO ACTION từ ANSWER_OPTION chặn khi câu hỏi đã có lựa chọn, nên ít liên quan.

**Nhận xét chung, góc đúng kỹ thuật:** Đặc tả đặt ràng buộc đúng chỗ ở phần lớn trường hợp: tám ràng buộc khai báo, mục lọc duy nhất cho các vế "nhiều nhất một", khóa ngoại ghép cho ràng buộc 23, và D9 tránh đúng lỗi 1785 về nhiều đường cascade. Khung trigger AFTER theo tập, THROW không ROLLBACK, hàm trả mã lỗi thay vì THROW đều đúng với SQL Server 2022. Vấn đề còn lại nằm ở chỗ hai cơ chế chồng nhau mà không ai thử cùng lúc: mục lọc duy nhất cộng trigger "ít nhất một" làm việc đổi chủ khóa chỉ thực hiện được bằng một câu UPDATE duy nhất, nhiều trigger AFTER cùng bảng cho số lỗi không xác định, và thứ tự bảng ở mục 7.2 không chèn sạch được khi mọi trigger đã bật như D10 đòi. Một lỗi nghiệp vụ ở màn hình 3.2 (đổi Status nhanh xóa mất Description) cũng bắt nguồn từ chữ ký usp_Course_Update ở mục 8.1.1.

#### F-ky-thuat-1 (mức gốc cao; kiểm chéo: đúng một phần, mức trung bình)

**Vị trí:** `/Users/nguyendinhdangkhoa0809/HCMUT/Assignment_1_Database/docs/btl2/dac-ta-btl2.md`, Mục 5.5 (dòng 196 đến 209) và mục 6, hàng R03, R04 (dòng 224, 225)

**Vấn đề:** Với R03, mục lọc UX_TEACHES_R03_OneOwner chặn dòng chủ thứ hai, còn trg_TEACHES_R03_OwnerRequired chặn bỏ cờ chủ hiện tại. Vì vậy đổi chủ khóa bằng hai câu UPDATE là bất khả thi theo cả hai thứ tự: gán chủ mới trước thì vấp lỗi 2601, bỏ chủ cũ trước thì vấp 50003. Chỉ một câu UPDATE chạm cả hai dòng (SET IsOwner = CASE ...) mới qua được, vì SQL Server kiểm mục lọc ở cuối câu lệnh và trigger AFTER chạy sau cả câu. Thông báo mẫu 'Assign another owner first.' khuyên đúng bước không thể làm. R04 (đổi topic chính) cũng y hệt. B15 bước 1 đòi mỗi thao tác có một case cho qua; case cho qua tự nhiên của UPDATE TEACHES sẽ FAIL nếu viết hai câu.

**Bằng chứng:** Dòng 206: `CONCAT(N'R03: Course ', @CourseID, N' would have no owner. Assign another owner first.')`. Dòng 224: 'UX_TEACHES_R03_OneOwner trên (CourseID) với WHERE IsOwner = 1; trg_TEACHES_R03_OwnerRequired'. Dòng 225 cùng cấu trúc cho R04.

**Đề xuất:** Ghi rõ ở mục 6 rằng đổi chủ và đổi topic chính phải là một câu UPDATE duy nhất trên cả hai dòng, đưa đúng câu đó vào case cho qua của B15 và vào demo ràng buộc. Sửa thông báo thành dạng 'Transfer ownership in a single UPDATE that sets the new owner and clears the old one.' Nếu muốn cho phép hai bước thì phải bỏ vế 'ít nhất một' khỏi trigger khi UPDATE và chỉ giữ cho DELETE, nhưng khi đó R03 không còn thường trực.

**Kiểm chéo:** Phân tích kỹ thuật đúng: UX_TEACHES_R03_OneOwner (dòng 224) chặn hai chủ cùng lúc bằng lỗi 2601, trg_TEACHES_R03_OwnerRequired (dòng 196 đến 209) là AFTER theo câu lệnh nên chặn câu bỏ cờ chủ trước. Chỉ một câu UPDATE chạm cả hai dòng mới qua được, vì SQL Server bảo trì mục lọc duy nhất theo cả câu lệnh. Thông báo "Assign another owner first." ở dòng 206 khuyên một bước không làm được, R04 (dòng 225) cũng vậy. Nhưng mức cao là quá: ứng dụng không có chức năng đổi chủ hay đổi topic chính, và case ExpectOk của B15 có thể chọn UPDATE IsVisible; đây là chỗ sửa thông báo và thêm một câu hướng dẫn.

#### F-ky-thuat-2 (mức gốc trung bình; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `/Users/nguyendinhdangkhoa0809/HCMUT/Assignment_1_Database/docs/btl2/dac-ta-btl2.md`, Mục 8.1.1 (dòng 309 đến 316), mục 8.4 (dòng 416) và mục 9.4 (dòng 483)

**Vấn đề:** usp_Course_Update ghi đè mọi cột và 'cột cho phép NULL nhận NULL thì xóa giá trị'. Màn hình 3.2 đổi Status nhanh bằng cách gọi usp_Course_Update 'với các cột còn lại giữ nguyên', nhưng dữ liệu của dòng lấy từ usp_Course_Search, mà cột trả về của thủ tục này không có Description. Giao diện chỉ có thể truyền Description NULL, nên mỗi lần đổi Status nhanh sẽ xóa mô tả khóa học. Lỗi này hiện ra ngay khi demo 3.2 rồi mở lại form sửa.

**Bằng chứng:** Dòng 316: 'usp_Course_Update ghi đè mọi cột được truyền; cột cho phép NULL nhận NULL thì xóa giá trị.' Dòng 416: 'Cột trả về: CourseID, Title, Subtitle, Level, Language, Status, CategoryID, CategoryName, ParentCategoryName, OwnerID, OwnerName, CreatedAt, PublishedAt.' Dòng 483: 'ô chọn Status đổi nhanh (gọi usp_Course_Update với các cột còn lại giữ nguyên)'.

**Đề xuất:** Chọn một trong hai. Hoặc 9.4 ghi rõ ô đổi nhanh phải gọi GET /api/courses/:id lấy đủ cột trước khi gọi PUT. Hoặc thêm Description vào cột trả về của usp_Course_Search. Cách đầu gọn hơn và không đổi chữ ký thủ tục.

**Kiểm chéo:** Dòng 316: usp_Course_Update ghi đè mọi cột, cột cho phép NULL nhận NULL thì xóa giá trị; @Description mặc định NULL (dòng 310). Dòng 416: cột trả về của usp_Course_Search không có Description. Dòng 483: ô đổi Status nhanh gọi usp_Course_Update "với các cột còn lại giữ nguyên" nhưng không nói lấy Description từ đâu. Làm theo đúng chữ của đặc tả thì mỗi lần đổi Status nhanh sẽ xóa mô tả. Lỗi thấy được khi demo 3.2.

#### F-ky-thuat-3 (mức gốc trung bình; kiểm chéo: đúng một phần, mức thấp)

**Vị trí:** `/Users/nguyendinhdangkhoa0809/HCMUT/Assignment_1_Database/docs/btl2/dac-ta-btl2.md`, Mục 7.2 (dòng 259 đến 273) đối chiếu với D10 (dòng 42), R16 (dòng 237), R06 (dòng 374, 375), R03 (dòng 224)

**Vấn đề:** D10 đòi dữ liệu mẫu chạy khi mọi trigger đã bật, nhưng thứ tự bảng ở 7.2 không chèn sạch được theo cách đó. Ở 09-data-1, INSTRUCTOR đứng trước INSTRUCTOR_APPLICATION, trong khi trg_INSTRUCTOR_R16_Approved đòi đơn Approved có trước, và đơn lại cần ADMINISTRATOR làm DeciderID. Ở 09-data-2, PUBLICATION_REVIEW đứng trước MODULE, LESSON và COURSE_LEARNING_OUTCOME, trong khi trg_PUBLICATION_REVIEW_R06 chặn chèn lần duyệt khi khóa chưa đủ 5 bài, 15 phút, 4 outcome; và UPDATE COURSE sang In Review bị trg_COURSE_R03_OwnerBeforeSubmit chặn nếu TEACHES chưa có dòng chủ. Vòng đời ở 7.1 đúng nhưng bảng 7.2 là thứ bạn Windows sẽ chép làm thứ tự. Thêm nữa, SET IDENTITY_INSERT chỉ bật được cho một bảng mỗi lúc, nên file phải tắt bật liên tục khi xen kẽ COURSE, PUBLICATION_REVIEW, LESSON.

**Bằng chứng:** Dòng 261 INSTRUCTOR rồi dòng 263 INSTRUCTOR_APPLICATION; dòng 271 PUBLICATION_REVIEW rồi dòng 272, 273 MODULE, LESSON. Dòng 237: 'trg_INSTRUCTOR_R16_Approved ... INSERT trên INSTRUCTOR'. Dòng 375: 'PUBLICATION_REVIEW | INSERT | Gửi duyệt khóa chưa đủ điều kiện'.

**Đề xuất:** Thêm vào 7.1 một đoạn 'Thứ tự câu lệnh trong file' nêu rõ: 09-data-1 theo USER_ACCOUNT, ADMINISTRATOR, INSTRUCTOR_APPLICATION, INSTRUCTOR, LEARNER; 09-data-2 chèn CATEGORY, TOPIC, COURSE ở Draft, TEACHES, TAGGED_WITH, outcome, requirement, MODULE, LESSON cho mọi khóa trước, rồi mới chạy các câu UPDATE và INSERT PUBLICATION_REVIEW theo vòng đời từng khóa. Ghi luôn quy tắc mỗi khối INSERT bao bởi cặp SET IDENTITY_INSERT ON và OFF của đúng bảng đó.

**Kiểm chéo:** Bảng 7.2 (dòng 257 đến 283) là bảng số dòng và khóa dành sẵn, không ghi là thứ tự chèn; mục 7.1 dòng 253 đã nêu vòng đời khóa học (chèn Draft, thêm nội dung, sang In Review kèm PUBLICATION_REVIEW, duyệt, rồi Live). Tuy vậy đúng là không chỗ nào nói INSTRUCTOR_APPLICATION phải chèn trước INSTRUCTOR (R16 dòng 237) hay TEACHES chủ phải có trước khi rời Draft (R03 dòng 224), và SET IDENTITY_INSERT chỉ bật cho một bảng mỗi lúc trong một phiên. Rủi ro có thật nhưng B20 bước 2 và mục Điểm dễ hỏng số 5 của kế hoạch đã có chỗ bắt, nên mức thấp.

#### F-ky-thuat-4 (mức gốc trung bình; kiểm chéo: đúng một phần, mức thấp)

**Vị trí:** `/Users/nguyendinhdangkhoa0809/HCMUT/Assignment_1_Database/docs/btl2/dac-ta-btl2.md`, Mục 8.2 bảng DML (dòng 376, 377) và mục 6 hàng 'giữ khóa' (dòng 247); mục 10 (dòng 502)

**Vấn đề:** Trên LESSON có hai trigger AFTER UPDATE cùng từ chối câu UPDATE CourseID: trg_LESSON_R06_PublicationRequirements (50006) và trg_LESSON_KeepCourse (50099). SQL Server không định thứ tự các trigger AFTER cùng bảng trừ khi dùng sp_settriggerorder cho đúng hai vị trí First và Last, nên số lỗi mà test.ExpectError nhận được là không xác định. Cùng kiểu đó, COURSE có R03, R06, R20 đều AFTER UPDATE, và QUESTION_REPLY có R13, R14 đều AFTER INSERT; một câu lệnh vi phạm hai luật cùng lúc cho số lỗi tùy phiên dựng. Riêng với LESSON, vế 'chuyển bài đi' của R06 còn thừa: UPDATE CourseID đã bị giữ khóa chặn hoàn toàn, còn đổi ModuleNo trong cùng khóa không đổi số bài.

**Bằng chứng:** Dòng 377: 'LESSON | UPDATE DurationMinutes, ContentType, CourseID, ModuleNo | ... chuyển bài đi'. Dòng 247: 'trg_LESSON_KeepCourse ... UPDATE CourseID của LESSON'. Mục 10 chỉ nói 'in FAIL ... khi số lỗi' khác, không có luật về case vi phạm nhiều ràng buộc.

**Đề xuất:** Bỏ CourseID và ModuleNo khỏi phạm vi của trg_LESSON_R06, chỉ giữ DurationMinutes, ContentType và DELETE. Thêm vào mục 10 một luật: mỗi case ExpectError chỉ được vi phạm đúng một ràng buộc; khi không tách được thì dùng sp_settriggerorder hoặc gộp hai kiểm tra vào một trigger.

**Kiểm chéo:** Đúng là SQL Server chỉ cho định First và Last bằng sp_settriggerorder, nên khi một câu vi phạm cả R06 (dòng 376, 377) và giữ khóa (dòng 247) thì số lỗi phụ thuộc trigger nào chạy trước; mục 10 dòng 502 không có luật mỗi case chỉ vi phạm một ràng buộc. Đúng là vế CourseID của trg_LESSON_R06 thừa vì trg_LESSON_KeepCourse đã chặn mọi UPDATE CourseID. Nhưng chỉ xảy ra khi case cố tình vi phạm hai luật; case giữ khóa thường dùng khóa vẫn đủ điều kiện sau khi chuyển bài, và thứ tự thực tế ổn định qua các lần dựng nên "tùy phiên dựng" là thổi phồng.

#### F-ky-thuat-5 (mức gốc thấp; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `/Users/nguyendinhdangkhoa0809/HCMUT/Assignment_1_Database/docs/btl2/dac-ta-btl2.md`, Mục 5.3 (dòng 157), mục 6 câu mở đầu (dòng 216) và hàng R08 (dòng 229)

**Vấn đề:** Vế 'tối đa 5 lựa chọn' của ràng buộc 8 đã được khai báo cài trọn: khóa chính (QuizID, QuestionNo, OptionNo) cộng CK_ANSWER_OPTION_OptionNo BETWEEN 1 AND 5 không cho câu hỏi nào có dòng thứ sáu. Nhưng mục 6 ghi R08 'Trigger' cho cả ba vế và đếm chỉ bốn ràng buộc cài một phần bằng khai báo. Đề nhắc hai lần rằng ràng buộc khai báo được thì không cài bằng trigger; nếu trigger R08 vẫn đếm số lựa chọn, giảng viên có cơ sở trừ điểm ở mục 1.1 hoặc hỏi lúc vấn đáp.

**Bằng chứng:** Dòng 157: 'CK_ANSWER_OPTION_OptionNo | OptionNo BETWEEN 1 AND 5'. Dòng 229: 'Tối đa 5 lựa chọn; Multiple Choice đúng một đáp án đúng; Multiple Selection ít nhất hai | Trigger'. Đề (de-btl2.txt dòng 4 và 15): 'Constraints that can be enforced directly within table creation statements should not be implemented using triggers.'

**Đề xuất:** Sửa hàng R08 thành 'CHECK cho vế tối đa 5, trigger cho hai vế đếm đáp án đúng', đổi tên CK_ANSWER_OPTION_OptionNo thành CK_ANSWER_OPTION_R08_MaxFive, và sửa câu mở đầu mục 6 thành năm ràng buộc cài một phần bằng khai báo (3, 4, 8, 14, 15). Trigger R08 không đếm tổng số lựa chọn nữa.

**Kiểm chéo:** Cùng bằng chứng với rubric-4: khóa chính (QuizID, QuestionNo, OptionNo) ở schema-check.sql dòng 216 cộng CK_ANSWER_OPTION_OptionNo ở đặc tả dòng 157 đã cài trọn vế tối đa 5; dòng 229 ghi R08 "Trigger" và dòng 216 đếm bốn ràng buộc cài một phần bằng khai báo. Nâng lên trung bình vì đề nhắc điều này ở dòng 4 và dòng 15, và mục 1.1 nặng 2 điểm.

#### F-ky-thuat-6 (mức gốc thấp; kiểm chéo: xác nhận, mức thấp)

**Vị trí:** `/Users/nguyendinhdangkhoa0809/HCMUT/Assignment_1_Database/docs/btl2/dac-ta-btl2.md`, Mục 5.3 (dòng 155) đối chiếu từ điển v1.3 mục 3, bảng LESSON (dòng 192)

**Vấn đề:** Đặc tả khai báo CK_LESSON_Duration là DurationMinutes > 0, trong khi từ điển, nguồn duy nhất của thiết kế, ghi miền của DurationMinutes là 'Integer of at least 0' và ghi chú bài Article tính 1 phút cho mỗi 240 từ, tức bài ngắn có thể là 0. Đây là lệch từ điển mà mục 5.2 không ghi và B04 (từ điển v1.4) không có bước sửa.

**Bằng chứng:** Đặc tả dòng 155: 'LESSON | CK_LESSON_Duration | DurationMinutes > 0'. Từ điển dòng 192: 'DurationMinutes | simple | Integer of at least 0 | SMALLINT | No | Bài article tính 1 phút cho mỗi 240 từ như Udemy'.

**Đề xuất:** Hoặc đổi CHECK thành DurationMinutes >= 0 cho khớp từ điển, hoặc ghi thay đổi này vào mục 5.2 và sửa miền ở từ điển v1.4 trong B04 bước 2.

**Kiểm chéo:** Đặc tả dòng 155: CK_LESSON_Duration là DurationMinutes > 0. Từ điển dòng 192 (bảng LESSON): Domain "Integer of at least 0". Mục 5.2 (dòng 133 đến 138) không ghi thay đổi này, B04 không có bước sửa miền. Lệch nhỏ nhưng trái nguyên tắc từ điển là nguồn duy nhất (đặc tả dòng 7).

#### F-ky-thuat-7 (mức gốc thấp; kiểm chéo: đúng một phần, mức thấp)

**Vị trí:** `/Users/nguyendinhdangkhoa0809/HCMUT/Assignment_1_Database/docs/btl2/dac-ta-btl2.md`, Mục 8.3 (dòng 386)

**Vấn đề:** Công thức Passed viết theo dạng không chia: bằng 1 khi 100 * Score >= PassingScore * TổngPoints. Khi quiz chưa có câu hỏi nào, TổngPoints là 0 và Score là 0, biểu thức 0 >= 0 đúng nên trigger viết theo đúng câu này sẽ ghi Passed = 1, trái với câu ngay sau nói trường hợp đó Passed là NULL. Tình huống xảy ra thật khi trg_QUIZ_QUESTION_Score chạy sau khi xóa câu hỏi cuối của một practice test đã có lần làm nộp.

**Bằng chứng:** Dòng 386: 'bằng 1 khi `100 * Score >= PassingScore * TổngPoints`, ngược lại bằng 0. Quiz thường, lần làm chưa nộp, hoặc quiz chưa có câu hỏi nào thì Passed là NULL.'

**Đề xuất:** Viết công thức thành CASE với điều kiện TổngPoints > 0 đứng trước phép so sánh, và thêm vào B22 bước 3 một case xóa hết câu hỏi của practice test rồi đối chiếu Passed là NULL.

**Kiểm chéo:** Biểu thức ở dòng 386 đúng là cho 0 >= 0 khi tổng Points bằng 0, nhưng ngay câu sau trong cùng đoạn đã nói rõ quiz chưa có câu hỏi thì Passed là NULL, nên đặc tả đã xử lý trường hợp này; chỉ là thứ tự viết dễ làm người cài bỏ sót. Tình huống cũng hiếm: câu hỏi còn lựa chọn thì khóa ngoại ANSWER_OPTION chặn DELETE QUIZ_QUESTION, lựa chọn đã được chọn thì khóa ngoại của SELECTS chặn xóa lựa chọn. Thêm case vào B22 là hợp lý.

#### F-ky-thuat-8 (mức gốc thấp; kiểm chéo: xác nhận, mức thấp)

**Vị trí:** `/Users/nguyendinhdangkhoa0809/HCMUT/Assignment_1_Database/docs/btl2/dac-ta-btl2.md`, Mục 6 hàng R03 (dòng 224), mục 8.2 (dòng 374), mục 6 hàng R20 (dòng 241)

**Vấn đề:** trg_COURSE_R03_OwnerBeforeSubmit chỉ kiểm 'UPDATE Status của COURSE sang khác Draft'. Một câu INSERT COURSE thẳng với Status là Needs Fixes hoặc Unpublished không bị trigger nào chặn: R06 chỉ xét In Review và Live, R20 chỉ xét Live. Kết quả là một khóa ngoài Draft tồn tại mà không có dòng TEACHES chủ, trái ràng buộc 3. Đề 2.2.1 chấm việc liệt kê đủ thao tác DML gây vi phạm, nên lỗ hổng này dễ bị hỏi khi vấn đáp dù ứng dụng không đi đường đó.

**Bằng chứng:** Dòng 224: 'UPDATE Status của COURSE sang khác Draft'. Dòng 374: 'COURSE | UPDATE Status sang In Review hoặc Live; INSERT với Status đó'. Dòng 241: 'INSERT hoặc UPDATE COURSE làm Status thành Live'.

**Đề xuất:** Đổi trg_COURSE_R03_OwnerBeforeSubmit thành AFTER INSERT, UPDATE và kiểm mọi dòng inserted có Status khác Draft; thêm case ExpectError 50003 cho INSERT COURSE với Status Unpublished vào test-03-courses.

**Kiểm chéo:** Dòng 224: trg_COURSE_R03_OwnerBeforeSubmit chỉ kiểm UPDATE Status sang khác Draft. Dòng 374: R06 chặn INSERT với Status In Review hoặc Live; dòng 241: R20 chỉ xét Live. INSERT COURSE thẳng với Status Needs Fixes hoặc Unpublished không bị trigger nào chặn, để lại khóa ngoài Draft không có chủ. Ứng dụng không đi đường này (usp_Course_Insert luôn tạo Draft, dòng 316) nên mức thấp, nhưng 2.2.1 và vấn đáp có thể hỏi.

#### F-ky-thuat-9 (mức gốc thấp; kiểm chéo: đúng một phần, mức thấp)

**Vị trí:** `/Users/nguyendinhdangkhoa0809/HCMUT/Assignment_1_Database/docs/btl2/dac-ta-btl2.md`, Mục 8.4 (dòng 413, 418, 428)

**Vấn đề:** usp_Course_Statistics nối COURSE với ENROLLMENT bằng JOIN thường và lọc EnrolledAt ở WHERE, rồi HAVING số ghi danh ít nhất @MinEnrollments. Khóa Live hoặc Unpublished không có ghi danh trong khoảng ngày sẽ không có dòng nào sau JOIN nên không bao giờ xuất hiện, kể cả khi @MinEnrollments = 0. Mã lỗi 52012 chỉ chặn số âm, tức cho phép 0, nhưng 0 và 1 cho cùng kết quả. Khi giảng viên thử 'Min enrollments 0' ở màn hình 3.3 sẽ thấy khóa 6, 7 vắng mặt mà không có lý do.

**Bằng chứng:** Dòng 418: 'Nó nối COURSE, CATEGORY, ENROLLMENT và COURSE_REVIEW (LEFT JOIN, ...)'; 'HAVING: số ghi danh ít nhất @MinEnrollments'. Dòng 428: '52012 | Statistics | @MinEnrollments âm'.

**Đề xuất:** Hoặc đổi 52012 thành chặn giá trị nhỏ hơn 1 và ghi mặc định 1 là tối thiểu; hoặc LEFT JOIN ENROLLMENT với điều kiện ngày đặt trong ON và đếm bằng COUNT(e.EnrollmentID) để khóa không ghi danh ra 0. Cách đầu không đổi thủ tục và đủ cho demo.

**Kiểm chéo:** Đúng là dòng 418 lọc EnrolledAt ở WHERE nên khóa không có ghi danh trong khoảng ngày sẽ biến mất kể cả khi @MinEnrollments = 0, và 52012 (dòng 428) cho phép 0 mà 0 với 1 cho cùng kết quả. Nhưng ví dụ khóa 6, 7 là sai: dòng 289 cho khóa 6 là In Review, khóa 7 là Needs Fixes, nên WHERE "khóa Live hoặc Unpublished" đã loại chúng đúng nghiệp vụ. Khóa Live, Unpublished là 1 đến 5 và đều có ghi danh (dòng 277), nên chỉ lộ khi lọc theo khoảng ngày hẹp.

**Nhận xét chung, góc kế hoạch chạy được không:** Kế hoạch có cấu trúc tốt: năm cụm theo EERD, mỗi người một mục phần 2, cổng rõ, bảng Điểm dễ hỏng cụ thể. Nhưng lịch đã lệch thực tế từ ngày đầu: hôm nay 4/11 mà Sprint 0 (hạn 2/11) chưa qua cổng, vai chưa gán, công cụ chạy chưa có, bốn máy Windows chưa cài, trong khi Sprint 1 theo lịch đã chạy từ 3/11. Đường găng tuần đầu nằm trọn trên vai A với tám task nối tiếp, Sprint 3 và 4 dồn toàn bộ API và ba màn hình vào tuần cuối không có dự trữ, và kế hoạch thiếu hẳn task báo cáo dù bài mẫu 9 điểm nộp một báo cáo 46 trang có mục 5, 6, 7 cho BTL2. Cần tái lập lịch ngay, nới các phụ thuộc giả, tách tải khỏi A và C, và chốt máy demo.

#### F-tien-do-1 (mức gốc nghiêm trọng; kiểm chéo: đúng một phần, mức cao)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Dòng 9, 61, 71 đến 73, 405, 406; thư mục btl2/

**Vấn đề:** Sprint 0 quá hạn 2/11 mà cổng chưa qua và không có bước tái lập lịch. B01 còn bước 1, 3, 4, 5 (vai chưa gán, H2 chưa chốt, H1 hạn nộp chưa biết), B02 mới xong trên một máy, B03 chưa bắt đầu (thư mục btl2/ chỉ có .env, chưa có chay_btl2.py). Theo luật ở dòng 9, chưa qua cổng thì sprint sau chưa bắt đầu, nên Sprint 1 (theo lịch 3/11 đến 9/11) về hình thức chưa được phép chạy, và bốn người kia chưa biết mình giữ vai nào để làm gì. Mọi mốc sau đó đang trượt ít nhất ba ngày mà bảng Lịch sprint vẫn ghi ngày cũ.

**Bằng chứng:** Dòng 9: "Cuối mỗi sprint có một cổng; chưa qua cổng thì sprint sau chưa bắt đầu". Dòng 61: cổng Sprint 0 đòi "năm máy chạy được SELECT @@VERSION; chay_btl2.py dung tạo được database rỗng". Dòng 73: B03 "Chưa làm". Dòng 406: H2 "Chưa chốt". Nhật ký 4/11: "Còn bước 3, 4, 6 trên máy anh và cả B02 trên bốn máy Windows". ls btl2/ chỉ có .env.

**Đề xuất:** Hôm nay gán vai (H2) và gửi đặc tả cho nhóm; lập lại bảng Lịch sprint với ngày bắt đầu thật là 5/11 và ghi "Lệch kế hoạch" vào Nhật ký. Tách cổng Sprint 0 thành hai phần: phần chặn A (B03 xong) và phần chặn người khác (máy của người đó chạy @@VERSION), để A làm B03, B05 ngay mà không chờ bốn máy Windows.

**Kiểm chéo:** Bằng chứng đúng: dòng 9 luật cổng, dòng 61 điều kiện cổng 0, dòng 73 B03 Chưa làm, dòng 405, 406 H1, H2 chưa có, Nhật ký 4/11 (dòng 416) ghi còn bước 3, 4, 6 trên máy anh và B02 trên bốn máy Windows, btl2/ chỉ có .env. Nhưng mức nghiêm trọng là quá: mới trễ hai ngày so với một lịch mà dòng 3 nói rõ là giả định (demo sau 30/11) và cho phép dời mốc. Trùng với rubric-2.

#### F-tien-do-2 (mức gốc nghiêm trọng; kiểm chéo: đúng một phần, mức cao)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Bảng Tiến độ dòng 73 đến 83; mục Vai dòng 23

**Vấn đề:** Đường găng của Sprint 1 là một chuỗi tám task nối tiếp trong bảy ngày, bốn task đầu đều của A: B03 (công cụ và harness) rồi B04 (từ điển v1.4) rồi B05 (25 bảng) rồi B07 (dữ liệu Tài khoản) rồi B08 (B) rồi B10 (D) rồi B09 (C) và B11 (E) rồi B06 (E). Bốn người kia, ngoài B12 và B13, không có việc gì cho tới khi A xong B05 và B07. Nếu A chậm hai ngày thì cả nhóm chậm hai ngày, và cổng 1 ngày 9/11 không thể đạt. Phụ thuộc B04 trước B05 là giả: B05 lấy tên cột từ schema-check.sql và mục 5 của đặc tả, còn B04 chỉ sửa mục 6, 9 của từ điển.

**Bằng chứng:** Cột Cần trước: B05 "B03, B04"; B07 "B05"; B08 "B05, B07"; B10 "B08"; B09 "B08, B10"; B11 "B10"; B06 "B05, B07 đến B11". Dòng 23: vai A giữ "Khung và công cụ chạy, từ điển v1.4, 01-tables.sql, tích hợp mỗi sprint, soát cuối". Đặc tả 7.2 đã dành sẵn khóa cho mọi bảng ("UserID 1 đến 18", "CourseID 1 đến 8"), nên các file dữ liệu viết song song được.

**Đề xuất:** Bỏ B04 khỏi Cần trước của B05, dời B04 sang cuối Sprint 1. Cho B07 đến B11 viết song song ngay khi B05 chạy được, dựa trên khóa dành sẵn ở bảng 7.2; chỉ khi ghép mới chạy theo thứ tự file. Giao B07 cho E (cụm E chỉ có 15 dòng dữ liệu) để A chỉ còn B03 và B05 trong tuần đầu.

**Kiểm chéo:** Cột Cần trước xác nhận chuỗi: B05 cần B03, B04 (dòng 75); B07 cần B05; B08 cần B05, B07; B10 cần B08; B09 cần B08, B10; B11 cần B10; B06 cần B05, B07 đến B11 (dòng 76 đến 81). Phụ thuộc B04 trước B05 đúng là giả: B05 dòng 160 lấy đầu vào từ schema-check.sql và mục 5, 6 của đặc tả, còn B04 chỉ sửa mục 6, 9 của từ điển. Bảng 7.2 có khóa dành sẵn nên các file dữ liệu viết song song được. Hạ còn cao vì B12, B13 vẫn chạy song song và việc viết file không bị chặn, chỉ việc chạy thử bị chặn.

#### F-tien-do-3 (mức gốc cao; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/dac-ta-btl2.md`, Dòng 5 và dòng 519; kế hoạch không có task báo cáo; materials/SAMPLE.pdf trang 2 và trang 4

**Vấn đề:** Đặc tả khẳng định "Đề không đòi báo cáo" trong khi câu hỏi "có phải nộp file nào không" vẫn mở ở mục 12, và kế hoạch 31 task không có task nào viết báo cáo, cập nhật Overleaf hay đóng gói nộp. Bài mẫu 9 điểm cùng giảng viên là một báo cáo 46 trang tên "Assignment 2 for Database Systems", có mục 5 Physical Database Design (tạo bảng, dữ liệu, thủ tục, trigger, hàm kèm ảnh kết quả), mục 6 Application Implementation (ảnh ba màn hình) và mục 7 Conclusion, cùng bảng Task Assignment ghi phần trăm đóng góp từng người. Nếu giảng viên đòi nộp báo cáo như bài mẫu thì nhóm thiếu một sản phẩm cỡ 30 trang mà không có ngày nào trong lịch để làm.

**Bằng chứng:** Đặc tả dòng 5: "Đề không đòi báo cáo; điểm chấm theo phiếu ở cuối đề, lúc demo và vấn đáp". Mục 12 dòng 519: "Có phải nộp file nào không (script SQL, mã nguồn, báo cáo ngắn) | Giảng viên | Thêm task đóng gói". SAMPLE.pdf mục lục: "5 PHYSICAL DATABASE DESIGN 14", "6 APPLICATION IMPLEMENTATION 39", "7 CONCLUSION 45"; trang 4: "Bảng 1: Member List and Workload Distribution" với cột Contribution 20% mỗi người.

**Đề xuất:** Hỏi giảng viên ngay trong tuần này về hình thức nộp. Dù chưa có câu trả lời, thêm task B32 "Báo cáo BTL2 trên Overleaf" (mục 5, 6, 7 theo khung bài mẫu, bảng đóng góp) giao cho A và một người nhẹ tải, chạy từ cuối Sprint 3 bằng xuat_latex.py để tận dụng đường lên Overleaf đã có; mỗi người tự viết đoạn cho mục mình đứng tên, dùng lại trang giải thích của B30.

**Kiểm chéo:** Cùng bằng chứng với rubric-1: đặc tả dòng 5 và dòng 519, kế hoạch không có task báo cáo. SAMPLE.pdf mục lục trang 2 có mục 5 (trang 14), 6 (trang 39), 7 (trang 45), trang 4 có "Bảng 1: Member List and Workload Distribution" với Contribution 20% mỗi người. Chưa biết lớp có bắt nộp hay không, nhưng thiếu cả task dự phòng là rủi ro thật.

#### F-tien-do-4 (mức gốc cao; kiểm chéo: xác nhận, mức cao)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Dòng 25 (vai C), dòng 79, 82, 86, 92, 95 đến 99

**Vấn đề:** C là điểm nghẽn thứ hai và B25 chặn cả ba màn hình. C giữ B09 (hai file, khoảng 145 dòng dữ liệu), B12 (khung Express), B16 (R08, R09, R15, R24, trong đó R08 là trigger khó), B22 (năm trigger của 2.2.2, mục phức tạp nhất phần 2), B25 (toàn bộ route còn lại) và B29. B25 cần B21 (B), B23 (D), B24 (E) đều xong, tức là sớm nhất cuối Sprint 3, nên thực tế B25 rơi vào Sprint 4 và B26, B27, B28 chỉ còn vài ngày. Trong khi đó màn hình 3.1 chỉ cần ba route khóa học của B21, không cần B23, B24.

**Bằng chứng:** B25 Cần trước: "B12, B21, B23, B24". B26 Cần trước: "B13, B25"; B27: "B13, B25, B26"; B28: "B13, B25". Đặc tả 9.2: 3.1 chỉ dùng GET /api/courses/:id, POST, PUT, DELETE /api/courses. Vai C cột Việc khác: "Máy chủ Express và API"; C còn B29 cùng A.

**Đề xuất:** Tách B25 thành ba phần theo người đứng tên: B viết route khóa học ngay sau B21, D viết route thống kê sau B23, E viết route hai hàm sau B24, theo mẫu route và toHttpError mà C làm ở B12. B25 của C chỉ còn soát chung. Dời B26 lên ngay sau route khóa học (giữa Sprint 3). Chuyển B29 từ "A, C" sang "A, E".

**Kiểm chéo:** Vai C (dòng 25) giữ B09 (QUIZ 8, QUIZ_QUESTION 20, ANSWER_OPTION 70, QUIZ_ATTEMPT 12, SELECTS 35, tổng 145 dòng theo 7.2), B12, B16, B22, B25, B29. B25 dòng 95 cần B12, B21, B23, B24, mà B24 lại cần B22 cũng của C, nên B25 chỉ bắt đầu được khi cả Sprint 3 xong. B26, B27, B28 (dòng 96 đến 98) đều cần B25. Đặc tả 9.2 cho thấy 3.1 chỉ cần route khóa học. Điểm nghẽn có thật.

#### F-tien-do-5 (mức gốc cao; kiểm chéo: đúng một phần, mức cao)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Dòng 3, 9, 65, 96 đến 101

**Vấn đề:** Sprint 4 không có dự trữ và kế hoạch không có phạm vi tối thiểu khi hạn sớm hơn 30/11. Chuỗi B25 rồi B26 rồi B27 rồi B29 rồi B31 nối tiếp; B30 chờ cổng 3; B31 đòi máy thứ hai và diễn tập hai lần; tất cả trong bảy ngày trước một mốc 30/11 chỉ là giả định. Dòng 3 nói hạn sớm thì cho Sprint 2 và 3 chồng nhau, nhưng dòng 9 cấm sprint sau bắt đầu khi chưa qua cổng, hai câu mâu thuẫn. Không chỗ nào ghi nếu hạn là 20/11 thì bỏ gì trước: 25 trigger ràng buộc (thuộc 2 điểm của mục 1.1) hay chín đối tượng phần 2 và ba màn hình (7 điểm).

**Bằng chứng:** Dòng 3: "hạn sớm hơn thì Sprint 2 và Sprint 3 chạy chồng lên nhau được". Dòng 9: "chưa qua cổng thì sprint sau chưa bắt đầu". Dòng 65: Sprint 4 gồm "Ba màn hình, soát theo phiếu chấm, giải thích chéo, diễn tập". B27 Cần trước "B13, B25, B26"; B31 Cần trước "B29, B30". Phiếu chấm: 1.1 hai điểm cho cả bảng lẫn ràng buộc, phần 2 bốn điểm, phần 3 ba điểm.

**Đề xuất:** Ghi vào đầu kế hoạch một bảng "Phạm vi tối thiểu": thứ tự ưu tiên là bảng và dữ liệu, chín đối tượng phần 2, ba màn hình, rồi mới trigger cho 13 ràng buộc chỉ cài được bằng trigger (làm theo thứ tự dễ trước, ràng buộc chưa kịp thì khai báo trong chú thích là cài ở tầng thủ tục). Sửa dòng 9 thành: cổng là điều kiện đánh dấu Xong, không phải điều kiện bắt đầu việc không phụ thuộc. Đẩy B30 (giải thích chéo) lên cuối Sprint 3 vì chỉ cần phần 2 xong.

**Kiểm chéo:** Đúng là Sprint 4 (dòng 65) dồn B26 đến B31 không có ngày dự trữ, và kế hoạch không có bảng phạm vi tối thiểu khi hạn sớm. Nhưng "mâu thuẫn" giữa dòng 3 và dòng 9 là thổi phồng: dòng 3 là ngoại lệ ghi rõ cho trường hợp hạn sớm hơn. Đề xuất hạ ưu tiên trigger của 13 ràng buộc cũng rủi ro vì đề dòng 4 đòi ALL ràng buộc trong mục 1.1 (2 điểm).

#### F-tien-do-6 (mức gốc cao; kiểm chéo: đúng một phần, mức trung bình)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, B02 dòng 119 đến 128; B03 dòng 137; đặc tả mục 3 dòng 60, 69

**Vấn đề:** Môi trường bốn máy Windows chưa được soát và công cụ chạy chỉ được thiết kế cho Mac. Lệnh nạp mật khẩu "set -a; source btl2/.env" là bash, Windows không chạy. chay_btl2.py ở B03 chỉ có bước "tạo database rỗng" trên máy A, không có bước chạy thử trên Windows. Đặc tả nói bộ cài Windows chọn collation theo vùng và có thể khác SQL_Latin1_General_CP1_CI_AS; collation khác làm lệch so sánh tiêu đề không phân biệt hoa thường (51008), LIKE của usp_Course_Search và ORDER BY Title, nên cùng file test có thể PASS trên máy này FAIL trên máy kia. Nghi vấn thêm: sqlcmd trên Windows đọc file SQL theo code page mặc định của hệ thống, tên có dấu dạng N'...' trong 09-data-1 có thể bị hỏng nếu file không có BOM hoặc không truyền -f 65001; cần một máy Windows chạy thử để biết. Nghi vấn nữa: nếu "x86" nghĩa là Windows 32-bit thì SQL Server 2022 không cài được vì chỉ có bản x64.

**Bằng chứng:** Đặc tả dòng 60: "set -a; source btl2/.env; set +a". Dòng 69: "Bộ cài Windows chọn collation theo vùng của Windows nên có thể khác; ở B02 bạn nào thấy khác thì báo người tích hợp". B03 bước 2 Xong khi: "python3 tools/chay_btl2.py dung tạo database rỗng, thoát 0" (không nói máy nào). B02 bước 6 "Đủ năm ảnh" chưa có ảnh nào ngoài máy A.

**Đề xuất:** Trong 00-database.sql ghi COLLATE SQL_Latin1_General_CP1_CI_AS tường minh khi CREATE DATABASE để mọi máy giống nhau. Thêm vào B02 bước chạy SELECT SERVERPROPERTY('Collation') và xác nhận Windows 64-bit. Thêm vào B03 bước "chạy chay_btl2.py dung trên một máy Windows", đọc .env bằng Python thay vì source, lưu file SQL dạng UTF-8 có BOM và truyền -f 65001 cho sqlcmd. Cổng 1 chỉ qua khi dung và test sạch trên ít nhất một máy Windows.

**Kiểm chéo:** Đúng: đặc tả dòng 69 thừa nhận collation Windows có thể khác nhưng 00-database.sql không ép COLLATE; B03 bước 2 (kế hoạch dòng 137) không đòi chạy chay_btl2.py trên Windows; cổng 0 chỉ đòi SELECT @@VERSION. Sai một phần: lệnh source ở dòng 60 nằm trong khối lệnh cho macOS (Docker), còn chay_btl2.py tự đọc btl2/.env theo B03 bước 2, nên Windows không cần source. Chuyện code page của sqlcmd và Windows 32-bit là suy đoán chưa có bằng chứng.

#### F-tien-do-7 (mức gốc cao; kiểm chéo: đúng một phần, mức trung bình)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, B29 bước 1 dòng 374; B31 bước 2, 3 dòng 396, 397; B01 bước 1 dòng 111; đặc tả mục 12

**Vấn đề:** Máy demo chưa được chỉ định, dù hai task nhắc tới "máy demo" và "máy thứ hai". Nếu demo trên Mac của A thì SQL Server chạy qua Rosetta trong container, chậm hơn, không có SSMS nếu giảng viên muốn xem trực tiếp, và mọi thứ phụ thuộc một máy; nếu demo trên Windows thì toàn bộ tích hợp đến nay chỉ chạy trên Mac và sẽ phải dựng lại ở tuần cuối. Hình thức demo (phòng lab hay laptop nhóm, thời lượng, có đủ năm người trình bày không) không nằm trong bốn câu hỏi của mục 12, nên B31 bước 2 "Xong trong thời lượng cho phép" không có con số để bấm giờ.

**Bằng chứng:** Dòng 374: "Dựng lại từ đầu trên máy demo: dung, dem, test". Dòng 397: "Chuẩn bị máy thứ hai đã dựng sẵn database và ứng dụng làm dự phòng". Dòng 396: "Diễn tập trọn kịch bản trên máy demo, bấm giờ | Xong trong thời lượng cho phép". Mục 12 chỉ hỏi hạn nộp, file nộp, hệ quản trị, hệ điều hành.

**Đề xuất:** Chốt ở B01: máy demo chính là laptop Windows của người giữ vai C hoặc D, máy dự phòng là Mac của A; từ B20 trở đi mỗi lần tích hợp A gửi gói lên Drive và chủ máy demo dựng lại ngay, để máy demo luôn là bản mới nhất. Thêm vào B01 bước 1 câu hỏi về thời lượng và địa điểm demo, và chuẩn bị phương án không có mạng (hotspot, không cần tải image lúc demo).

**Kiểm chéo:** Đúng: B29 dòng 374 và B31 dòng 396, 397 nói "máy demo", "máy thứ hai" mà không chỉ định máy nào; mục 12 đặc tả (dòng 516 đến 521) không hỏi thời lượng hay hình thức demo, nên "thời lượng cho phép" chưa có số. Nhưng mức cao là quá vì việc này thuộc Sprint 4, còn đủ thời gian chốt; lý do SSMS hay Rosetta chậm là phụ.

#### F-tien-do-8 (mức gốc trung bình; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Dòng 39 (Ràng buộc chung), B14 đến B18 bước 5 dòng 242, B19 dòng 246, B22 dòng 285, B26 đến B28; đặc tả dòng 79, 97

**Vấn đề:** Cách tích hợp qua Drive không git chỉ an toàn khi mỗi người sửa file riêng, nhưng chính kế hoạch tạo ra file dùng chung: 02-views.sql do cả A (B19, vw_CoursePublicationCheck) và C (B22, vw_AttemptQuestionResult) viết; demo/demo-constraints.sql do năm người cùng chèn đoạn; dự án React btl2/app/web do D dựng rồi B, D, E cùng sửa khung trang, api.js, package.json ở B26 đến B28, và trao đổi một dự án Node qua Drive (node_modules, lock file) rất dễ ghi đè nhau. Không có quy ước đặt tên gói gửi, không có cách biết bản trên Drive là bản mới nhất.

**Bằng chứng:** Dòng 39: "mỗi người chỉ sửa file của mình". Đặc tả dòng 79: "02-views.sql vw_CoursePublicationCheck, vw_AttemptQuestionResult". Dòng 242: "Thêm vào demo/demo-constraints.sql một đoạn cho cụm". B26, B27, B28 đều xuất file trong btl2/app/web/src/pages/ nhưng còn phải nối vào menu và route của khung D dựng ở B13.

**Đề xuất:** Tách 02-views.sql thành 02-views-r06.sql (A) và 02-views-score.sql (C); demo ràng buộc mỗi cụm một file demo-constraints-<cụm>.sql. Với ứng dụng: D giữ quyền ghi các file khung (App, router, api.js, package.json), B và E chỉ gửi file trang của mình; gửi mã dạng zip không có node_modules, tên kèm ngày giờ và vai; A giữ một file "ban-moi-nhat.md" trên Drive ghi gói nào đã ghép.

**Kiểm chéo:** Kế hoạch dòng 39 đòi mỗi người chỉ sửa file của mình, nhưng 02-views.sql (đặc tả dòng 79) do A viết ở B19 (dòng 246) và C viết ở B22 (dòng 285); demo/demo-constraints.sql do năm người cùng thêm đoạn (dòng 242); B26, B27, B28 viết trang vào dự án React của D (B13) và phải nối vào menu, route. Không có quy ước đặt tên gói hay cách biết bản mới nhất trên Drive.

#### F-tien-do-9 (mức gốc trung bình; kiểm chéo: đúng một phần, mức trung bình)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Bảng Vai dòng 21 đến 27; bảng B07 đến B11 dòng 185 đến 191; đặc tả 7.2

**Vấn đề:** Tải và độ khó giữa năm vai không cân. Dữ liệu mẫu theo bảng 7.2: B khoảng 151 dòng trên 10 bảng kèm vòng đời khóa học, C khoảng 145 dòng, D 87, A 47, E 15. Cụm trigger của B (R03, R04, R05, R20) và C (R08, R09, R15, R24) khó hơn hẳn A (R07, R16) và E (R13, R14, R25). B còn giữ 2.1 (ba thủ tục với 18 mã lỗi, bảng chuyển trạng thái) và màn hình 3.1; D giữ 2.3, màn hình 3.2 là màn hình nhiều yêu cầu nhất và khung React. E nhẹ ở Sprint 1 và 2 nhưng B06 (test mọi ràng buộc khai báo) lại phải chờ B07 đến B11 nên E rảnh đầu sprint rồi dồn cuối. Mỗi người vẫn đứng tên một mục phần 2 nên luật của đề được giữ, nhưng B và C có nguy cơ trễ kéo cả nhóm.

**Bằng chứng:** Đặc tả 7.2: 09-data-2 gồm CATEGORY 7, TOPIC 10, COURSE 8, COURSE_LEARNING_OUTCOME 28, COURSE_REQUIREMENT 8, TAGGED_WITH 14, TEACHES 10, PUBLICATION_REVIEW 10, MODULE 16, LESSON 40; 09-data-6 gồm COURSE_QUESTION 6, QUESTION_REPLY 9. Mục 7.1: khóa học phải "đi đúng vòng đời thật" qua nhiều câu UPDATE. B06 Cần trước: "B05, B07 đến B11". Mục 10: harness luôn hủy giao dịch nên case không cần dữ liệu mẫu để lại.

**Đề xuất:** Chuyển B07 sang E và cho E bắt đầu B06 ngay sau B05 với dữ liệu tự chèn trong giao dịch (harness rollback), bỏ phụ thuộc B07 đến B11. Tách 09-data-2 thành hai file (danh mục, topic, khóa, outcome, requirement, tagged, teaches, review do B; module và lesson do E) để B tập trung vào vòng đời khóa học. Cho A nhận thêm một trigger khó của B hoặc C (ví dụ R20) vì cụm A chỉ có hai ràng buộc.

**Kiểm chéo:** Số dòng đúng theo 7.2: B 151, C 145, D 87, A 47, E 15; B06 dòng 76 đúng là chờ B07 đến B11. Nhưng kết luận cụm A nhẹ và đề xuất giao thêm R20 cho A là sai: A đã giữ B03, B04, B05, B07, B14, B19 (R06 với bốn trigger và view), B20, B29 và tích hợp mỗi sprint (dòng 23), là vai nặng nhất. Phần chuyển B07 cho E và tách 09-data-2 là hợp lý.

#### F-tien-do-10 (mức gốc trung bình; kiểm chéo: xác nhận, mức trung bình)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Lịch sprint dòng 59 đến 65; B20 bước 2 dòng 263; B29 bước 4 dòng 377; dòng 15

**Vấn đề:** Không có hạn gửi nội bộ trong mỗi sprint. Sprint kết thúc Thứ Hai và sprint sau bắt đầu Thứ Ba, trong khi quy trình ở dòng 15 cần A chép file về, chạy test, rồi trả lỗi cho người làm; B20 bước 2 và B29 bước 4 còn cho người làm "một ngày" để sửa. Nếu mọi người gửi đúng ngày cuối sprint thì tích hợp và sửa lỗi ăn vào sprint sau, cổng không bao giờ qua đúng ngày.

**Bằng chứng:** Dòng 15: "Người làm gửi file đúng tên ở mục 4 của đặc tả vào thư mục Drive chung (D11); người tích hợp chép vào repo, chạy python3 tools/chay_btl2.py test, rồi đổi Trạng thái. Lỗi phát sinh khi ghép quay về người làm task gây lỗi". Dòng 263: "trả về vai giữ file đó sửa trong một ngày". Lịch: Sprint 1 "Thứ Ba 3/11 đến Thứ Hai 9/11", Sprint 2 "Thứ Ba 10/11".

**Đề xuất:** Thêm vào mỗi dòng Lịch sprint một cột "Hạn gửi Drive" là Thứ Bảy; Chủ Nhật và Thứ Hai dành cho A tích hợp và trả lỗi; ai gửi sau Thứ Bảy thì tự chịu trách nhiệm ghép vào đầu sprint sau. Thêm quy ước mỗi gói gửi kèm kết quả chạy test trên máy người gửi để A không phải tìm lỗi từ đầu.

**Kiểm chéo:** Lịch sprint dòng 61 đến 65 không có hạn gửi nội bộ; sprint kết thúc Thứ Hai, sprint sau bắt đầu Thứ Ba. Dòng 15 đòi A chép, chạy test rồi trả lỗi; B20 bước 2 (dòng 263) và B29 bước 4 (dòng 377) cho thêm một ngày sửa. Nếu gửi ngày cuối thì tích hợp tràn sang sprint sau.

#### F-tien-do-11 (mức gốc trung bình; kiểm chéo: đúng một phần, mức thấp)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Toàn bảng Tiến độ; đặc tả D11 dòng 43 và mục 11 dòng 510, 511

**Vấn đề:** Thiếu task sao lưu và thiếu người dự phòng cho từng mục phần 2. Repo cố ý không dùng git, bản chính nằm trên một máy, nhưng không task nào chép btl2/ lên Drive theo mốc; mất máy hoặc ghi đè nhầm trong lúc ghép là mất cả bài. Mỗi mục phần 2 chỉ một người đứng tên; nếu người đó trễ hoặc vắng thì không ai được giao viết thay, trong khi đề phạt cả nhóm nếu có thành viên không hiểu hoặc không đóng góp. B30 giải thích chéo là nơi tự nhiên để chỉ định người dự phòng nhưng lại xếp ở Sprint 4, sau khi mọi thứ đã xong.

**Bằng chứng:** D11: "Giữ Q4 của BTL1 (repo không dùng git)". Mục 11: "Thành viên không đóng góp | Mỗi người đứng tên ít nhất một mục phần 2 ngay ở bảng phân công". Đề: "If a member does not contribute to the assignment, other members are responsible for reporting this". B30 Cần trước "Cổng 3". Không có task nào chứa chữ sao lưu hay dự phòng ngoài máy thứ hai ở B31.

**Đề xuất:** Thêm bước cuối cho B20, B25 và B29: nén repo (trừ node_modules) lên Drive với hậu tố ngày, giống cách docs/archive/ đang làm. Thêm cột "Người dự phòng" vào bảng Vai: dự phòng của mỗi mục phần 2 là người sẽ trình bày chéo mục đó ở B30, và người đó đọc đặc tả của mục ngay từ Sprint 2. Ghi vào kế hoạch mốc báo nhóm nếu một người không gửi bài sau hai sprint.

**Kiểm chéo:** Đúng là không task nào sao lưu repo đã ghép hay chỉ định người dự phòng cho từng mục phần 2, và B30 (dòng 100) cần Cổng 3. Nhưng mất bài toàn bộ là thổi phồng: theo dòng 15 và D11 mọi file nguồn của bốn bạn đều đi qua thư mục Drive chung trước khi ghép, nên đã có một bản ngoài máy A; phần dễ mất chỉ là file của vai A và bản đã ghép.

#### F-tien-do-12 (mức gốc thấp; kiểm chéo: xác nhận, mức thấp)

**Vị trí:** `docs/btl2/ke-hoach-btl2.md`, Cột Cần trước của B14 đến B19 dòng 84 đến 89; cổng 1 dòng 62; B04 bước 5 dòng 155

**Vấn đề:** Một số phụ thuộc cứng hơn cần, làm người xong sớm phải ngồi chờ. B14 đến B19 ghi Cần trước là "Cổng 1" trong khi trigger của một cụm chỉ cần 01-tables.sql và dữ liệu của cụm đó; cổng 1 lại gồm cả "trang web hiện danh mục" và "năm chế độ của kiem_tra_nhat_quan.py sạch", là việc của BTL1 không được chấm ở BTL2 và có thể buộc A sửa script (B04 bước 5). Vì vậy một lỗi ở khung React hay ở chế độ rang-buoc cũng chặn cả năm người viết trigger.

**Bằng chứng:** Dòng 62, cổng 1: "dung sạch; dem báo 25 bảng đủ 5 dòng; test 0 FAIL; năm chế độ của kiem_tra_nhat_quan.py sạch; trang web hiện danh mục lấy từ database". Dòng 84 đến 89: Cần trước "Cổng 1". Dòng 155: "Nếu rang-buoc hỏng vì mục 9 đã đổi thì sửa chế độ này".

**Đề xuất:** Đổi Cần trước của B14 đến B18 thành "B05 và file dữ liệu của cụm", của B19 thành "B05, B08". Giữ cổng 1 làm điều kiện ghi Xong cho Sprint 1, nhưng tách hai ý "kiem_tra_nhat_quan.py sạch" và "trang web hiện danh mục" thành điều kiện riêng của B04 và B13, không chặn Sprint 2.

**Kiểm chéo:** Dòng 84 đến 89: B14 đến B19 đều cần Cổng 1. Dòng 62: Cổng 1 gồm cả "năm chế độ của kiem_tra_nhat_quan.py sạch" và "trang web hiện danh mục lấy từ database"; dòng 155 cho thấy B04 bước 5 có thể phải sửa chế độ rang-buoc. Hai điều kiện này không liên quan tới việc viết trigger nhưng lại chặn cả năm người.
