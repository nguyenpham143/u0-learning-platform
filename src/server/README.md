# U0 Learning API Server

Express 5 REST API for the U0 Learning Platform. It listens on port `3001` and connects to the `U0Learning` SQL Server 2022 database using the settings in the root `.env` file.

Run every command from the repository root:

| Task | Command |
| --- | --- |
| Install packages (locked versions in `package-lock.json`) | `npm ci --prefix src/server` |
| Start the server with auto-reload | `npm run dev --prefix src/server` |
| Run unit tests (no database required) | `npm test --prefix src/server` |

The unit suite validates request-level checks (ID parsing, JSON body shape, query parameter validation, and SQL Server error mapping) without requiring a live database. Integration behavior against `U0Learning` can be verified with the sample `curl` calls below after loading the database via `python3 scripts/db.py build`.

## Course Routes

The commands below use bash/zsh syntax (on PowerShell, use `curl.exe` and pass JSON payloads via `--data-binary @file.json`).

A title of 3 characters is rejected by `usp_Course_Insert` with error `51002`:

```bash
curl -s -w '\nHTTP %{http_code}\n' -X POST -H 'Content-Type: application/json' \
  -d '{"title":"abc","language":"English","categoryId":3,"ownerInstructorId":7}' \
  http://localhost:3001/api/courses
```

Expected: `{"code":51002,"message":"Course title must be 5 to 120 characters (got 3)."}` and `HTTP 400`.

Course `1` has active learners, so even its owner (instructor `6`) cannot delete it:

```bash
curl -s -w '\nHTTP %{http_code}\n' -X DELETE 'http://localhost:3001/api/courses/1?actorId=6'
```

Expected: `{"code":51032,"message":"Course 1 has 6 enrollments. A course with learners cannot be deleted."}` and `HTTP 400`.

A keyword containing `%` is escaped and matched literally rather than as a SQL wildcard:

```bash
curl -s -w '\nHTTP %{http_code}\n' 'http://localhost:3001/api/courses?keyword=50%25'
```

Expected: `[]` and `HTTP 200`.

Course `5` is `Unpublished` and owned by instructor `7`. A quick status update transitions it back to `Live` while preserving all other fields:

```bash
curl -s -w '\nHTTP %{http_code}\n' -X PATCH -H 'Content-Type: application/json' \
  -d '{"status":"Live","actorInstructorId":7}' \
  http://localhost:3001/api/courses/5/status
```

Expected: course `5` JSON with `"Status":"Live"` and `HTTP 200`. Run `python3 scripts/db.py build` afterwards to reset sample data.

## Statistics and Function Routes

With `minEnrollments=3`, `usp_Course_Statistics` returns three courses sorted by average rating:

```bash
curl -s -w '\nHTTP %{http_code}\n' 'http://localhost:3001/api/statistics/courses?minEnrollments=3'
```

Expected: courses `3` (`4.8`), `1` (`4.5`), and `2` (`3.5`) with `HTTP 200`.

An inverted date range is rejected by `usp_Course_Statistics` with error `52011`:

```bash
curl -s -w '\nHTTP %{http_code}\n' 'http://localhost:3001/api/statistics/courses?from=2026-10-20&to=2026-10-10'
```

Expected: `{"code":52011,"message":"FromDate 2026-10-20 is after ToDate 2026-10-10."}` and `HTTP 400`.

Learner `10` completed lessons on October 26, 27, 28, and 29, 2026, giving a 4-day streak as of October 30:

```bash
curl -s -w '\nHTTP %{http_code}\n' 'http://localhost:3001/api/learners/10/streak?asOf=2026-10-30'
```

Expected: `{"Value":4}` and `HTTP 200`.

## Route Summary

| Route | Success | Response Body |
| --- | --- | --- |
| `GET /api/courses` | `200` | Rows returned by `usp_Course_Search` |
| `GET /api/courses/:id` | `200` (`404` if missing) | Single `COURSE` row with `OwnerInstructorID` and `OwnerFullName` |
| `POST /api/courses` | `201` | Newly created row |
| `PUT /api/courses/:id` | `200` | Updated row |
| `PATCH /api/courses/:id/status` | `200` | Updated row after quick status transition |
| `DELETE /api/courses/:id?actorId=` | `204` | Empty body |
| `GET /api/statistics/courses` | `200` | Rows returned by `usp_Course_Statistics` |
| `GET /api/learners/:id/streak?asOf=` | `200` | `{ "Value": <days, -1 or -2> }` from `fn_LearningStreakDays` |
| `GET /api/enrollments/:id/completion-check` | `200` | `{ "Value": "<status text>" }` from `fn_EnrollmentCompletionCheck` |

Database `THROW` errors from stored procedures or triggers map to HTTP `400` with `{ code, message }` (where `code` is the SQL Server error number, e.g., `50001`–`52099`). Malformed JSON returns `400`, payloads over 100 KB return `413` (`PAYLOAD_TOO_LARGE`), and invalid parameter syntax returns `400` before touching the database.
