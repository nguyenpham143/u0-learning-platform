# U0 Learning API server

Express API of the Assignment 2 web app (spec 9 in `btl2/docs/dac-ta-btl2.md`). It listens on port 3001 and talks to the `U0Learning` database with the settings in `btl2/.env`.

Run every command from the root of the repository.

| Task | Command |
| --- | --- |
| Install packages, exactly the versions of `package-lock.json` | `npm ci --prefix btl2/app/server` |
| Start the server, restarting on file changes | `npm run dev --prefix btl2/app/server` |
| Run the tests (no database needed) | `npm test --prefix btl2/app/server` |

The tests only cover what the server checks before it asks the database: ids, the shape of the body and the query string. What the procedures answer is checked with the curl commands below, on the sample data loaded by `python tools/chay_btl2.py dung`.

## Course routes (B25)

The commands are written for bash or zsh (macOS, Linux, Git Bash on Windows). In PowerShell type `curl.exe` instead of `curl` and put the JSON body in a file passed with `--data-binary @file.json`, because PowerShell changes the quotes.

A title of 3 characters is refused by usp_Course_Insert with 51002:

```bash
curl -s -w '\nHTTP %{http_code}\n' -X POST -H 'Content-Type: application/json' -d '{"title":"abc","language":"English","categoryId":3,"ownerInstructorId":7}' http://localhost:3001/api/courses
```

Expected: `{"code":51002,"message":"Course title must be 5 to 120 characters (got 3)."}` and `HTTP 400`.

Course 1 has learners, so even its owner (instructor 6) cannot delete it:

```bash
curl -s -w '\nHTTP %{http_code}\n' -X DELETE 'http://localhost:3001/api/courses/1?actorId=6'
```

Expected: `{"code":51032,"message":"Course 1 has 6 enrollments. A course with learners cannot be deleted."}` and `HTTP 400`.

A keyword with `%` is searched as the character itself, not as a wildcard, so no course matches:

```bash
curl -s -w '\nHTTP %{http_code}\n' 'http://localhost:3001/api/courses?keyword=50%25'
```

Expected: `[]` and `HTTP 200`. With `keyword=%25` alone the answer is also `[]`; an unescaped `%` would list all eight courses.

Course 5 is Unpublished and its owner is instructor 7. The quick status change puts it back to Live and keeps every other column, Description included:

```bash
curl -s -w '\nHTTP %{http_code}\n' -X PATCH -H 'Content-Type: application/json' -d '{"status":"Live","actorInstructorId":7}' http://localhost:3001/api/courses/5/status
```

Expected: the course 5 row with `"Status":"Live"`, the same Description as `GET /api/courses/5` gave before, and `HTTP 200`. Run `python tools/chay_btl2.py dung` afterwards to bring course 5 back to Unpublished.

## Statistics and function routes (B32)

With at least 3 enrollments, usp_Course_Statistics keeps three courses, sorted by average rating:

```bash
curl -s -w '\nHTTP %{http_code}\n' 'http://localhost:3001/api/statistics/courses?minEnrollments=3'
```

Expected: courses 3 (4.8), 1 (4.5) and 2 (3.5), and `HTTP 200`.

A start date after the end date is refused by the procedure with 52011:

```bash
curl -s -w '\nHTTP %{http_code}\n' 'http://localhost:3001/api/statistics/courses?from=2026-10-20&to=2026-10-10'
```

Expected: `{"code":52011,"message":"FromDate 2026-10-20 is after ToDate 2026-10-10."}` and `HTTP 400`.

Learner 10 completed lessons on 26, 27, 28 and 29 October, so the streak as of 30 October is 4 days:

```bash
curl -s -w '\nHTTP %{http_code}\n' 'http://localhost:3001/api/learners/10/streak?asOf=2026-10-30'
```

Expected: `{"Value":4}` and `HTTP 200`.

Both function routes answer `{ "Value": ... }` with 200, also when the function reports a bad input: the streak is -1 for a learner that does not exist and -2 when `asOf` is missing, and the completion check starts with `Invalid input: ` for an enrollment that does not exist.

## Answers of the routes

| Route | Success | Body on success |
| --- | --- | --- |
| `GET /api/courses` | 200 | Rows of usp_Course_Search |
| `GET /api/courses/:id` | 200, or 404 when the course does not exist | One COURSE row with OwnerInstructorID and OwnerFullName |
| `POST /api/courses` | 201 | The new row, read back as `GET /api/courses/:id` gives it |
| `PUT /api/courses/:id` | 200 | The row after the change |
| `PATCH /api/courses/:id/status` | 200 | The row after the change |
| `DELETE /api/courses/:id?actorId=` | 204 | None |
| `GET /api/statistics/courses` | 200 | Rows of usp_Course_Statistics |
| `GET /api/learners/:id/streak?asOf=` | 200 | `{ "Value": <days, -1 or -2> }` from fn_LearningStreakDays |
| `GET /api/enrollments/:id/completion-check` | 200 | `{ "Value": "<text>" }` from fn_EnrollmentCompletionCheck |

The two functions cannot raise an error, so an id in the right format that names no learner or enrollment still gives 200, with the value of the function: `{"Value":-1}` for the streak, a text starting with `Invalid input: ` for the completion check. An id in the wrong format or a date that is not `YYYY-MM-DD` gives 400 before the database is asked. For example `GET /api/enrollments/1/completion-check` gives `Eligible: 7/7 lessons completed, 1/1 practice tests passed.` and `GET /api/enrollments/2/completion-check` lists modules 2 and 3 as unfinished.

Errors use the body `{ code, message }` of spec 9.6. A THROW of a procedure or trigger gives 400 with the SQL Server error number as `code`, for example 51020 when `PUT` or `PATCH` names a course that does not exist. A body that is not valid JSON gives 400, a body over 100 kB gives 413 with code `PAYLOAD_TOO_LARGE`, and a path with a broken percent escape gives 400.
