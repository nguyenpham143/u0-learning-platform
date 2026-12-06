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

The API server calls the procedures and functions of Part 4 and never writes to a table itself. Creating, editing and deleting a course call the three procedures of Section 4.3. The course list calls `usp_Course_Search`, and the statistics page calls `usp_Course_Statistics` and the two functions of Section 4.6.

## 5.1 Data management interface

One dialog serves both creating and editing a course. A selector named "Acting as" at the top of the page sets the instructor who performs the action. The dialog checks the input before it sends anything, as Figure 5.1 shows. These checks only give early feedback, and the database remains the place that decides.

![Figure 5.1: The course dialog reporting invalid input](../hinh/B26-2-loi-kiem-tra.png)

Saving and deleting call the three procedures of Section 4.3 through the API. Creating a course calls `usp_Course_Insert`, which stores it as a Draft owned by the instructor in "Acting as". Figure 5.2 shows the new course at the top of the list.

![Figure 5.2: A course created from the dialog and stored as a Draft](../hinh/B26-1-them-thanh-cong.png)

Editing calls `usp_Course_Update` with every field of the dialog, and the list shows the saved row at once, as Figure 5.3 shows. The Status box lists only the moves that Section 4.3 allows from the current status.

![Figure 5.3: Course 7 after its subtitle was edited](../hinh/B26-5-sua-thanh-cong.png)

When a procedure refuses a request, the dialog shows its message and error number as SQL Server raised them. Figure 5.4 comes from a test run with the title check of the dialog switched off, so the three character title reached `usp_Course_Insert`.

![Figure 5.4: Error 51002 of usp_Course_Insert shown inside the dialog](../hinh/B26-3-loi-thu-tuc-51002.png)

The Delete button asks for confirmation and states the deletion rules of Section 4.3 first. Figure 5.5 shows the owner of course 1 trying to delete it while learners are enrolled.

![Figure 5.5: Error 51032 of usp_Course_Delete shown inside the dialog](../hinh/B26-4-xoa-bi-chan-51032.png)

## 5.2 Data retrieval and list interface

The Courses page lists courses from `usp_Course_Search` of Section 4.5. A keyword box searches titles and subtitles, and three pickers filter by category, level and status. Choosing a top level category also lists the courses of its subcategories.

Clicking a column header sorts by Title, Level, Status, Created or Published. The interface sends the column and direction to the procedure again, because the ORDER BY clause lives in the procedure. Figure 5.6 shows the list sorted by title.

![Figure 5.6: The course list sorted by title](../hinh/B27-1-danh-sach-sap-theo-title.png)

Each row has an Edit button that opens the dialog of Section 5.1, and a Delete button. The status box beside each badge offers only the moves allowed from the current status. It changes the status without opening the dialog, as Figure 5.7 shows.

![Figure 5.7: Course 5 moved from Unpublished back to Live from the list](../hinh/B27-2-doi-status-nhanh.png)

The list rows do not carry the description, so the server reads the stored row before it calls `usp_Course_Update`. Only the status changes, and the description stays as it was.

Deleting from the list calls `usp_Course_Delete` after a confirmation that states the deletion rules. Figure 5.8 shows the list after the owner deleted course 9, a Draft with no enrollment and no publication review. The Delete button of the dialog reports success with the same message.

![Figure 5.8: Course 9 deleted from the list by its owner](../hinh/B27-7-xoa-thanh-cong.png)

When an action fails, the page shows the message of the procedure and reloads the list. Figure 5.9 shows a delete refused because the course has learners. A course deleted in another browser tab gives error 51020 when it is saved, and the list then drops it.

![Figure 5.9: Error 51032 shown after a delete from the list](../hinh/B27-3-xoa-bi-chan-51032.png)

## 5.3 Procedure and function demonstration

The Statistics page has two parts. The first part shows `usp_Course_Statistics` of Section 4.5 as a table. Its filters are a category, an enrollment period, a minimum number of enrollments and a minimum average rating. Figure 5.10 shows the courses with at least three enrollments.

![Figure 5.10: Course statistics for courses with at least three enrollments](../hinh/B28-1-min-enrollments-3.png)

The enrollment period counts every enrollment up to the end of its last day. Figure 5.11 ends on 20 October, the day of the last sample enrollment, and that enrollment is counted. A course whose learners have written no visible review shows "No ratings".

The page checks the input before it calls the procedure. A start date after the end date is not sent, and the page asks for the dates again, as Figure 5.12 shows. The procedure would refuse the same range with error 52011.

![Figure 5.11: Course statistics for 2 to 20 October 2026](../hinh/B28-2-loc-ngay-no-ratings.png)

![Figure 5.12: A reversed enrollment period stopped by the page](../hinh/B28-3-chan-khoang-ngay-nguoc.png)

The second part follows one learner. After a learner and an "As of" date are chosen, the page calls `fn_LearningStreakDays` and states the streak in a sentence. Choosing one of the learner's enrollments calls `fn_EnrollmentCompletionCheck`.

The result of the completion check is coloured by its prefix: green for Eligible, yellow for Not eligible and red for Invalid input. Figure 5.13 shows learner 10, whose streak is four days as of 30 October and whose enrollment 1 is eligible.

![Figure 5.13: A four day streak and an eligible enrollment](../hinh/B28-4-chuoi-ngay-eligible.png)

Figure 5.14 shows an enrollment that is not eligible yet. Each module that still misses lessons or practice tests is listed on its own line.

![Figure 5.14: An enrollment that is not eligible, with the missing parts of each module](../hinh/B28-5-not-eligible.png)

A function cannot raise an error, so it reports a bad input through its result. The page turns the value -1 into "This learner does not exist." and -2 into a request to choose a date.
