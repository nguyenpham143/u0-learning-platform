# U0 Learning: Assignment 2 of group 5

This package is Assignment 2 of group 5 for Database Systems (CO2014, HCMUT, semester 261). It installs the U0 online learning database on SQL Server 2022 and runs a web application on top of it. U0 is the design of Assignment 1: 25 tables and 25 semantic constraints.

Run every command below from the folder that holds `btl2/` and `tools/`. On Windows type `python` (or `py`) where this file writes `python3`.

## Contents

| Path | What it holds |
| --- | --- |
| `btl2/sql/` | SQL scripts `00` to `09`, run in file name order: database, tables, views, triggers, procedures, functions and sample data |
| `btl2/sql/tests/` | One test file per part. Each case states the expected error number or result and prints PASS or FAIL |
| `btl2/sql/demo/` | One demonstration script per item of Part 2, plus one for the semantic constraints |
| `btl2/app/server/` | Express API on port 3001. It calls the procedures and functions and returns their errors unchanged |
| `btl2/app/web/` | React web application on port 5173 with three screens |
| `tools/chay_btl2.py` | Builds the database, runs the tests, counts the rows and runs a demonstration |
| `btl2/.env.example` | The four connection settings, copied to `btl2/.env` on each machine |

## Requirements

| Component | macOS | Windows |
| --- | --- | --- |
| SQL Server 2022 Developer | The image `mcr.microsoft.com/mssql/server:2022-latest` in OrbStack or Docker Desktop. Apple silicon runs it with `--platform linux/amd64` | The Developer installer with the Custom option, Mixed Mode authentication and a password for sa. Enable TCP/IP in SQL Server Configuration Manager, then restart the service |
| go-sqlcmd | `brew install sqlcmd` | `winget install sqlcmd` (preferred; `sqlcmd --version` prints version 1.x). The older ODBC sqlcmd that SQL Server setup installs also works: `tools/chay_btl2.py` detects it and adds `-f 65001`, so the Vietnamese names of the sample data stay intact |
| Node.js | Version 24 | Version 24 |
| Python | Python 3, standard library only | Python 3 |

On macOS the container is started once with the command below, using the sa password of `btl2/.env`. Afterwards `docker start btl2-sql` starts it again.

```bash
docker run -d --name btl2-sql --platform linux/amd64 -e ACCEPT_EULA=Y -e MSSQL_SA_PASSWORD='<sa password>' -p 1433:1433 mcr.microsoft.com/mssql/server:2022-latest
```

## Building the database

Copy `btl2/.env.example` to `btl2/.env` and fill in the sa password. The other three values already fit a local server on port 1433. A Windows instance that listens on another TCP port needs `BTL2_DB_SERVER=localhost,<port>` instead. The password reaches sqlcmd through an environment variable and never appears on a command line.

`dung` and `test` drop the database `U0Learning` and create it again, so never point `btl2/.env` at a database that holds other data.

| Step | Command | Expected last line |
| --- | --- | --- |
| Build the database with its sample data | `python3 tools/chay_btl2.py dung` | `dung: 20 files ran without error.` |
| Count the rows of every table | `python3 tools/chay_btl2.py dem` | `dem: 25 of 25 tables, 0 under 5 rows.` |
| Run every test file | `python3 tools/chay_btl2.py test` | `test: 12 files, 678 PASS, 0 FAIL, 0 with SQL errors.` |
| Run one demonstration | `python3 tools/chay_btl2.py demo demo-2-1.sql` | The output of each step |

`dung` drops and creates the database `U0Learning`, so every run starts from the same sample data. `test` rebuilds the database before each test file and leaves the data of the last file behind. Run `dung` again after `test`.

## Running the web application

Install the packages once, then start the API and the web application in two terminals. Open `http://localhost:5173` when both are running.

| Step | Command |
| --- | --- |
| Install the API packages | `npm ci --prefix btl2/app/server` |
| Install the web packages | `npm ci --prefix btl2/app/web` |
| Start the API on port 3001 | `npm run dev --prefix btl2/app/server` |
| Check that the API reaches the database | Open `http://localhost:3001/api/health`, which answers `{"status":"ok"}` |
| Start the web application on port 5173 | `npm run dev --prefix btl2/app/web` |
| Test the API checks (no database needed) | `npm test --prefix btl2/app/server` |
| Build the web application | `npm run build --prefix btl2/app/web` |

The selector "Acting as" at the top of the page chooses the instructor who performs each action. Every sample date falls in September and October 2026, so the Statistics page gives the clearest results with the date "As of" set to 30 October 2026. On that page the date range filters enrollments by their enrollment date, and the average rating counts only the visible reviews of the enrollments inside the range. A course can therefore show `No ratings` for a short range although it has ratings without the filter.

## Where each item of the assignment is

| Item | Database objects | File | Demonstration |
| --- | --- | --- | --- |
| 1.1 Tables and constraints | 25 tables, 40 CHECK constraints, 4 filtered unique indexes and 33 triggers for the semantic constraints | `01-tables.sql`, the five files `03-triggers-*.sql` and `04-trigger-2-2-1.sql` (constraint 6) | `demo-constraints.sql`, `demo-2-2-1.sql` |
| 1.2 Sample data | At least 5 rows in every table, 496 rows in total | The six files `09-data-*.sql` | `python3 tools/chay_btl2.py dem` |
| 2.1 Insert, update and delete | `usp_Course_Insert`, `usp_Course_Update`, `usp_Course_Delete` and the shared helper `usp_Course_CheckFields` | `06-proc-2-1.sql` | `demo-2-1.sql` |
| 2.2.1 Trigger for a business constraint | `vw_CoursePublicationCheck` and four triggers for constraint 6 | `02-view-2-2-1.sql`, `04-trigger-2-2-1.sql` | `demo-2-2-1.sql` |
| 2.2.2 Trigger for a derived attribute | `vw_AttemptQuestionResult` and five triggers that keep Score and Passed of QUIZ_ATTEMPT | `02-view-2-2-2.sql`, `05-trigger-2-2-2.sql` | `demo-2-2-2.sql` |
| 2.3 Query procedures | `usp_Course_Search` and `usp_Course_Statistics` | `07-proc-2-3.sql` | `demo-2-3.sql` |
| 2.4 Functions | `fn_LearningStreakDays` and `fn_EnrollmentCompletionCheck` | `08-func-2-4.sql` | `demo-2-4.sql` |
| 3.1 Insert, update and delete screen | The course dialog, which calls the three procedures of 2.1 | `btl2/app/web/src/pages/CourseFormModal.jsx` | Courses page, buttons New course, Edit and Delete |
| 3.2 List screen | The course list, which calls `usp_Course_Search` with its filters and sort order | `btl2/app/web/src/pages/CourseListPage.jsx` | Courses page |
| 3.3 Procedure and function screen | Course statistics from `usp_Course_Statistics` and the two functions of 2.4 | `btl2/app/web/src/pages/StatisticsPage.jsx` | Statistics page |

The SQL files sit in `btl2/sql/`, the test files in `btl2/sql/tests/` and the demonstrations in `btl2/sql/demo/`. Every blocked operation raises its own error number: 50000 plus the constraint number for the semantic constraints, 51001 and above for 2.1, 52001 and above for 2.3.
