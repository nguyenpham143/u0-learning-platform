# Lọc và chọn ràng buộc ngữ nghĩa (T4)

Lập ngày 9/10/2026, sau khi EERD qua cổng G1. File này ghi cách đi từ 32 ứng viên tới 15 ràng buộc của mục 1.3. Bản tiếng Anh nộp nằm ở `docs/report/1-3-semantic-constraints.md`; mã chính thức, tên dùng và cách cài ở BTL2 nằm ở mục 9 của từ điển.

## Ba câu hỏi lọc

Theo bước 1 của T4, mỗi ứng viên qua ba câu hỏi, một câu trả lời "có" là loại:

| # | Câu hỏi | Vì sao |
| --- | --- | --- |
| 1 | EERD đã vẽ được chưa (khóa, tỉ số, tham gia toàn phần, thực thể yếu, chuyên biệt hóa)? | Đề chỉ tính ràng buộc không biểu diễn được trên EERD. Slide 2A trang 63 và 64 có ký hiệu (min, max), nên giới hạn số lượng trên một quan hệ (tối đa 15 lựa chọn, tối đa 4 topic) cũng bị coi là vẽ được |
| 2 | Có dựa trên thuộc tính dẫn xuất không? | Bài mẫu mất ràng buộc số 15 vì viết công thức của thuộc tính dẫn xuất |
| 3 | Có dùng thuộc tính không có trong từ điển không? | Bài mẫu mất ràng buộc số 16 vì nhắc số xu mà Order không lưu |

Ngoài ba câu hỏi, ứng viên còn phải là điều kiện trên dữ liệu chứ không phải phân quyền thao tác hay một hành động (lỗi số 3 và 12 của bài mẫu).

## Bảng lọc

Mã tạm C01 đến C28 lấy từ `thiet-ke-U0.md`, C29 đến C31 từ mục 8 của từ điển, N1 thêm khi lọc. Cột Kết quả nhận một trong bốn giá trị: Chọn (kèm mã mới), Gộp (vào một mã mới), Dự phòng (hợp lệ nhưng không chọn), Loại.

| Mã tạm | Ràng buộc | Câu 1 | Câu 2 | Câu 3 | Kết quả | Lý do |
| --- | --- | --- | --- | --- | --- | --- |
| C01 | Chủ tài khoản đủ 18 tuổi lúc tạo tài khoản | Không | Không | Không | Chọn C01 | Có nguồn [2]. Viết bằng DateOfBirth và CreatedAt, không dùng Age |
| C02 | Chỉ thuộc INSTRUCTOR khi có đơn đã duyệt | Không | Không | Không | Chọn C02 | Là một trong ba điểm khác Udemy ở 1.2.1; liên bảng |
| C03 | Admin không duyệt đơn của chính mình | Không | Không | Không | Chọn C03 | 1.2.1 đã nói thẳng luật này nên 1.3 phải có |
| C04 | Mỗi tài khoản tối đa một đơn đang chờ | Không | Không | Không | Dự phòng | Thiết kế, không có nguồn; cụm Tài khoản đã đủ ba |
| C05 | DecisionAt chỉ có khi đơn đã xử lý và sau SubmittedAt | Không | Không | Không | Dự phòng | Chỉ trên một bảng, mỏng hơn các ràng buộc liên bảng |
| C06 | Mỗi khóa đúng một giảng viên có IsOwner đúng | Không | Không | Không | Chọn C04 | Có nguồn [4]; điều kiện trên thuộc tính của quan hệ N:M |
| C07 | Gửi duyệt khi có ít nhất 5 bài giảng | Không | Không | Không | Gộp vào C05 | C07, C08, C09 là cùng một danh sách điều kiện gửi duyệt [6], [9], cài bằng một trigger |
| C08 | Gửi duyệt khi có ít nhất 30 phút video | Không | Không | Không | Gộp vào C05 | Như trên |
| C09 | Gửi duyệt khi có ít nhất 4 LearningOutcome | Không | Không | Không | Gộp vào C05 | Như trên. Đếm giá trị của thuộc tính đa trị tại lúc gửi, không vẽ được |
| C10 | PassingScore, TimeLimitMinutes chỉ có khi là Practice Test | Không | Không | Không | Chọn C08 | Có nguồn [15]. Viết chặt hơn ứng viên: Practice Test phải có cả hai, Quiz không có cái nào |
| C11 | Số đáp án đúng theo loại câu hỏi | Không | Không | Không | Chọn C09 | Có nguồn [14]. Sửa ứng viên ở hai chỗ: Multiple Selection cần ít nhất hai đáp án đúng chứ không phải một (`docs/research/he-thong-tham-khao.md`, quy tắc 13); điều kiện chỉ áp cho câu hỏi đã có lựa chọn, vì viết cho mọi câu hỏi thì thành tham gia toàn phần, trái với tham gia bán phần của QUIZ_QUESTION trong HAS_OPTION đã chốt ở G0 |
| C12 | Mỗi câu hỏi tối đa 15 lựa chọn | Có | Không | Không | Loại | Ký hiệu (min, max) vẽ được (1, 15) trên HAS_OPTION |
| C13 | Câu Multiple Choice chỉ được chọn tối đa một lựa chọn trong một lần làm | Không | Không | Không | Dự phòng | Hợp lệ; nhường chỗ cho hai ràng buộc đường đi C10, C11 |
| C14 | Lựa chọn được chọn phải thuộc quiz của lần làm | Không | Không | Không | Chọn C10 | Giữ toàn vẹn cho SELECTS, nơi QuizID xuất hiện hai lần sau mapping |
| C15 | Quiz của lần làm thuộc khóa của lần ghi danh | Không | Không | Không | Chọn C11 | Ràng buộc vòng: hai đường từ QUIZ_ATTEMPT tới COURSE phải gặp nhau |
| C16 | Tiến độ chỉ ghi cho bài thuộc khóa đã ghi danh | Không | Không | Không | Dự phòng | Cùng dạng với C11 |
| C17 | Mỗi học viên tối đa một lần ghi danh mỗi khóa | Không | Không | Không | Chọn C13 | ENROLLMENT có khóa thay thế nên cặp học viên và khóa không hiện trên EERD; BTL2 cần UNIQUE này |
| C18 | Chỉ đánh giá sau khi đã bắt đầu học | Không | Không | Không | Chọn C14 | Có nguồn [23]. Viết thành điều kiện thường trực (mọi đánh giá thuộc một lần ghi danh đã có tiến độ) thay vì điều kiện trước một thao tác, để không bị coi là hành động như lỗi số 12 của bài mẫu |
| C19 | Rating từ 1 đến 5, nửa sao từ mức trên 1 | Không | Không | Không | Loại | Chỉ là miền giá trị, đã nằm ở mục 4 của từ điển và thành CHECK trong lược đồ ở T5, ghi lại ở 1.3 không thêm gì |
| C20 | Tối đa 4 topic, đúng một topic có IsPrimary đúng | Một phần | Không | Không | Dự phòng | Phần "tối đa 4" vẽ được bằng (min, max); phần IsPrimary hợp lệ |
| C21 | Topic không đổi sau khi khóa Live | Không | Không | Không | Dự phòng | Ràng buộc chuyển trạng thái, có nguồn [8] |
| C22 | Bài giảng liên quan của câu hỏi quiz cùng khóa với quiz | Không | Không | Không | Dự phòng | Cùng dạng với C11 |
| C23 | Admin không duyệt xuất bản khóa mình dạy | Không | Không | Không | Chọn C07 | 1.2.1 đã nói thẳng luật này |
| C24 | Khóa chỉ Live khi lần duyệt gần nhất là Approved | Không | Không | Không | Chọn C06 | Có nguồn [5] |
| C25 | DisplayOrder không trùng giữa bài giảng và quiz cùng module | Không | Không | Không | Dự phòng | Thiết kế, không có nguồn |
| C26 | Bài giảng mà câu hỏi Q&A nhắc tới thuộc khóa của lần ghi danh | Không | Không | Không | Dự phòng | Cùng dạng với C11 |
| C27 | Người trả lời là học viên đã ghi danh hoặc giảng viên hiển thị | Không | Không | Không | Chọn C15 | Có nguồn [4], [22]; khớp câu "learners and the visible instructors" ở 1.2.1. Viết là cách đơn giản hóa quyền Q&A của Udemy, vì Udemy còn có trợ giảng không hiển thị mà vẫn trả lời được; chỉ kiểm lúc viết câu trả lời |
| C28 | Tối đa một câu trả lời hay nhất, chỉ giảng viên được chọn | Không | Không | Không | Dự phòng | Vế "chỉ giảng viên được chọn" là phân quyền, không thuộc tính nào ghi ai chọn, phải bỏ; vế còn lại hợp lệ |
| C29 | Danh mục của khóa phải là danh mục con | Không | Không | Không | Dự phòng | Có nguồn [7]; hợp lệ nhưng cụm Danh mục và khóa học đã đủ bốn |
| C30 | CompletedAt của ENROLLMENT có khi và chỉ khi Status là Completed | Không | Không | Không | Dự phòng | Chỉ trên một bảng |
| C31 | Mỗi khóa tối đa 2 practice test | Không | Không | Không | Dự phòng | Có nguồn [15]; điều kiện theo giá trị QuizType nên (min, max) không vẽ được |
| N1 | Chỉ ghi danh vào khóa đang Live | Không | Không | Không | Chọn C12 | 1.2.1 viết "enroll in any live course" nhưng chưa ứng viên nào giữ luật này |

Kết quả: 15 mã mới lấy từ 17 ứng viên (ba ứng viên gộp thành C05), 13 dự phòng, 2 loại. Mỗi cụm có ít nhất ba ràng buộc: Tài khoản 3, Danh mục và khóa học 4, Quiz 4, Học tập và tương tác 4. Tám ràng buộc có nguồn Udemy (C01, C04, C05, C06, C08, C09, C14, C15). Bảy ràng buộc còn lại là luật 1.2.1 đã nêu (C02, C03, C07, C12) hoặc ràng buộc toàn vẹn mà mapping cần (C10, C11, C13).

## Vì sao 15 mà không nhiều hơn

Đề cần tối thiểu 10. Có 15 thì giảng viên loại tới năm cái vẫn đủ. Viết thêm không được điểm, mà mỗi mã lại là một CHECK hoặc trigger phải cài và demo ở BTL2; bài mẫu có năm ràng buộc không được cài và đó là lỗi Chắc chắn. Mười ba ứng viên dự phòng ở trên đều đã qua ba câu hỏi lọc, nhóm muốn thêm thì lấy từ đó.
