# Module 6: Đếm bảng và vấn đáp

File ra: `btl1/on-tap/modules/06-van-dap.html`, `<section class="module" id="module-6" style="background: var(--color-bg-warm)">`, số module "06".

Tiêu đề: "Đếm bảng và phòng vấn đáp". Phụ đề: "Biện luận 24 bảng, luyện các câu hỏi khó, và biết trước điểm yếu của bài".

## Teaching arc

Ẩn dụ: phiên tòa. Thầy là thẩm phán, nhóm là luật sư bào chữa cho thiết kế. Luật sư giỏi không cãi bằng cảm tính: mỗi câu trả lời dẫn một "bằng chứng" (slide 2A, 2B, 3A, giáo trình Elmasri, một nguồn Udemy ở 1.1, hoặc một dòng trong đề), và khi bằng chứng bất lợi thì thừa nhận gọn rồi chuyển sang hướng khắc phục.

Câu mở: "Đến đây bạn đã có đủ nội dung. Module này là buổi tập dượt: nghe câu hỏi, trả lời trong 30 giây, có lý do, có bằng chứng."

Ý chính: câu trả lời mạnh nhất có ba phần: kết luận, lý do, đánh đổi hoặc cách khắc phục. Với điểm yếu thật, thừa nhận ngắn gọn và nêu cách sửa ở BTL2 có sức thuyết phục hơn cãi.

## Màn 1: Ba loại bảng bị hạn chế khi đếm

Ba card (từ đề bài, Part 3 của báo cáo nhắc lại):

Card 1: bảng sinh từ lớp cha hoặc lớp con chỉ được tính khi thực thể đó có thuộc tính riêng VÀ quan hệ riêng.
Card 2: mọi bảng sinh từ thuộc tính đa trị chỉ tính chung là một, dù có bao nhiêu thuộc tính đa trị.
Card 3: bảng tách riêng từ quan hệ 1:1 hay 1:N chỉ được tính khi có biện luận.

Một câu: bảng từ thực thể thường và từ quan hệ N:M được tính vô điều kiện. Mức tối thiểu cho nhóm 5 người là 15 bảng (số sinh viên nhân 3).

## Màn 2: Biện luận 24 bảng (CODE ↔ LỜI GIẢI THÍCH, bắt buộc)

Nhãn trái "BÁO CÁO", nhãn phải "NÓI CHO DỄ HIỂU". Chép nguyên văn `btl1/mapping/mapping.md` dòng 24 đến 31:

```text
| Source of the tables | Tables | Counted |
| --- | --- | --- |
| Regular entity types | 12 | 12 |
| Subclasses of USER_ACCOUNT | 3 | 3 |
| Weak entity types | 4 | 4 |
| N:M relationship types | 4 | 4 |
| Multivalued attributes of COURSE | 2 | 1 |
| Total | 25 | 24 |
```

Ý giải thích từng dòng: dòng tiêu đề; dòng kẻ; 12 thực thể thường (kể cả USER_ACCOUNT, vốn có thuộc tính riêng và quan hệ riêng SUBMITS, WRITES) đều tính; 3 lớp con đều tính vì mỗi lớp có hai thuộc tính riêng và quan hệ mà lớp anh em không có (LEARNER có ENROLLS, INSTRUCTOR có TEACHES, ADMINISTRATOR có DECIDES và EVALUATES); 4 thực thể yếu có thuộc tính riêng nên tính; 4 bảng N:M tính vô điều kiện; hai bảng đa trị COURSE_LEARNING_OUTCOME và COURSE_REQUIREMENT chỉ tính là một; tổng 25 bảng, 24 được tính. Câu cuối: mọi quan hệ 1:1 và 1:N đều giữ làm khóa ngoại, không tách bảng nào, nên không có bảng nào cần biện luận kiểu thứ ba.

Ngay dưới là DRAG AND DROP, id `dnd-m6`: kéo tên bảng vào đúng nguồn. Năm chip: COURSE_REQUIREMENT, SELECTS, ANSWER_OPTION, ADMINISTRATOR, TOPIC. Năm ô thả theo thứ tự xáo trộn: "Sinh từ thuộc tính đa trị" (COURSE_REQUIREMENT), "Sinh từ quan hệ N:M" (SELECTS), "Sinh từ thực thể yếu" (ANSWER_OPTION), "Sinh từ lớp con của chuyên biệt hóa" (ADMINISTRATOR), "Sinh từ thực thể thường" (TOPIC).

Card "thử sức chịu đựng": nếu thầy không công nhận LEARNER (vì hai thuộc tính đều tùy chọn) thì còn 23; nếu không công nhận cả ba lớp con thì còn 21; vẫn trên 15. Câu nói mẫu: "Dù thầy loại hết bảng lớp con, lược đồ vẫn còn 21 bảng được tính."

## Màn 3: Tập dượt vấn đáp (GROUP CHAT, bắt buộc), id `chat-m6`

Hai nhân vật: "Thầy" (actor-1, avatar "T") và "Nhóm 5" (actor-2, avatar "N5"). Khoảng 12 tin, nhịp hỏi đáp nhanh:

Thầy: "Em nói hệ thống miễn phí. Vậy tiền quyên góp lưu ở đâu?"
Nhóm 5: "Dạ không lưu ạ. 1.2.1 ghi rõ quyên góp xử lý ngoài CSDL, nhóm tập trung vào quá trình học."
Thầy: "MODULE yếu, LESSON mạnh. Bài giảng sống được ngoài module à?"
Nhóm 5: "Dạ không. Việc phụ thuộc đó nhóm vẽ bằng tham gia toàn phần ở HAS_LESSON. LESSON có mã riêng như Udemy nên không phải thực thể yếu, và tránh khóa ba cột lan sang LESSON_PROGRESS, RELATES_TO, CONCERNS."
Thầy: "Sao ghi danh lại là thực thể?"
Nhóm 5: "Vì tiến độ, lần làm quiz, câu hỏi và đánh giá đều bám vào lần ghi danh. Quan hệ không tham gia quan hệ khác được, nên phải là thực thể. Đổi lại, luật một học viên một lần mỗi khóa thành ràng buộc 10."
Thầy: "Chuyên biệt hóa em map kiểu gì, vì sao?"
Nhóm 5: "Dạ 8A. Chuyên biệt hóa là overlapping nên 8B và 8C không hợp, và mỗi lớp con cần bảng riêng để TEACHES, ENROLLMENT, DECIDES, EVALUATES trỏ khóa ngoại vào."
Thầy: "Ràng buộc 12 chỉ là miền giá trị thôi mà?"
Nhóm 5: "Dạ đúng, đó là ràng buộc mỏng nhất. Nếu thầy không tính thì còn 24, vẫn trên mức 10."
Thầy: "Đếm bảng thế nào ra 24?"
Nhóm 5: "12 thực thể thường, 3 lớp con có thuộc tính và quan hệ riêng, 4 thực thể yếu, 4 bảng N:M, hai bảng đa trị tính là một. Không tách bảng nào từ 1:1 hay 1:N."

Nút: "Tin tiếp", "Chạy hết", "Xem lại".

## Màn 4: Ngân hàng câu hỏi khó (pattern cards, mỗi card: câu hỏi, câu trả lời mẫu, bằng chứng)

Chia theo nhóm, khoảng 14 card. Mỗi card có ba phần nhỏ: "Thầy hỏi", "Trả lời", "Bằng chứng". Viết câu trả lời ngắn, nói được.

Phạm vi:
1. "Sao chỉ khảo sát mỗi Udemy?" Trả lời: đề cần hệ thống tham khảo; Udemy có đủ cấu trúc giảng viên, khóa, section, quiz, duyệt xuất bản, Q&A, đánh giá; bài mẫu 9 điểm cũng chỉ khảo sát Shopee. Bằng chứng: mục 1.1, 13 nguồn Udemy trong References.
2. "Sao mọi giảng viên phải được duyệt, Udemy đâu có?" Trả lời: Udemy chỉ duyệt người bán khóa có phí [2]; nền tảng miễn phí không có doanh số để lộ khóa kém nên lọc người dạy từ đầu; thể hiện bằng INSTRUCTOR_APPLICATION và ràng buộc 16.

Thực thể và thuộc tính:
3. "QUIZ_ATTEMPT sao không là thực thể yếu?" Trả lời: có AttemptID riêng; nó phụ thuộc hai thứ (ENROLLMENT và QUIZ), làm yếu thì cần hai chủ và khóa nhiều cột lan sang SELECTS. AttemptNo là thuộc tính đơn để hiển thị lần làm thứ mấy.
4. "LearningOutcome là đa trị, vậy thứ tự hiển thị lưu ở đâu?" Trả lời thật: thuộc tính đa trị là một tập hợp nên không giữ thứ tự; khóa (CourseID, LearningOutcome) chỉ chặn trùng. Nếu cần thứ tự thì phải thành thực thể có số thứ tự; nhóm chấp nhận đơn giản hóa này.
5. "AverageRating của em có giống Udemy?" Trả lời: không, U0 dùng trung bình đơn giản của các đánh giá Visible, làm tròn một chữ số; Udemy dùng điểm có trọng số. Đây là đơn giản hóa có chủ ý.
6. "Sao WRITES nối USER_ACCOUNT mà không nối LEARNER hay INSTRUCTOR?" Trả lời: người trả lời có thể là học viên hoặc giảng viên; gắn ở lớp cha tránh phải dùng union type hay hai khóa ngoại; ai được trả lời là ràng buộc 13.
7. "Sao có TEACHES.IsOwner thay vì một quan hệ OWNS riêng?" Trả lời: chủ khóa cũng là một giảng viên của khóa; một quan hệ OWNS riêng sẽ phải thêm ràng buộc "chủ phải nằm trong danh sách giảng viên". Dùng cờ IsOwner thì chỉ cần ràng buộc 3 (đúng một chủ). Udemy cũng coi owner là một instructor có quyền riêng [3].

EERD:
8. "Tại sao không có union type hay quan hệ bậc ba?" Trả lời: đề để tùy chọn; nhóm cân nhắc quan hệ bậc ba gợi ý khóa học và quyết định không thêm vì không có nghiệp vụ Udemy nào cần (quyết định D4).
9. "Sao chỉ có một quan hệ 1:1?" Trả lời: đề bắt có, không bắt nhiều; RATES có nghĩa nghiệp vụ thật. Bài mẫu có 5 quan hệ 1:1 nhưng U0 không ép thêm.

Mapping và BTL2:
10. "Sao không lưu thuộc tính dẫn xuất cho nhanh?" Trả lời: một quy tắc cho cả năm thuộc tính là tính bằng view để không bao giờ lệch dữ liệu; nếu BTL2 cần tốc độ thì mới lưu và phải có trigger duy trì.
11. "Khóa thay thế ở khắp nơi, sao không dùng Email làm khóa?" Trả lời: Email là khóa thứ hai (UNIQUE) nhưng có thể đổi; khóa ngoại trỏ vào mã số ổn định không phải cập nhật dây chuyền. Udemy cũng dùng mã số.
12. "Lược đồ có cài được nguyên vẹn ở BTL2 không?" Trả lời: có; nhóm đã viết CREATE TABLE cho 25 bảng, dựng trên SQLite, nạp dữ liệu mẫu, và 12 câu sai đều bị khóa, khóa ngoại, NOT NULL, UNIQUE hoặc CHECK chặn đúng.
13. "TOPIC.Name trùng nhau thì sao?" Trả lời thật: thiết kế giữ đúng U0, chưa đặt UNIQUE cho TOPIC.Name; thêm UNIQUE ở BTL2 là vô hại.
14. "Ràng buộc 6 nói ít nhất 5 bài giảng, vậy khóa Draft 0 bài có vi phạm không?" Trả lời: không, ràng buộc 6 chỉ kiểm lúc gửi duyệt, khớp với phía COURSE bán phần trong HAS_MODULE.

## Màn 5: Điểm yếu đã biết (bảng, trung thực)

Tiêu đề màn: "Biết trước để không bị bất ngờ". Bảng ba cột: điểm yếu, thầy có thể hỏi, cách trả lời và hướng sửa ở BTL2.

| Điểm yếu | Thầy có thể hỏi | Trả lời và hướng sửa |
| --- | --- | --- |
| Cây category hai tầng không được ép | "Cái gì chặn một category cấp ba, hay một category tự làm cha của chính nó?" | Hiện chưa có ràng buộc nào chặn; ứng viên "danh mục của khóa phải là danh mục con" đã được nhóm cân nhắc nhưng chưa đưa vào. BTL2 thêm trigger trên CATEGORY |
| Tính total của chuyên biệt hóa không được khóa ép | "Bảng nào bảo đảm mọi tài khoản có ít nhất một vai?" | Không bảng nào; BTL2 dùng thủ tục đăng ký thêm USER_ACCOUNT và LEARNER trong một giao dịch |
| "Chỉ ghi danh vào khóa Live" có ở 1.2.1 nhưng không có trong 25 ràng buộc | "1.2.1 nói enroll in any live course, ràng buộc nào giữ luật này?" | Thừa nhận đây là luật nghiệp vụ còn thiếu trong 1.3; BTL2 thêm trigger trước khi thêm ENROLLMENT kiểm COURSE.Status là Live (cách cài đã ghi sẵn trong từ điển) |
| Ràng buộc 12 là miền giá trị; vế "tối đa 5 lựa chọn" của ràng buộc 8 vẽ được bằng (min, max); vế "chỉ INSTRUCTOR được chọn" của ràng buộc 14 là phân quyền | "Mấy cái này EERD vẽ được hoặc không phải ràng buộc dữ liệu" | Thừa nhận từng vế, chỉ ra phần còn lại vẫn hợp lệ; dù trừ cả ba vẫn trên mức 10 |
| AttemptNo suy ra được từ thứ tự StartedAt | "AttemptNo có phải thuộc tính dẫn xuất không?" | Có thể coi là dư thừa; nhóm lưu để hiển thị lần làm thứ mấy, BTL2 có thể bỏ cột và tính bằng view |
| ENROLLMENT.Status Completed không bị ép khớp với tiến độ | "Completed mà chưa học hết thì sao?" | Ứng viên "CompletedAt có khi và chỉ khi Status là Completed" đang dự phòng; BTL2 thêm CHECK cho vế này |

Callout cuối màn: điểm yếu không làm mất điểm bằng việc không biết mình có điểm yếu. Câu "Dạ phần này nhóm chưa ép, ở BTL2 nhóm sẽ cài bằng trigger X" cho thấy nhóm hiểu thiết kế.

## Màn 6: Thẻ ghi nhớ trước giờ vào phòng

Một lưới "số phải thuộc" (badge lớn): 19 thực thể (12, 3, 4); 25 quan hệ (20 1:N, 4 N:M, 1 1:1); 102 thuộc tính; 4 quan hệ định danh; 1 quan hệ đệ quy; 2 đa trị, 5 dẫn xuất, 1 phức hợp; 25 bảng, 24 được tính, tối thiểu 15; 25 ràng buộc, tối thiểu 10; 3 vai lưu trong CSDL, tối thiểu 2 tác nhân.

Một card "câu mở đầu 30 giây" nhắc lại câu ở module 1.

## Quiz cuối module (bắt buộc), id `quiz-m6`, 5 câu tổng hợp

Câu 1. Thầy nói: "LEARNER chỉ có hai thuộc tính tùy chọn, thầy không tính bảng này." Câu trả lời tốt nhất? Đúng: "Dạ LEARNER có hai thuộc tính riêng và quan hệ riêng ENROLLS nên theo đúng điều kiện của đề vẫn được tính; nếu thầy không tính thì lược đồ vẫn còn 23 bảng." Sai: "Dạ vậy nhóm em bỏ LEARNER"; "Dạ thuộc tính tùy chọn cũng là thuộc tính" (không đủ, thiếu quan hệ riêng); "Dạ do đề cho phép".

Câu 2. Thầy hỏi: "Hai bảng đa trị sao chỉ tính một?" Đúng: đề quy định mọi bảng sinh từ thuộc tính đa trị chỉ tính chung là một. Sai: "Vì COURSE_REQUIREMENT không có khóa"; "Vì một bảng là thực thể yếu"; "Vì nhóm tự chọn".

Câu 3. Thầy hỏi điều gì ngăn một category tự làm cha của chính nó. Câu trả lời nên là? Đúng: thừa nhận khóa ngoại không chặn được, hiện chưa có ràng buộc, BTL2 thêm trigger. Sai: "Khóa ngoại ParentCategoryID chặn rồi"; "Quan hệ đệ quy không cho phép"; "NOT NULL chặn".

Câu 4. Thầy: "Nếu tách RATES thành bảng riêng thì có thêm một bảng được tính không?" Đúng: chỉ được tính nếu có biện luận, và ở đây không có lý do tách vì khóa ngoại UNIQUE đã đủ; nhóm giữ làm khóa ngoại. Sai: "Có, tự động thêm một bảng"; "Không, 1:1 không bao giờ thành bảng"; "Có, vì RATES là N:M".

Câu 5. Thầy hỏi một câu bạn chưa chuẩn bị, về một thuộc tính bạn không nhớ. Cách xử lý tốt nhất? Đúng: mở từ điển hoặc 1.2.2 trong báo cáo, đọc đúng định nghĩa và nói lý do theo quy tắc chung của nhóm (ví dụ quy tắc toàn phần, quy tắc dẫn xuất). Sai: "Đoán cho nhanh"; "Nói là phần của bạn khác"; "Đổi chủ đề".

## Tooltip cần có

biện luận (justification), counted table (bảng được tính), multivalued attribute, subclass, N:M, union type, ternary relationship (quan hệ bậc ba), view, surrogate key, secondary key, trigger, transaction, (min, max) notation, domain constraint, D4 (quyết định thiết kế số 4 của nhóm), Visible, Hidden.

## Đọc thêm

`btl1/on-tap/briefs/00-chung.md` (đọc trước). Trong `/Users/nguyendinhdangkhoa0809/.claude/skills/codebase-to-course/references/`: `content-philosophy.md`, `gotchas.md`; `interactive-elements.md` các mục Code ↔ English Translation Blocks, Multiple-Choice Quizzes, Drag-and-Drop Matching, Group Chat Animation, Callout Boxes, Pattern/Feature Cards, Glossary Tooltips; `design-system.md` mục Module Structure.

## Nối module

Trước: module 5 về ánh xạ. Đây là module cuối: kết bằng một dòng động viên ngắn, không sáo rỗng, ví dụ "Bạn không cần nhớ hết 102 thuộc tính. Bạn cần nhớ các quy tắc nhóm đã dùng để quyết định chúng."
