# Part 5: Application implementation

The application is a web application named HCMUT Learning, built for the instructor side of the platform. It connects to the `U0Learning` database of Part 4.

The application has three layers. The interface is written with React and Ant Design and runs in the browser. It calls an API server written with Node.js and Express. The server keeps one connection pool to SQL Server through the `mssql` library. Every value typed by a user reaches SQL Server as a typed parameter and is never concatenated into a statement.

The server turns each database error into a response that the interface can show, as Table 5.1 describes. A message raised by a trigger or a procedure of the group is shown word for word, because it already names the rule and the row.

Table 5.1: How the server reports database errors

| Error from SQL Server | HTTP status | Message shown in the interface |
| --- | --- | --- |
| 50001 to 52099, raised with THROW by the triggers and procedures of the group | 400 | The original message |
| 547, 2601 or 2627, a violated declared constraint | 409 | A sentence looked up by the name of the constraint |
| The database cannot be reached | 503 | `Cannot connect to the database. Check that SQL Server is running.` |
| Any other error | 500 | `Unexpected database error.` |

> TODO B25, B32: vai A thêm một câu nói các route ghi gọi thủ tục 2.1 và route danh sách gọi thủ tục 2.3, sau khi các route đó chạy thật.

## 5.1 Data management interface

One dialog serves both creating and editing a course. A selector named "Acting as" at the top of the page sets the instructor who performs the action. The dialog checks the input before it sends anything, as Figure 5.1 shows. These checks only give early feedback, and the database remains the place that decides.

![Figure 5.1: The course dialog reporting invalid input](../hinh/B26-2-loi-kiem-tra.png)

> TODO B26: vai A viết phần thêm, sửa, xóa gọi ba thủ tục của mục 4.3 và chèn ảnh, sau khi B21 và B25 xong. Nội dung và ảnh ghi ở dòng 3.1 của bảng "Nội dung từng mục còn chờ" trong `README.md`.

## 5.2 Data retrieval and list interface

> TODO B27: vai A viết mục này sau khi màn hình danh sách chạy thật. Nội dung và ảnh ghi ở dòng 3.2 của bảng "Nội dung từng mục còn chờ" trong `README.md`.

## 5.3 Procedure and function demonstration

> TODO B28: vai A viết mục này sau khi màn hình thống kê chạy thật. Nội dung và ảnh ghi ở dòng 3.3 của bảng "Nội dung từng mục còn chờ" trong `README.md`.
