# Thiết kế U0: nền tảng học miễn phí theo mô hình từ thiện

Cập nhật 3/10/2026. U0 là thiết kế làm việc để chuẩn bị viết 1.2, 1.3, EERD và mapping. Hệ thống là một nền tảng học miễn phí, sống nhờ quyên góp, dùng cấu trúc của Udemy (giảng viên, khóa học, duyệt xuất bản, Q&A, đánh giá) nhưng không thu tiền. Nhóm chưa chốt chính thức U0 thay cho các bản có thanh toán (xem mục Việc còn phải chốt).

Lý do của từng thực thể dùng chung với các bản khác nằm trong `../archive/dictionary-1.2-huong-B.md`. File này ghi những gì riêng của U0, kết quả soát và những việc phải làm trước khi viết.

## Tóm tắt

| Chỉ số | Giá trị |
| --- | --- |
| Thực thể | 19 (12 thực thể mạnh, 3 lớp con, 4 thực thể yếu) |
| Mối quan hệ | 25 (20 quan hệ 1:N, 4 quan hệ N:M, 1 quan hệ 1:1), cộng một chuyên biệt hóa |
| Bảng sau mapping | 25, trong đó 24 được tính (mức tối thiểu 15) |
| Ứng viên ràng buộc ngữ nghĩa | 28 (mức tối thiểu 10, nhóm nhắm 12) |
| Hệ thống tham khảo | Udemy cho cấu trúc và nghiệp vụ; freeCodeCamp chỉ làm bằng chứng cho mô hình từ thiện (bỏ khỏi báo cáo ngày 16/10/2026, mô hình từ thiện nay là lựa chọn của nhóm, nêu ở 1.2.1) |

## Phạm vi và các điểm khác Udemy

Nhóm sợ không kham nổi phần thanh toán, nên U0 bỏ hẳn thanh toán. Người dùng chốt ngày 3/10/2026 rằng không bám Udemy một cách máy móc: hệ thống là nền tảng từ thiện, vẫn có Q&A, đánh giá và đơn đăng ký giảng viên, và nội dung khóa học phải được duyệt trước khi đăng. Phương án clone freeCodeCamp bị loại, vì freeCodeCamp không có giảng viên, trong khi đặc tả ghi đề Elearning cần tác nhân learner và instructor.

Đặc tả cho phép làm tập con và tùy biến ("proposed system based on the reference system", bước 4 và 5), chỉ phạt khi EERD không nhất quán với hệ thống tham khảo và Phần 1. Vì vậy 1.2.1 phải khai báo rõ ba điểm khác Udemy và các tính năng ngoài phạm vi.

| Điểm khác Udemy | Lý do ghi trong 1.2.1 | Hình liên quan ở 1.1 |
| --- | --- | --- |
| Mọi khóa đều miễn phí, nền tảng sống nhờ quyên góp | Mô hình từ thiện, giống freeCodeCamp | Hình 15, Hình 25 |
| Khóa miễn phí vẫn có Q&A, trong khi khóa miễn phí của Udemy thì không | Hỗ trợ người học là mục tiêu chính của nền tảng từ thiện | Hình 15 |
| Mọi giảng viên phải được admin duyệt đơn trước khi đăng khóa, trong khi Udemy chỉ duyệt người muốn bán khóa có phí | Kiểm soát chất lượng khi không có cơ chế thị trường | Hình 9, nguồn [3] |

| Ngoài phạm vi | Hình ở 1.1 cần khai báo |
| --- | --- |
| Giá, mua bán, giỏ hàng, wishlist | Hình 1, 2, 3, 4 (giá và bộ lọc giá) |
| Coupon | Hình 13 |
| Hoàn tiền | Hình 14 |
| Chia doanh thu, trả tiền cho giảng viên | Hình 10 (chỉ phần chia doanh thu) |
| Xử lý quyên góp | Hình 25 |
| Chứng chỉ, nhắn tin trực tiếp | Hình 16 |
| Gói thuê bao, Udemy Business, assignment, coding exercise, thông báo | Dòng 25 bảng truy vết 1.1.4 |

Kiểm duyệt: chỉ khóa học phải duyệt trước khi đăng (qua PUBLICATION_REVIEW). Câu hỏi, câu trả lời và đánh giá được đăng ngay; admin ẩn sau nếu vi phạm, kết quả lưu ở thuộc tính Status (Visible hoặc Hidden).

## Thực thể (19)

| Thực thể | Loại | Thuộc tính |
| --- | --- | --- |
| USER_ACCOUNT | Mạnh, lớp cha | UserID (khóa), Email (khóa thứ hai), PasswordHash, FullName {FirstName, LastName}, DateOfBirth, Age (dẫn xuất), Status, CreatedAt |
| LEARNER | Lớp con | PreferredLanguage, LearningGoal |
| INSTRUCTOR | Lớp con | Headline, Biography |
| ADMINISTRATOR | Lớp con | EmployeeCode, JobTitle |
| INSTRUCTOR_APPLICATION | Mạnh | ApplicationID, SubmittedAt, Status, DecisionAt, Notes |
| CATEGORY | Mạnh | CategoryID, Name, Description |
| TOPIC | Mạnh | TopicID, Name |
| COURSE | Mạnh | CourseID, Title, Subtitle, Description, Level, Language, Status, CreatedAt, PublishedAt, LearningOutcome (đa trị), Requirement (đa trị), AverageRating (dẫn xuất) |
| MODULE | Yếu, chủ là COURSE | ModuleNo (khóa riêng phần), Title, Description, DisplayOrder |
| LESSON | Mạnh | LessonID, Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview |
| PUBLICATION_REVIEW | Mạnh | PublicationReviewID, SubmittedAt, Decision, Feedback, ReviewedAt |
| QUIZ | Mạnh | QuizID, Title, QuizType, PassingScore, TimeLimitMinutes, DisplayOrder |
| QUIZ_QUESTION | Yếu, chủ là QUIZ | QuestionNo (khóa riêng phần), Prompt, QuestionType, Points, Explanation |
| ANSWER_OPTION | Yếu, chủ là QUIZ_QUESTION | OptionNo (khóa riêng phần), OptionText, IsCorrect |
| QUIZ_ATTEMPT | Mạnh | AttemptID, AttemptNo, StartedAt, SubmittedAt, Score (dẫn xuất), Passed (dẫn xuất) |
| ENROLLMENT | Mạnh | EnrollmentID, EnrolledAt, Status, CompletedAt, ProgressPercentage (dẫn xuất) |
| COURSE_QUESTION | Mạnh | QuestionID, Title, Body, CreatedAt, Status |
| QUESTION_REPLY | Yếu, chủ là COURSE_QUESTION | ReplyNo (khóa riêng phần), Body, CreatedAt, IsTopAnswer, Status |
| COURSE_REVIEW | Mạnh | ReviewID, Rating, Comment, CreatedAt, UpdatedAt, Status |

So với DOC 27 thực thể: bỏ 6 thực thể tô xanh (CART, CART_ITEM, ORDER, ORDER_ITEM, PAYMENT, CERTIFICATE); gộp LEARNER_ANSWER và ANSWER_SELECTION vào quan hệ SELECTS; LESSON_PROGRESS chuyển thành quan hệ N:M; thêm TOPIC; giữ MODULE dù đang tô xanh (chờ nhóm chốt, xem D5). INSTRUCTOR_APPLICATION quay về đúng nghĩa trong DOC: người dùng nộp đơn làm giảng viên, admin duyệt. Không còn ListPrice, AccessType, PricePaid, IsPremium, RevenueShare, PayoutMethod. LESSON chuyển thành thực thể mạnh (xem mục Soát, dòng 3).

## Mối quan hệ (25)

| # | Quan hệ | Hai đầu | Tỉ số | Ghi chú |
| --- | --- | --- | --- | --- |
| 0 | (chuyên biệt hóa) | USER_ACCOUNT với LEARNER, INSTRUCTOR, ADMINISTRATOR | | Giao nhau (o), toàn phần |
| 1 | SUBMITS | USER_ACCOUNT, INSTRUCTOR_APPLICATION | 1:N | Đơn toàn phần. Bị từ chối thì được nộp lại |
| 2 | DECIDES | ADMINISTRATOR, INSTRUCTOR_APPLICATION | 1:N | Đơn chưa duyệt thì chưa có admin |
| 3 | HAS_SUBCATEGORY | CATEGORY, CATEGORY | 1:N | Đệ quy, vai trò ParentCategory phía 1, Subcategory phía N |
| 4 | CLASSIFIES | CATEGORY, COURSE | 1:N | COURSE toàn phần |
| 5 | TAGGED_WITH | TOPIC, COURSE | N:M | Thuộc tính IsPrimary |
| 6 | TEACHES | INSTRUCTOR, COURSE | N:M | Thuộc tính AssignedAt, IsOwner, IsVisible. COURSE toàn phần |
| 7 | HAS_MODULE | COURSE, MODULE | 1:N | Định danh |
| 8 | HAS_LESSON | MODULE, LESSON | 1:N | LESSON toàn phần |
| 9 | HAS_QUIZ | MODULE, QUIZ | 1:N | QUIZ toàn phần |
| 10 | HAS_QUESTION | QUIZ, QUIZ_QUESTION | 1:N | Định danh |
| 11 | HAS_OPTION | QUIZ_QUESTION, ANSWER_OPTION | 1:N | Định danh |
| 12 | RELATES_TO | LESSON, QUIZ_QUESTION | 1:N | Bài giảng liên quan của câu hỏi, cả hai phía không bắt buộc (nguồn [14]) |
| 13 | UNDERGOES | COURSE, PUBLICATION_REVIEW | 1:N | PUBLICATION_REVIEW toàn phần |
| 14 | EVALUATES | ADMINISTRATOR, PUBLICATION_REVIEW | 1:N | Lần gửi chưa xử lý thì chưa có admin |
| 15 | ENROLLS | LEARNER, ENROLLMENT | 1:N | ENROLLMENT toàn phần |
| 16 | GRANTS | COURSE, ENROLLMENT | 1:N | ENROLLMENT toàn phần |
| 17 | LESSON_PROGRESS | ENROLLMENT, LESSON | N:M | Thuộc tính CompletionStatus, LastPositionSeconds, CompletedAt |
| 18 | TAKES | ENROLLMENT, QUIZ_ATTEMPT | 1:N | QUIZ_ATTEMPT toàn phần |
| 19 | ATTEMPT_OF | QUIZ, QUIZ_ATTEMPT | 1:N | QUIZ_ATTEMPT toàn phần |
| 20 | SELECTS | QUIZ_ATTEMPT, ANSWER_OPTION | N:M | Không có thuộc tính |
| 21 | ASKS | ENROLLMENT, COURSE_QUESTION | 1:N | COURSE_QUESTION toàn phần. Lần ghi danh xác định người hỏi và khóa |
| 22 | CONCERNS | LESSON, COURSE_QUESTION | 1:N | Câu hỏi không bắt buộc gắn bài giảng |
| 23 | HAS_REPLY | COURSE_QUESTION, QUESTION_REPLY | 1:N | Định danh |
| 24 | WRITES | USER_ACCOUNT, QUESTION_REPLY | 1:N | QUESTION_REPLY toàn phần |
| 25 | RATES | ENROLLMENT, COURSE_REVIEW | 1:1 | COURSE_REVIEW toàn phần. Mỗi học viên đánh giá một lần cho mỗi khóa |

## Đếm bảng

| Nguồn bảng | Bảng | Được tính |
| --- | --- | --- |
| Thực thể mạnh | 12 | 12 |
| Lớp con (cả ba đều có thuộc tính riêng và quan hệ riêng: ENROLLS, TEACHES, EVALUATES và DECIDES) | 3 | 3 |
| Thực thể yếu | 4 | 4 |
| Quan hệ N:M | 4 | 4 |
| Thuộc tính đa trị | 2 | 1 |
| **Tổng** | **25** | **24** |

## Ứng viên ràng buộc ngữ nghĩa (28)

Mã chỉ là tạm, số thứ tự chính thức đặt lúc viết 1.3.

| Mã | Ràng buộc | Nguồn |
| --- | --- | --- |
| C01 | Chủ tài khoản phải đủ 18 tuổi tại thời điểm tạo tài khoản | [2] |
| C02 | Một tài khoản chỉ thuộc lớp INSTRUCTOR khi có đơn INSTRUCTOR_APPLICATION đã được duyệt | Tùy biến từ thiện |
| C03 | Admin không được duyệt đơn do chính mình nộp | DOC 1.2.1 |
| C04 | Mỗi tài khoản có tối đa một đơn đang chờ duyệt | Thiết kế |
| C05 | DecisionAt chỉ có giá trị khi đơn đã được duyệt hoặc từ chối, và phải sau SubmittedAt | Thiết kế |
| C06 | Mỗi khóa có đúng một giảng viên với IsOwner đúng | Hình 10, [4] |
| C07 | Khóa chỉ được gửi duyệt khi có ít nhất 5 bài giảng | [6] |
| C08 | Khóa chỉ được gửi duyệt khi tổng thời lượng video từ 30 phút trở lên | [6] |
| C09 | Khóa chỉ được gửi duyệt khi có ít nhất 4 LearningOutcome | [9] |
| C10 | PassingScore và TimeLimitMinutes chỉ có giá trị khi QuizType là Practice Test | [15] |
| C11 | Câu Multiple Choice có đúng một lựa chọn đúng, câu Multiple Selection có ít nhất một | Hình 12, [14] |
| C12 | Mỗi câu hỏi có tối đa 15 lựa chọn | Hình 12, [14] |
| C13 | Trong một lần làm, mỗi câu Multiple Choice được chọn tối đa một lựa chọn | [14] |
| C14 | Các lựa chọn được chọn trong một lần làm phải thuộc câu hỏi của chính quiz đó | Thiết kế |
| C15 | Quiz của một lần làm phải thuộc khóa của lần ghi danh tương ứng | Thiết kế |
| C16 | Tiến độ chỉ được ghi cho bài giảng thuộc khóa của lần ghi danh | Thiết kế |
| C17 | Mỗi học viên có tối đa một lần ghi danh cho mỗi khóa | Thiết kế |
| C18 | Học viên chỉ được đánh giá sau khi đã bắt đầu học, tức có ít nhất một bản ghi tiến độ | [23] |
| C19 | Rating từ 1 đến 5, cho phép nửa sao với mức trên 1 | [23] |
| C20 | Mỗi khóa có tối đa 4 topic, và đúng một topic có IsPrimary đúng nếu khóa có topic | [8] |
| C21 | Topic của khóa không được đổi sau khi khóa ở trạng thái Live | [8] |
| C22 | Bài giảng liên quan của một câu hỏi quiz phải thuộc cùng khóa với quiz chứa câu hỏi đó | [14] |
| C23 | Admin không được duyệt xuất bản khóa mà chính mình dạy | DOC 1.2.1 |
| C24 | Khóa chỉ ở trạng thái Live khi lần duyệt gần nhất có Decision là Approved | Hình 11, [5] |
| C25 | DisplayOrder không trùng nhau giữa các bài giảng và quiz trong cùng một module | Thiết kế |
| C26 | Bài giảng mà một câu hỏi Q&A nhắc tới phải thuộc khóa của lần ghi danh đặt câu hỏi | [22] |
| C27 | Người trả lời phải là học viên đã ghi danh khóa đó, hoặc giảng viên của khóa có IsVisible đúng | [22], [4] |
| C28 | Mỗi câu hỏi có tối đa một câu trả lời hay nhất, và chỉ giảng viên của khóa được chọn | [22] |

Không đưa vào 1.3: giới hạn thời gian khi nộp bài (Udemy vẫn cho nộp practice test khi hết giờ, nguồn [15]); giới hạn 2 giờ video của khóa miễn phí Udemy (không hợp với nền tảng học đầy đủ); email duy nhất (đã là khóa); các quan hệ bắt buộc tham gia (EERD đã vẽ được); công thức của Age, AverageRating, ProgressPercentage, Score, Passed (định nghĩa thuộc tính dẫn xuất).

## So với bài mẫu (phần BTL1)

| Tiêu chí | Bài mẫu Shopee | U0 |
| --- | --- | --- |
| Thực thể (kể cả lớp con) | 21 | 19 |
| Thực thể yếu | 4 | 4 |
| Chuyên biệt hóa | 2 (giao nhau, rời nhau) | 1 (giao nhau) |
| Mối quan hệ | khoảng 23 | 25 |
| Quan hệ 1:1 | 5 | 1 |
| Quan hệ N:M | 2 | 4 |
| Thuộc tính đa trị | 1 | 2 |
| Thuộc tính dẫn xuất | khoảng 13 | 5 |
| Tổng thuộc tính | khoảng 130 | khoảng 105 |
| Bảng sau mapping | 21 | 25 (24 được tính) |
| Ràng buộc hợp lệ | 8 trên 17 | 28 ứng viên |

Sau khi thêm lại ba thực thể, U0 gần bằng bài mẫu về số thực thể, hơn về số quan hệ, số bảng và ràng buộc. Bài mẫu chỉ còn hơn ở quan hệ 1:1, chuyên biệt hóa rời nhau và số thuộc tính dẫn xuất.

## Đối chiếu đặc tả

| Yêu cầu | U0 | Trạng thái |
| --- | --- | --- |
| 1.1: tên, link, phân tích nghiệp vụ, ảnh làm bằng chứng | 16 hình Udemy, 6 hình freeCodeCamp trong bản nháp | Cần sửa: khai báo điểm khác và ngoài phạm vi, sửa câu "video content only" cho đúng nguồn [20], chốt phần Coursera |
| 1.2.1: người dùng và chức năng, văn xuôi | Có trong dictionary, cần cập nhật theo bản từ thiện | Chưa viết bản tiếng Anh |
| 1.2.2: thực thể, thuộc tính, quan hệ kiểu COMPANY, văn xuôi | Có trong file này | Chưa viết bản tiếng Anh |
| Quản lý tài khoản người dùng | USER_ACCOUNT, ba vai, đơn đăng ký giảng viên | Đạt |
| Ít nhất 2 tác nhân, Elearning cần learner và instructor | Learner, instructor, administrator | Đạt |
| 1.3: ít nhất 10 ràng buộc không vẽ được trên EERD | 28 ứng viên | Chưa viết |
| Thực thể, thực thể yếu, lớp cha, lớp con | Đủ | Đạt |
| Thuộc tính đơn trị, đa trị, dẫn xuất, phức hợp | Đủ | Đạt |
| Quan hệ 1:1, 1:N, N:M, định danh, đệ quy | Đủ (1:1 chỉ có RATES) | Đạt |
| Ít nhất 15 bảng được tính | 24 | Đạt |
| EERD vẽ bằng công cụ, rõ, nhất quán | draw.io theo ký hiệu slide | Chưa vẽ |

## Soát lần cuối

| # | Vấn đề | Xử lý | Trạng thái |
| --- | --- | --- | --- |
| 1 | Các hình có giá, coupon, hoàn tiền, chia doanh thu, chứng chỉ cho thấy tính năng U0 không làm; Hình 15 cho thấy khóa miễn phí Udemy không có Q&A trong khi U0 có | Hai bảng khai báo ở mục Phạm vi, viết thành văn xuôi trong 1.2.1 | Áp dụng khi viết |
| 2 | Ràng buộc giới hạn thời gian nộp bài sai với Udemy | Đã loại khỏi danh sách ứng viên | Đã áp dụng |
| 3 | LESSON là thực thể yếu của thực thể yếu, gây khóa ngoại 3 cột ở LESSON_PROGRESS, RELATES_TO và CONCERNS | LESSON thành thực thể mạnh với LessonID (bài giảng Udemy có mã riêng trong đường dẫn). Vẫn còn 4 thực thể yếu | Đã áp dụng, chờ anh xác nhận |
| 4 | 1.1 còn phần Coursera dù U0 không còn mượn gì của Coursera | Bỏ Coursera. Giữ freeCodeCamp ở dạng một đoạn ngắn làm bằng chứng cho mô hình từ thiện | Chờ chốt |
| 5 | Chỉ một quan hệ 1:1 | Đạt yêu cầu. Viết chắc lý do trong 1.2.2 | Đã ghi nhận |
| 6 | Chỉ một chuyên biệt hóa | Tùy chọn: PRACTICE_TEST thành lớp con rời nhau của QUIZ, mang PassingScore và TimeLimitMinutes; C10 khi đó chuyển thành cấu trúc. Khoảng 30 phút công | Chờ chốt |
| 7 | AverageRating là trung bình đơn giản, Udemy dùng điểm có trọng số | Ghi rõ là đơn giản hóa trong 1.2.2 | Áp dụng khi viết |
| 8 | DateOfBirth không hiện trên hồ sơ Udemy, nhưng cần để thực thi luật đủ 18 tuổi | Mô tả là cách hệ thống thực thi luật tuổi | Áp dụng khi viết |
| 9 | Q&A và đánh giá đăng ngay, admin ẩn sau, nên không lưu admin nào đã ẩn | Chấp nhận theo quyết định chỉ duyệt trước với khóa học | Đã chốt |

## Việc còn phải chốt trước khi viết

| Mã | Việc | Mặc định nếu chưa chốt |
| --- | --- | --- |
| D1 | Nhóm chốt chính thức U0 (từ thiện), hay chọn bản mua lẻ tối giản hoặc bản đầy đủ | U0 |
| D2 | 1.1: bỏ Coursera, giữ freeCodeCamp ngắn gọn làm bằng chứng cho mô hình từ thiện | Làm như vậy. Cập nhật 16/10/2026: anh bỏ luôn freeCodeCamp để báo cáo bám rubric và bài mẫu, 1.1 chỉ còn Udemy |
| D3 | Có tách PRACTICE_TEST thành lớp con không | Không tách |
| D4 | Có thêm mức thành thạo theo topic và quan hệ bậc ba gợi ý khóa học (dùng chung với Đồ án Tổng hợp) không | Không thêm |
| D5 | MODULE đang tô xanh trong DOC. U0 đề xuất giữ vì Hình 7 cho thấy section, Đồ án Tổng hợp có chapter, và phần phức tạp đã gỡ nhờ LESSON thành thực thể mạnh. Nếu bỏ: LESSON thành thực thể yếu của COURSE và khai báo trong 1.2.1 | Giữ MODULE, ghi rõ ứng với section của Udemy |
| D6 | Xác nhận LESSON thành thực thể mạnh | Đã áp dụng |

## Quy tắc khi viết

| Phần | Quy tắc |
| --- | --- |
| Toàn bài | Tiếng Anh, kể cả nhãn mục lục và bảng. Tên thực thể và thuộc tính giống hệt nhau ở 1.2.2, EERD và lược đồ |
| 1.2.1, 1.2.2 | Văn xuôi, không bảng, không bullet. Có đoạn nêu điểm khác Udemy và đoạn ngoài phạm vi |
| 1.2.2 | Không ghi khóa ngoại như thuộc tính. Lớp con không có khóa riêng. Mỗi quan hệ nêu tỉ số và ràng buộc tham gia |
| 1.3 | Đánh mã, viết dạng "must" hoặc "must not", chỉ dùng thuộc tính có thật, ít nhất 12 ràng buộc |
| EERD | draw.io theo style `lab2-eerd.drawio`, ghi tên vai trò cho quan hệ đệ quy, xuất vector |
| Mapping | Theo đúng các bước slide 3A, kèm bảng truy vết và biện luận đếm bảng |

Thứ tự viết đề xuất: chốt D1 đến D6, viết 1.2.1 và 1.2.2, rồi 1.3 và EERD song song, rồi mapping, cuối cùng ghép PDF và chạy checklist trong `docs/research/bai-hoc-tu-bai-mau-9-diem.md`.
