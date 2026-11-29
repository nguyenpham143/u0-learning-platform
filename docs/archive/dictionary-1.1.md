# Dictionary 1.1: hình và thuật ngữ

Cập nhật 3/10/2026. Bản trực tuyến để comment: https://claude.ai/code/artifact/2f044be5-d466-46d3-927f-bd470e724511 (cùng tài liệu với dictionary 1.2 ở file `dictionary-1.2-huong-B.md`). Bản nháp 1.1 nằm ở https://claude.ai/code/artifact/534dd484-5604-403a-b393-53cfe43f7e80.

## Từng hình dùng để làm gì

Cả 25 hình trong bản nháp 1.1 đều chỉ được về ít nhất một thành phần của hướng B. Khi thầy hỏi "hình này để làm gì", người thuyết trình đọc cột cuối.

| Hình | Hệ thống | Hình cho thấy | Dẫn tới thiết kế |
| --- | --- | --- | --- |
| 1 | Udemy | Trang chủ khi chưa đăng nhập: tìm kiếm, danh mục, nút Teach on Udemy, giỏ hàng | Vai Visitor trong 1.2.1 |
| 2 | Udemy | Trang danh mục con Web Development, bộ lọc theo điểm, thời lượng, cấp độ, ngôn ngữ, giá | CATEGORY nhiều cấp. COURSE.Level, Language, ListPrice, AverageRating |
| 3 | Udemy | Kết quả tìm "sql" với đầy đủ bộ lọc | Chức năng tìm kiếm và lọc trong 1.2.1 |
| 4 | Udemy | Đầu trang khóa học: đường dẫn danh mục, tiêu đề, giảng viên, ngôn ngữ, điểm, số học viên | COURSE.Title, Subtitle, Language. AverageRating dẫn xuất. Quan hệ CLASSIFIES |
| 5 | Udemy | Danh sách "What you'll learn" gồm 8 mục tiêu | Thuộc tính đa trị COURSE.LearningOutcome. Ràng buộc ít nhất 4 mục tiêu khi gửi duyệt |
| 6 | Udemy | Danh sách "Requirements" dạng văn bản | Thuộc tính đa trị COURSE.Requirement. Lý do bỏ quan hệ khóa tiên quyết |
| 7 | Udemy | Nội dung khóa: 45 phần, 374 bài, bài có nhãn Preview | MODULE và LESSON là thực thể yếu. LESSON.DurationMinutes, DisplayOrder, IsPreview |
| 8 | Udemy | Khối giảng viên: headline, điểm, số học viên, số khóa | INSTRUCTOR.Headline. Quan hệ TEACHES |
| 9 | Udemy | Trang Teach on Udemy, khách nào cũng đăng ký dạy được | Chuyên biệt hóa giao nhau: một tài khoản vừa học vừa dạy |
| 10 | Udemy | Chia doanh thu đồng giảng viên, tổng 100% | TEACHES.IsOwner, RevenueShare. Ràng buộc tổng bằng 100% |
| 11 | Udemy | Quy trình duyệt chất lượng với bốn trạng thái | PUBLICATION_REVIEW. Các giá trị của COURSE.Status |
| 12 | Udemy | Câu hỏi quiz Multiple Choice hoặc Multiple Selection, tối đa 15 lựa chọn | QUIZ_QUESTION.QuestionType, ANSWER_OPTION, quan hệ SELECTS. Ràng buộc tối đa 15 lựa chọn |
| 13 | Udemy | Coupon của giảng viên: tối đa 3 mã mỗi khóa mỗi tháng, bốn loại | COUPON (thực thể yếu) và các ràng buộc coupon |
| 14 | Udemy | Chính sách hoàn tiền trong 30 ngày | ORDER_ITEM.RefundStatus, RefundRequestedAt. ENROLLMENT.Status có Refunded |
| 15 | Udemy | Khóa miễn phí không có chứng chỉ, không có Q&A | Ràng buộc chứng chỉ và Q&A chỉ cho khóa có phí. Lập luận K2 trong mục Phản biện của dictionary 1.2 |
| 16 | Udemy | Chứng chỉ chỉ cấp cho khóa có phí, sau khi mọi mục hoàn thành | CERTIFICATE và điều kiện cấp. Lý do bỏ IsRequired |
| 17 | Coursera | Trang khóa học công khai: nhà cung cấp, giảng viên, số module, điểm, cấp độ | Xác nhận cấu trúc khóa theo module |
| 18 | Coursera | Danh sách module, mỗi module có video, bài đọc, bài kiểm tra | Tên thực thể MODULE. Quan hệ HAS_LESSON và HAS_QUIZ |
| 19 | Coursera | Bài kiểm tra có điểm đạt thường 80%, giới hạn thời gian, giới hạn lượt ở khóa riêng | QUIZ.MaxAttempts (mượn Coursera). Phần "đạt quiz mới có chứng chỉ" |
| 20 | freeCodeCamp | Trang Learn, phải đăng nhập mới lưu được tiến độ | Tiến độ gắn với người học có tài khoản, qua ENROLLMENT |
| 21 | freeCodeCamp | Chương trình học với "X of Y steps complete" | ProgressPercentage là thuộc tính dẫn xuất. Quan hệ LESSON_PROGRESS |
| 22 | freeCodeCamp | Quiz phải đúng ít nhất 18 trên 20 câu | Score và Passed dẫn xuất, điểm đạt tính theo số câu đúng |
| 23 | freeCodeCamp | Điều kiện nhận chứng chỉ, chứng chỉ có đường dẫn xác minh công khai | CERTIFICATE.VerificationCode là khóa thứ hai |
| 24 | freeCodeCamp | Diễn đàn hỏi đáp, mỗi chủ đề gắn với một bài cụ thể | Quan hệ CONCERNS giữa COURSE_QUESTION và LESSON |
| 25 | freeCodeCamp | Trang quyên góp, nền tảng hoàn toàn miễn phí | Bằng chứng cho mục Phản biện (A1, K3) của dictionary 1.2 |

### Dòng cần sửa trong bảng truy vết 1.1.4 cho khớp hướng B

| Dòng | Đang ghi | Sửa thành |
| --- | --- | --- |
| 4 | TEACHES with IsLead; add RevenueSharePercent | TEACHES with IsOwner and RevenueShare |
| 9 | Proposed CURRICULUM_ITEM superclass | MODULE (weak), LESSON (weak), QUIZ; no superclass |
| 12 | QUIZ_QUESTION, ANSWER_OPTION, ANSWER_SELECTION | QUIZ_QUESTION, ANSWER_OPTION, relationship SELECTS |
| 13 | QUIZ.PassingScore, MaxAttempts, TimeLimitMinutes, IsRequired | QUIZ.QuizType, PassingScore, TimeLimitMinutes, MaxAttempts |
| 21 | QUESTION_REPLY.IsAccepted | QUESTION_REPLY.IsTopAnswer |

## Thuật ngữ

Báo cáo viết bằng tiếng Anh và dùng đúng tên gọi của từng nền tảng. Bảng dưới đây giải nghĩa từng thuật ngữ và cho biết nó ứng với thành phần nào trong thiết kế.

### Thuật ngữ của các nền tảng

| Thuật ngữ | Nền tảng | Nghĩa | Trong thiết kế |
| --- | --- | --- | --- |
| Marketplace | Udemy | Chợ khóa học: giảng viên độc lập đăng bán, Udemy thu tiền rồi chia lại | Lý do chọn Udemy làm hệ thống chính |
| Course owner | Udemy | Người tạo khóa, luôn có toàn quyền và không bị gỡ khỏi khóa | TEACHES.IsOwner |
| Co-instructor | Udemy | Giảng viên được mời dạy cùng, có thể được chia doanh thu | Một dòng TEACHES với IsOwner = false |
| Teaching assistant | Udemy | Đồng giảng viên ẩn, chỉ trả lời Q&A | Một dòng TEACHES với IsVisible = false |
| Premium instructor | Udemy | Giảng viên đã được duyệt để bán khóa có phí | INSTRUCTOR_APPLICATION đã duyệt, INSTRUCTOR.IsPremium |
| Revenue share | Udemy | Tỷ lệ doanh thu mỗi giảng viên nhận, tổng 100% mỗi khóa | TEACHES.RevenueShare |
| Quality Review | Udemy | Nhóm của Udemy duyệt khóa trước khi lên sàn | PUBLICATION_REVIEW, ADMINISTRATOR |
| Live, In Review, Submitted for Review, Needs Fixes | Udemy | Các trạng thái duyệt của một khóa | Giá trị của COURSE.Status và PUBLICATION_REVIEW.Decision |
| Section | Udemy | Một phần của khóa, chứa các bài theo thứ tự | MODULE |
| Lecture | Udemy | Bài giảng video hoặc bài viết | LESSON |
| Curriculum item | Udemy | Mọi thứ nằm trong một section: lecture, quiz, practice test | LESSON và QUIZ |
| Free preview | Udemy | Bài giảng khách xem được trước khi mua | LESSON.IsPreview |
| Quiz | Udemy | Bài tự kiểm tra, không có điểm đạt | QUIZ với QuizType = Quiz |
| Practice test | Udemy | Bài thi thử có giới hạn thời gian và điểm đạt | QUIZ với QuizType = Practice Test |
| Multiple Choice, Multiple Selection | Udemy | Một đáp án đúng, hoặc nhiều đáp án đúng | QUIZ_QUESTION.QuestionType |
| Coupon | Udemy | Mã giảm giá giảng viên tạo cho khóa của mình | COUPON |
| Best price, Custom price, Free Open, Free Targeted | Udemy | Bốn loại coupon, khác nhau về giá, hạn dùng và số lượt | COUPON.CouponType, EndDate, MaxRedemptions |
| Buy Now | Udemy | Mua ngay một khóa, không qua giỏ | Một ORDER có một ORDER_ITEM. Cơ sở của phương án tối giản |
| Refund | Udemy | Hoàn tiền từng khóa trong 30 ngày | ORDER_ITEM.RefundStatus, RefundRequestedAt |
| Free course | Udemy | Khóa không đặt giá, không có chứng chỉ và Q&A | COURSE.ListPrice = 0 |
| Certificate of completion | Udemy | Chứng chỉ hoàn thành, không phải bằng cấp có kiểm định | CERTIFICATE |
| Q&A, Top answer | Udemy | Hỏi đáp trong khóa, giảng viên chọn một câu trả lời hay nhất | COURSE_QUESTION, QUESTION_REPLY.IsTopAnswer |
| Headline | Udemy | Một dòng giới thiệu ngắn dưới tên giảng viên | INSTRUCTOR.Headline |
| Module | Coursera | Đơn vị nhóm bài học trong một khóa | Tên thực thể MODULE |
| Graded assignment, passing grade | Coursera | Bài kiểm tra có điểm và ngưỡng đạt | QUIZ.PassingScore |
| Certification | freeCodeCamp | Chứng chỉ cấp cao nhất, gồm nhiều module và bài thi | So sánh với CERTIFICATE |
| Challenge | freeCodeCamp | Một bài học nhỏ trong chương trình | Tương đương LESSON |
| Supporter | freeCodeCamp | Người quyên góp, chỉ nhận huy hiệu chứ không nhận thêm nội dung | Không mô hình hóa, dùng trong phản biện |

### Thuật ngữ thiết kế dùng trong dictionary

| Thuật ngữ | Nghĩa |
| --- | --- |
| Khóa thứ hai | Một thuộc tính khác cũng xác định duy nhất thực thể, ví dụ Email. Trên EERD cũng gạch chân |
| Khóa riêng phần | Khóa của thực thể yếu, chỉ duy nhất trong phạm vi một chủ sở hữu, ví dụ ModuleNo trong một COURSE. Trên EERD gạch chân nét đứt |
| Tham gia toàn phần | Mọi thực thể ở một phía bắt buộc phải có quan hệ. Trên EERD vẽ nét đôi |
| Chuyên biệt hóa giao nhau | Một thực thể có thể thuộc nhiều lớp con cùng lúc. Trên EERD là vòng tròn chữ o |
| Thuộc tính dẫn xuất | Giá trị tính được từ dữ liệu khác, ví dụ Age từ DateOfBirth. Trên EERD là ellipse nét đứt |
| Mượn Coursera | Quy tắc Udemy không có, nhóm lấy từ Coursera và phải nói rõ khi thuyết trình |
