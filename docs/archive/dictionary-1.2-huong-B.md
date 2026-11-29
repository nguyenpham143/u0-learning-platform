# Dictionary 1.2: thiết kế hướng B

Cập nhật 3/10/2026. Bản trực tuyến để comment: https://claude.ai/code/artifact/2f044be5-d466-46d3-927f-bd470e724511 (dictionary 1.1 nằm ở file `dictionary-1.1.md` cùng thư mục).

## Cách đọc

Dictionary này giải thích thiết kế **hướng B**: tinh chỉnh bộ 27 thực thể trong DOC (bản ngày 1/10/2026) cho bám sát Udemy, giữ đầy đủ phần mua bán. Kết quả là 23 thực thể và 4 quan hệ N:M có bảng riêng. Phần mua bán **chưa chốt**: mục Phản biện bày ba phương án kèm bằng chứng để nhóm quyết.

Cột Nguồn dùng ba loại nhãn. "Hình N" là hình số N trong bản nháp 1.1. "[n]" là tài liệu tham khảo số n của 1.1. "Mượn Coursera" nghĩa là Udemy không có, nhóm lấy từ Coursera và phải nói rõ điều này khi thuyết trình.

Cột Thay đổi dùng năm nhãn: **Giữ** (như DOC), **Sửa** (đổi thuộc tính hoặc quan hệ), **Thêm** (mới so với DOC), **Gộp** (nhiều thực thể DOC thành một), **Bỏ**.

Mục tiêu của dictionary: bất kỳ ai trong nhóm cũng trả lời được câu "vì sao có thực thể này, vì sao thuộc tính này nằm ở đây" bằng một câu và một nguồn.

## Dictionary 1.2.1: người dùng và chức năng

Bốn vai trong DOC (Visitor, Learner, Instructor, Administrator) được giữ nguyên. Thay đổi lớn nhất là viết lại toàn bộ thành văn xuôi và sửa các chức năng cho khớp luật của Udemy.

| # | Thay đổi | Nội dung | Vì sao | Nguồn |
| --- | --- | --- | --- | --- |
| 1 | Sửa | Viết lại 1.2.1 thành văn xuôi, bỏ bullet và tiêu đề con in đậm | Đề cấm bảng và bullet ở mục 1.2. Bài mẫu 9 điểm viết văn xuôi | Đề BTL1, note bài mẫu |
| 2 | Giữ | Visitor xem danh mục, tìm kiếm, xem trang khóa học và bài học xem trước mà không cần tài khoản | Udemy cho khách xem mà không cần đăng nhập | Hình 1, 2, 3, 7 |
| 3 | Sửa | Instructor: ai cũng tạo và gửi duyệt khóa miễn phí được. Chỉ bán khóa có phí mới cần đơn premium instructor được admin duyệt | DOC viết "tạo khóa sau khi admin duyệt", sai với Udemy | Hình 9, [3] |
| 4 | Sửa | Đồng giảng dạy: mỗi khóa có đúng một chủ sở hữu, tỷ lệ chia doanh thu của mọi giảng viên cộng lại bằng 100% | DOC chỉ nói "cùng dạy", chưa có luật | Hình 10, [4] |
| 5 | Thêm | Instructor tạo coupon cho khóa của mình | 1.1 có hình coupon nhưng 1.2 chưa có chức năng tương ứng | Hình 13, [17] |
| 6 | Thêm | Learner yêu cầu hoàn tiền từng khóa trong 30 ngày | 1.1 có hình hoàn tiền nhưng 1.2 chưa có | Hình 14, [18] |
| 7 | Sửa | Q&A và chứng chỉ chỉ mở cho khóa có phí, kể cả khóa có phí ghi danh bằng coupon miễn phí | Luật của Udemy về khóa miễn phí | Hình 15, [20] |
| 8 | Sửa | Đánh giá khóa học: được viết sau khi bắt đầu học và sửa bất cứ lúc nào, thang 1 đến 5 | DOC nói "mỗi lần ghi danh hợp lệ" nhưng chưa nói hợp lệ là gì | [23] |
| 9 | Sửa | Quiz: tách quiz thường (không có điểm đạt) và practice test (có điểm đạt, giới hạn thời gian). Giới hạn số lượt làm là mượn Coursera | Udemy không có điểm đạt cho quiz thường | Hình 12, [15], Hình 19 (mượn Coursera) |
| 10 | Sửa | Chứng chỉ: cấp khi hoàn thành mọi bài học và đạt mọi quiz có điểm đạt, chỉ cho khóa có phí | Udemy yêu cầu hoàn thành mọi mục. Phần "đạt quiz" là mượn Coursera | Hình 16, [24], Hình 19 |
| 11 | Sửa | Kiểm duyệt nội dung của admin vẫn là chức năng, nhưng kết quả lưu bằng thuộc tính Status trên câu hỏi, câu trả lời và đánh giá | Tránh ba quan hệ kiểm duyệt không có thuộc tính nào, vẽ rối mà không thêm thông tin | Quyết định thiết kế |
| 12 | Giữ | Ngoài phạm vi: gói thuê bao, hạn nộp, chấm chéo, chương trình cấp bằng | Giữ phạm vi vừa sức nhóm | Dòng 25 bảng truy vết 1.1.4 |

## Dictionary 1.2.2: thực thể và quan hệ N:M

Hướng B có 23 thực thể và 4 quan hệ N:M có thuộc tính hoặc có bảng riêng, chia làm năm cụm nghiệp vụ. Mỗi dòng trả lời được câu "vì sao nó nằm ở đây".

### Tài khoản và vai trò

| Thành phần | Ý nghĩa và thuộc tính | Thay đổi | Vì sao | Nguồn |
| --- | --- | --- | --- | --- |
| USER_ACCOUNT (mạnh, lớp cha) | Mọi tài khoản. UserID (khóa), Email (khóa thứ hai), PasswordHash, FullName {FirstName, LastName}, DateOfBirth, Age (dẫn xuất), Status, CreatedAt | Sửa | Bỏ PhoneNumber đa trị vì Udemy không dùng nhiều số điện thoại. Giữ DateOfBirth và Age vì Udemy yêu cầu chủ tài khoản đủ 18 tuổi. Email gạch chân làm khóa thứ hai nên "email duy nhất" không cần vào 1.3 | [2], dòng 1 và 2 bảng 1.1.4 |
| LEARNER (lớp con) | Người học. PreferredLanguage, LearningGoal | Giữ | Có thuộc tính riêng và quan hệ riêng (giỏ, đơn, ghi danh) nên bảng được tính | [2] |
| INSTRUCTOR (lớp con) | Người dạy. Headline, Biography, IsPremium (dẫn xuất) | Sửa | Thêm Headline vì khối giảng viên của Udemy hiển thị nó. Bỏ Expertise vì Udemy không có. Bỏ ApprovalStatus vì trùng với Status của đơn, thay bằng IsPremium suy ra từ đơn đã duyệt | Hình 8, [3] |
| ADMINISTRATOR (lớp con) | Nhân viên vận hành. EmployeeCode, JobTitle | Sửa | Bỏ ba quan hệ kiểm duyệt (xem 1.2.1 dòng 11). Vẫn còn quan hệ duyệt đơn và duyệt xuất bản nên bảng vẫn được tính | [5] |
| INSTRUCTOR_APPLICATION (mạnh) | Đơn xin làm premium instructor để bán khóa có phí. ApplicationID, SubmittedAt, PayoutMethod, Status, DecisionAt, Notes | Sửa | Người nộp đổi từ USER_ACCOUNT sang INSTRUCTOR vì trên Udemy phải là giảng viên rồi mới xin bán khóa có phí. Thêm PayoutMethod vì đơn premium yêu cầu phương thức nhận tiền | [3], dòng 3 bảng 1.1.4 |

### Danh mục và cấu trúc khóa học

| Thành phần | Ý nghĩa và thuộc tính | Thay đổi | Vì sao | Nguồn |
| --- | --- | --- | --- | --- |
| CATEGORY (mạnh) | Danh mục nhiều cấp. CategoryID, Name, Description | Sửa | Ghi tên vai trò ParentCategory và Subcategory cho quan hệ đệ quy, đúng lỗi bài mẫu đã mắc | Hình 2, 4, [7] |
| COURSE (mạnh) | Khóa học. CourseID, Title, Subtitle, Description, Level, Language, ListPrice, Status, CreatedAt, PublishedAt, LearningOutcome (đa trị), Requirement (đa trị), AverageRating (dẫn xuất) | Sửa | Thêm Subtitle vì trang khóa học có. Requirement thay cho quan hệ khóa tiên quyết. Status theo đúng trạng thái Udemy. AverageRating là trung bình đơn giản, trong khi Udemy hiển thị điểm có trọng số, nên phải nói rõ đây là đơn giản hóa | Hình 4, 5, 6, 11, [10] |
| TEACHES (N:M INSTRUCTOR với COURSE) | AssignedAt, IsOwner, RevenueShare, IsVisible | Sửa | IsLead đổi thành IsOwner vì Udemy gọi là course owner và không gỡ được. Thêm RevenueShare (tổng 100%) và IsVisible (chỉ giảng viên hiển thị mới trả lời Q&A) | Hình 10, [4] |
| MODULE (yếu, chủ là COURSE) | Một phần của khóa, Udemy gọi là section. ModuleNo (khóa riêng phần), Title, Description, DisplayOrder | Giữ | Tên MODULE theo Coursera, nhóm đã chốt | Hình 7, Hình 18 |
| LESSON (yếu, chủ là MODULE) | Bài giảng video hoặc bài viết. LessonNo (khóa riêng phần), Title, ContentType, ResourceURL, DurationMinutes, DisplayOrder, IsPreview | Sửa | Bỏ IsRequired vì Udemy yêu cầu hoàn thành mọi mục mới cấp chứng chỉ | Hình 7, [12], [13] |
| PUBLICATION_REVIEW (mạnh) | Một lần gửi duyệt xuất bản. PublicationReviewID, SubmittedAt, Decision, Feedback, ReviewedAt | Sửa | Decision chỉ còn Approved và Needs Fixes như Udemy | Hình 11, [5] |

### Quiz

| Thành phần | Ý nghĩa và thuộc tính | Thay đổi | Vì sao | Nguồn |
| --- | --- | --- | --- | --- |
| QUIZ (mạnh) | Bài kiểm tra trong module. QuizID, Title, QuizType, PassingScore, TimeLimitMinutes, MaxAttempts, DisplayOrder | Sửa | Thêm QuizType (Quiz hoặc Practice Test). PassingScore và TimeLimitMinutes chỉ dùng cho Practice Test như Udemy. MaxAttempts mượn Coursera, để trống nghĩa là không giới hạn. Bỏ IsRequired, thêm DisplayOrder để xếp chung với bài học | Hình 12, [15], Hình 19 (mượn Coursera) |
| QUIZ_QUESTION (yếu, chủ là QUIZ) | QuestionNo, Prompt, QuestionType, Points, Explanation | Sửa | QuestionType chỉ còn Multiple Choice hoặc Multiple Selection như Udemy | Hình 12, [14] |
| ANSWER_OPTION (yếu, chủ là QUIZ_QUESTION) | OptionNo, OptionText, IsCorrect | Giữ | Luật tối đa 15 lựa chọn mỗi câu để ở 1.3 | Hình 12 |
| QUIZ_ATTEMPT (mạnh) | Một lần làm quiz. AttemptID, AttemptNo, StartedAt, SubmittedAt, Score (dẫn xuất), Passed (dẫn xuất) | Giữ | Score tính từ các đáp án đã chọn qua SELECTS | Hình 19, Hình 22 |
| SELECTS (N:M QUIZ_ATTEMPT với ANSWER_OPTION) | Không có thuộc tính | Gộp | Thay cho LEARNER_ANSWER và ANSWER_SELECTION. Từ đáp án đã chọn suy ra được câu hỏi nên không cần thực thể trung gian | Hình 12 |

### Mua bán (chưa chốt, xem mục Phản biện)

| Thành phần | Ý nghĩa và thuộc tính | Thay đổi | Vì sao | Nguồn |
| --- | --- | --- | --- | --- |
| IN_CART (N:M LEARNER với COURSE) | AddedAt | Gộp | Thay cho CART và CART_ITEM. Mỗi học viên chỉ có một giỏ và giỏ không có thuộc tính riêng. Quan hệ N:M tự chặn việc một khóa vào giỏ hai lần | [16], dòng 14 bảng 1.1.4 |
| ORDER (mạnh) | Một giao dịch mua. OrderID, OrderedAt, Status, Currency, TotalAmount (dẫn xuất) | Giữ | Udemy cho mua nhiều khóa trong một giao dịch | [16], dòng 15 bảng 1.1.4 |
| ORDER_ITEM (yếu, chủ là ORDER) | Một khóa trong đơn. LineNo, UnitPrice, DiscountAmount, RefundStatus, RefundRequestedAt | Sửa | Thêm hai thuộc tính hoàn tiền vì Udemy hoàn tiền theo từng khóa. Thêm quan hệ dùng COUPON | Hình 14, [18] |
| COUPON (yếu, chủ là COURSE) | Mã giảm giá của giảng viên. Code (khóa riêng phần), CouponType, CouponPrice, StartDate, EndDate, MaxRedemptions, IsActive | Thêm | 1.1 có Hình 13 nhưng DOC chưa có thực thể này. Là thực thể yếu vì mã coupon chỉ duy nhất trong phạm vi một khóa | Hình 13, [17] |
| PAYMENT (mạnh) | Một lần thử thanh toán. PaymentID, Amount, Method, ProviderReference, Status, PaidAt | Giữ | Một đơn có thể thanh toán lỗi rồi thử lại | Quyết định thiết kế |

### Học tập và tương tác

| Thành phần | Ý nghĩa và thuộc tính | Thay đổi | Vì sao | Nguồn |
| --- | --- | --- | --- | --- |
| ENROLLMENT (mạnh) | Quyền học một khóa. EnrollmentID, EnrolledAt, AccessType, Status, CompletedAt, ProgressPercentage (dẫn xuất) | Sửa | Status có thêm giá trị Refunded vì hoàn tiền thu hồi quyền học | Hình 14, [18] |
| LESSON_PROGRESS (N:M ENROLLMENT với LESSON) | CompletionStatus, LastPositionSeconds, CompletedAt | Sửa | Đổi từ thực thể kết hợp sang quan hệ N:M có thuộc tính, vì nó không tham gia quan hệ nào khác | [21], dòng 20 bảng 1.1.4 |
| COURSE_QUESTION (mạnh) | Câu hỏi Q&A. QuestionID, Title, Body, CreatedAt, Status | Sửa | Thêm quan hệ tùy chọn với LESSON vì câu hỏi thường gắn với một bài cụ thể. Status lưu kết quả kiểm duyệt | [22], Hình 24 |
| QUESTION_REPLY (yếu, chủ là COURSE_QUESTION) | ReplyNo, Body, CreatedAt, IsTopAnswer, Status | Sửa | IsAccepted đổi thành IsTopAnswer theo đúng tên của Udemy | [22], dòng 21 bảng 1.1.4 |
| COURSE_REVIEW (mạnh) | Đánh giá khóa học. ReviewID, Rating, Comment, CreatedAt, UpdatedAt, Status | Sửa | Thêm Status để lưu kết quả kiểm duyệt | [23] |
| CERTIFICATE (mạnh) | Chứng chỉ hoàn thành. CertificateID, VerificationCode (khóa thứ hai), IssueDate, Status | Sửa | VerificationCode gạch chân làm khóa thứ hai. Mã xác minh công khai giống cách của freeCodeCamp | Hình 16, Hình 23, [24], [25] |

## Những gì đã bỏ khỏi DOC

Bốn thực thể, một quan hệ đệ quy và sáu thuộc tính bị bỏ hoặc thay thế. Không có chức năng nào của 1.2.1 bị mất, vì mỗi thứ bị bỏ đều có thứ thay.

| Bỏ khỏi DOC | Thay bằng | Vì sao | Nguồn |
| --- | --- | --- | --- |
| CART và CART_ITEM | Quan hệ N:M IN_CART | Giỏ không có thuộc tính riêng, CART_ITEM với LineNo còn cho phép một khóa nằm trong giỏ hai lần | [16] |
| LEARNER_ANSWER và ANSWER_SELECTION | Quan hệ N:M SELECTS | Bớt một thực thể trung gian và bớt luôn ràng buộc vá "mỗi cặp lần làm và câu hỏi có tối đa một câu trả lời" | Hình 12 |
| AwardedPoints và AnsweredAt của LEARNER_ANSWER | Score (dẫn xuất) của QUIZ_ATTEMPT | Điểm tính được từ đáp án đã chọn và Points của câu hỏi | Hình 22 |
| Quan hệ đệ quy N:M "khóa tiên quyết" giữa các COURSE | Thuộc tính đa trị COURSE.Requirement | Mục "Requirements" của Udemy là văn bản, không trỏ tới khóa khác. Quan hệ đệ quy bắt buộc vẫn còn ở CATEGORY | Hình 6, dòng 8 bảng 1.1.4 |
| USER_ACCOUNT.PhoneNumber (đa trị) | Không thay | Udemy không dùng nhiều số điện thoại. Thuộc tính đa trị bắt buộc đã có LearningOutcome và Requirement, cả hai đều có hình chứng minh | Hình 5, 6 |
| INSTRUCTOR.Expertise (đa trị) | INSTRUCTOR.Headline | Udemy hiển thị headline, không có danh sách chuyên môn | Hình 8 |
| INSTRUCTOR.ApprovalStatus | INSTRUCTOR.IsPremium (dẫn xuất) | Trạng thái duyệt đã nằm ở Status của đơn. Lưu hai nơi thì dễ lệch nhau | [3] |
| LESSON.IsRequired và QUIZ.IsRequired | Không thay | Udemy cấp chứng chỉ khi mọi mục đã hoàn thành, không có mục tùy chọn | Hình 16, [24] |
| Ba quan hệ kiểm duyệt của ADMINISTRATOR | Thuộc tính Status trên COURSE_QUESTION, QUESTION_REPLY, COURSE_REVIEW | Ba quan hệ không có thuộc tính nào, làm sơ đồ rối mà không thêm thông tin | Quyết định thiết kế |

Một đề xuất cũ **không được áp dụng**: lớp cha CURRICULUM_ITEM gộp LESSON và QUIZ (dòng 9 bảng 1.1.4). Lý do là hai thực thể này khác nhau gần như hoàn toàn về thuộc tính và quan hệ, nên thêm một tầng chuyên biệt hóa chỉ làm sơ đồ nặng hơn. Bảng 1.1.4 cần sửa dòng này cho khớp.

## Phản biện: giữ hay bỏ phần mua bán

Nhóm từng đề xuất bỏ mua bán để làm nền tảng miễn phí kiểu freeCodeCamp, vì sợ dự án quá sức. Phân tích dưới đây cho thấy cả ba phương án đều qua được chỉ tiêu của đề. Khác biệt thật nằm ở **tính nhất quán với hệ thống tham khảo** và **khối lượng việc**. Nhóm chưa chốt phương án.

| Phương án | Giữ lại | Bảng được tính | Ứng viên ràng buộc cho 1.3 | Khớp Udemy |
| --- | --- | --- | --- | --- |
| Giữ đầy đủ (hướng B) | IN_CART, ORDER, ORDER_ITEM, COUPON, PAYMENT | 28 | khoảng 30 | Khớp |
| Giữ tối giản | Chỉ PAYMENT gắn với ENROLLMENT, mua lẻ từng khóa bằng Buy Now | 24 | khoảng 24 | Khớp |
| Bỏ hẳn | Không có gì. Để nhất quán phải bỏ thêm CERTIFICATE, COURSE_QUESTION, QUESTION_REPLY và INSTRUCTOR_APPLICATION | 19 | khoảng 16 | Chỉ khớp khi bỏ thêm bốn thực thể trên |

### Lập luận ủng hộ việc bỏ (phía nhóm)

| # | Lập luận | Bằng chứng |
| --- | --- | --- |
| A1 | Đề không bắt buộc phải có thanh toán. Bỏ đi vẫn đủ mọi thành phần EERD bắt buộc và vẫn trên 15 bảng | Đề BTL1, bảng đếm ở trên |
| A2 | Đồ án Tổng hợp cùng đề tài đã để thanh toán và cấp chứng chỉ ngoài phạm vi. Bỏ mua bán thì hai môn dùng chung phân tích nghiệp vụ dễ hơn | Proposal Đồ án Tổng hợp, mục Out of scope: "Payments, live classes, issued certificates" |
| A3 | Logic tiền bạc là nơi dễ sai nhất khi cài ở BTL2 | Bài mẫu 9 điểm sai đúng ở hàm voucher, cập nhật giả để tính tổng đơn và số tiền giảm nhập tay |

### Lập luận ủng hộ việc giữ

| # | Lập luận | Bằng chứng |
| --- | --- | --- |
| K1 | 1.1 chọn Udemy làm hệ thống chính chính vì mô hình bán khóa. Bỏ mua bán thì lý do chọn hệ thống chính không còn đứng vững | Đoạn mở đầu 1.1: "an open marketplace where instructors sell individual courses to learners" |
| K2 | Bỏ mua bán mà vẫn giữ chứng chỉ và Q&A là mâu thuẫn với bằng chứng của chính nhóm, đúng lỗi "không nhất quán với hệ thống tham khảo" mà đề cấm | Hình 15 và [20]: khóa miễn phí trên Udemy không có chứng chỉ, không có Q&A |
| K3 | Đổi sang freeCodeCamp làm hệ thống chính không cứu được: freeCodeCamp không có giảng viên độc lập, nên INSTRUCTOR, TEACHES, đơn giảng viên, duyệt xuất bản và đánh giá khóa học đều mất cơ sở. 1.1 cũng phải viết lại vì freeCodeCamp mới có 6 hình | 1.1.3: bài học do nhân viên và cộng đồng viết, không phải giảng viên độc lập ([39], [43], [45]) |
| K4 | Phần phức tạp thật nằm ở giỏ hàng, đơn nhiều dòng và coupon. Bản tối giản bỏ đúng ba phần đó, nên trả lời được nỗi lo A3 mà vẫn giữ được K1, K2 | Note bài mẫu 9 điểm, mục Lỗi kéo sang BTL2 |
| K5 | Các ràng buộc có nguồn rõ nhất đều xoay quanh phân biệt có phí và miễn phí: chứng chỉ và Q&A chỉ cho khóa có phí, hoàn tiền trong 30 ngày, phải là premium instructor mới được bán, tổng chia doanh thu bằng 100% | Hình 10, 14, 15, 16, [3] |
| K6 | Bản tối giản là một phần có thật của Udemy, không phải tự chế | 1.1.1: học viên mua một khóa bằng Buy Now hoặc nhiều khóa qua giỏ ([16], [19]) |

**Lưu ý trung thực:** số lượng ràng buộc không phải lý do quyết định, vì cả ba phương án đều có trên 12 ứng viên. Lý do quyết định là K2 và K3: bỏ hẳn thì hoặc phải bỏ thêm bốn thực thể, hoặc phải viết lại 1.1.

**Câu nhóm cần trả lời để chốt:** nhóm có chấp nhận bỏ chứng chỉ và Q&A, hoặc viết lại 1.1 quanh freeCodeCamp không? Nếu không thì nên giữ ít nhất bản tối giản. Nếu có thì phương án bỏ hẳn vẫn qua được chỉ tiêu, chỉ mỏng hơn.

## Quan hệ, thành phần EERD và đếm bảng

Hướng B có 34 mối quan hệ, mỗi quan hệ một tên riêng, đủ mọi thành phần bắt buộc của EERD, và có 28 bảng được tính (mức tối thiểu là 15).

### Danh sách quan hệ

"Toàn phần" nghĩa là mọi thực thể ở phía đó bắt buộc tham gia, trên sơ đồ vẽ nét đôi.

| # | Quan hệ | Hai đầu | Tỉ số | Ghi chú |
| --- | --- | --- | --- | --- |
| 1 | (chuyên biệt hóa) | USER_ACCOUNT với LEARNER, INSTRUCTOR, ADMINISTRATOR | | Giao nhau (o), toàn phần |
| 2 | SUBMITS | INSTRUCTOR, INSTRUCTOR_APPLICATION | 1:N | Đơn toàn phần |
| 3 | DECIDES | ADMINISTRATOR, INSTRUCTOR_APPLICATION | 1:N | Đơn chưa duyệt thì chưa có admin |
| 4 | HAS_SUBCATEGORY | CATEGORY, CATEGORY | 1:N | Đệ quy, vai trò ParentCategory phía 1, Subcategory phía N |
| 5 | CLASSIFIES | CATEGORY, COURSE | 1:N | COURSE toàn phần |
| 6 | TEACHES | INSTRUCTOR, COURSE | N:M | COURSE toàn phần, có thuộc tính |
| 7 | HAS_MODULE | COURSE, MODULE | 1:N | Định danh |
| 8 | HAS_LESSON | MODULE, LESSON | 1:N | Định danh |
| 9 | HAS_QUIZ | MODULE, QUIZ | 1:N | QUIZ toàn phần |
| 10 | HAS_QUESTION | QUIZ, QUIZ_QUESTION | 1:N | Định danh |
| 11 | HAS_OPTION | QUIZ_QUESTION, ANSWER_OPTION | 1:N | Định danh |
| 12 | UNDERGOES | COURSE, PUBLICATION_REVIEW | 1:N | PUBLICATION_REVIEW toàn phần |
| 13 | EVALUATES | ADMINISTRATOR, PUBLICATION_REVIEW | 1:N | Lần gửi chưa xử lý thì chưa có admin |
| 14 | OFFERS | COURSE, COUPON | 1:N | Định danh |
| 15 | CREATES | INSTRUCTOR, COUPON | 1:N | COUPON toàn phần |
| 16 | IN_CART | LEARNER, COURSE | N:M | Có thuộc tính AddedAt |
| 17 | PLACES | LEARNER, ORDER | 1:N | ORDER toàn phần |
| 18 | CONTAINS | ORDER, ORDER_ITEM | 1:N | Định danh |
| 19 | PURCHASES | COURSE, ORDER_ITEM | 1:N | ORDER_ITEM toàn phần |
| 20 | REDEEMS | COUPON, ORDER_ITEM | 1:N | Cả hai phía không bắt buộc |
| 21 | SETTLES | ORDER, PAYMENT | 1:N | PAYMENT toàn phần |
| 22 | ENROLLS | LEARNER, ENROLLMENT | 1:N | ENROLLMENT toàn phần |
| 23 | GRANTS | COURSE, ENROLLMENT | 1:N | ENROLLMENT toàn phần |
| 24 | ACTIVATES | ORDER_ITEM, ENROLLMENT | 1:1 | Cả hai phía không bắt buộc, vì khóa miễn phí không có dòng đơn |
| 25 | LESSON_PROGRESS | ENROLLMENT, LESSON | N:M | Có thuộc tính |
| 26 | TAKES | ENROLLMENT, QUIZ_ATTEMPT | 1:N | QUIZ_ATTEMPT toàn phần |
| 27 | ATTEMPT_OF | QUIZ, QUIZ_ATTEMPT | 1:N | QUIZ_ATTEMPT toàn phần |
| 28 | SELECTS | QUIZ_ATTEMPT, ANSWER_OPTION | N:M | Không có thuộc tính |
| 29 | ASKS | ENROLLMENT, COURSE_QUESTION | 1:N | COURSE_QUESTION toàn phần |
| 30 | CONCERNS | LESSON, COURSE_QUESTION | 1:N | Câu hỏi không bắt buộc gắn bài học |
| 31 | HAS_REPLY | COURSE_QUESTION, QUESTION_REPLY | 1:N | Định danh |
| 32 | WRITES | USER_ACCOUNT, QUESTION_REPLY | 1:N | QUESTION_REPLY toàn phần |
| 33 | RATES | ENROLLMENT, COURSE_REVIEW | 1:1 | COURSE_REVIEW toàn phần |
| 34 | EARNS | ENROLLMENT, CERTIFICATE | 1:1 | CERTIFICATE toàn phần |

### Thành phần bắt buộc của EERD

| Thành phần | Có ở đâu |
| --- | --- |
| Thực thể yếu và quan hệ định danh | MODULE, LESSON, QUIZ_QUESTION, ANSWER_OPTION, ORDER_ITEM, COUPON, QUESTION_REPLY |
| Lớp cha và lớp con | USER_ACCOUNT với LEARNER, INSTRUCTOR, ADMINISTRATOR |
| Thuộc tính đa trị | COURSE.LearningOutcome, COURSE.Requirement |
| Thuộc tính dẫn xuất | Age, IsPremium, AverageRating, TotalAmount, ProgressPercentage, Score, Passed |
| Thuộc tính phức hợp | USER_ACCOUNT.FullName |
| Quan hệ 1:1 | ACTIVATES, RATES, EARNS |
| Quan hệ 1:N | Phần lớn các quan hệ còn lại |
| Quan hệ N:M | TEACHES, IN_CART, LESSON_PROGRESS, SELECTS |
| Quan hệ đệ quy | HAS_SUBCATEGORY |
| Union type, quan hệ bậc ba (tùy chọn) | Không dùng. Slide 51 khuyên tránh union type, nghiệp vụ Udemy không có chỗ cần quan hệ bậc ba thật sự. Bài mẫu không có vẫn 9 điểm |

### Đếm bảng theo luật của đề

| Nguồn bảng | Bảng | Được tính | Vì sao |
| --- | --- | --- | --- |
| Thực thể mạnh | 13 | 13 | Tính vô điều kiện |
| Lớp con | 3 | 3 | Cả ba đều có thuộc tính riêng và quan hệ riêng |
| Thực thể yếu | 7 | 7 | Là thực thể, không thuộc nhóm bị hạn chế |
| Quan hệ N:M | 4 | 4 | Tính vô điều kiện |
| Thuộc tính đa trị | 2 | 1 | Luật chỉ tính một lần |
| Quan hệ 1:1 và 1:N | 0 | 0 | Ánh xạ thành khóa ngoại, không tách bảng |
| **Tổng** | **29** | **28** | Dư 13 bảng so với mức 15 |
