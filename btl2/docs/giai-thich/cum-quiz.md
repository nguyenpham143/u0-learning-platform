# Cụm Quiz: R08, R09, R15, R19, R23, R24

Cụm Quiz giữ sáu ràng buộc quanh quiz, câu hỏi, lựa chọn và lần làm bài. R19 và R23 cài trọn bằng khai báo trong `btl2/sql/01-tables.sql`. R08 và R15 cài một nửa bằng khai báo, nửa còn lại bằng trigger. R09 và R24 chỉ cài được bằng trigger trong `btl2/sql/03-triggers-quizzes.sql`. Câu chữ gốc của từng ràng buộc ở `btl1/report/1-3-semantic-constraints-group.md` (ràng buộc số n là Rnn). Score và Passed của lần làm là mục 2.2.2, giải thích riêng ở trang của mục đó.

## Vế nào khai báo, vế nào trigger

| Ràng buộc | Nội dung ngắn | Cách cài và đối tượng | Vì sao cài như vậy |
| --- | --- | --- | --- |
| R08 | Tối đa 5 lựa chọn; Multiple Choice đúng một đáp án đúng; Multiple Selection ít nhất hai | Khai báo: khóa chính `PK_ANSWER_OPTION` (QuizID, QuestionNo, OptionNo) cùng CHECK `CK_ANSWER_OPTION_R08_MaxFive` (`OptionNo BETWEEN 1 AND 5`). Trigger: `trg_ANSWER_OPTION_R08_OptionRules` và `trg_QUIZ_QUESTION_R08_TypeChange` | Số thứ tự lựa chọn chỉ nhận 1 đến 5 và không trùng trong một câu, nên một câu không thể có quá 5 lựa chọn. Số đáp án đúng lại là phép đếm trên nhiều dòng ANSWER_OPTION, so với QuestionType nằm ở bảng QUIZ_QUESTION; CHECK chỉ nhìn một dòng nên phần này cần trigger |
| R09 | Một lần làm chỉ chọn một lựa chọn cho mỗi câu Multiple Choice | Trigger `trg_SELECTS_R09_SingleChoice` và `trg_QUIZ_QUESTION_R09_TypeChange` | Điều kiện đếm số dòng SELECTS của một cặp lần làm và câu hỏi, nhưng chỉ khi câu đó là Multiple Choice. UNIQUE không gắn được điều kiện nằm ở bảng khác |
| R15 | DisplayOrder không trùng giữa LESSON và QUIZ trong một module | Khai báo: `UQ_LESSON_R15_Order`, `UQ_QUIZ_R15_Order` trên (CourseID, ModuleNo, DisplayOrder). Trigger: `trg_LESSON_R15_OrderVsQuiz` và `trg_QUIZ_R15_OrderVsLesson` | Trùng vị trí trong cùng một bảng thì UNIQUE chặn được. Một UNIQUE không trải qua hai bảng, nên trùng giữa bài học và quiz cần trigger ở cả hai phía |
| R19 | Trường của practice test | CHECK `CK_QUIZ_R19_PracticeTestFields` | QuizType, PassingScore và TimeLimitMinutes nằm trên cùng một dòng QUIZ |
| R23 | Lựa chọn được chọn thuộc quiz của lần làm | Khóa ngoại ghép `FK_SELECTS_QUIZ_ATTEMPT_R23` (AttemptID, QuizID) trỏ tới `UQ_QUIZ_ATTEMPT_R23_AttemptQuiz`, cùng `FK_SELECTS_ANSWER_OPTION` (QuizID, QuestionNo, OptionNo) | SELECTS mang QuizID hai lần: một lần ghép với lần làm, một lần ghép với lựa chọn. Vì là cùng một cột, hai khóa ngoại buộc lựa chọn và lần làm cùng một quiz mà không cần trigger |
| R24 | Bài liên quan của câu hỏi cùng khóa với quiz | Trigger `trg_QUIZ_QUESTION_R24_RelatedLesson` | Điều kiện so CourseID của LESSON với CourseID của QUIZ, hai bảng khác nhau với câu hỏi. Khóa ngoại `FK_QUIZ_QUESTION_LESSON_Related` chỉ bảo đảm bài học tồn tại |

Luật chung "vế nào khai báo được thì khai báo" và lý do của nó ở [cau-hoi-chung.md](cau-hoi-chung.md).

## Thao tác DML được kiểm

Danh sách đầy đủ câu lệnh nào kiểm ở trigger nào nằm ở các dòng 8, 9, 15, 19, 23, 24 trong bảng mục 6 của `btl2/docs/dac-ta-btl2.md`, và ở bảng chú thích đầu file `03-triggers-quizzes.sql`. Đoạn dưới giải thích vì sao mỗi ràng buộc cần kiểm ở những phía đó.

R08 bị phá từ hai phía. Phía ANSWER_OPTION là thêm, xóa, đổi IsCorrect, hoặc đổi khóa để chuyển một lựa chọn sang câu hỏi khác. Trigger gom mọi câu hỏi có trong cả `inserted` lẫn `deleted`, nên khi chuyển lựa chọn, cả câu bị mất lẫn câu được thêm đều được đếm lại. Phía QUIZ_QUESTION là đổi QuestionType khi câu đã có lựa chọn. Trigger chỉ đếm ở câu hỏi đã có ít nhất một lựa chọn. Lý do là quan hệ HAS_OPTION tham gia bán phần (ghi chú C09 của từ điển): câu hỏi được phép tồn tại khi chưa có lựa chọn nào. Hệ quả là mọi lựa chọn của một câu phải thêm trong một câu INSERT (mục 7.1 của đặc tả), hoặc lựa chọn đầu tiên phải tự nó hợp lệ.

R09 cũng có hai phía. Phía SELECTS là thêm một lựa chọn, hoặc đổi dòng chọn sang câu hỏi hay lần làm khác. Phía QUIZ_QUESTION là đổi một câu sang Multiple Choice khi đã có lần làm chọn nhiều lựa chọn của nó. Xóa dòng SELECTS không cần kiểm, vì xóa chỉ làm bớt số lựa chọn. Câu Multiple Selection có lựa chọn thì luôn có từ hai đáp án đúng trở lên, nên đổi nó sang Multiple Choice cũng bị R08 chặn; trigger R09 phía câu hỏi là lớp chặn thứ hai.

R15 bị phá khi thêm bài học hay quiz, hoặc khi UPDATE đổi DisplayOrder hay ModuleNo. Hai trigger chạy ở mọi UPDATE trên LESSON và QUIZ. Xóa không cần kiểm. Muốn đổi chỗ một bài học với một quiz thì phải dời một bên sang vị trí trống trước, vì một câu lệnh chỉ ghi được một bảng.

R24 bị phá khi thêm câu hỏi, đổi RelatedLessonID, hoặc chuyển câu hỏi sang quiz khác. Phía bên kia là dời bài học hay quiz sang khóa khác; đường này đóng bởi hai trigger giữ khóa `trg_LESSON_KeepCourse` và `trg_QUIZ_KeepCourse` của cụm Học tập (lỗi 50099). Xóa bài học đang được câu hỏi trỏ tới bị khóa ngoại chặn.

R19 và R23 là khai báo nên SQL Server tự kiểm ở mọi INSERT và UPDATE. Mọi khóa ngoại của cụm đều là NO ACTION. Vì vậy câu hỏi đã có lựa chọn không đổi khóa được, lựa chọn đã có người chọn không chuyển được, và lần làm đã có lựa chọn không đổi quiz được. Đây là lý do các trigger trên không phải xét trường hợp dòng cha đổi khóa kéo theo dòng con.

Mỗi trigger theo mẫu ở mục 5.5 của đặc tả: chạy AFTER một lần cho cả câu lệnh, xét mọi dòng trong `inserted` và `deleted`, THROW lỗi 50008, 50009, 50015 hoặc 50024 kèm dòng vi phạm đầu tiên. Vì vậy một câu lệnh chạm nhiều dòng mà chỉ một dòng sai vẫn bị chặn, và thông báo nêu đúng dòng sai đó.

## Dữ liệu mẫu dùng cho cụm

| Dòng trong `09-data-3-quizzes.sql` và `09-data-5-attempts.sql` | Dùng để |
| --- | --- |
| Mười quiz, trong đó quiz 3, 6, 9 là practice test (PassingScore 70, 60, 80) | Dữ liệu hợp lệ của R19; quiz 3 là quiz demo của mục 2.2.2 |
| Mọi câu Multiple Choice có đúng một đáp án đúng, mọi câu Multiple Selection có hai | Dữ liệu hợp lệ của R08; câu 1 của quiz 5 có đủ năm lựa chọn, mức tối đa |
| Câu 1 của quiz 1 (Multiple Choice) | Bước chặn R08 trong demo: thêm đáp án đúng thứ hai |
| Lần làm 1 trên practice test 3 | Bước chặn R09 trong demo: chọn thêm lựa chọn thứ hai ở câu 1 |
| Quiz 1 ở vị trí 4 của module 1 khóa 1, sau ba bài học | Bước chặn R15 trong demo: dời bài học 3 sang vị trí 4 |
| Mọi RelatedLessonID trỏ tới bài cùng khóa | Dữ liệu hợp lệ của R24; bước chặn trỏ câu 1 của quiz 1 sang bài 8 của khóa 2 |
| Mười bốn lần làm, SELECTS luôn cùng quiz với lần làm | Dữ liệu hợp lệ của R09 và R23 |

## Bằng chứng chạy

Test của R08, R09, R15, R24 ở `btl2/sql/tests/test-03-quizzes.sql`; vế khai báo của R08, R15, R19, R23 có thêm case ở `btl2/sql/tests/test-01-tables.sql`. Số case chặn và case cho qua của từng ràng buộc ở [b20-bang-dem-case.md](../b20-bang-dem-case.md); bảng đó chưa tính 22 case soát thêm ngày 3/12. Chạy riêng file test của cụm bằng `python tools/chay_btl2.py test test-03-quizzes.sql`.

Demo nằm trong phần Quiz cluster của `btl2/sql/demo/demo-constraints.sql`, chạy bằng `python tools/chay_btl2.py demo demo-constraints.sql`. Có bốn bước bị chặn (R08, R09, R15, R24, lần lượt ra lỗi 50008, 50009, 50015, 50024) và một bước cho qua: đáp án đúng của câu 1 quiz 1 chuyển từ lựa chọn 1 sang lựa chọn 2 trong một câu UPDATE. Ảnh kết quả ở `btl2/docs/hinh/B16-1-test-r08-r09-r15-r24.png` và `btl2/docs/hinh/B16-2-demo-r08-r09-r15-r24.png`.

## Kết quả soát

Vai C soát ngày 3/12/2026 (issue 14, nhánh `soat-cum-quiz`), trên database dựng lại từ `main` ở commit `971ca70` trong SQL Server 2022 Developer chạy bằng Docker. Trước khi soát, cả bộ cho `test: 12 files, 528 PASS, 0 FAIL, 0 with SQL errors.` Hai bản rà soát dự án (1/12 và 3/12) không có phát hiện nào chạm cụm này.

**Đối chiếu câu chữ.** Cả sáu ràng buộc khớp câu chữ 1.3, không có chỗ để lọt.

| Ràng buộc | Nhận xét |
| --- | --- |
| R08 | Khớp. "Tối đa 5" do khóa chính cộng CHECK; số đáp án đúng do trigger đếm ở cả câu bị mất lẫn câu được thêm lựa chọn. Hai chỗ trigger cho qua mà câu chữ cũng cho phép: câu Multiple Choice chỉ có đúng một lựa chọn (là đáp án đúng), và câu Multiple Selection mà mọi lựa chọn đều đúng. Câu hỏi chưa có lựa chọn được bỏ qua, đúng ghi chú C09 của từ điển |
| R09 | Khớp. Chỉ giới hạn câu Multiple Choice; câu Multiple Selection chọn bao nhiêu cũng được, đúng câu chữ. Không phụ thuộc lần làm đã nộp hay chưa, cũng đúng câu chữ |
| R15 | Khớp. UNIQUE trong từng bảng, trigger giữa hai bảng; vị trí trùng ở module khác hay khóa khác vẫn được phép |
| R19 | Khớp, và chặn thêm một điều câu chữ không nói: `TimeLimitMinutes > 0`. Câu chữ chỉ đòi hai trường khác NULL và PassingScore từ 0 đến 100. Thời gian làm bài 0 phút vô nghĩa nên chặn thêm là hợp lý; ghi lại để trả lời được nếu giảng viên hỏi |
| R23 | Khớp. Hai khóa ngoại ghép cùng dùng cột QuizID của SELECTS |
| R24 | Khớp. RelatedLessonID được NULL, đúng vì RELATES_TO là quan hệ tùy chọn |

**Thao tác chưa có case.** 22 case mới thêm vào cuối `test-03-quizzes.sql`, tên bắt đầu bằng "review". Tất cả PASS, file cho `test: 1 files, 68 PASS, 0 FAIL, 0 with SQL errors.`

| Ràng buộc | Thao tác thêm case | Kết quả |
| --- | --- | --- |
| R08 | Chuyển một đáp án đúng sang câu khác, câu nhận bị sai (nhìn từ phía câu nhận); một câu DELETE chạm hai câu hỏi; một câu INSERT chạm hai câu hỏi; đổi khóa câu hỏi đang có lựa chọn; chuyển một lựa chọn sai sang câu hỏi của quiz khác (cho qua) | Chặn đúng 50008, khóa ngoại 547, và cho qua đúng |
| R09 | Chuyển dòng chọn sang lần làm khác đã trả lời câu đó (đổi AttemptID); chuyển một lựa chọn đã có người chọn sang câu khác | Chặn đúng 50009 và khóa ngoại 547 |
| R15 | Một câu UPDATE dời nhiều bài học, một bài rơi vào vị trí của quiz; đổi chỗ hai bài học trong một câu (cho qua); dời bài học đi trước rồi quiz mới vào (cho qua) | Đúng |
| R24 | Dời bài học sang khóa khác; dời quiz sang khóa khác; xóa bài học đang được trỏ tới; một câu UPDATE chạm câu hỏi của hai quiz | Chặn đúng 50099, 547 và 50024 |
| R19 | Các case cũ chỉ dùng INSERT. Case mới dùng UPDATE: quiz thường có thời gian làm bài; đổi sang practice test mà chưa điền hai trường; PassingScore -1; practice test đổi về quiz thường mà giữ hai trường; thời gian 0 phút; biên PassingScore 0 rồi đổi về quiz thường (cho qua) | Đúng |
| R23 | Đổi QuizID của một dòng chọn; đổi quiz của lần làm đã có lựa chọn | Chặn đúng 547 |

**Dữ liệu mẫu.** Score và Passed của mười bốn lần làm sau khi dựng khớp đúng bảng giá trị mong đợi ở đầu `09-data-5-attempts.sql`. Không có dòng nào vô lý. Ba chỗ có thể nói thêm nếu giảng viên hỏi, không cần sửa. Thứ nhất, mọi quiz đều đứng sau tất cả bài học trong module, nên dữ liệu không có ví dụ quiz chen giữa hai bài học; R15 vẫn được demo vì bước chặn dời bài học vào vị trí của quiz. Thứ hai, câu hỏi nào cũng đã có lựa chọn, nên trường hợp câu hỏi chưa có lựa chọn (tham gia bán phần) chỉ thấy trong test. Thứ ba, quiz 9 và 10 chưa có lần làm nào; điều này hợp lý vì khóa 6 đang In Review và khóa 7 đang Needs Fixes.

**Kết luận.** Không tìm thấy lỗi trong cụm Quiz. Không có case FAIL.
