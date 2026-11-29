# Quy ước chung cho cả khóa ôn tập

Khóa này giúp một sinh viên HCMUT (anh Khoa, người giữ vai tích hợp của nhóm 5) chuẩn bị buổi báo cáo miệng Bài tập lớn 1 môn Hệ cơ sở dữ liệu với thầy Dương Huỳnh Anh Đức. Đề tài là Online Learning Platform, thiết kế đã duyệt tên là U0. Người học đã học môn này (biết ERD, khóa, khóa ngoại ở mức cơ bản) và đã đọc báo cáo, nhưng cần nắm chắc LÝ DO của từng quyết định và luyện cách trả lời khi thầy hỏi vặn. Khóa học không dạy script Python trong repo.

## Ngôn ngữ và văn phong (BẮT BUỘC, vi phạm là sai)

Viết toàn bộ bằng tiếng Việt có dấu, xưng hô trung tính ("bạn" hoặc không xưng). Giữ nguyên tên tiếng Anh của thực thể, quan hệ, thuộc tính và thuật ngữ mà thầy sẽ dùng (weak entity, partial key, total participation, specialization, overlapping, mapping, foreign key...), lần đầu nhắc trong module thì kèm nghĩa tiếng Việt trong tooltip.

Ba luật tuyệt đối của người dùng áp cho MỌI chữ hiển thị, kể cả tooltip, nhãn nút, data-steps, đáp án quiz:

1. Không dùng ký tự em dash (—) hay en dash (–) ở bất cứ đâu. Thay bằng dấu phẩy, dấu hai chấm, dấu ngoặc đơn hoặc tách câu. Khoảng số viết "1 đến 25", không viết "1–25".
2. Không dùng danh sách gạch đầu dòng: KHÔNG dùng thẻ `<ul>`, `<ol>`, `<li>`, không dùng ký tự "•" hay "-" đầu dòng. Thay bằng thẻ card (pattern cards, numbered step cards, icon-label rows), bảng, hoặc câu văn.
3. Hạn chế dấu gạch nối chen giữa câu. Chỉ giữ gạch nối khi là một phần của thuật ngữ (ví dụ tên file).

Câu ngắn, tối đa khoảng 35 từ. Mỗi khối văn tối đa 2 đến 3 câu rồi chuyển sang hình, card, bảng hoặc phần tử tương tác.

Nhãn nút điều khiển viết tiếng Việt: chat dùng "Tin tiếp", "Chạy hết", "Xem lại"; flow dùng "Bước tiếp", "Làm lại"; quiz dùng "Kiểm tra" và "Làm lại". Nhãn của khối dịch mã: `<span class="translation-label">SQL</span>` (hoặc "TỪ ĐIỂN" nếu đoạn trích là dòng bảng markdown của từ điển) và `<span class="translation-label">NÓI CHO DỄ HIỂU</span>`. Câu nhắc ban đầu của flow: `Bấm "Bước tiếp" để bắt đầu`.

## Đối tượng và giọng

Giọng như một đàn anh giỏi môn này ngồi kèm trước buổi vấn đáp: thẳng, cụ thể, chỉ ra chỗ thầy dễ hỏi vặn và câu trả lời mẫu. Mỗi module trả lời "vì sao phần này giúp bạn đứng vững khi thầy hỏi" trước khi giải thích. Câu trả lời mẫu nên ngắn, nói được thành lời trong 20 đến 40 giây, nêu lý do và nếu có thì nêu đánh đổi.

Khi nói tới điểm yếu của bài, nói thật: điểm nào có thể bị bắt lỗi, nên thừa nhận thế nào và đề xuất sửa ra sao ở BTL2. Không bịa điều bài không có. Chỉ dùng sự kiện ghi trong brief.

## Nhân vật và màu dùng chung

Khi cần nhân vật cho chat hoặc flow, dùng tên thực thể thật làm nhân vật: USER_ACCOUNT, LEARNER, INSTRUCTOR, ADMINISTRATOR, COURSE, MODULE, LESSON, QUIZ, ENROLLMENT, COURSE_REVIEW... Riêng màn vấn đáp dùng hai nhân vật "Thầy" và "Nhóm 5". Màu nhân vật dùng biến `--color-actor-1` đến `--color-actor-5` có sẵn trong styles.css.

## Kỹ thuật

Mỗi file module chỉ chứa `<section class="module" id="module-N">...</section>`, không có html, head, body, style, script. Module lẻ dùng `style="background: var(--color-bg)"`, module chẵn dùng `var(--color-bg-warm)`. ID của quiz, chat, flow phải duy nhất toàn khóa: thêm tiền tố theo module, ví dụ `quiz-m3`, `chat-m2`. main.js tìm actor của gói tin (packet) trên toàn trang, nên id actor của flow phải duy nhất toàn khóa: đặt `id="flow-m{N}a{K}"` (ví dụ module 1 có `flow-m1a1`, `flow-m1a2`...). Trong `data-steps`, `highlight` ghi đủ id (`"flow-m1a2"`), còn `from` và `to` bỏ tiền tố `flow-` (`"from":"m1a1","to":"m1a2"`). Trong `data-steps` không dùng dấu nháy đơn.

Drag-and-drop: `.dnd-container` phải có id duy nhất (ví dụ `dnd-m3`), nút gọi `onclick="checkDnD('dnd-m3')"` (nhãn "Kiểm tra") và `onclick="resetDnD('dnd-m3')"` (nhãn "Làm lại"), mỗi ô thả ban đầu ghi "Thả vào đây". Mỗi ô thả nhận đúng một chip, mỗi chip có `data-answer` riêng. Quiz: nút gọi `checkQuiz('quiz-m3')` và `resetQuiz('quiz-m3')` với id của khối quiz.

Hình EERD và hình lược đồ thật nằm ở `../eerd/export/eerd-u0.svg` và `../mapping/export/schema-u0.svg` tính từ thư mục khóa học (`docs/on-tap/`). Khi nhúng, bọc trong một khung có `overflow:auto`, ảnh `width:100%`, và thêm link "Mở hình cỡ lớn" trỏ tới đúng file đó (`target="_blank"`).

Đoạn mã trong khối dịch phải chép nguyên văn từ brief, không sửa, không cắt dòng giữa chừng. Dùng các class tô màu `code-keyword`, `code-string`, `code-function`, `code-property`, `code-comment` như mẫu trong interactive-elements.md.

## Số liệu chuẩn của U0 (dùng thống nhất ở mọi module)

| Chỉ số | Giá trị |
| --- | --- |
| Thực thể | 19: 12 thực thể mạnh (strong), 3 lớp con (subclass) của USER_ACCOUNT, 4 thực thể yếu (weak) |
| Quan hệ | 25: 20 quan hệ 1:N, 4 quan hệ N:M, 1 quan hệ 1:1, cộng một chuyên biệt hóa |
| Thuộc tính | 102; 2 đa trị, 5 dẫn xuất, 1 phức hợp |
| Bảng sau mapping | 25, trong đó 24 được tính; tối thiểu cho nhóm 5 người là 15 |
| Ràng buộc ngữ nghĩa ở 1.3 | 25 (bản nhóm phụ trách viết, đánh số 1 đến 25); tối thiểu là 10 |
| Tác nhân | learner, instructor, administrator (visitor không lưu trong CSDL); tối thiểu 2 |
| Rubric | 1.1 = 0.5; 1.2.1 = 0.5; 1.2.2 = 1.5; 1.3 = 1.0; EERD = 4.0; mapping = 2.5; tổng 10 |
