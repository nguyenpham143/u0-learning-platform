# Bảng đếm case theo ràng buộc (B20, bước 3)

Lập ngày 28/11/2026 cho bước 3 của B20: mỗi ràng buộc R01 đến R25 phải có ít nhất một case bị chặn và một case cho qua. Số liệu đếm từ tên case (`@Case`) trong các file `btl2/sql/tests/test-0*.sql`; một case nhắc hai ràng buộc thì được đếm cho cả hai. Cột Cách cài lấy từ mục 6 của đặc tả. Lần chạy cùng ngày: `test` 8 file, 314 PASS, 0 FAIL, 0 lỗi SQL; `dung` và `dem` thoát 0.

| Ràng buộc | Cách cài | Case chặn | Case cho qua | File test |
| --- | --- | --- | --- | --- |
| R01 | CHECK | 1 | 1 | `test-01-tables.sql` |
| R02 | Mục lọc duy nhất | 1 | 1 | `test-01-tables.sql` |
| R03 | Mục lọc cho "nhiều nhất một", trigger cho "ít nhất một" | 9 | 8 | `test-01-tables.sql`, `test-03-courses.sql` |
| R04 | Mục lọc cho "nhiều nhất một", trigger cho "ít nhất một" | 6 | 5 | `test-01-tables.sql`, `test-03-courses.sql` |
| R05 | Trigger | 6 | 2 | `test-03-courses.sql` |
| R06 | Trigger, là mục 2.2.1 | 18 | 14 | `test-03-courses.sql`, `test-04-r06.sql` |
| R07 | Trigger | 8 | 5 | `test-03-accounts.sql` |
| R08 | Khóa chính và CHECK cho "tối đa 5", trigger cho số đáp án đúng | 14 | 9 | `test-01-tables.sql`, `test-03-quizzes.sql` |
| R09 | Trigger | 6 | 7 | `test-03-quizzes.sql` |
| R10 | UNIQUE | 1 | 1 | `test-01-tables.sql` |
| R11 | Trigger | 5 | 6 | `test-03-learning.sql` |
| R12 | CHECK | 2 | 1 | `test-01-tables.sql` |
| R13 | Trigger | 5 | 4 | `test-03-interaction.sql` |
| R14 | Mục lọc cho vế đầu, trigger cho vế sau | 5 | 7 | `test-01-tables.sql`, `test-03-interaction.sql` |
| R15 | UNIQUE trong từng bảng, trigger giữa hai bảng | 10 | 6 | `test-01-tables.sql`, `test-03-quizzes.sql` |
| R16 | Trigger | 9 | 6 | `test-03-accounts.sql` |
| R17 | CHECK | 5 | 1 | `test-01-tables.sql` |
| R18 | CHECK | 4 | 1 | `test-01-tables.sql` |
| R19 | CHECK | 4 | 1 | `test-01-tables.sql` |
| R20 | Trigger | 12 | 6 | `test-03-courses.sql` |
| R21 | Trigger | 4 | 2 | `test-03-learning.sql` |
| R22 | Trigger | 4 | 2 | `test-03-learning.sql` |
| R23 | Khóa ngoại ghép | 1 | 1 | `test-01-tables.sql` |
| R24 | Trigger | 4 | 3 | `test-03-quizzes.sql` |
| R25 | Trigger | 4 | 5 | `test-03-interaction.sql` |
| Giữ khóa (R21 đến R25, phía còn lại) | Trigger, lỗi 50099 | 7 | 4 | `test-03-learning.sql` |

Không dòng nào có số 0, nên bước 3 của B20 đạt. Tổng số lượt đếm là 155 lượt chặn và 109 lượt cho qua (lớn hơn số case thật vì một case có thể nhắc hai ràng buộc). Khi thêm test mới thì đếm lại theo cùng quy tắc: tìm mã Rnn trong tên case, ExpectError tính là chặn, ExpectOk tính là cho qua.
