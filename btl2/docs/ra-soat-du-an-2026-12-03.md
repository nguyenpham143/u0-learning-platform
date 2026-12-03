# Báo cáo rà soát dự án và kiểm tra PR #8 (03/12/2026)

Báo cáo này tổng hợp kết quả rà soát độc lập toàn bộ dự án BTL2 Nhóm 5 môn Hệ cơ sở dữ liệu (CO2014, HCMUT, học kỳ 261) trên nhánh `main` (`152f7a6`, nền SQL từ `51fcc69`) và nhánh đang mở PR #8 (`origin/tai-lieu-bon-diem-sot`, `e45162c`), sau hai đợt vá lớn từ PR #6 (`5893874`) và PR #7 (`51fcc69`).

Quá trình rà soát thực hiện ở chế độ **chỉ đọc tuyệt đối** trên mã nguồn (không sửa file theo dõi, không đụng `btl2/.env`), kết hợp `/swarm` (`sync-tester`, `verifier`, `monitor`) và `/run-workflow` chạy song song 5 góc độ độc lập (SQL Schema/Views/Triggers, SQL Procs/Funcs/Seed/Tests, Express API, React Web, Tài liệu/Tools/PR #8), rồi đối chiếu lại từng phát hiện trực tiếp trên file nguồn cùng [ra-soat-du-an-2026-12-01.md](ra-soat-du-an-2026-12-01.md) để loại bỏ trùng lặp và dương tính giả.

> **Phạm vi chưa chạy trực tiếp (`Not checked`):** Máy thực hiện rà soát (macOS) chưa cài SQL Server, `sqlcmd` và Docker (`sqlcmd not found`, `docker not found`), nên chưa chạy lại trực tiếp `python3 tools/chay_btl2.py dung` và `test` trên máy này. Toàn bộ phần SQL được rà soát tĩnh trên mã nguồn và đối chiếu số liệu với PR #7 (`51fcc69`) và PR #8.

---

## 1. Tổng quan trạng thái repo và kiểm tra tự động ngày 03/12/2026

| Hạng mục | Kiểm tra đã thực hiện | Kết quả quan sát được | Trạng thái |
| --- | --- | --- | --- |
| Nhánh `main` | `git log -n 10 main` | Mới nhất `152f7a6` (`2026-12-02 09:37:59 +0700`, `Dang Khoa`: *Cập nhật tiến độ BTL2 ngày 2/12*) | Sạch |
| Pull Request #8 | `gh pr view 8` & `git diff main..origin/tai-lieu-bon-diem-sot` | Nhánh `tai-lieu-bon-diem-sot` (`e45162c`), trạng thái `OPEN`, sửa 4 file tài liệu (`+7/-6`) | Cần chỉnh 2 điểm trước khi merge |
| Unit test API Express | `npm ci && npm test --prefix btl2/app/server` | `node --test`: **155 pass, 0 fail**, 0 skipped (test dùng mock DB) | Đạt |
| Build giao diện Web | `npm ci && npm run build --prefix btl2/app/web` | `vite build` thoát 0 trong `408ms`; ra `dist/assets/index-GoBg_ZX7.js` (`1,144.11 kB`, có cảnh báo chunk > 500 kB) | Đạt (có warning bundle) |
| Kiểm đếm tĩnh SQL | Quét file trong [btl2/sql/](../sql/) | 25 bảng, 25 PK, 34 FK, 40 CHECK, 8 UNIQUE, 4 mục lọc duy nhất, **38 trigger** (33 ràng buộc/giữ + 5 Score/Passed), 12 file `test-*.sql` với **521** `EXEC test.Expect*` | Khớp tài liệu |
| Chạy SQL Server (`dung`/`test`) | Không khả dụng trên máy rà soát | `sqlcmd not found`, `docker not found` | **Not checked** |

---

## 2. Đối chiếu 4 điểm của PR #8 (`tai-lieu-bon-diem-sot`)

| Điểm trong PR #8 | File sửa trong PR #8 | Kết quả đối chiếu với mã thật trên `main` | Ghi chú |
| --- | --- | --- | --- |
| Điểm 1: Cập nhật 38 trigger (33 ràng buộc, 5 Score/Passed) và 521 PASS theo `51fcc69` | [kich-ban-demo.md](kich-ban-demo.md#L3-L23) | **Khớp 100%.** `03-triggers-*.sql` có 29 trigger (accounts: 4, courses: 7, interaction: 4, learning: 7, quizzes: 7), `04-trigger-2-2-1.sql` có 4 trigger -> 33 trigger ràng buộc/giữ; `05-trigger-2-2-2.sql` có 5 trigger -> tổng 38 trigger. 12 file test (trừ `test-00-harness.sql`) có 521 case. | Hợp lệ |
| Điểm 2: Thêm `PAYLOAD_TOO_LARGE` vào danh sách mã lỗi không từ SQL Server | [dac-ta-btl2.md](dac-ta-btl2.md#L559) | **Khớp 100%.** Trong `btl2/app/server/src/` có đúng 5 mã chuỗi: `BAD_REQUEST`, `NOT_FOUND`, `PAYLOAD_TOO_LARGE`, `DB_UNAVAILABLE`, `INTERNAL`. | Hợp lệ |
| Điểm 3: Giữ `CONVERT(NVARCHAR(16), ..., 120)` trong thông báo của `trg_COURSE_R05_KeepPublishedAt` | [ke-hoach-btl2.md](ke-hoach-btl2.md#L577) | **Khớp & có chủ đích.** [03-triggers-courses.sql](../sql/03-triggers-courses.sql#L136-L142) so điều kiện đầy đủ tới giây (`DATETIME2(0)`) nhưng format thông báo tới phút giống `trg_TAGGED_WITH_R05_LockedAfterLive` (L116) và [test-03-courses.sql](../sql/tests/test-03-courses.sql#L338-L342). | Hợp lệ |
| Điểm 4: Lệnh `git archive` tự gắn `$(date +%F)` và bổ sung bước dựng lại gói + PDF trước 6/12 | [bao-cao/README.md](bao-cao/README.md#L192-L194), [ke-hoach-btl2.md](ke-hoach-btl2.md#L39) | **Có 2 lỗi cần chỉnh trước khi merge:** thiếu `mkdir -p outputs/nop-bai` khiến lệnh `git archive` lỗi trên bản clone sạch (mã `D2`); thân PR #8 ghi đã chạy `test` và `dung` ngày 3/12 trong khi L577 của chính PR ghi không chạy lại vì SQL Server tắt (mã `D3`). | Cần sửa (`D2`, `D3`) |

---

## 3. Bảng tổng hợp 13 phát hiện đã kiểm chứng (đặt mã tiếp nối bản 01/12)

> Các mã từ bản [ra-soat-du-an-2026-12-01.md](ra-soat-du-an-2026-12-01.md) đã xử lý ở PR #6/#7 (`S1`, `S2`, `S4`, `S5`, `A1`, `A2`, `U2`, `P1`, `R3`) hoặc đã chốt ngoại lệ có chủ đích (`S3`, `W1`, `W3`, `A3`) không lặp lại. Riêng `U1`, `L1` và cảnh báo chunk Vite được tách phần còn tồn đọng rõ ràng để Claude kiểm.

| Mã | Mức độ | Nhóm | Vị trí chính xác | Tóm tắt vấn đề & hướng xử lý gọn nhất |
| --- | --- | --- | --- | --- |
| S6 | **Must fix** | SQL Trigger (R14) | [03-triggers-interaction.sql](../sql/03-triggers-interaction.sql#L60-L84) | `trg_QUESTION_REPLY_R14_MarkedByInstructor` có thể bị qua mặt bằng một câu `UPDATE` nhiều dòng đổi `(QuestionID, ReplyNo)` sang ô đang có `IsTopAnswer = 1` ở khóa khác. Cần thêm `@MovedQuestion` (`UPDATE(QuestionID)`) vào điều kiện kích hoạt kiểm tra `TEACHES`. |
| U3 | **Should fix** | Frontend Modal State | [CourseFormModal.jsx](../app/web/src/pages/CourseFormModal.jsx#L88-L152), [CourseListPage.jsx](../app/web/src/pages/CourseListPage.jsx#L157-L163) | Nút `Cancel`, nút `X`/Esc đóng modal và nút ngược chiều (`Delete` lúc đang `saving`, `Save` lúc đang `deleting`) không bị khóa khi request đang chạy. Đóng modal giữa lúc `PUT` làm `dialog.course === null`, hiện sai toast tạo mới hoặc đóng nhầm modal mới mở. |
| U4 | **Should fix** | Frontend Error State | [CourseListPage.jsx](../app/web/src/pages/CourseListPage.jsx#L58-L97) | Dùng chung một state `error` cho `/courses` và `/lookups/categories`: `/courses` thành công (L74) gọi `setError(null)` xóa luôn lỗi tải danh mục (L95), khiến dropdown Category rỗng im lặng. Cần tách `categoryError` riêng. |
| U5 | **Should fix** | Frontend `useLatest` *(tồn đọng của U1)* | [StatisticsPage.jsx](../app/web/src/pages/StatisticsPage.jsx#L22-L39), [L171-L176](../app/web/src/pages/StatisticsPage.jsx#L171-L176), [L229](../app/web/src/pages/StatisticsPage.jsx#L229) | `useLatest` (L32) giữ nguyên `data` và `error` cũ khi `loading: true`. Bấm xóa ngày `As of` (`asOfText = null`) trong lúc đang tải streak khiến L229 render chuỗi `"up to null."` (hoặc `"on null"` nếu `Value === 0`), đồng thời lỗi cũ vẫn dính trên màn hình. |
| U6 | **Should fix** | Frontend Race Condition | [CourseListPage.jsx](../app/web/src/pages/CourseListPage.jsx#L144-L155), [L229](../app/web/src/pages/CourseListPage.jsx#L229) | `openEdit` dùng 1 biến `busyId` và không có `requestRef` chống response về muộn. Bấm `Edit` hai dòng liên tiếp khi mạng trễ làm spinner tắt sớm và mở/ghi đè nhầm sang khóa học của request về sau. |
| D2 | **Should fix** | Tài liệu đóng gói (PR #8) | [bao-cao/README.md](bao-cao/README.md#L192-L194) | Lệnh `git archive ... -o "outputs/nop-bai/group5-btl2-$(date +%F).zip"` lỗi exit `128` trên bản clone sạch vì `outputs/nop-bai/` bị `.gitignore` bỏ qua và không tự tạo thư mục cha. Cần thêm `mkdir -p outputs/nop-bai &&`. |
| D3 | **Should fix** | Nhật ký PR #8 | [ke-hoach-btl2.md](ke-hoach-btl2.md#L577) vs `gh pr view 8` | Thân PR #8 ghi đã chạy `test` 521 PASS và `dung` ngày 3/12 trên commit PR, trái với chính dòng 577 trong commit `e45162c` của PR #8 (*"`dung` và `test` không chạy lại vì SQL Server đang tắt"*). |
| L2 | **Nice to have** | SQL Proc (2.3) | [07-proc-2-3.sql](../sql/07-proc-2-3.sql#L148-L149) | `usp_Course_Statistics` sắp xếp cuối cùng theo `c.Title` mà thiếu `, c.CourseID` làm tiêu chí tách hòa (khác với `usp_Course_Search` ở L85), dù `Title` không `UNIQUE` toàn cục giữa các giảng viên khác nhau. |
| L3 | **Nice to have** | SQL Test (2.3) | [test-07-proc-2-3.sql](../sql/tests/test-07-proc-2-3.sql#L79-L99) | Chưa có test cho ký tự thoát `\` (`07-proc-2-3.sql:L59`) và chưa có test khớp dương (`Title` chứa thật `%`, `_`, `[`, `\`); nếu mất `REPLACE(@Keyword, N'\', N'\\')` bộ test hiện tại vẫn 100% PASS. |
| L4 | **Nice to have** | API / SQL Date Boundary *(L1 cũ chưa làm)* | [params.js](../app/server/src/params.js#L20-L29), [07-proc-2-3.sql](../sql/07-proc-2-3.sql#L143), [08-func-2-4.sql](../sql/08-func-2-4.sql#L46-L51) | `queryDate` nhận `0001-01-01` và `9999-12-31`, xuống SQL bị tràn `DATEADD(DAY, ±1, ...)` (lỗi 517 -> HTTP 500 `INTERNAL`). Có thể đổi sang `CAST(e.EnrolledAt AS DATE) <= @ToDate` và chặn lùi ngày `'0001-01-01'`. |
| L5 | **Nice to have** | Backend Error Handler | [errors.js](../app/server/src/errors.js#L68-L72) | Nhánh fallback 4xx trả thông báo `"The address of the request is not valid."` cho cả lỗi `415` của `body-parser` (`charset.unsupported` / `encoding.unsupported`). |
| L6 | **Nice to have** | Backend Unit Tests | [errors.test.js](../app/server/test/errors.test.js#L1-L69), [app.js](../app/server/src/app.js#L25-L27) | Bộ test không cần DB còn thiếu case trực tiếp cho JSON lỗi cú pháp (`entity.parse.failed`), route `/api/*` không tồn tại (404 `NOT_FOUND`), `toHttpError` với mã SQL `2601` và các mã THROW `50xxx`/`52xxx`. |
| L7 | **Nice to have** | Vite Bundle | [vite.config.js](../app/web/vite.config.js#L5-L11), [App.jsx](../app/web/src/App.jsx#L6-L7) | Gộp toàn bộ React + Ant Design vào 1 bundle `1,144.11 kB`, gây cảnh báo chunk > 500 kB khi `npm run build` (có thể tách bằng `React.lazy` hoặc `codeSplitting`). |

---

## 4. Chi tiết tái hiện và hướng sửa gọn nhất (Must fix & Should fix)

### 4.1 `S6`: Qua mặt trigger `trg_QUESTION_REPLY_R14_MarkedByInstructor` ([03-triggers-interaction.sql](../sql/03-triggers-interaction.sql#L60-L84))

- **Nguyên nhân gốc:** Khóa chính của `QUESTION_REPLY` là `(QuestionID, ReplyNo)` (có thể đổi khi `UPDATE`). Dòng 69 đến 73 nối `inserted AS i LEFT JOIN deleted AS d ON d.QuestionID = i.QuestionID AND d.ReplyNo = i.ReplyNo` và chỉ kiểm tra quyền giảng viên khi `i.IsTopAnswer = 1 AND (d.QuestionID IS NULL OR d.IsTopAnswer = 0)`. Khi một lệnh `UPDATE` đồng thời dời một dòng `IsTopAnswer = 1` từ câu hỏi khác vào đúng cặp `(QuestionID, ReplyNo)` vừa có dòng `IsTopAnswer = 1` cũ rời đi, `d.QuestionID` khác `NULL` và `d.IsTopAnswer = 1`, khiến điều kiện lọc ra rỗng và bỏ qua kiểm tra `TEACHES`.
- **Cách tái hiện tối thiểu (theo fixture `test-03-interaction.sql`):**
  1. Đảm bảo `(9001, 2)` và `(9002, 2)` đều đang có `IsTopAnswer = 1` (hoặc tạo tạm trên 2 khóa khác nhau) với `AuthorID` hợp lệ ở khóa đích hoặc cập nhật `AuthorID` trong cùng câu lệnh.
  2. Đặt `EXEC sys.sp_set_session_context @key = N'UserID', @value = NULL;` (chưa đăng nhập) hoặc học viên `10` (không dạy khóa 9001).
  3. Chạy hoán đổi/dời trong một lệnh:
     ```sql
     UPDATE dbo.QUESTION_REPLY
     SET QuestionID = CASE QuestionID WHEN 9002 THEN 9001 ELSE 9002 END,
         ReplyNo = 2,
         AuthorID = 10
     WHERE (QuestionID = 9001 AND ReplyNo = 2)
        OR (QuestionID = 9002 AND ReplyNo = 2);
     ```
  4. **Kết quả sai:** Lệnh thành công dù không có giảng viên hợp lệ trên phiên, không ném lỗi `50014`.
- **Cách sửa nhỏ nhất:**
  1. Viết test FAIL trước trong [test-03-interaction.sql](../sql/tests/test-03-interaction.sql) theo kịch bản trên (`ExpectError 50014`).
  2. Tại [03-triggers-interaction.sql](../sql/03-triggers-interaction.sql#L64-L74), thêm:
     ```sql
     DECLARE @MovedQuestion BIT = CASE WHEN UPDATE(QuestionID) THEN 1 ELSE 0 END;
     ```
     và đổi điều kiện dòng 73 thành:
     ```sql
     AND (d.QuestionID IS NULL OR d.IsTopAnswer = 0 OR @MovedQuestion = 1)
     ```
     *(Lưu ý: Khi `UPDATE(QuestionID)` xảy ra, mọi dòng `i.IsTopAnswer = 1` trong `inserted` đều được kiểm tra lại quyền giảng viên trên câu hỏi đích.)*

### 4.2 Các điểm UI React (`U3` đến `U6`)

- **`U3` ([CourseFormModal.jsx](../app/web/src/pages/CourseFormModal.jsx#L88-L152)):** Tạo `const busy = saving || deleting;`, truyền `disabled={busy}` cho cả `Cancel`, `Delete`, `Save`, đặt `closable={!busy} maskClosable={!busy} keyboard={!busy} onCancel={busy ? undefined : onClose}`, và đổi chữ ký `onSaved({ mode: editing ? 'edit' : 'create', course: result })` để [CourseListPage.jsx](../app/web/src/pages/CourseListPage.jsx#L157-L163) không dựa vào `dialog.course`.
- **`U4` ([CourseListPage.jsx](../app/web/src/pages/CourseListPage.jsx#L58-L97)):** Tách `const [categoryError, setCategoryError] = useState(null);` cho `/lookups/categories`, chỉ xóa khi gọi lại `/lookups/categories` thành công, và render `<ErrorAlert error={categoryError} />`.
- **`U5` ([StatisticsPage.jsx](../app/web/src/pages/StatisticsPage.jsx#L22-L39), [L171-L176](../app/web/src/pages/StatisticsPage.jsx#L171-L176)):** Ở dòng 32 đổi thành `setState({ data: null, loading: true, error: null });` để không hiện dữ liệu/lỗi cũ khi đổi học viên hoặc xóa ngày; đồng thời thêm `if (!asOf) return null;` ở đầu `streakSentence`.
- **`U6` ([CourseListPage.jsx](../app/web/src/pages/CourseListPage.jsx#L144-L155)):** Thêm `const editRequestRef = useRef(0);` trong `CourseListPage` để bỏ qua response của các lần bấm `Edit` cũ hơn, hoặc disable toàn bộ nút `Edit` trên bảng khi `busyId !== null`.

### 4.3 Hai điểm trên PR #8 (`D2`, `D3`)

- **`D2` ([bao-cao/README.md](bao-cao/README.md#L192-L194)):** Đổi câu lệnh đóng gói thành `mkdir -p outputs/nop-bai && git archive ...`.
- **`D3` (PR #8 body vs [ke-hoach-btl2.md](ke-hoach-btl2.md#L577)):** Sửa lại phần `Test:` trên thân PR #8 (ghi đúng là chạy 521 PASS trên `51fcc69`, PR #8 chỉ sửa tài liệu, không chạy lại vì SQL Server tắt) hoặc chạy lại `dung`/`test` thật trên commit mới nhất rồi cập nhật L577 trước khi merge.

---

## 5. Việc còn chờ người phụ trách trước hạn 06/12/2026

1. Nhắc vai E (`hoangnguyen2807`) nhận lời mời vào repo GitHub (hết hạn 07/12).
2. Nhờ 1 thành viên dùng Windows bung gói ZIP chạy `python3 tools/chay_btl2.py dung` (Cổng 0, kiểm chứng thực tế nhánh `sqlcmd` ODBC `-f 65001` trên Windows).
3. Vai B đến E hoàn thành PR soát (`B30`) và bổ sung 8/11 trang còn thiếu trong `btl2/docs/giai-thich/`.
4. Vai A chốt nội dung `-- Author:` trong 39 file `.sql` (`R1`), bảng phân công BTL2 & `Conclusion` của báo cáo PDF (`R4`).
5. Chốt lịch/máy demo (`H1`, `H3`), diễn tập (`B31`) và dựng lại gói ZIP + PDF bản cuối trước khi nộp 06/12.

---

## 6. Bảng đối chiếu và xử lý (Claude điền ngày 3/12/2026)

Đối chiếu trên `main` (`152f7a6`) và PR #8, sửa trên hai nhánh: D2, D3 ở nhánh của PR #8 (`tai-lieu-bon-diem-sot`, commit `2048729`), các mã còn lại ở nhánh `ra-soat-0312-sua-loi` (commit `04f08f0`) dựng tiếp trên `2048729`. Mỗi lỗi có test thì viết test trước, thấy FAIL rồi mới sửa. Ba thử nghiệm giao diện chạy thật trên trình duyệt với API nối database, chèn độ trễ vào `fetch` của trang để tái hiện race condition (chỉ trong phiên thử, không sửa mã).

| Mã | Mức độ | Kết luận sau khi đối chiếu | Đã xử lý / Commit |
| --- | --- | --- | --- |
| S6 | Must fix | Đúng. Trigger ghép `inserted` với `deleted` theo khóa `(QuestionID, ReplyNo)`, nên dòng dời vào khóa mà một top answer vừa rời bị coi như top answer đứng yên. Tái hiện được hai dạng: hoán đổi hai top answer giữa câu hỏi 9001 và 9002 khi người thao tác là học viên 10, và đổi số `ReplyNo` cùng `IsTopAnswer` trong một câu hỏi khi chưa ai đăng nhập (câu trả lời của học viên thành top answer). Kịch bản ở 4.1 đặt `AuthorID = 10` nên vấp R13 (50013) trước R14, vì vậy case dùng hai giảng viên dạy cả hai khóa làm tác giả để chỉ còn R14 quyết. Cách sửa rộng hơn đề xuất (thêm vế `ReplyNo`) để chặn cả dạng thứ hai. Đã quét các trigger khác có ghép `inserted` với `deleted`: đều ghép theo cột IDENTITY không UPDATE được, nên chỉ R14 dính. Không đổi từ điển và đặc tả vì cột Enforcement của R14 đã ghi đúng ý (kiểm khi UPDATE QuestionID chuyển top answer) | Đã sửa, `04f08f0`. Thêm 5 case vào `test-03-interaction.sql` (2 chặn, 3 cho qua); trước khi sửa hai case chặn FAIL với `got no error`. Trigger thêm `@KeyWritten = UPDATE(QuestionID) OR UPDATE(ReplyNo)`: câu lệnh ghi khóa thì mọi top answer nó ghi đều được kiểm lại. Đổi số câu trả lời mà không ghi `IsTopAnswer` hay `QuestionID` vẫn không kiểm (top answer vẫn là câu đó, có case cho qua). File này 42 PASS |
| U3 | Should fix | Đúng phần khóa nút: khi đang lưu hay xóa, Cancel, X, Esc, bấm nền vẫn đóng được hộp thoại và nút ngược chiều vẫn bấm được. Phần "toast tạo mới sai" không xảy ra: `save` giữ closure của lần render lúc bấm nên `dialog.course` vẫn là khóa đang sửa. Hậu quả thật là phản hồi về muộn đóng nhầm hộp thoại mở sau, và hộp thoại mới bị khóa theo `saving` của lần trước | Đã sửa, `04f08f0`. `busy` khóa Cancel, X (`closable` disabled), nền (`mask.closable`), Esc (`keyboard`), Delete khi đang lưu, Save khi đang xóa; `onSaved` nhận `{ action, courseId }`, trang danh sách chọn câu toast theo `action`. Thử với `PUT` trễ 4 giây: X, Cancel, nền, Esc đều không đóng; xong thì đóng và hiện `Course 7 was saved.` |
| U4 | Should fix | Đúng | Đã sửa, `04f08f0`. `categoryError` riêng với `ErrorAlert` riêng. Thử: `/lookups/categories` trả 503, sau khi `/courses` tìm `sql` thành công lỗi danh mục vẫn hiện |
| U5 | Should fix | Đúng, hiện thoáng qua trong lúc tải: `up to null` (hoặc `on null`) và lỗi cũ đứng tới khi phản hồi mới về | Đã sửa, `04f08f0`. `useLatest` bỏ lỗi cũ và dữ liệu cũ khi bắt đầu tải; riêng bảng thống kê giữ hàng dưới vòng xoay (`keepData`) vì không ghép với ô nào khác. `streakSentence` trả `null` khi không có ngày. Thử: streak trễ 3 giây rồi xóa As of: trong lúc tải không có câu streak nào, sau đó hiện `Choose an As of date to count the streak.` |
| U6 | Should fix | Đúng | Đã sửa, `04f08f0`. `lastEdit` (ref) chỉ cho lần bấm Edit mới nhất mở hộp thoại; vòng xoay của Edit dùng `editLoadingId` riêng, không chung `busyId` với Delete và đổi Status; New course cũng hủy lần Edit đang chờ. Thử: `GET` khóa 8 trễ 2,5 giây, khóa 7 trễ 0,3 giây, bấm Edit 8 rồi 7: hộp thoại là khóa 7 và giữ nguyên sau khi khóa 8 về |
| D2 | Should fix | Đúng. Trên bản clone sạch thiếu `outputs/nop-bai/` thì `git archive` dừng với mã 128 | Đã sửa trên PR #8, `2048729`. Lệnh mới chạy nguyên văn trên bản clone sạch ra gói 92 file |
| D3 | Should fix | Đúng. Thân PR #8 ghi đã chạy `test` và `dung` ngày 3/12 trên `e45162c`, còn dòng Nhật ký 2/12 ghi không chạy | Đã sửa trên PR #8, `2048729`: chạy thật `dung` (sạch) và `test` (12 file 521 PASS) trên nhánh, sửa dòng Test của thân PR và ghi thêm vào dòng Nhật ký 2/12 |
| L2 | Nice to have | Đúng | Đã sửa, `04f08f0`. Thêm `c.CourseID` cuối ORDER BY; mục 8.4 của đặc tả và Listing 4.11 của báo cáo đổi theo. Không thêm case riêng vì phải dựng hai khóa trùng cả điểm, số ghi danh và Title; các case thứ tự sẵn có vẫn PASS |
| L3 | Nice to have | Đúng | Đã sửa, `04f08f0`. Một case tìm năm từ khóa `100%`, `a_b`, `[x]`, `C:\t`, `C:\` trên khóa 9001 dựng trong case. Thử đột biến bỏ `REPLACE` dấu `\` thì case FAIL (3 dòng thay vì 5) |
| L4 | Nice to have | Đúng một phần. Chạy thật: `usp_Course_Statistics @ToDate = '9999-12-31'` ném 517 (API thành 500), `@FromDate = '0001-01-01'` không lỗi; `fn_LearningStreakDays` với `0001-01-01` và `9999-12-31` đều trả 0 vì `DATEADD` chỉ chạy khi có ngày học trước `@AsOfDate`. Không cần chặn thêm ở `params.js` | Đã sửa, `04f08f0`. Vế `@ToDate` đổi thành `CAST(e.EnrolledAt AS DATE) <= @ToDate` (vẫn tính hết ngày `@ToDate`); case khoảng ngày rộng nhất FAIL 517 trước khi sửa, PASS sau |
| L5 | Nice to have | Đúng | Đã sửa, `04f08f0`. `charset.unsupported` và `encoding.unsupported` trả 415 `BAD_REQUEST` với câu nói về thân yêu cầu; mục 9.6 của đặc tả thêm câu này. Hai case FAIL trước khi sửa |
| L6 | Nice to have | Đúng | Đã thêm 8 case, `04f08f0`: THROW 50014 và 52011, biên 50000 và 52100, 2601 trên `UX_TEACHES_R03_OneOwner`, `entity.parse.failed`, và qua app thật: route `/api` lạ ra 404, JSON hỏng ra 400, thân `latin1` ra 415. `npm test` từ 155 lên 163 |
| L7 | Nice to have | Đúng, để sau | Không sửa. Thử tách vendor bằng `codeSplitting` (file cấu hình tạm, không commit) thì riêng chunk antd vẫn 866 kB, lớn hơn 500 kB; muốn hết cảnh báo chỉ còn nâng `chunkSizeWarningLimit`, tức là giấu cảnh báo. Demo chạy bằng `npm run dev`, nên bundle build chỉ là bước kiểm tra |

Kiểm tra chạy thật ngày 3/12 trên máy anh: SQL Server 2022 Developer 16.0.4325.4 trong container `btl2-sql` (Colima 0.10.3, vz và Rosetta), go-sqlcmd 1.11.0, Node 26.5.0. Mốc trên `main` `152f7a6`: `dung` sạch, `test` 12 file 521 PASS. Trên `2048729` (PR #8): `dung` sạch, `test` 521 PASS. Trên `04f08f0`: `dung` sạch, `test: 12 files, 528 PASS, 0 FAIL, 0 with SQL errors.`, `dung` lại sạch, `dem` đủ 25 bảng không bảng nào dưới 5 dòng, sáu file demo thoát 0, `npm test` 163 pass 0 fail, `npm run build` thoát 0 (vẫn cảnh báo chunk 1,144.58 kB, xem L7).

Số PASS đổi từ 521 lên 528 nên `btl2/README.md` (README của gói nộp), `bao-cao/README.md` và `kich-ban-demo.md` đã ghi số mới. Còn lại cho anh: ghép PR #8 trước rồi nhánh `ra-soat-0312-sua-loi`, chụp lại ảnh B05-1 với 528 PASS, dựng lại gói ZIP và PDF (Listing 4.11 đã đổi) trước 6/12.
