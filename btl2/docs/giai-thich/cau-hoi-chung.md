# Câu hỏi chung khi vấn đáp

Trang này trả lời bốn câu mà người nào trong nhóm cũng có thể bị hỏi, bất kể giữ cụm hay mục nào. Mỗi câu trả lời dẫn tới nơi giữ lý do gốc (đặc tả, test) để người đọc kiểm lại được.

## Chọn SQL Server thay MySQL (quyết định D1)

Đề cho chọn một trong hai hệ (mục 12 của `btl2/docs/dac-ta-btl2.md`). Nhóm chọn SQL Server 2022 vì ba tính năng mà ràng buộc của U0 cần, đã ghi ở quyết định D1 của đặc tả.

Thứ nhất là mục lọc duy nhất có điều kiện (filtered unique index). Nhờ nó, các vế "nhiều nhất một dòng thỏa điều kiện" của R02, R03, R04 và R14 được khai báo ngay khi tạo bảng, ví dụ `UX_TEACHES_R03_OneOwner` trên CourseID với `WHERE IsOwner = 1`. Thứ hai là trigger chạy một lần cho cả câu lệnh, có hai bảng `inserted` và `deleted`. Nhờ đó, vế "ít nhất một" hay "đúng một" (R04, R08) được kiểm sau khi cả nhóm dòng đã chèn xong. MySQL chỉ có trigger theo từng dòng nên không làm được việc này. Thứ ba là THROW, cho mỗi ràng buộc một số lỗi riêng (R06 là 50006) kèm thông báo nêu dòng sai, và ứng dụng hiện nguyên văn thông báo đó.

Cái giá là máy Mac phải chạy SQL Server trong Docker qua Rosetta. Mục 3 của đặc tả ghi lệnh đã chạy thật, và kết quả thử ba tính năng trên dưới Rosetta. MySQL hơn ở chỗ dễ cài và dễ làm quen: nó chạy thẳng trên Mac, hàm của nó báo lỗi được, trigger BEFORE gán thẳng giá trị cho dòng sắp ghi, và phần BTL2 của bài mẫu 9 điểm cũng dùng MySQL 8.0. Nhóm cân hai bên ngày 1/11 và 4/11/2026 (Nhật ký của `btl2/docs/ke-hoach-btl2.md`) và giữ SQL Server, vì ba tính năng trên quyết định việc cài, kiểm thử và giải thích ràng buộc.

## Score và Passed lưu thành cột (quyết định D3)

Đề 2.2.2 đòi một trigger tính thuộc tính dẫn xuất. Đề còn nêu trường hợp thuộc tính A phụ thuộc thuộc tính dẫn xuất B thì phải tính B trước. Passed phụ thuộc Score, đúng trường hợp đó. Score lại phụ thuộc bốn bảng (SELECTS, ANSWER_OPTION, QUIZ_QUESTION, QUIZ_ATTEMPT), nên phần chỉ ra thao tác DML nào làm đổi giá trị có nội dung thật (quyết định D3).

Muốn trigger tính thì giá trị phải có chỗ để lưu, nên hai thuộc tính này lưu thành cột. Đây là ngoại lệ duy nhất của quy tắc Q3 ở BTL1, ghi ở mục 6 của `design/data-dictionary.md` từ v1.4. Age, AverageRating và ProgressPercentage vẫn tính lúc truy vấn. Trên EERD và lược đồ BTL1, Score và Passed vẫn là thuộc tính dẫn xuất. Vì sao Score được tính trước Passed, và thao tác nào làm đổi hai cột, ở mục 8.3 của đặc tả; người đứng tên mục 2.2.2 giải thích chi tiết.

## Vế khai báo được thì không cài bằng trigger

Phần ghi chú của đề 1.1 yêu cầu như vậy: ràng buộc khai báo được khi tạo bảng thì không cài bằng trigger (mục 1 của đặc tả). Ngoài ra còn hai lý do kỹ thuật. Ràng buộc khai báo được SQL Server kiểm ở mọi đường ghi dữ liệu, nên không có chuyện quên một câu lệnh nào đó như khi viết trigger. Thông báo lỗi của nó mang tên ràng buộc, và máy chủ ứng dụng đổi tên đó thành câu dễ hiểu (mục 9.6 của đặc tả).

Cách chia ở mục 6 của đặc tả: tám ràng buộc cài trọn bằng khai báo (R01, R02, R10, R12, R17, R18, R19, R23), sáu ràng buộc cài một phần bằng khai báo và phần còn lại bằng trigger (R03, R04, R05, R08, R14, R15), mười một ràng buộc chỉ cài được bằng trigger. R05 có vế khai báo là CHECK CK_COURSE_LivePublishedAt, giữ cho dấu PublishedAt mà trigger R05 dựa vào luôn đúng. Ví dụ R03: mục lọc giữ vế "nhiều nhất một chủ", trigger chỉ giữ vế "ít nhất một chủ". R23 khai báo được bằng một khóa ngoại ghép (AttemptID, QuizID), vì SELECTS đã có QuizID. R21, R22, R24, R25 cùng dạng "hai đường dẫn tới một khóa học" nhưng không khai báo, vì muốn khai báo phải thêm cột CourseID dư vào bảng con, làm lệch lược đồ BTL1 đã bảo vệ.

## Đổi chủ khóa học dưới R03

Phải đổi trong một câu UPDATE chạm cả hai dòng TEACHES, với người chủ mới đã có dòng TEACHES của khóa đó:

```sql
UPDATE dbo.TEACHES
SET IsOwner = CASE WHEN InstructorID = @New THEN 1 ELSE 0 END
WHERE CourseID = @C AND InstructorID IN (@Old, @New);
```

Tách thành hai câu thì thứ tự nào cũng bị chặn. Đặt chủ mới trước thì khóa có hai chủ, vi phạm mục lọc `UX_TEACHES_R03_OneOwner` (lỗi 2601). Bỏ chủ cũ trước thì khóa không còn chủ, trigger `trg_TEACHES_R03_OwnerRequired` báo lỗi 50003. Câu gộp đi qua được vì SQL Server kiểm mục lọc duy nhất sau cả câu lệnh, lúc đó khóa vẫn có đúng một chủ.

Bằng chứng nằm trong test. Case "R03 passes: the owner of course 9001 changes from 6 to 8 in a single UPDATE (spec 6)" và case "R03 blocked: changing the owner in two statements fails at the first one (old owner cleared)" ở `btl2/sql/tests/test-03-courses.sql`. Case "R03 blocked: a second owner for course 9001" ở `btl2/sql/tests/test-01-tables.sql`. Ứng dụng không có chức năng đổi chủ; đây là câu trả lời khi vấn đáp. Đổi topic chính của R04 cũng làm theo cách này, và phần Courses cluster của `btl2/sql/demo/demo-constraints.sql` có bước khóa 8 đổi topic chính trong một câu UPDATE.
