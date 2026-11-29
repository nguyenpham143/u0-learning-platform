# Hệ thống tham khảo cho đề tài "Nền tảng học trực tuyến"

Tài liệu này phục vụ mục 1.1 (ứng dụng thực tế tham khảo) và mục 1.2 (mô tả hệ thống đề xuất) của Bài tập lớn 1 môn Hệ cơ sở dữ liệu. Ba hệ thống được khảo sát là Udemy (ứng viên chính, mô hình chợ khóa học), Coursera (tham khảo phụ cho bài kiểm tra có điểm, hạn nộp và chứng chỉ) và Unica (bối cảnh Việt Nam).

**Ngày truy cập tất cả nguồn: 2026-09-30.** Mọi nhận định đều kèm liên kết tới trang của chính nền tảng đó. Những điểm không tìm được nguồn chính thức được đánh dấu rõ là **CHƯA XÁC MINH**.

**Ghi chú về cách đọc nguồn.** Trang support.udemy.com trả về lỗi 403 khi tải trực tiếp bằng công cụ, nên nội dung bài viết được đọc qua API Help Center của chính tên miền đó (support.udemy.com/api/v2/help_center), API này trả về đúng bài viết gốc kèm ngày cập nhật; liên kết trích dẫn bên dưới là địa chỉ bài viết gốc. Trung tâm trợ giúp học viên của Coursera hiện nằm ở coursera.support (các liên kết cũ learner.coursera.help chuyển hướng về đây), trang này chỉ hiển thị nội dung sau khi chạy JavaScript nên được đọc bằng trình duyệt. Điều khoản của Udemy được đọc bằng trình duyệt ở giao diện tiếng Việt; chính Udemy ghi rằng bản tiếng Anh được ưu tiên khi có mâu thuẫn ([Udemy Instructor Terms, mục 9.2](https://www.udemy.com/terms/instructor/)).

**Bối cảnh doanh nghiệp.** Trang giới thiệu của Coursera ghi rằng Coursera gần đây đã kết hợp với Udemy ([Coursera About](https://www.coursera.org/about)). Tại ngày truy cập, hai nền tảng vẫn có website, trung tâm trợ giúp và chính sách riêng, nên tài liệu này xét chúng như hai hệ thống độc lập.

## 1. Tóm tắt các quy tắc quan trọng cho thiết kế cơ sở dữ liệu

| Chủ đề | Udemy | Coursera | Unica |
|---|---|---|---|
| Ai được đánh giá khóa học | Học viên đã ghi danh, được đánh giá ngay "sau khi bắt đầu khóa học", có thể sửa hoặc xóa bất kỳ lúc nào ([nguồn](https://support.udemy.com/hc/en-us/articles/229234267-How-to-Leave-and-Edit-a-Course-Rating)) | Người đang học khóa đó, chấm 1 đến 5 sao, nhận xét không bắt buộc ([nguồn](https://www.coursera.support/s/article/learner-000001479?language=en_US)) | "Học viên khi tham gia khóa học" có quyền đánh giá ([nguồn](https://unica.vn/dieu-khoan-dich-vu.html)) |
| Mức tiến độ tối thiểu để đánh giá | Không có ngưỡng phần trăm; hệ thống nhắc đánh giá ba lần (đầu, giữa, cuối khóa) | CHƯA XÁC MINH (không tìm thấy quy định) | CHƯA XÁC MINH |
| Thang điểm đánh giá | 1 đến 5 sao, cho phép nửa sao với mức trên 1 sao | 1 đến 5 sao | Hiển thị điểm trung bình dạng 4.8 và số lượt đánh giá (quan sát trên trang khóa học) |
| Điều kiện nhận chứng chỉ | Chỉ khóa trả phí; mọi mục trong chương trình phải được đánh dấu hoàn thành ([nguồn](https://support.udemy.com/hc/en-us/articles/14291607637015-Certificates-of-Completion-Frequently-Asked-Questions)) | Xác minh tên, đạt tất cả bài đánh giá bắt buộc, đã trả phí hoặc được hỗ trợ tài chính ([nguồn](https://www.coursera.support/s/article/learner-000001268?language=en_US)) | Hoàn thành 100% khóa học và bài trắc nghiệm cuối khóa nếu có ([nguồn](https://help.unica.vn/chung-nhan-hoan-thanh-khoa-hoc.html)); một trang khác ghi 90% |
| Hạn nộp bài | Không tìm thấy khái niệm hạn nộp; học viên có quyền truy cập trọn đời | Lịch cá nhân hóa; trễ hạn không trừ điểm ở khóa công khai; tự động đặt lại hạn khi trễ hai hạn liên tiếp hoặc trễ một hạn hai tuần ([nguồn](https://www.coursera.support/s/article/learner-000001570?language=en_US)) | Không tìm thấy khái niệm hạn nộp |
| Hoàn tiền | Trong 30 ngày với khóa đủ điều kiện, có thể từ chối khi đã xem hoặc tải nhiều nội dung ([nguồn](https://support.udemy.com/hc/en-us/articles/360050856093-Udemy-s-refund-policy)) | Khóa lẻ: hủy trong 7 ngày và chưa nhận chứng chỉ; Coursera Plus năm: 14 ngày ([nguồn](https://www.coursera.support/s/article/learner-000001562?language=en_US)) | Trong 7 ngày, học chưa quá 30%, thanh toán trực tiếp qua Unica ([nguồn](https://unica.vn/dieu-khoan-dich-vu.html)) |
| Độ sâu danh mục | 3 cấp: Category, Subcategory, Topic (quan sát trên breadcrumb) | 2 cấp: lĩnh vực và lĩnh vực con trong đường dẫn /browse | 2 cấp danh mục cộng thẻ (tag) |
| Số lần làm quiz | Quiz tự đánh giá, không tìm thấy giới hạn; practice test làm lại không giới hạn ([nguồn](https://support.udemy.com/hc/en-us/articles/10985362294551-Taking-Practice-Tests)) | Đa số không giới hạn, tính điểm cao nhất hoặc lần gần nhất; khóa riêng tư có thể giới hạn ([nguồn](https://www.coursera.support/s/article/learner-000001563?language=en_US)) | CHƯA XÁC MINH |
| Điểm đạt quiz | Quiz không có điểm đạt; practice test có điểm tối thiểu do giảng viên đặt ([nguồn](https://support.udemy.com/hc/en-us/articles/1500006547442-How-to-create-practice-tests-or-practice-test-courses)) | Đa số yêu cầu từ 80% trở lên | CHƯA XÁC MINH |

## 2. Udemy

### 2.1. Tên, liên kết, mô hình kinh doanh và tác nhân

Tên hệ thống là **Udemy**, địa chỉ [https://www.udemy.com](https://www.udemy.com). Udemy vận hành theo mô hình chợ khóa học: giảng viên tạo và đăng khóa học, học viên trả tiền cho Udemy, Udemy chia doanh thu cho giảng viên. Giảng viên ký hợp đồng trực tiếp với Udemy, Inc. và **không có quan hệ hợp đồng trực tiếp với học viên** ([Instructor Terms, mục mở đầu và 3.3](https://www.udemy.com/terms/instructor/)). Khi ghi danh, học viên nhận giấy phép xem nội dung từ Udemy (Udemy là bên cấp phép, nội dung được cấp phép chứ không bán đứt), thường là giấy phép truy cập trọn đời, trừ khi nội dung bị vô hiệu vì lý do pháp lý hoặc chính sách; giấy phép trọn đời không áp dụng cho ghi danh qua gói thuê bao ([Terms of Use, mục 2](https://www.udemy.com/terms/terms-of-use/), cập nhật ngày 31/07/2026). Học viên và giảng viên phải đủ 18 tuổi để tạo tài khoản ([Terms of Use](https://www.udemy.com/terms/terms-of-use/)).

Ai cũng có thể tạo khóa miễn phí; muốn bán khóa có phí thì phải trở thành **premium instructor**, việc này miễn phí và thường xong trong 2 ngày làm việc ([How to become a Premium Instructor](https://support.udemy.com/hc/en-us/articles/229604948-How-to-become-a-Premium-Instructor)). Không có phí tạo và lưu trữ khóa học ([Instructor revenue share](https://support.udemy.com/hc/en-us/articles/229605008-Instructor-revenue-share)).

Bảng chia doanh thu cho khóa học bán lẻ (tính trên Net Amount, tức số tiền học viên trả trừ thuế và phí, ví dụ phí 30% của Apple hoặc Google):

| Nguồn bán | Giảng viên nhận | Nguồn |
|---|---|---|
| Học viên mua qua coupon hoặc referral link của giảng viên | 97% | [Instructor revenue share](https://support.udemy.com/hc/en-us/articles/229605008-Instructor-revenue-share), [Instructor Terms 5.2](https://www.udemy.com/terms/instructor/) |
| Các giao dịch còn lại (học viên tự tìm, quảng cáo của Udemy) | 37% | [Instructor revenue share](https://support.udemy.com/hc/en-us/articles/229605008-Instructor-revenue-share), [Instructor Terms 5.1](https://www.udemy.com/terms/instructor/) |
| Dịch vụ huấn luyện (coaching) | 80% | [Instructor Terms 5.1](https://www.udemy.com/terms/instructor/) |

Theo Instructor Terms, trước khi tính Net Amount, Udemy trừ thuế giao dịch, phí nền tảng di động, **phí dịch vụ và xử lý 3%** (4% tại Nhật) cho giao dịch không qua di động. Udemy trả tiền cho giảng viên bằng USD trong vòng 45 ngày kể từ cuối tháng, với điều kiện số tiền đạt tối thiểu 25 USD; giảng viên không nhận doanh thu từ giao dịch đã hoàn tiền, và nếu đã trả rồi thì Udemy khấu trừ vào kỳ sau ([Instructor Terms 5.1, 5.3, 5.4](https://www.udemy.com/terms/instructor/)).

Các tác nhân tìm thấy trong nguồn:

| Tác nhân | Vai trò | Nguồn |
|---|---|---|
| Học viên (learner) | Tìm, mua, học khóa học; đánh giá; đặt câu hỏi Q&A; yêu cầu hoàn tiền | [Terms of Use](https://www.udemy.com/terms/terms-of-use/) |
| Giảng viên sở hữu khóa (course owner) | Người tạo khóa, luôn có quyền Manage, không thể bị gỡ khỏi khóa | [Co-instructors](https://support.udemy.com/hc/en-us/articles/229604308-Instructors-How-to-Add-Co-instructors-And-Teaching-Assistants-And-Manage-Course-Permissions) |
| Đồng giảng viên (co-instructor) | Được mời qua email, có các quyền Visible, Manage, Captions, Performance, Q&A, Reviews, Assignments, Revenue Report | như trên |
| Trợ giảng (teaching assistant) | Đồng giảng viên không hiển thị nhưng có quyền Q&A, được gắn nhãn Teaching Assistant khi trả lời | như trên |
| Nhóm Quality Review của Udemy | Duyệt khóa trước khi xuất bản | [Quality Review Process](https://support.udemy.com/hc/en-us/articles/229605348-Udemy-s-Quality-Review-Process) |
| Tổ chức doanh nghiệp (Udemy Business) | Mua gói cho nhân viên; giảng viên có thể nhận doanh thu từ chương trình này | [Udemy Business and subscription revenue](https://support.udemy.com/hc/en-us/articles/115013221767-How-do-I-earn-revenue-from-Udemy-Business-and-subscription-plans) (chỉ đọc tiêu đề, chi tiết CHƯA XÁC MINH) |

### 2.2. Dữ liệu trên trang giới thiệu khóa học (course landing page)

Theo trợ giúp của Udemy, trang giới thiệu gồm tiêu đề, phụ đề, tóm tắt, tiểu sử giảng viên và mục tiêu khóa học ([Course landing page rules](https://support.udemy.com/hc/en-us/articles/229233007-Course-landing-page-Rules-and-guidelines)); học viên xem được các mục "What you'll learn", "Requirements", "Description", "Featured review", "Course content", "Instructor" và "Student feedback" ([How to preview and compare courses](https://support.udemy.com/hc/en-us/articles/229231027-How-to-preview-and-compare-courses)). Điểm trung bình **không phải trung bình cộng trọn đời** mà được tính có xét số lượt, độ mới và khả năng gian lận của các đánh giá (cùng nguồn). Mục "Intended learners" yêu cầu ít nhất 4 mục tiêu học tập, hiển thị ở "What you'll learn" ([Intended Learners](https://support.udemy.com/hc/en-us/articles/229604888-Add-Descriptions-for-your-Intended-Learners)). Phần Basic info gồm ngôn ngữ, cấp độ (beginner, intermediate, expert, all levels), danh mục và danh mục con ([Basic Info](https://support.udemy.com/hc/en-us/articles/360060625813-How-to-Enter-The-Basic-Info-For-a-Course)).

Bảng dưới đối chiếu với một trang thật: [The Complete Full-Stack Web Development Bootcamp](https://www.udemy.com/course/the-complete-web-development-bootcamp/), tải ngày 2026-09-30 (số liệu thay đổi theo thời gian).

| Thuộc tính | Giá trị quan sát | Gợi ý thuộc tính EERD |
|---|---|---|
| Tiêu đề | The Complete Full-Stack Web Development Bootcamp | KhoaHoc.TieuDe |
| Phụ đề | "Become a Full-Stack Web Developer with just ONE course..." | KhoaHoc.PhuDe |
| Nhãn | Bestseller | thuộc tính dẫn xuất hoặc bảng nhãn |
| Điểm trung bình, số lượt đánh giá | 4.7, 475,020 ratings | dẫn xuất từ DanhGia |
| Số học viên | 1,592,035 students | dẫn xuất từ GhiDanh |
| Breadcrumb | Development > Web Development > Web Development (topic) | DanhMuc 3 cấp |
| Giảng viên | Created by Dr. Angela Yu | quan hệ GiangDay |
| Cập nhật lần cuối | Last updated 11/2025 | KhoaHoc.NgayCapNhat |
| Ngôn ngữ | English, kèm phụ đề tự động nhiều ngôn ngữ | KhoaHoc.NgonNgu, PhuDe (đa trị) |
| What you'll learn | 8 mục | thuộc tính đa trị |
| Course content | 45 sections, 374 lectures, 61h 53m total length | Phan, BaiHoc, tổng thời lượng dẫn xuất |
| Bài học xem thử | nhãn "Preview" trên từng bài | BaiHoc.XemThu |
| Requirements | 3 mục | thuộc tính đa trị |
| Giá, giảm giá | Không có trong HTML tĩnh (tải động); Udemy ghi thời lượng video hiển thị ở khung Buy Now ([Calculating Course Length](https://support.udemy.com/hc/en-us/articles/229604328-Calculating-Course-Length)) | CHƯA XÁC MINH trên trang mẫu, cần chụp màn hình khi đăng nhập |

Cách tính thời lượng: bài article tính 1 phút cho mỗi 240 từ, bài video tính theo độ dài video, assignment chỉ cộng video trong phần hướng dẫn; practice test, quiz và coding exercise không được tính vào thời lượng ([Calculating Course Length](https://support.udemy.com/hc/en-us/articles/229604328-Calculating-Course-Length)).

### 2.3. Cấu trúc chương trình học

Khóa học chia thành các **section**, trong mỗi section có các **curriculum item** ([Create a quiz](https://support.udemy.com/hc/en-us/articles/229231627-Create-a-quiz-for-your-course) mô tả thao tác "Within a section, click + Curriculum item"). Các loại mục hợp lệ: Lecture (Video, Video & Slide Mashup, Article), In-course lab, Quiz, Coding exercise, Assignment, Practice test, Role Play ([Understanding Curriculum Items](https://support.udemy.com/hc/en-us/articles/229606188-Understanding-Curriculum-Items-for-Your-Course)). Practice test chỉ được thêm vào khóa trả phí (cùng nguồn).

Về xem thử: bài video đầu tiên tự động được xem thử; giảng viên chọn thêm bài sao cho đủ 10 phút video xem thử, bật "Free Preview" cho từng bài video; bài mashup không hỗ trợ xem thử ([Free Lecture Preview](https://support.udemy.com/hc/en-us/articles/229604168-Free-Lecture-Preview)).

Coding exercise hỗ trợ nhiều ngôn ngữ như C++, C#, Java, Python, Ruby, Swift, PHP; học viên chạy "Run tests" để kiểm tra và có thể Reset để làm lại ([Learning With Coding Exercises](https://support.udemy.com/hc/en-us/articles/229606768-Learning-With-Coding-Exercises)).

### 2.4. Quiz và practice test

Quiz trên Udemy dùng để **tự đánh giá**, có hai loại câu hỏi là Multiple Choice (một đáp án đúng) và Multiple Selection (nhiều đáp án đúng); mỗi câu có tối đa 15 lựa chọn, có thể kèm ảnh, giải thích và liên kết tới một "related lecture" hiện ra sau khi nộp ([Create a quiz for your course](https://support.udemy.com/hc/en-us/articles/229231627-Create-a-quiz-for-your-course), cập nhật 16/09/2026). Nguồn này **không nêu điểm đạt, giới hạn số lần làm hay giới hạn thời gian** cho quiz thường (CHƯA XÁC MINH là có tồn tại hay không).

Practice test khác quiz ở chỗ giảng viên đặt **thời gian làm bài**, **điểm tối thiểu để đạt** và tùy chọn xáo trộn câu hỏi; một khóa thường chỉ được xuất bản tối đa 2 practice test; khóa chỉ gồm practice test cần ít nhất 2 và tối đa 6 bài; practice test đã xuất bản không thể xóa mà chỉ được ẩn ([How to create practice tests](https://support.udemy.com/hc/en-us/articles/1500006547442-How-to-create-practice-tests-or-practice-test-courses)). Có hai chế độ: practice mode (không tính giờ, xem đáp án ngay) và exam mode (tính giờ, xem đáp án sau khi nộp); học viên bấm "Retake test" để làm lại **bao nhiêu lần tùy ý**, vẫn được nộp dù hết giờ ([Taking Practice Tests](https://support.udemy.com/hc/en-us/articles/10985362294551-Taking-Practice-Tests)). Chỉ học viên xem được câu trả lời và điểm của mình, giảng viên không xem được ([Practice Tests FAQ](https://support.udemy.com/hc/en-us/articles/231954647-Practice-Tests-Frequently-Asked-Questions)).

### 2.5. Assignment

Mỗi assignment có tiêu đề, mô tả, thời lượng ước tính (phút), hướng dẫn dạng video hoặc văn bản (tối đa 65K ký tự), tài nguyên tải về, **từ 1 đến 12 câu hỏi** và lời giải cho từng câu; ảnh học viên nộp phải nhỏ hơn 30 MB, định dạng JPG, PNG hoặc BMP ([How to create assignments](https://support.udemy.com/hc/en-us/articles/115008174307-How-to-create-assignments-for-your-course)). Giảng viên xem bài nộp ở mục Communication và đăng phản hồi (cùng nguồn).

Phía học viên: có thể lưu nháp, chọn chia sẻ bài để nhận góp ý từ bạn học, góp ý cho tối đa 3 bài của học viên khác; **bài đã nộp không thể nộp lại hay sửa**, không thể bỏ đánh dấu hoàn thành; giảng viên không bắt buộc phải phản hồi; assignment **không bắt buộc** để hoàn thành khóa và nhận chứng chỉ ([Assignments for learners](https://support.udemy.com/hc/en-us/articles/115000340668-Assignments-Apply-Your-Knowledge-and-Improve-the-Skills-You-ve-Learned-With-Udemy)). Không tìm thấy khái niệm **hạn nộp, nộp trễ hay chấm điểm** cho assignment trên Udemy.

### 2.6. Theo dõi tiến độ

Bài giảng tự động được đánh dấu hoàn thành khi học viên xem hết mọi phút của bài; học viên cũng có thể tự đánh dấu hoặc bỏ đánh dấu bằng ô vuông cạnh tên bài (trừ assignment) ([How to Mark or Unmark Lectures as Complete](https://support.udemy.com/hc/en-us/articles/229607188-How-to-Mark-or-Unmark-Lectures-as-Complete-on-a-Browser)). Không cần học theo thứ tự ([Certificates FAQ](https://support.udemy.com/hc/en-us/articles/14291607637015-Certificates-of-Completion-Frequently-Asked-Questions)). Tỷ lệ phần trăm hoàn thành hiển thị trên thẻ khóa học là **CHƯA XÁC MINH** qua bài trợ giúp; nên chụp màn hình trang My learning để làm bằng chứng.

### 2.7. Đánh giá khóa học

Học viên được đánh giá **sau khi bắt đầu khóa học**, luôn có thể sửa hoặc xóa; đánh giá từ trang My learning, từ nút "Leave a rating" trong trình phát, hoặc khi được nhắc ba lần (đầu, giữa, cuối khóa); chọn số sao (hỗ trợ nửa sao với mức trên 1 sao), viết nhận xét và trả lời thêm câu hỏi về thuộc tính khóa học; hiện không thể đánh giá trên ứng dụng di động ([How to Leave and Edit a Course Rating](https://support.udemy.com/hc/en-us/articles/229234267-How-to-Leave-and-Edit-a-Course-Rating), cập nhật 26/09/2026). Giảng viên có thể **trả lời công khai**; nếu học viên sửa đánh giá sau khi giảng viên trả lời thì phản hồi của giảng viên bị gỡ (cùng nguồn). Để trả lời, giảng viên cần quyền Reviews và phải ở trạng thái Visible ([Co-instructors](https://support.udemy.com/hc/en-us/articles/229604308-Instructors-How-to-Add-Co-instructors-And-Teaching-Assistants-And-Manage-Course-Permissions)). Udemy lọc đánh giá spam tự động và gỡ đánh giá vi phạm chính sách hoặc có được bằng cách không chính đáng ([Udemy review system guidelines](https://support.udemy.com/hc/en-us/articles/229605048-Udemy-review-system-guidelines)).

### 2.8. Chứng chỉ hoàn thành (certificate of completion)

Chỉ **khóa trả phí đã được duyệt** mới có chứng chỉ; khóa miễn phí (ghi danh sau 17/03/2020) và khóa chỉ gồm practice test không có chứng chỉ ([Certificates FAQ](https://support.udemy.com/hc/en-us/articles/14291607637015-Certificates-of-Completion-Frequently-Asked-Questions), cập nhật 29/09/2026). Điều kiện là **mọi curriculum item đều được đánh dấu hoàn thành**, không cần theo thứ tự; Role Play cũng phải hoàn thành (cùng nguồn). Ngày hoàn thành ghi trên chứng chỉ là **ngày hoàn thành lần đầu**, học lại không đổi ngày; số giờ ghi trên chứng chỉ bằng tổng giờ video và article tại lần hoàn thành gần nhất (cùng nguồn). Học viên ghi danh bằng coupon miễn phí, quà tặng hay Udemy credits vào khóa trả phí vẫn có đủ tính năng kể cả chứng chỉ ([The Free Course Experience](https://support.udemy.com/hc/en-us/articles/360040701614-The-Free-Course-Experience)); khóa được tặng thì chứng chỉ mang tên người nhận ([Certificates FAQ](https://support.udemy.com/hc/en-us/articles/14291607637015-Certificates-of-Completion-Frequently-Asked-Questions)). Chứng chỉ tải được dạng PDF hoặc JPG, có **URL riêng hiển thị ở góc trên bên phải** để chia sẻ; Udemy không phải tổ chức kiểm định nên chứng chỉ không dùng cho công nhận chính thức ([How to download your certificate](https://support.udemy.com/hc/en-us/articles/229603868-How-to-download-your-certificate-of-completion-on-a-browser)). Định dạng mã chứng chỉ trong URL là **CHƯA XÁC MINH** qua tài liệu chính thức.

Mâu thuẫn cần lưu ý: bài Certificates FAQ nói mọi mục phải hoàn thành, nhưng bài về assignment nói rõ assignment không cần hoàn thành vẫn nhận chứng chỉ ([Assignments for learners](https://support.udemy.com/hc/en-us/articles/115000340668-Assignments-Apply-Your-Knowledge-and-Improve-the-Skills-You-ve-Learned-With-Udemy)). Nhóm nên chọn một quy tắc và ghi rõ trong ràng buộc ngữ nghĩa.

### 2.9. Giá, coupon và hoàn tiền

**Bậc giá.** Giảng viên không tham gia Udemy Deals chọn một bậc giá làm giá niêm yết và khóa của họ không nằm trong các đợt giảm giá toàn sàn; giảng viên tham gia Deals chọn giá dự phòng, còn Udemy có thể tạo giá niêm yết riêng theo thị trường ([Pricing tiers](https://support.udemy.com/hc/en-us/articles/229605368-Instructors-Udemy-s-pricing-tiers-for-courses), cập nhật 28/09/2026). Ma trận giá chính thức ([Price Tier Matrix V3, ghi ngày 2024-10-01](https://s.udemycdn.com/support/Udemy+Price+Tier+Matrix-V3.pdf)) có 29 bậc:

| Tiền tệ | Bậc 1 | Bậc 29 | Giá sàn sau giảm giá |
|---|---|---|---|
| USD | 19.99 | 199.99 | 9.99 |
| VND | 399,000 | 2,499,000 | 199,000 |

Khóa chỉ được chuyển từ miễn phí sang trả phí **một lần**; đổi qua lại sau khi xuất bản sẽ khóa vĩnh viễn tính năng thông báo quảng bá; khóa bán có phí trên Udemy không được phát miễn phí ở nơi khác ([Set The Price](https://support.udemy.com/hc/en-us/articles/229605668-Instructors-How-to-Set-The-Price-of-Your-Course)). Mua lẻ là thanh toán một lần, có quyền truy cập trọn đời; ngoài ra có gói thuê bao Personal Plan ([Pricing Learner FAQ](https://support.udemy.com/hc/en-us/articles/229606248-Udemy-course-pricing-Learner-FAQ)).

**Coupon của giảng viên.** Mỗi khóa được tạo tối đa 3 coupon mỗi tháng; coupon hết hạn sẽ trở thành referral link; mã tùy chỉnh dài 6 đến 20 ký tự, chỉ gồm chữ in hoa, số, dấu chấm, gạch nối và gạch dưới, mỗi mã chỉ dùng một lần cho mỗi khóa; ngày bắt đầu không vượt quá tháng hiện tại (giờ PST); **coupon đã tạo không thể sửa hay xóa**, chỉ bật hoặc tắt ([Promote your course with coupons](https://support.udemy.com/hc/en-us/articles/229603968-Promote-your-course-with-coupons-and-referral-links), cập nhật 19/09/2026). Referral link ghi nhận doanh số nếu học viên mua trong 24 giờ sau khi bấm (cùng nguồn).

| Loại coupon | Mô tả | Hết hạn hoặc giới hạn |
|---|---|---|
| Current best price | Giá tốt nhất hiện tại | 5 ngày sau khi kích hoạt |
| Custom price | Giá giảng viên chọn trong khoảng cho phép | 31 ngày sau khi kích hoạt |
| Free: Open | Miễn phí cho tối đa 10 học viên, chỉ 1 coupon loại này mỗi tháng | 10 lượt dùng hoặc 5 ngày, tùy điều kiện nào đến trước |
| Free: Targeted | Miễn phí cho tối đa 100 học viên, chỉ 1 coupon loại này mỗi tháng | 100 lượt dùng hoặc 31 ngày, tùy điều kiện nào đến trước |

Coupon toàn sàn của Udemy tự áp dụng khi thanh toán; nếu nhập nhiều mã cho một khóa thì hệ thống áp mã giảm nhiều nhất; coupon không dùng được trên ứng dụng di động và coupon giảng viên không áp dụng cho gói thuê bao ([Udemy coupons FAQ](https://support.udemy.com/hc/en-us/articles/229231647-Udemy-coupons-FAQ), [Shopping cart FAQ](https://support.udemy.com/hc/en-us/articles/229233487-Shopping-cart-FAQ)). Giảng viên không được đặt coupon trên trang giới thiệu, trong announcement giáo dục, tin nhắn hay nội dung khóa (trừ Bonus Lecture) ([Coupons rules](https://support.udemy.com/hc/en-us/articles/229605888-Coupons-and-course-referral-links-Rules-and-guidelines)).

**Hoàn tiền (điều kiện chính xác).** Khóa đủ điều kiện được hoàn trong **30 ngày**; yêu cầu gửi sau thời hạn này không được xử lý vì Udemy trả tiền cho giảng viên sau 30 ngày ([Udemy's refund policy](https://support.udemy.com/hc/en-us/articles/360050856093-Udemy-s-refund-policy), cập nhật 29/09/2026). Udemy có quyền từ chối khi: học viên đã xem hoặc tải một lượng đáng kể nội dung; yêu cầu hoàn nhiều lần cho cùng một khóa; yêu cầu hoàn quá nhiều; tài khoản bị báo cáo, cấm hoặc bị khóa truy cập do vi phạm; bên thứ ba đã hoàn tiền; và **không hoàn tiền cho gói thuê bao** trừ khi luật yêu cầu (cùng nguồn). Một số phương thức chỉ được hoàn bằng Udemy credits: iOS, chuyển khoản ngân hàng hoặc tiền mặt, Boleto, Pix, Oxxo, Alfamart, Indomaret (cùng nguồn). Terms of Use bổ sung rằng sau 30 ngày vẫn có thể được hoàn nếu nội dung bị vô hiệu vì lý do pháp lý hoặc chính sách, hoặc khi có gian lận tài khoản; dịch vụ huấn luyện và voucher kỳ thi không được hoàn ([Terms of Use](https://www.udemy.com/terms/terms-of-use/)). Học viên yêu cầu từ trang Purchase history hoặc trình phát, chọn phương thức hoàn (tiền gốc hoặc credits), chọn lý do hoàn toàn phần hoặc một phần kèm mô tả; không gửi được trên ứng dụng di động ([How to refund a course](https://support.udemy.com/hc/en-us/articles/229604248-How-to-refund-a-course)). Hoàn một phần cũng áp dụng trong 30 ngày, ví dụ khi thấy giá giảm thấp hơn giá đã mua ([Partial refund requests](https://support.udemy.com/hc/en-us/articles/4423274572439-Partial-refund-requests), [Udemy coupons FAQ](https://support.udemy.com/hc/en-us/articles/229231647-Udemy-coupons-FAQ)).

### 2.10. Giảng viên, đồng giảng viên, Q&A và thông báo

**Hồ sơ.** Hồ sơ gồm tên, headline, biography, ảnh và cài đặt riêng tư; hồ sơ công khai của giảng viên xem được cả khi chưa đăng nhập ([Creating and editing your profile](https://support.udemy.com/hc/en-us/articles/115012221107-Creating-and-editing-your-profile)). Đơn đăng ký premium instructor yêu cầu tên cá nhân hoặc tên công ty, headline tối đa 60 ký tự, bio ngắn, ảnh đại diện, chương trình khuyến mãi tham gia và phương thức nhận tiền (PayPal, Payoneer, Tipalti, hoặc chuyển khoản trực tiếp tại Mỹ) ([Premium Instructor](https://support.udemy.com/hc/en-us/articles/229604948-How-to-become-a-Premium-Instructor)). Liên kết ngoài chỉ được đặt ở mục "Links" của hồ sơ ([Instructor Bio standards](https://support.udemy.com/hc/en-us/articles/229232447-Instructor-Bio-Quality-standards)).

**Đồng giảng viên và chia doanh thu.** Udemy **có** cho thêm đồng giảng viên và chia doanh thu: người sở hữu khóa hoặc người có quyền Manage đặt tỷ lệ chia; **chỉ đồng giảng viên là premium instructor mới nhận tỷ lệ lớn hơn 0%**; **tổng tỷ lệ của mọi giảng viên phải bằng 100%**; ai có tỷ lệ lớn hơn 0% tự động xem được Revenue Report ([Co-instructors](https://support.udemy.com/hc/en-us/articles/229604308-Instructors-How-to-Add-Co-instructors-And-Teaching-Assistants-And-Manage-Course-Permissions)). Phần của đồng giảng viên được trả từ phần doanh thu của giảng viên theo tỷ lệ đã đặt tại ngày mua ([Instructor Terms 3.2](https://www.udemy.com/terms/instructor/)). Chỉ chủ khóa phải xác minh danh tính và nộp video thử để khóa được xuất bản; chủ khóa không thể bị gỡ; lời mời có trạng thái chờ và có thể thu hồi ([Co-instructors](https://support.udemy.com/hc/en-us/articles/229604308-Instructors-How-to-Add-Co-instructors-And-Teaching-Assistants-And-Manage-Course-Permissions)). Udemy cấm lập quan hệ đồng giảng viên chỉ để khai thác công cụ marketing ([Co-instructor rules](https://support.udemy.com/hc/en-us/articles/229605728-Co-instructor-relationships-Rules-and-guidelines)).

**Q&A.** Học viên xem câu hỏi, đặt câu hỏi mới (cần tiêu đề hoặc tóm tắt), theo dõi phản hồi; giảng viên chọn "top answer" có biểu tượng ngôi sao và tạo Featured Questions; người hỏi, giảng viên hoặc trợ giảng có thể xóa bài; Q&A và tin nhắn không có ở khóa miễn phí; chỉ học viên đã ghi danh mới nhắn tin được cho giảng viên khóa trả phí ([How to Ask a Question](https://support.udemy.com/hc/en-us/articles/229233387-How-to-Ask-a-Question-About-a-Course-You-re-Taking)). Giảng viên phải ở trạng thái Visible mới trả lời Q&A ([Co-instructors](https://support.udemy.com/hc/en-us/articles/229604308-Instructors-How-to-Add-Co-instructors-And-Teaching-Assistants-And-Manage-Course-Permissions)).

**Thông báo.** Có hai loại: educational announcement (gửi email và đăng ở mục Announcement của khóa) và promotional email (gửi cho học viên đã ghi danh ít nhất một khóa trả phí của giảng viên); người gửi phải Visible và có quyền Manage; có thể lưu nháp ([Send Promotional Emails and Educational Announcements](https://support.udemy.com/hc/en-us/articles/229605788-Send-Promotional-Emails-and-Educational-Announcements)).

### 2.11. Danh mục

Giảng viên chọn **category** và **subcategory** ([Basic Info](https://support.udemy.com/hc/en-us/articles/360060625813-How-to-Enter-The-Basic-Info-For-a-Course)), sau đó chọn **tối đa 4 topic** và một topic đại diện; có thể đề xuất topic mới; topic được nhóm review duyệt và **bị khóa sau khi xuất bản**; khóa riêng tư không có topic ([Adding and Proposing Topics](https://support.udemy.com/hc/en-us/articles/115000371028-Adding-and-Proposing-Topics-for-Your-Course)). Breadcrumb trên trang mẫu cho thấy ba cấp với ba kiểu đường dẫn khác nhau: /courses/development, /courses/development/web-development và /topic/web-development ([trang khóa học mẫu](https://www.udemy.com/course/the-complete-web-development-bootcamp/)). Như vậy danh mục là cây hai cấp cố định (Category, Subcategory), còn Topic là tầng thứ ba có quan hệ nhiều nhiều với khóa học (một khóa tối đa 4 topic).

### 2.12. Wishlist, giỏ hàng và đơn hàng

Wishlist lưu khóa để mua sau, **không áp dụng cho khóa miễn phí**, xem ở tab Wishlist của My learning ([Add a course to your wishlist](https://support.udemy.com/hc/en-us/articles/229603748-Add-a-course-to-your-wishlist)). Giỏ hàng chứa **tối đa 50 khóa**, áp dụng không giới hạn số coupon; khóa nằm trong giỏ 30 ngày mà chưa mua sẽ chuyển sang danh sách "Saved for Later"; có thể mua một khóa bằng "Buy Now" mà không qua giỏ ([Shopping cart FAQ](https://support.udemy.com/hc/en-us/articles/229233487-Shopping-cart-FAQ)). Các thao tác trong giỏ gồm Save for Later, Move to Wishlist, Move to Cart, Remove và Checkout ([Using the shopping cart](https://support.udemy.com/hc/en-us/articles/229233447-Using-the-shopping-art)). Đơn hàng xem ở Purchase history; nếu mua theo giỏ thì một giao dịch chứa nhiều khóa và hoàn tiền được yêu cầu **theo từng khóa** trong giao dịch ([How to refund a course](https://support.udemy.com/hc/en-us/articles/229604248-How-to-refund-a-course)). Điều này gợi ý tách DonHang và ChiTietDonHang.

### 2.13. Điều kiện xuất bản khóa học và giới hạn của khóa miễn phí

Danh sách tối thiểu để xuất bản ([Udemy course quality checklist](https://support.udemy.com/hc/en-us/articles/229604988-Udemy-course-quality-checklist), [Calculating Course Length](https://support.udemy.com/hc/en-us/articles/229604328-Calculating-Course-Length)):

| Yêu cầu | Giá trị |
|---|---|
| Nội dung video | ít nhất 30 phút (khóa chỉ có practice test thì không cần video) |
| Số bài giảng | ít nhất 5 bài riêng biệt |
| Chất lượng video | HD 720p hoặc 1080p, âm thanh hai kênh, đồng bộ |
| Trang giới thiệu | duy nhất, có ảnh khóa học đạt chuẩn, tiêu đề và phụ đề có từ khóa |
| Mô tả khóa học | hơn 200 từ |
| Intended learners | hoàn thành, ít nhất 4 mục tiêu học tập |
| Giảng viên | tiểu sử và ảnh đại diện đầy đủ |
| Khóa miễn phí xuất bản từ 17/03/2020 | dưới 2 giờ video |

Quy trình: giảng viên hoàn thành các mục bắt buộc, bấm Submit for Review, xác minh danh tính và tạo URL riêng cho khóa ([Submit a Course for Review](https://support.udemy.com/hc/en-us/articles/229604268-Submit-a-Course-for-Review)); nhóm Quality Review phản hồi trong khoảng 2 ngày làm việc; trạng thái khóa gồm **Live, In Review, Submitted for Review, Needs Fixes**; khóa cần sửa thì không lên sàn, sửa xong phải gửi lại ([Quality Review Process](https://support.udemy.com/hc/en-us/articles/229605348-Udemy-s-Quality-Review-Process)).

Khóa miễn phí: không có chứng chỉ, không có Q&A và tin nhắn trực tiếp, có thể hiển thị quảng cáo ([The Free Course Experience](https://support.udemy.com/hc/en-us/articles/360040701614-The-Free-Course-Experience)); điều kiện xuất bản giống khóa trả phí ngoại trừ giới hạn dưới 2 giờ video; "khóa miễn phí" nghĩa là khóa không được đặt giá, khác với khóa trả phí được ghi danh bằng coupon miễn phí ([Free Courses: What Should Instructors Know](https://support.udemy.com/hc/en-us/articles/1500010482202-Free-Courses-What-Should-Instructors-Know)); không thêm được vào wishlist ([Wishlist](https://support.udemy.com/hc/en-us/articles/229603748-Add-a-course-to-your-wishlist)).

## 3. Coursera

### 3.1. Tên, liên kết, mô hình kinh doanh và tác nhân

Tên hệ thống là **Coursera**, địa chỉ [https://www.coursera.org](https://www.coursera.org). Coursera cung cấp khóa học và nội dung ("Content Offerings") từ các trường đại học và tổ chức khác ("Content Providers"); việc tham gia khóa học không tạo quan hệ giữa học viên và Content Provider, trừ các chương trình Degree, MasterTrack và University Certificate ([Coursera Terms of Use](https://www.coursera.org/about/terms), hiệu lực từ 01/01/2026). Học viên trả phí cho Coursera; **15% phí được phân bổ cho quyền truy cập nền tảng, phần còn lại là phí truy cập nội dung**; với chương trình cấp bằng, học phí có thể do Coursera hoặc đối tác thu và đối tác quyết định chính sách tuyển sinh, hoàn tiền, tốt nghiệp (cùng nguồn). Tỷ lệ chia doanh thu giữa Coursera và đối tác **không được công bố** trong các nguồn đã đọc (CHƯA XÁC MINH). Coursera hợp tác với hơn 375 trường và công ty ([Coursera About](https://www.coursera.org/about)); trang đối tác ghi 450 đối tác tại 37 quốc gia ([Coursera Partners](https://www.coursera.org/partners)).

| Tác nhân | Vai trò | Nguồn |
|---|---|---|
| Học viên | Ghi danh, làm bài, đánh giá, nhận chứng chỉ | [Get a Course Certificate](https://www.coursera.support/s/article/learner-000001268?language=en_US) |
| Giảng viên | Đặt giới hạn thời gian bài, cách tính điểm; nhận đánh giá của học viên | [Taking assignments](https://www.coursera.support/s/article/learner-000001563?language=en_US), [Rate a course](https://www.coursera.support/s/article/learner-000001479?language=en_US) |
| Content Provider (trường, công ty) | Cung cấp nội dung, logo trên chứng chỉ | [Terms of Use](https://www.coursera.org/about/terms), [About Course Certificates](https://www.coursera.support/s/article/learner-000001187?language=en_US) |
| Course staff | Chấm bài thủ công ở khóa riêng tư, quyết định cấp thêm lượt làm bài | [Retake assessments in private courses](https://www.coursera.support/s/article/learner-000001109?language=en_US) |
| Mentor | Học viên cũ giúp trả lời diễn đàn, không sửa được nội dung và điểm | [About Course mentors](https://www.coursera.support/s/article/learner-000001418?language=en_US) |
| Quản trị tổ chức | Có thể bắt buộc hoàn thành mọi mục kể cả bài không tính điểm | [Course items and assessment types](https://www.coursera.support/s/article/learner-000002244?language=en_US) |

### 3.2. Dữ liệu trên trang khóa học

Quan sát trên [Supervised Machine Learning: Regression and Classification](https://www.coursera.org/learn/machine-learning) ngày 2026-09-30:

| Thuộc tính | Giá trị quan sát |
|---|---|
| Danh mục | Data Science > Machine Learning (đường dẫn /browse/data-science và /browse/data-science/machine-learning) |
| Thuộc chương trình | Machine Learning Specialization |
| Giảng viên | Andrew Ng và 3 người khác, nhãn Top Instructor |
| Số người đã ghi danh | 1,253,919 already enrolled |
| Điểm, số đánh giá | 4.9, 32,925 reviews, kèm phân bố 5 sao 91.53%, 4 sao 7.25%, 3 sao 0.68%, 2 sao 0.16%, 1 sao 0.36% |
| Cấp độ, lịch học | Beginner level; Flexible schedule, 3 weeks at 10 hours a week |
| What you'll learn, Skills, Tools | danh sách đa trị |
| Details to know | Shareable certificate; Assessments: 9 assignments; Taught in English, 30 languages available |
| Modules | 3 modules; mỗi module có số giờ và số video, reading, assignment, programming assignment, ungraded lab, app item |
| Thông tin giảng viên | Instructor ratings 5.0 (11,570 ratings), 53 Courses, 9,987,444 learners |
| Offered by | DeepLearning.AI, Stanford Online |
| Giá | không hiển thị trên trang mẫu (nút "Enroll for free", "Starts Sep 30"); CHƯA XÁC MINH cách hiển thị giá |

### 3.3. Cấu trúc chương trình học

Nội dung hướng dẫn gồm video (có thể kèm quiz trong video), reading, resources, plugin và công cụ bên thứ ba (Lab Sandboxes), Coursera AI; bài đánh giá có điểm gồm assignment, peer-graded assignment, graded lab, graded discussion prompt (chỉ ở phiên riêng tư); bài không tính điểm gồm discussion prompt, practice assignment, ungraded lab, graded app item ([Course items and assessment types](https://www.coursera.support/s/article/learner-000002244?language=en_US)). Trang khóa học mẫu cho thấy phân cấp Specialization > Course > Module (Week) > Item. Một Specialization gồm nhiều khóa, cần chứng chỉ của từng khóa và Capstone nếu có, phải học cùng một ngôn ngữ ([Complete a Specialization](https://www.coursera.support/s/article/learner-000001327?language=en_US)).

### 3.4. Quiz (assignment tự chấm)

| Khía cạnh | Quy định | Nguồn |
|---|---|---|
| Loại câu hỏi | Trắc nghiệm một hoặc nhiều đáp án, drop-down, trả lời ngắn (khớp chính xác, không phân biệt hoa thường), trả lời dài, câu toán, Code Blocks | [Taking assignments](https://www.coursera.support/s/article/learner-000001563?language=en_US) |
| Loại bài | Graded (bắt buộc để nhận chứng chỉ), Practice (không tính điểm), Honors (tùy chọn, ghi nhận honors) | như trên |
| Điểm đạt | Đa số từ 80% trở lên, xem trong từng bài | như trên |
| Giới hạn thời gian | Một số bài có giới hạn do giảng viên đặt; hết giờ ở lần nộp đầu thì tự nộp | như trên |
| Số lần làm | Đa số không giới hạn; tính điểm cao nhất hoặc lần gần nhất tùy bài | như trên |
| Khóa riêng tư | Có thể giới hạn số lần, có thể được thêm lượt sau một khoảng thời gian; hết lượt thì course staff quyết định | [Retake in private courses](https://www.coursera.support/s/article/learner-000001109?language=en_US) |
| Khóa bài | Bài có thể mở theo khoảng ngày hoặc khóa cho đến khi đạt bài trước | như trên |

Con số "3 lần mỗi 8 giờ" chỉ xuất hiện trong câu hỏi của cộng đồng trên coursera.support, **không có trong bài trợ giúp chính thức** nên xem là CHƯA XÁC MINH.

### 3.5. Hạn nộp, bài chấm chéo và điểm

**Hạn nộp ở khóa công khai.** Học viên có hạn nộp theo lịch cá nhân hóa, xem ở mục "Course timeline"; **trễ hạn không ảnh hưởng điểm** ở khóa công khai và vẫn nhận được chứng chỉ khi đạt mọi bài; hạn được **tự động đặt lại** khi trễ hai hạn liên tiếp hoặc trễ một hạn hai tuần, tiến độ và điểm được giữ ([Assessment deadlines](https://www.coursera.support/s/article/learner-000001570?language=en_US)). Nếu giảng viên thêm bài có điểm vào module trước, học viên phải đạt bài đó mới hoàn thành khóa (cùng nguồn).

**Khóa cấp bằng và khóa giới hạn thời gian.** Khóa Degree có hạn cứng, có thể **phạt nộp trễ** (thông tin phạt hiện ở đầu bài trước khi nộp), không nộp trước khi khóa kết thúc có thể bị tính 0 điểm, hạn không tự đặt lại ([Degree course schedules and deadlines](https://www.coursera.support/s/article/learner-000001437?language=en_US)). Khóa limited availability có lịch cố định, trễ hạn có thể ảnh hưởng điểm; peer-graded assignment có **hai hạn**: hạn nộp bài và hạn chấm bài bạn học; Coursera khuyên nộp trước hạn 7 đến 10 ngày ([Assessment deadlines for limited availability courses](https://www.coursera.support/s/article/learner-000001612?language=en_US)). **Thời gian ân hạn (grace period)** không được nêu trong bất kỳ bài chính thức nào đã đọc (CHƯA XÁC MINH).

**Bài chấm chéo (peer review).** Để có điểm, học viên phải nộp bài, chấm đủ số bài bạn học theo yêu cầu và nhận ít nhất một lượt chấm; nếu dùng AI grader thì có điểm ngay sau khi chấm xong bài bạn học, nếu không thì có điểm trong 7 đến 10 ngày; học viên có thể chuyển từ AI sang chấm chéo nhưng không quay lại được; **điểm cuối bằng tổng trung vị điểm của từng phần** ([Getting and viewing grades for peer-graded assignments](https://www.coursera.support/s/article/learner-000001434?language=en_US)). Người chấm chấm theo rubric, tên đầy đủ hiện với người được chấm trừ khi giảng viên bật chế độ ẩn danh ([Write peer reviews](https://www.coursera.support/s/article/learner-000001352?language=en_US)).

**Trang Grades.** Hiển thị trạng thái, điểm và điều chỉnh, trọng số của từng bài, hạn nộp, trạng thái khóa, yêu cầu chấm chéo và điểm cuối; các trạng thái gồm "--", Started, Submitted, Graded, Passed, Didn't Pass, Dropped, Adjusted ([Check assessment grades](https://www.coursera.support/s/article/learner-000001566?language=en_US)). Danh sách trạng thái này rất hợp để làm miền giá trị cho thuộc tính trạng thái bài nộp.

### 3.6. Theo dõi tiến độ

Tiến độ được thể hiện qua trang Grades và Course timeline như trên. Cơ chế đánh dấu hoàn thành từng video hoặc reading và phần trăm hoàn thành khóa là **CHƯA XÁC MINH** qua bài trợ giúp chính thức (chỉ tìm thấy câu hỏi cộng đồng). Khi học lại khóa trong Specialization, tiến độ cũ được giữ, không thể đặt lại, điểm cao nhất của mỗi bài được lưu ([Complete a Specialization](https://www.coursera.support/s/article/learner-000001327?language=en_US)).

### 3.7. Đánh giá khóa học

Học viên chấm 1 đến 5 sao cho khóa mình đang học, viết nhận xét không bắt buộc, có thể sửa bằng cách đánh giá lại; điểm góp vào điểm trung bình trên trang khóa học; giảng viên thấy đánh giá, thường không trả lời trực tiếp nhưng có thể liên hệ qua email; học viên còn có thể bấm thích hoặc không thích cho từng video, reading, quiz và chỉ giảng viên thấy các phản hồi này ([Rate a course or course materials](https://www.coursera.support/s/article/learner-000001479?language=en_US)). Ngưỡng tiến độ tối thiểu để được đánh giá là CHƯA XÁC MINH.

### 3.8. Chứng chỉ

Điều kiện: xác minh tên (một số khóa yêu cầu xác minh giấy tờ tùy thân), đạt mọi bài đánh giá bắt buộc, đã trả phí hoặc được duyệt hỗ trợ tài chính; sau khi trả phí, học viên có **180 ngày kể từ ngày trả hoặc từ ngày bắt đầu chương trình, lấy mốc dài hơn** để hoàn thành; hết hạn thì mất quyền truy cập đầy đủ nhưng tiến độ được giữ; hoàn thành trong thời gian dùng thử thì chỉ nhận chứng chỉ sau lần thanh toán đầu ([Get a Course Certificate](https://www.coursera.support/s/article/learner-000001268?language=en_US)). Chứng chỉ gồm tên khóa, chữ ký giảng viên, logo đối tác, **URL xác minh**, và tuyên bố Coursera đã xác minh danh tính; không ghi điểm, không ghi tín chỉ ([About Course Certificates](https://www.coursera.support/s/article/learner-000001187?language=en_US)). Khi chia sẻ, chứng chỉ hiển thị tên nội dung, họ tên đã xác minh, tháng năm cấp và thời gian học ước tính; **URL chia sẻ công khai và không bao giờ hết hạn** ([Share your Coursera certificates](https://www.coursera.support/s/article/learner-000001329?language=en_US)). Định dạng cụ thể của mã xác minh trong URL là CHƯA XÁC MINH qua bài chính thức.

### 3.9. Giá, khuyến mãi và hoàn tiền

Coursera có khóa lẻ trả một lần (180 ngày truy cập), Specialization trả một lần hoặc thuê bao tháng, Coursera Plus tháng hoặc năm, Coursera Lite, Guided Project, Degree ([Refund policies](https://www.coursera.support/s/article/learner-000001562?language=en_US)). Coursera **không hoàn tiền một phần** (cùng nguồn).

| Loại mua | Điều kiện hoàn tiền đầy đủ |
|---|---|
| Khóa lẻ bắt đầu ngay | Hủy trong 7 ngày kể từ ngày trả tiền và chưa nhận chứng chỉ |
| Khóa lẻ đặt trước | Hủy trong 7 ngày kể từ ngày khóa mở và chưa nhận chứng chỉ |
| Specialization trả một lần | Hủy trong 7 ngày và chưa có chứng chỉ của bất kỳ khóa nào trong đó |
| Coursera Plus năm | Hủy trong 14 ngày kể từ lần trả tiền đầu; chứng chỉ đạt trong 14 ngày đó sẽ mất nếu hoàn tiền |
| Thuê bao tháng | Không hoàn sau khi hết dùng thử (thường 7 ngày, một số Specialization 1 ngày) |
| Guided Project | Không hoàn |
| Degree | Theo chính sách của trường đối tác |

Nguồn bảng: [Refund policies](https://www.coursera.support/s/article/learner-000001562?language=en_US). Terms of Use bổ sung các trường hợp Coursera có thể từ chối: vi phạm Honor Code, đã truy cập phần lớn nội dung, yêu cầu hoàn nhiều lần, đã hoàn qua chợ ứng dụng, chargeback, hoặc đã làm bài có điểm và không hài lòng với kết quả ([Coursera Terms of Use](https://www.coursera.org/about/terms)). Cơ chế coupon hoặc mã khuyến mãi dành cho khóa học (loại, hạn, giới hạn lượt) **không tìm thấy bài chính thức** (CHƯA XÁC MINH).

### 3.10. Giảng viên, diễn đàn và thông báo

Trang khóa học hiển thị giảng viên kèm điểm đánh giá giảng viên, số khóa và số học viên ([trang mẫu](https://www.coursera.org/learn/machine-learning)). Trao đổi diễn ra ở diễn đàn thảo luận, nơi mentor trả lời câu hỏi và mở chủ đề ([About Course mentors](https://www.coursera.support/s/article/learner-000001418?language=en_US)). Cơ chế đồng giảng viên, chia doanh thu cho giảng viên và thông báo khóa học phía giảng viên là CHƯA XÁC MINH (thuộc trung tâm trợ giúp đối tác, không đọc được công khai).

### 3.11. Danh mục, wishlist và giỏ hàng

Danh mục quan sát được có hai cấp (lĩnh vực và lĩnh vực con) qua đường dẫn /browse ([trang mẫu](https://www.coursera.org/learn/machine-learning)); trang còn có danh sách kỹ năng (Skills you'll gain) gắn với khóa. Không tìm thấy giỏ hàng hay wishlist trong các bài trợ giúp đã đọc; việc mua diễn ra theo từng lần ghi danh hoặc đăng ký thuê bao, lịch sử xem ở mục Purchases ([Refund policies](https://www.coursera.support/s/article/learner-000001562?language=en_US)). Sự vắng mặt của giỏ hàng là CHƯA XÁC MINH.

## 4. Unica (bối cảnh Việt Nam)

### 4.1. Tên, liên kết, mô hình kinh doanh và tác nhân

Tên hệ thống là **Unica**, địa chỉ [https://unica.vn](https://unica.vn), là sàn các khóa học online do Công ty cổ phần đào tạo trực tuyến Unica vận hành, hoạt động như sàn giao dịch thương mại điện tử; thành viên gồm đối tác, giảng viên và học viên; giá bán đã gồm thuế GTGT, học viên trả một lần và học mãi mãi; khi giảng viên sửa nội dung hay mô tả, ban quản trị duyệt lại trước khi hiển thị ([Quy chế hoạt động](https://unica.vn/quy-che-hoat-dong.html)). Ngoài học viên và giảng viên còn có Affiliate và Đại lý; Unica có thể bán khóa của giảng viên trên nền tảng doanh nghiệp Acabiz.vn nếu giảng viên đồng ý ([Điều khoản dịch vụ, Điều 9, 10, 13](https://unica.vn/dieu-khoan-dich-vu.html)). Có gói Hội viên truy cập hơn 800 khóa với giá 833.000đ mỗi tháng (thanh toán 12 tháng là 10.000.000đ) ([Hội viên Unica là gì](https://help.unica.vn/hoi-vien-unica-la-gi.html)).

Bảng chia doanh thu theo nguồn học viên (Bên A là Unica, Bên B là giảng viên), trích từ hình ảnh hợp đồng đăng trên trang [Lợi nhuận từ khóa học](https://help.unica.vn/loi-nhuan-tu-khoa-hoc.html):

| Nguồn học viên | Quảng cáo | Affiliate | Sale | Unica | Giảng viên |
|---|---|---|---|---|---|
| Học viên tự tìm đến | | | 10% | 45% | 45% |
| Unica quảng cáo | 70% | | 10% | 10% | 10% |
| Đại lý và Affiliate | | 60% | 10% | 15% | 10% |
| Giảng viên giới thiệu qua link affiliate | | | 10% | 10% | 80% |
| Giảng viên tự bán (tự thu tiền, cấp coupon) | | | 0% | 0% | 100% |

Thù lao được xác nhận trước ngày 10 và thanh toán trước ngày 15 tháng sau, hạn mức tối thiểu 1.000.000đ (cùng nguồn). Trang Hoa hồng giảng viên ghi thời gian thanh toán từ ngày 15 đến 20 hằng tháng và khấu trừ 10% thuế khi thu nhập từ 5 triệu đồng ([Hoa hồng giảng viên](https://help.unica.vn/hoa-hong-giang-vien.html)).

### 4.2. Dữ liệu trên trang khóa học

Quan sát trên [Kế Toán Hộ Kinh Doanh](https://unica.vn/ke-toan-ho-kinh-doanh) ngày 2026-09-30:

| Thuộc tính | Giá trị quan sát |
|---|---|
| Tiêu đề, mô tả ngắn | Kế Toán Hộ Kinh Doanh, một câu mô tả |
| Điểm, số đánh giá, số học viên | 4.8, 35 đánh giá, 180 học viên |
| Bạn sẽ học được gì | 5 mục |
| Nội dung khóa học | 8 Phần, 48 Bài, 03h 22p; mỗi bài có thời lượng; có bài "Học thử" |
| Thẻ | Kế Toán, Kế toán thuế, Báo cáo thuế, kế toán Hộ kinh doanh |
| Thông tin giảng viên | tên, chức danh (GIÁM ĐỐC), điểm 4.8, 101+ học viên, 1 khóa học, tiểu sử |
| Đánh giá | tên người đánh giá, ngày, nội dung (có thể trống) |
| Giá | 799.000đ, giá gốc 1.500.000đ, giảm 47%, đếm ngược "Ưu đãi chỉ còn 5 giờ 12 phút" |
| Nút | MUA NGAY, THÊM VÀO GIỎ HÀNG, ô "Bạn có mã giảm giá?" |
| Cam kết | Hoàn tiền trong 7 ngày, truy cập trọn đời, chứng nhận hoàn thành |

### 4.3. Cấu trúc, bài kiểm tra, tiến độ và trao đổi

Khóa học chia thành Phần và Bài (quan sát trên trang mẫu). Giảng viên thêm "Bài trắc nghiệm" vào danh sách bài học với tiêu đề, mô tả, vị trí; câu hỏi nhập tay hoặc tải lên từ file Excel mẫu ([Cách tạo bài kiểm tra](https://help.unica.vn/cach-tao-bai-kiem-tra-trong-khoa-hoc.html)). Điểm đạt, số lần làm và giới hạn thời gian là CHƯA XÁC MINH. Học viên có thể tạo lịch học với tần suất, giờ học, ngày bắt đầu, nhắc nhở và ngày kết thúc ([Hướng dẫn quản lý thời gian học tập](https://help.unica.vn/huong-dan-quan-ly-thoi-gian-hoc-tap-cua-ban.html)). Hỏi đáp diễn ra ở mục "Thảo luận" dưới mỗi video, giảng viên thường phản hồi trong 24 giờ ([Hướng dẫn trao đổi với giảng viên](https://help.unica.vn/huong-dan-trao-doi-voi-giang-vien.html)); mỗi khóa còn có nhóm thảo luận riêng ([Điều khoản dịch vụ, Điều 3](https://unica.vn/dieu-khoan-dich-vu.html)).

Tiêu chuẩn khóa học: tổng thời lượng tối thiểu 120 đến 150 phút, tối thiểu 20 đến 30 video (ngoại ngữ tối thiểu 60 bài), mỗi bài nên dưới 15 phút, video HD 1080p hoặc 720p tỷ lệ 16:9, lưu trên YouTube hoặc Vimeo, không chứa logo hay thông tin liên hệ của giảng viên ([Tiêu chuẩn, quy định khóa học và video](https://help.unica.vn/tieu-chuan--quy-dinh-khoa-hoc-va-video.html)).

### 4.4. Chứng nhận, coupon, hoàn tiền, danh mục, giỏ hàng

**Chứng nhận.** Nhận sau khi hoàn thành khóa học 100% và bài trắc nghiệm cuối khóa nếu có; bản online miễn phí; bản in có dấu tốn 250.000đ một bản hoặc 450.000đ cho bản tiếng Việt và tiếng Anh; không phải chứng chỉ do Bộ Giáo dục và Đào tạo cấp ([Chứng nhận hoàn thành khóa học](https://help.unica.vn/chung-nhan-hoan-thanh-khoa-hoc.html)). Trang hướng dẫn lịch học lại ghi mốc **90%** ([Hướng dẫn quản lý thời gian học tập](https://help.unica.vn/huong-dan-quan-ly-thoi-gian-hoc-tap-cua-ban.html)), hai nguồn mâu thuẫn.

**Coupon.** Giảng viên có hai loại: coupon bán hưởng 100% doanh thu (giảng viên tự thu tiền, mã kích hoạt 16 ký tự, khai báo khóa, mã, số lượng) ([Hướng dẫn tạo mã Coupon hưởng 100%](https://help.unica.vn/huong-dan-giang-vien-tao-ma-coupon.html)) và coupon giảm giá (khóa, mã, mức giá giảm, số lượng, thời hạn) ([Hướng dẫn lấy link bán và tạo coupon](https://help.unica.vn/huong-dan-lay-link-ban-va-tao-coupon-nhan-90-doanh-thu.html)). Tiêu đề trang này ghi 90% nhưng nội dung ghi link affiliate hưởng 80%, khớp với bảng doanh thu. Học viên nhập mã ở ô "Nhập mã giảm giá" ([Hướng dẫn học thử và mã giảm giá](https://help.unica.vn/huong-dan-hoc-thu-va-su-dung-ma-giam-gia-neu-co.html)).

**Hoàn tiền.** Khóa online được hoàn khi đồng thời: trong vòng 07 ngày kể từ ngày thanh toán, chưa học quá 30% nội dung, đơn thanh toán trực tiếp trên hệ thống Unica; không hoàn cho tài khoản vi phạm, đơn mua qua đối tác, đại lý hoặc giảng viên, ebook và gói hội viên; phản hồi trong 03 ngày làm việc, hoàn trong 07 ngày làm việc, số tiền hoàn là số Unica thực nhận sau phí thanh toán ([Điều khoản dịch vụ, Điều 7](https://unica.vn/dieu-khoan-dich-vu.html)). Nếu giảng viên tự bán và tự thu tiền thì giảng viên chịu trách nhiệm hoàn tiền (cùng nguồn, Điều 12). Trang [Chính sách đổi khóa học và hoàn học phí](https://help.unica.vn/chinh-sach-doi-khoa-hoc-va-hoan-tien.html) trên trung tâm trợ giúp hiện chỉ có chữ "Test", không dùng làm nguồn được.

**Danh mục.** Đường dẫn danh mục có hai cấp, ví dụ /course/tai-chinh-dau-tu/ke-toan và /course/ai-cong-nghe/co-so-du-lieu, kèm thẻ ở /tag/ke-toan (quan sát trên menu [unica.vn](https://unica.vn/ke-toan-ho-kinh-doanh)).

**Giỏ hàng và đơn hàng.** Trang khóa học có nút "THÊM VÀO GIỎ HÀNG" (quan sát). Người dùng đặt hàng, nhập mã giảm giá, dùng Xu; đơn chỉ được xác nhận khi hệ thống hoặc nhân viên xác nhận; thanh toán bằng chuyển khoản, ví điện tử, thẻ Visa hoặc Master ([Điều khoản dịch vụ, Điều 5](https://unica.vn/dieu-khoan-dich-vu.html)). Wishlist là CHƯA XÁC MINH.

## 5. So sánh nhanh ba hệ thống

| Tiêu chí | Udemy | Coursera | Unica |
|---|---|---|---|
| Người bán | Giảng viên cá nhân qua sàn | Coursera bán nội dung của trường và công ty đối tác | Giảng viên và đối tác qua sàn, kèm affiliate và đại lý |
| Người trả tiền | Học viên, doanh nghiệp | Học viên, tổ chức | Học viên, doanh nghiệp (Acabiz) |
| Hình thức mua | Mua lẻ trọn đời, thuê bao | Khóa lẻ 180 ngày, thuê bao, Plus | Mua lẻ trọn đời, gói hội viên |
| Chia doanh thu công khai | 37% hoặc 97% | Không công bố | 10% đến 100% tùy nguồn |
| Hạn nộp và điểm | Không có | Có, trọng tâm của hệ thống | Không thấy |
| Chấm chéo | Góp ý tùy chọn, không chấm điểm | Có điểm, trung vị theo phần | Không thấy |
| Chứng chỉ | Hoàn thành mọi mục, khóa trả phí | Đạt mọi bài có điểm, đã trả phí, xác minh tên | Hoàn thành 100% (hoặc 90%) và bài cuối khóa |
| Hoàn tiền | 30 ngày | 7 ngày, Plus năm 14 ngày | 7 ngày và dưới 30% nội dung |

**Khuyến nghị.** Udemy phù hợp làm hệ thống tham khảo chính vì chính sách về khóa học, giảng viên, coupon, giỏ hàng, đánh giá, chứng chỉ và hoàn tiền đều được công bố chi tiết. Nếu nhóm muốn EERD có bài kiểm tra tính điểm, hạn nộp và chấm chéo, nên mượn các quy tắc của Coursera và ghi rõ đó là phần mở rộng so với Udemy, để giữ tính nhất quán với hệ thống tham khảo. Unica dùng để minh họa bối cảnh Việt Nam (giá VND, chính sách hoàn tiền theo phần trăm đã học).

## 6. Ràng buộc ngữ nghĩa ứng viên rút ra từ nguồn

Bảng sau liệt kê các quy tắc có nguồn rõ ràng, nhóm có thể chọn làm ràng buộc ngữ nghĩa cho EERD.

| STT | Ràng buộc | Nguồn |
|---|---|---|
| 1 | Điểm đánh giá từ 1 đến 5, bước 0.5 với mức trên 1 sao | [Udemy rating](https://support.udemy.com/hc/en-us/articles/229234267-How-to-Leave-and-Edit-a-Course-Rating) |
| 2 | Chỉ học viên đã ghi danh và đã bắt đầu khóa mới được đánh giá; mỗi học viên một đánh giá cho mỗi khóa, sửa được | như trên |
| 3 | Phản hồi của giảng viên bị gỡ khi học viên sửa đánh giá | như trên |
| 4 | Yêu cầu hoàn tiền phải trong 30 ngày kể từ ngày mua | [Udemy refund policy](https://support.udemy.com/hc/en-us/articles/360050856093-Udemy-s-refund-policy) |
| 5 | Chứng chỉ chỉ cấp cho khóa trả phí và khi mọi mục bắt buộc đã hoàn thành; ngày hoàn thành là lần đầu | [Udemy Certificates FAQ](https://support.udemy.com/hc/en-us/articles/14291607637015-Certificates-of-Completion-Frequently-Asked-Questions) |
| 6 | Khóa xuất bản cần ít nhất 5 bài và 30 phút video; khóa miễn phí dưới 2 giờ video | [Udemy checklist](https://support.udemy.com/hc/en-us/articles/229604988-Udemy-course-quality-checklist) |
| 7 | Mỗi khóa tối đa 4 topic, topic khóa lại sau khi xuất bản | [Udemy topics](https://support.udemy.com/hc/en-us/articles/115000371028-Adding-and-Proposing-Topics-for-Your-Course) |
| 8 | Tổng tỷ lệ doanh thu của các giảng viên một khóa bằng 100%; chỉ premium instructor nhận hơn 0% | [Udemy co-instructors](https://support.udemy.com/hc/en-us/articles/229604308-Instructors-How-to-Add-Co-instructors-And-Teaching-Assistants-And-Manage-Course-Permissions) |
| 9 | Chủ khóa không thể bị gỡ và luôn có quyền Manage | như trên |
| 10 | Mỗi khóa tối đa 3 coupon mỗi tháng; mã 6 đến 20 ký tự in hoa, số, dấu chấm, gạch nối, gạch dưới; coupon không sửa hay xóa được | [Udemy coupons](https://support.udemy.com/hc/en-us/articles/229603968-Promote-your-course-with-coupons-and-referral-links) |
| 11 | Coupon miễn phí Open tối đa 10 lượt trong 5 ngày; Targeted tối đa 100 lượt trong 31 ngày | như trên |
| 12 | Giỏ hàng tối đa 50 khóa; khóa miễn phí không vào wishlist | [Udemy cart FAQ](https://support.udemy.com/hc/en-us/articles/229233487-Shopping-cart-FAQ), [Udemy wishlist](https://support.udemy.com/hc/en-us/articles/229603748-Add-a-course-to-your-wishlist) |
| 13 | Câu hỏi quiz có tối đa 15 lựa chọn; Multiple Selection cần ít nhất 2 đáp án đúng | [Udemy quiz](https://support.udemy.com/hc/en-us/articles/229231627-Create-a-quiz-for-your-course) |
| 14 | Assignment có từ 1 đến 12 câu hỏi; bài đã nộp không nộp lại được | [Udemy assignments](https://support.udemy.com/hc/en-us/articles/115008174307-How-to-create-assignments-for-your-course) |
| 15 | Khóa thường tối đa 2 practice test; khóa chỉ có practice test cần 2 đến 6 bài | [Udemy practice tests](https://support.udemy.com/hc/en-us/articles/1500006547442-How-to-create-practice-tests-or-practice-test-courses) |
| 16 | Bài có điểm đạt khi điểm từ ngưỡng đạt trở lên (thường 80%) | [Coursera taking assignments](https://www.coursera.support/s/article/learner-000001563?language=en_US) |
| 17 | Hạn nộp tự đặt lại khi trễ hai hạn liên tiếp hoặc trễ một hạn 14 ngày (khóa công khai) | [Coursera deadlines](https://www.coursera.support/s/article/learner-000001570?language=en_US) |
| 18 | Điểm bài chấm chéo bằng tổng trung vị từng phần; cần ít nhất một lượt chấm | [Coursera peer grades](https://www.coursera.support/s/article/learner-000001434?language=en_US) |
| 19 | Hoàn tiền Unica khi trong 7 ngày và học chưa quá 30% | [Unica điều khoản](https://unica.vn/dieu-khoan-dich-vu.html) |

## 7. Danh sách màn hình nên chụp làm minh chứng

Các màn hình có đánh dấu "cần đăng nhập" đòi hỏi tài khoản học viên hoặc giảng viên do nhóm tự tạo; không cần mua khóa để chụp các trang công khai. Nên chụp cả thanh địa chỉ để hiện URL và ngày chụp.

| STT | Hệ thống | Trang và URL | Cần chụp | Chứng minh cho |
|---|---|---|---|---|
| 1 | Udemy | Trang chủ udemy.com | Logo, thanh tìm kiếm, menu Explore, nút Teach on Udemy | Tên, link hệ thống; hai vai trò học viên và giảng viên |
| 2 | Udemy | Trang khóa học mẫu (phần đầu) | Breadcrumb, tiêu đề, phụ đề, nhãn Bestseller, điểm, số lượt đánh giá, số học viên, Created by, Last updated, ngôn ngữ | KhoaHoc và thuộc tính; DanhMuc 3 cấp; thuộc tính dẫn xuất |
| 3 | Udemy | Cùng trang, khung giá bên phải | Giá bán, giá gốc, phần trăm giảm, thời gian còn ưu đãi, Add to cart, Buy now, ô coupon, "This course includes" | Giá, KhuyenMai, ô nhập coupon |
| 4 | Udemy | Cùng trang, "What you'll learn" và "Requirements" | Hai danh sách | Thuộc tính đa trị |
| 5 | Udemy | Cùng trang, "Course content" mở một section | Số section, số bài, tổng thời lượng, bài có nhãn Preview, thời lượng từng bài, quiz và coding exercise nếu có | Phan (thực thể yếu), BaiHoc, loại mục (chuyên biệt hóa), XemThu |
| 6 | Udemy | Cùng trang, mục Instructor | Ảnh, tên, headline, điểm giảng viên, số đánh giá, số học viên, số khóa, tiểu sử | GiangVien và thuộc tính |
| 7 | Udemy | Cùng trang, "Student feedback" | Điểm trung bình, phân bố sao, vài đánh giá có tên và thời gian | DanhGia |
| 8 | Udemy | Trang hồ sơ giảng viên (bấm tên giảng viên) | Danh sách khóa của giảng viên | Quan hệ GiangVien và KhoaHoc |
| 9 | Udemy | Trang danh mục /courses/development và trang topic | Cây danh mục, danh sách khóa theo topic | DanhMuc đệ quy hoặc 3 cấp |
| 10 | Udemy | Giỏ hàng (cần đăng nhập) | Danh sách khóa, Save for Later, Move to Wishlist, tổng tiền, ô coupon | GioHang, ChiTietGioHang |
| 11 | Udemy | My learning, tab Wishlist (cần đăng nhập) | Các khóa đã thích | DanhSachYeuThich |
| 12 | Udemy | Purchase history (cần đăng nhập và cần ít nhất một giao dịch; việc ghi danh khóa miễn phí có tạo dòng giao dịch hay không là CHƯA XÁC MINH) | Mã đơn, ngày, số tiền, nút Request Refund | DonHang, YeuCauHoanTien |
| 13 | Udemy | Trình phát khóa học (cần đăng nhập) | Danh sách bài có ô đánh dấu hoàn thành, biểu tượng cúp, Q&A, Announcements | TienDo, HoiDap, ThongBao |
| 14 | Udemy | Bài trợ giúp Refund policy và Instructor revenue share | Đoạn 30 ngày và bảng 37% hoặc 97% | Quy tắc nghiệp vụ cho ràng buộc |
| 15 | Udemy | Trang tạo coupon của giảng viên (cần tài khoản giảng viên, hoặc chụp bảng loại coupon trong bài trợ giúp) | Bốn loại coupon và hạn | MaGiamGia |
| 16 | Coursera | Trang khóa học mẫu | Categories, "This course is part of", số người ghi danh, điểm, Details to know, danh sách module | ChuongTrinh, KhoaHoc, Module |
| 17 | Coursera | Trang Grades của một khóa (cần đăng nhập, khóa miễn phí xem trước được) | Trạng thái, hạn nộp, trọng số, điểm | BaiNop, trạng thái, HanNop |
| 18 | Coursera | Màn hình mở một quiz có điểm | Điểm đạt, số lần làm, giới hạn thời gian | BaiKiemTra và thuộc tính |
| 19 | Coursera | Trang xác minh chứng chỉ công khai (bất kỳ URL chứng chỉ công khai nào) | Tên, khóa, ngày cấp, URL xác minh | ChungChi.MaXacMinh |
| 20 | Unica | Trang khóa học mẫu | Giá, giá gốc, phần trăm giảm, đếm ngược, nút giỏ hàng, cam kết hoàn tiền 7 ngày, nội dung khóa có "Học thử", thông tin giảng viên, đánh giá | Bối cảnh Việt Nam, đơn vị VND |
| 21 | Unica | Trang Lợi nhuận từ khóa học | Bảng chia doanh thu | Quy tắc chia doanh thu theo nguồn |

## 8. Các điểm chưa xác minh hoặc mâu thuẫn

| Nội dung | Tình trạng |
|---|---|
| Udemy: quiz thường có điểm đạt, giới hạn lượt, giới hạn thời gian không | Không tìm thấy trong bài trợ giúp |
| Udemy: phần trăm hoàn thành hiển thị cho học viên | Chưa có bài chính thức, cần chụp màn hình |
| Udemy: định dạng mã chứng chỉ | Chỉ biết có URL chứng chỉ |
| Udemy: assignment có bắt buộc cho chứng chỉ không | Hai bài trợ giúp mâu thuẫn |
| Udemy: giá trên trang mẫu | Tải động, không có trong HTML tĩnh |
| Coursera: ngưỡng tiến độ để đánh giá khóa | Không tìm thấy |
| Coursera: grace period | Không tìm thấy trong bài chính thức |
| Coursera: "3 lần mỗi 8 giờ" | Chỉ có trong câu hỏi cộng đồng |
| Coursera: tỷ lệ chia doanh thu với đối tác, đồng giảng viên, coupon, giỏ hàng, wishlist, đánh dấu hoàn thành | Không tìm thấy nguồn công khai |
| Unica: mốc chứng nhận 100% hay 90% | Hai trang trợ giúp mâu thuẫn |
| Unica: điểm đạt và số lần làm bài trắc nghiệm, wishlist | Không tìm thấy |
| Unica: trang chính sách hoàn tiền trên help.unica.vn | Chỉ chứa chữ "Test"; dùng Điều khoản dịch vụ thay thế |

## 9. Danh mục nguồn đã đọc

| Hệ thống | Tài liệu | URL |
|---|---|---|
| Udemy | Terms of Use (cập nhật 31/07/2026) | https://www.udemy.com/terms/terms-of-use/ |
| Udemy | Instructor Terms (cập nhật 29/07/2026) | https://www.udemy.com/terms/instructor/ |
| Udemy | Udemy's refund policy | https://support.udemy.com/hc/en-us/articles/360050856093-Udemy-s-refund-policy |
| Udemy | How to refund a course | https://support.udemy.com/hc/en-us/articles/229604248-How-to-refund-a-course |
| Udemy | Partial refund requests | https://support.udemy.com/hc/en-us/articles/4423274572439-Partial-refund-requests |
| Udemy | How to Leave and Edit a Course Rating | https://support.udemy.com/hc/en-us/articles/229234267-How-to-Leave-and-Edit-a-Course-Rating |
| Udemy | Udemy review system guidelines | https://support.udemy.com/hc/en-us/articles/229605048-Udemy-review-system-guidelines |
| Udemy | How to preview and compare courses | https://support.udemy.com/hc/en-us/articles/229231027-How-to-preview-and-compare-courses |
| Udemy | Certificates of Completion FAQ | https://support.udemy.com/hc/en-us/articles/14291607637015-Certificates-of-Completion-Frequently-Asked-Questions |
| Udemy | How to download your certificate | https://support.udemy.com/hc/en-us/articles/229603868-How-to-download-your-certificate-of-completion-on-a-browser |
| Udemy | Instructor revenue share | https://support.udemy.com/hc/en-us/articles/229605008-Instructor-revenue-share |
| Udemy | Understanding Curriculum Items | https://support.udemy.com/hc/en-us/articles/229606188-Understanding-Curriculum-Items-for-Your-Course |
| Udemy | Create a quiz for your course | https://support.udemy.com/hc/en-us/articles/229231627-Create-a-quiz-for-your-course |
| Udemy | Practice tests (tạo, làm, FAQ) | https://support.udemy.com/hc/en-us/articles/1500006547442-How-to-create-practice-tests-or-practice-test-courses |
| Udemy | Taking Practice Tests | https://support.udemy.com/hc/en-us/articles/10985362294551-Taking-Practice-Tests |
| Udemy | Practice Tests FAQ | https://support.udemy.com/hc/en-us/articles/231954647-Practice-Tests-Frequently-Asked-Questions |
| Udemy | Assignments (giảng viên) | https://support.udemy.com/hc/en-us/articles/115008174307-How-to-create-assignments-for-your-course |
| Udemy | Assignments (học viên) | https://support.udemy.com/hc/en-us/articles/115000340668-Assignments-Apply-Your-Knowledge-and-Improve-the-Skills-You-ve-Learned-With-Udemy |
| Udemy | Learning With Coding Exercises | https://support.udemy.com/hc/en-us/articles/229606768-Learning-With-Coding-Exercises |
| Udemy | Mark or Unmark Lectures as Complete | https://support.udemy.com/hc/en-us/articles/229607188-How-to-Mark-or-Unmark-Lectures-as-Complete-on-a-Browser |
| Udemy | Wishlist | https://support.udemy.com/hc/en-us/articles/229603748-Add-a-course-to-your-wishlist |
| Udemy | Shopping cart FAQ | https://support.udemy.com/hc/en-us/articles/229233487-Shopping-cart-FAQ |
| Udemy | Using the shopping cart | https://support.udemy.com/hc/en-us/articles/229233447-Using-the-shopping-art |
| Udemy | Coupons and referral links | https://support.udemy.com/hc/en-us/articles/229603968-Promote-your-course-with-coupons-and-referral-links |
| Udemy | Udemy coupons FAQ | https://support.udemy.com/hc/en-us/articles/229231647-Udemy-coupons-FAQ |
| Udemy | Coupons rules and guidelines | https://support.udemy.com/hc/en-us/articles/229605888-Coupons-and-course-referral-links-Rules-and-guidelines |
| Udemy | Co-instructors and permissions | https://support.udemy.com/hc/en-us/articles/229604308-Instructors-How-to-Add-Co-instructors-And-Teaching-Assistants-And-Manage-Course-Permissions |
| Udemy | Co-instructor rules | https://support.udemy.com/hc/en-us/articles/229605728-Co-instructor-relationships-Rules-and-guidelines |
| Udemy | Free Lecture Preview | https://support.udemy.com/hc/en-us/articles/229604168-Free-Lecture-Preview |
| Udemy | Basic Info | https://support.udemy.com/hc/en-us/articles/360060625813-How-to-Enter-The-Basic-Info-For-a-Course |
| Udemy | Topics | https://support.udemy.com/hc/en-us/articles/115000371028-Adding-and-Proposing-Topics-for-Your-Course |
| Udemy | Intended Learners | https://support.udemy.com/hc/en-us/articles/229604888-Add-Descriptions-for-your-Intended-Learners |
| Udemy | Calculating Course Length | https://support.udemy.com/hc/en-us/articles/229604328-Calculating-Course-Length |
| Udemy | Course landing page rules | https://support.udemy.com/hc/en-us/articles/229233007-Course-landing-page-Rules-and-guidelines |
| Udemy | Pricing tiers | https://support.udemy.com/hc/en-us/articles/229605368-Instructors-Udemy-s-pricing-tiers-for-courses |
| Udemy | Price Tier Matrix V3 (PDF) | https://s.udemycdn.com/support/Udemy+Price+Tier+Matrix-V3.pdf |
| Udemy | Set The Price | https://support.udemy.com/hc/en-us/articles/229605668-Instructors-How-to-Set-The-Price-of-Your-Course |
| Udemy | Pricing Learner FAQ | https://support.udemy.com/hc/en-us/articles/229606248-Udemy-course-pricing-Learner-FAQ |
| Udemy | Creating and editing your profile | https://support.udemy.com/hc/en-us/articles/115012221107-Creating-and-editing-your-profile |
| Udemy | Instructor Bio standards | https://support.udemy.com/hc/en-us/articles/229232447-Instructor-Bio-Quality-standards |
| Udemy | Q&A cho học viên | https://support.udemy.com/hc/en-us/articles/229233387-How-to-Ask-a-Question-About-a-Course-You-re-Taking |
| Udemy | Announcements | https://support.udemy.com/hc/en-us/articles/229605788-Send-Promotional-Emails-and-Educational-Announcements |
| Udemy | Premium Instructor | https://support.udemy.com/hc/en-us/articles/229604948-How-to-become-a-Premium-Instructor |
| Udemy | The Free Course Experience | https://support.udemy.com/hc/en-us/articles/360040701614-The-Free-Course-Experience |
| Udemy | Free Courses for instructors | https://support.udemy.com/hc/en-us/articles/1500010482202-Free-Courses-What-Should-Instructors-Know |
| Udemy | Submit a Course for Review | https://support.udemy.com/hc/en-us/articles/229604268-Submit-a-Course-for-Review |
| Udemy | Quality Review Process | https://support.udemy.com/hc/en-us/articles/229605348-Udemy-s-Quality-Review-Process |
| Udemy | Course quality checklist | https://support.udemy.com/hc/en-us/articles/229604988-Udemy-course-quality-checklist |
| Udemy | Trang khóa học mẫu | https://www.udemy.com/course/the-complete-web-development-bootcamp/ |
| Coursera | Terms of Use (hiệu lực 01/01/2026) | https://www.coursera.org/about/terms |
| Coursera | About, Partners | https://www.coursera.org/about , https://www.coursera.org/partners |
| Coursera | Assessment deadlines | https://www.coursera.support/s/article/learner-000001570?language=en_US |
| Coursera | Deadlines for limited availability courses | https://www.coursera.support/s/article/learner-000001612?language=en_US |
| Coursera | Degree course schedules and deadlines | https://www.coursera.support/s/article/learner-000001437?language=en_US |
| Coursera | Taking assignments | https://www.coursera.support/s/article/learner-000001563?language=en_US |
| Coursera | Retake assessments in private courses | https://www.coursera.support/s/article/learner-000001109?language=en_US |
| Coursera | Check assessment grades | https://www.coursera.support/s/article/learner-000001566?language=en_US |
| Coursera | Write peer reviews | https://www.coursera.support/s/article/learner-000001352?language=en_US |
| Coursera | Grades for peer-graded assignments | https://www.coursera.support/s/article/learner-000001434?language=en_US |
| Coursera | Course items and assessment types | https://www.coursera.support/s/article/learner-000002244?language=en_US |
| Coursera | Rate a course or course materials | https://www.coursera.support/s/article/learner-000001479?language=en_US |
| Coursera | Get a Course Certificate | https://www.coursera.support/s/article/learner-000001268?language=en_US |
| Coursera | About Course Certificates | https://www.coursera.support/s/article/learner-000001187?language=en_US |
| Coursera | Share your Coursera certificates | https://www.coursera.support/s/article/learner-000001329?language=en_US |
| Coursera | Refund policies | https://www.coursera.support/s/article/learner-000001562?language=en_US |
| Coursera | Complete a Specialization | https://www.coursera.support/s/article/learner-000001327?language=en_US |
| Coursera | About Course mentors | https://www.coursera.support/s/article/learner-000001418?language=en_US |
| Coursera | Trang khóa học mẫu | https://www.coursera.org/learn/machine-learning |
| Unica | Điều khoản dịch vụ | https://unica.vn/dieu-khoan-dich-vu.html |
| Unica | Quy chế hoạt động | https://unica.vn/quy-che-hoat-dong.html |
| Unica | Lợi nhuận từ khóa học | https://help.unica.vn/loi-nhuan-tu-khoa-hoc.html |
| Unica | Hoa hồng giảng viên | https://help.unica.vn/hoa-hong-giang-vien.html |
| Unica | Chứng nhận hoàn thành khóa học | https://help.unica.vn/chung-nhan-hoan-thanh-khoa-hoc.html |
| Unica | Quản lý thời gian học tập | https://help.unica.vn/huong-dan-quan-ly-thoi-gian-hoc-tap-cua-ban.html |
| Unica | Cách tạo bài kiểm tra | https://help.unica.vn/cach-tao-bai-kiem-tra-trong-khoa-hoc.html |
| Unica | Coupon 100% doanh thu | https://help.unica.vn/huong-dan-giang-vien-tao-ma-coupon.html |
| Unica | Link bán và coupon giảm giá | https://help.unica.vn/huong-dan-lay-link-ban-va-tao-coupon-nhan-90-doanh-thu.html |
| Unica | Học thử và mã giảm giá | https://help.unica.vn/huong-dan-hoc-thu-va-su-dung-ma-giam-gia-neu-co.html |
| Unica | Tiêu chuẩn khóa học và video | https://help.unica.vn/tieu-chuan--quy-dinh-khoa-hoc-va-video.html |
| Unica | Trao đổi với giảng viên | https://help.unica.vn/huong-dan-trao-doi-voi-giang-vien.html |
| Unica | Hội viên Unica | https://help.unica.vn/hoi-vien-unica-la-gi.html |
| Unica | Trang khóa học mẫu | https://unica.vn/ke-toan-ho-kinh-doanh |
