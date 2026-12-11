# U0 Learning: Online Learning Platform Database & Web App

[![SQL Server 2022](https://img.shields.io/badge/SQL%20Server-2022-CC2927?style=flat&logo=microsoftsqlserver&logoColor=white)](sql/01-tables.sql)
[![Express 5](https://img.shields.io/badge/Express-5-000000?style=flat&logo=express&logoColor=white)](src/server/package.json)
[![React 19](https://img.shields.io/badge/React-19-61DAFB?style=flat&logo=react&logoColor=black)](src/web/package.json)
[![Ant Design 6](https://img.shields.io/badge/Ant%20Design-6-0170FE?style=flat&logo=antdesign&logoColor=white)](src/web/package.json)
[![Tests](https://img.shields.io/badge/Tests-678%20SQL%20%2B%20163%20API%20Passing-success)](scripts/db.py)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Course](https://img.shields.io/badge/Course-Database%20Systems%20(CO2013)-blue)](https://cse.hcmut.edu.vn/)

> **Academic Project — Database Systems (CO2013 / CO2014), Semester 261**  
> **Faculty of Computer Science and Engineering — Ho Chi Minh City University of Technology (HCMUT - VNU-HCM)**

---

## Overview

**U0 Learning** (*HCMUT Learning*) is a free, donation-funded online learning platform modeled after Udemy. The repository covers the end-to-end database engineering lifecycle across two assignments:

- **Assignment 1 — Conceptual & Logical Design:** System study, proposed platform scope (`U0`), `25` semantic business constraints (`R01`–`R25`), a **Chen-notation Enhanced Entity-Relationship Diagram (EERD)**, and a **9-step Relational Schema Mapping**. Full report: [`docs/report/CO2013_Assignment1_CC06_Group5.pdf`](docs/report/CO2013_Assignment1_CC06_Group5.pdf).
- **Assignment 2 — Physical Implementation & Full-Stack Web App:** Complete physical implementation on **Microsoft SQL Server 2022** (`25` tables, `38` triggers, stored procedures, scalar/table-valued functions, `496` sample rows, `678` automated SQL assertions) paired with a 3-tier **Express 5 + React 19 + Ant Design 6** web application (`163` API unit tests). Full report: [`docs/report/CO2013_Assignment2_CC06_Group5.pdf`](docs/report/CO2013_Assignment2_CC06_Group5.pdf).

---

## Database Design & Schema Architecture

The database (`U0Learning`) enforces strict data integrity at the engine layer rather than relying on application-side validation:

- **25 Tables & Keys:** `25` Primary Keys, `34` Foreign Keys (including `4` `ON DELETE CASCADE` links anchored to `COURSE` for draft/un-enrolled course cleanup and a composite FK `(AttemptID, QuizID)` enforcing `R23`).
- **Declarative Constraints:** `40` `CHECK` constraints, `8` `UNIQUE` constraints, and `4` Filtered Unique Indexes (enforcing single pending instructor applications `R02`, single course owners `R03`, single primary topics `R04`, and single top answers `R14`).
- **38 Database Triggers:** `33` semantic-constraint triggers across all five domain clusters (`50001`–`50025` error codes) plus `5` nested-trigger handlers maintaining derived attributes `QUIZ_ATTEMPT.Score` and `QUIZ_ATTEMPT.Passed`.
- **496 Sample Rows:** Seeded across all `25` tables with all triggers active from the first insert (`sql/09-data-*.sql`).

### EERD & Relational Schema

- **Enhanced ER Diagram (Chen Notation):** [`docs/design/eerd-u0.pdf`](docs/design/eerd-u0.pdf) · [`docs/design/eerd-u0.drawio`](docs/design/eerd-u0.drawio)
- **Relational Schema:** [`docs/design/schema-u0.pdf`](docs/design/schema-u0.pdf) · [`docs/design/schema-u0.drawio`](docs/design/schema-u0.drawio)

![U0 Relational Schema](docs/design/schema-u0.svg)

### Table Clusters & Semantic Constraints

| Cluster | Tables | Enforced Constraints & Highlights |
| --- | --- | --- |
| **Accounts** | `USER_ACCOUNT`, `LEARNER`, `INSTRUCTOR`, `ADMIN_STAFF`, `INSTRUCTOR_APPLICATION` | Self-approval prevention (`R01`), one pending application per user (`R02`), prerequisite completion before applying (`R07`), audit fields (`R17`), account promotion (`R16`) |
| **Courses** | `COURSE`, `CATEGORY`, `TOPIC`, `TEACHES`, `TAGGED_WITH`, `PUBLICATION_REVIEW` | Single owner (`R03`), single primary topic (`R04`), category/topic hierarchy rules (`R05`), publication readiness (`R06`), review decision & ownership rules (`R18`, `R20`) |
| **Quizzes** | `MODULE`, `LESSON`, `QUIZ`, `QUESTION`, `ANSWER_OPTION`, `QUIZ_ATTEMPT`, `SELECTS` | Max 5 options (`R08`), correct option uniqueness (`R09`), display order uniqueness (`R15`), practice test metadata (`R19`), cross-quiz selection integrity (`R23`), score/pass derivation |
| **Learning & Progress** | `ENROLLMENT`, `LESSON_PROGRESS` | Single enrollment per learner/course (`R10`), enrollment prerequisite before lesson progress (`R11`), lesson/course boundary (`R21`), status/completion timestamp alignment (`R22`) |
| **Interaction** | `COURSE_REVIEW`, `COURSE_QUESTION`, `QUESTION_REPLY`, `DONATION` | Half-star rating domain `1.0`–`5.0` (`R12`), review after enrollment (`R13`), single top answer per question (`R14`), reply hierarchy (`R25`), positive donation rules |

---

## Stored Objects & Application Architecture

### SQL Stored Objects & Error Ranges

| Object Group | SQL File(s) | Key Objects | Error Codes |
| --- | --- | --- | --- |
| **Course Management (CRUD)** | [`sql/06-proc-2-1.sql`](sql/06-proc-2-1.sql) | `usp_Course_CheckFields`, `usp_Course_Insert`, `usp_Course_Update`, `usp_Course_Delete` | `51001`–`51032` |
| **Publication Integrity Trigger** | [`sql/02-view-2-2-1.sql`](sql/02-view-2-2-1.sql), [`sql/04-trigger-2-2-1.sql`](sql/04-trigger-2-2-1.sql) | `vw_CoursePublicationCheck` and triggers enforcing constraint `R06` across `COURSE`, `MODULE`, `LESSON`, `TEACHES` | `50006` |
| **Derived Score/Passed Triggers** | [`sql/02-view-2-2-2.sql`](sql/02-view-2-2-2.sql), [`sql/05-trigger-2-2-2.sql`](sql/05-trigger-2-2-2.sql) | `vw_AttemptQuestionResult` and 5 triggers syncing `QUIZ_ATTEMPT.Score` and `QUIZ_ATTEMPT.Passed` | — |
| **Query & Analytics Procedures** | [`sql/07-proc-2-3.sql`](sql/07-proc-2-3.sql) | `usp_Course_Search`, `usp_Course_Statistics` | `52001`–`52011` |
| **Scalar Functions** | [`sql/08-func-2-4.sql`](sql/08-func-2-4.sql) | `fn_LearningStreakDays`, `fn_EnrollmentCompletionCheck` | Returns `-1`/`-2` or `"Invalid input: ..."` |

### 3-Tier Web Application

```text
React 19 + Ant Design 6 + Vite (:5173)  ──[/api proxy]──▶  Express 5 + mssql (:3001)  ──[TDS]──▶  SQL Server 2022 (:1433)
```

- **Database-First Integrity:** The Express API performs **zero raw write SQL**; all mutations execute stored procedures (`usp_Course_Insert`, `usp_Course_Update`, `usp_Course_Delete`) and propagate SQL Server `THROW` errors (`50001`–`52099`) verbatim as HTTP `400 { code, message }`.
- **Course Management Modal & List (`Courses`):** Full CRUD dialog with instructor switching (`Acting as`), live search, filtering (`Status`, `Category`, `Language`), sorting, quick status transitions, and protected delete rules.
- **Analytics & Function Inspector (`Statistics`):** Interactive dashboard backed by `usp_Course_Statistics`, plus live evaluators for `fn_LearningStreakDays` and `fn_EnrollmentCompletionCheck`.

---

## Getting Started

### Prerequisites

- **SQL Server 2022 Developer** (Docker Desktop / OrbStack on macOS/Windows/Linux, or local Windows SQL Server instance with TCP/IP enabled)
- **`go-sqlcmd`** (`winget install sqlcmd` on Windows, `brew install sqlcmd` on macOS) — legacy ODBC `sqlcmd` is also supported automatically with `-f 65001`
- **Node.js 24+** and **Python 3** (standard library only)

### 1. Start SQL Server 2022 (Docker)

```bash
docker run -d --name u0-sql -e ACCEPT_EULA=Y -e MSSQL_PID=Developer -e MSSQL_SA_PASSWORD='<YourStrongPassword>' -p 1433:1433 mcr.microsoft.com/mssql/server:2022-latest
```

### 2. Configure Environment & Build Database

Copy `.env.example` to `.env` at the repository root and set `DB_PASSWORD`:

```bash
cp .env.example .env
```

> **Warning:** `scripts/db.py build` and `scripts/db.py test` drop and recreate `U0Learning`. Point `.env` only at a dedicated local/dev SQL Server instance.

Build the schema, objects, and `496` sample rows, then verify row counts:

```bash
python3 scripts/db.py build
python3 scripts/db.py count
```

Expected output ends with:
- `build: 20 files ran without error.`
- `count: 25 of 25 tables, 0 under 5 rows.`

### 3. Run the Web Application

Install dependencies once and start the API (`:3001`) and Web UI (`:5173`) in separate terminals:

```bash
npm ci --prefix src/server
npm ci --prefix src/web

# Terminal 1: Express API
npm run dev --prefix src/server

# Terminal 2: React + Vite UI
npm run dev --prefix src/web
```

Open `http://localhost:5173` in your browser (check `http://localhost:3001/api/health` to confirm API-to-database connectivity). Note that sample dataset dates span **September–October 2026**, so setting **As of** to `2026-10-30` on the Statistics page highlights the streak and date-range metrics best.

---

## Testing & Verification

| Check | Command | Scope & Expected Result |
| --- | --- | --- |
| **SQL Test Suite** | `python3 scripts/db.py test` | Rebuilds `U0Learning` cleanly per file and executes 12 test suites (`678 PASS, 0 FAIL, 0 with SQL errors`) |
| **Single SQL Suite** | `python3 scripts/db.py test test-06-proc-2-1.sql` | Runs an individual test file inside `sql/tests/` |
| **SQL Demos** | `python3 scripts/db.py demo demo-2-1.sql` | Runs any script in `sql/demo/` (`demo-constraints.sql`, `demo-2-1.sql` through `demo-2-4.sql`) |
| **API Unit Tests** | `npm test --prefix src/server` | `163` Node test-runner checks covering input validation, JSON serialization, and SQL error mapping (no DB needed) |
| **Web Production Build** | `npm run build --prefix src/web` | Bundles the React + Ant Design application cleanly into `src/web/dist/` |

> Run `python3 scripts/db.py build` after `scripts/db.py test` if you want to restore clean sample data before launching the web app.

---

## Project Layout

```text
.
├── .github/
│   └── workflows/
│       └── ci.yml                                   # GitHub Actions: SQL Server 2022, SQL tests, API tests, web build
├── docs/
│   ├── design/
│   │   ├── eerd-u0.{drawio,pdf,svg}                 # Chen-notation EERD (draw.io source + vector exports)
│   │   └── schema-u0.{drawio,pdf,svg}               # 9-step Relational Schema diagram (draw.io source + exports)
│   ├── report/
│   │   ├── CO2013_Assignment1_CC06_Group5.pdf       # Assignment 1 final report (Design, EERD, Mapping)
│   │   └── CO2013_Assignment2_CC06_Group5.pdf       # Assignment 2 final report (SQL Server, Stored Objects, Web App)
│   └── specs/
│       ├── Assignment_1_Spec.pdf                    # Official Assignment 1 specification
│       └── Assignment_2_Spec.pdf                    # Official Assignment 2 specification
├── scripts/
│   └── db.py                                        # Cross-platform SQL Server build/test/count/demo runner
├── sql/
│   ├── 00-database.sql                              # U0Learning database creation & settings
│   ├── 01-tables.sql                                # 25 tables, PKs, FKs, CHECKs, UNIQUEs, filtered unique indexes
│   ├── 02-view-2-2-*.sql                            # Publication check (R06) & quiz result derived views
│   ├── 03-triggers-*.sql                            # 29 semantic-constraint triggers across 5 domain clusters
│   ├── 04-trigger-2-2-1.sql                         # R06 publication readiness triggers
│   ├── 05-trigger-2-2-2.sql                         # Derived Quiz Score & Passed maintenance triggers
│   ├── 06-proc-2-1.sql                              # Course CRUD & validation procedures
│   ├── 07-proc-2-3.sql                              # Search & statistics procedures
│   ├── 08-func-2-4.sql                              # Learning streak & completion check scalar functions
│   ├── 09-data-*.sql                                # 496 sample rows loaded with all triggers enabled
│   ├── demo/                                        # Auto-rollback demo scripts (constraints, 2.1–2.4)
│   └── tests/                                       # Reusable test harness & 12 automated SQL test suites (678 cases)
├── src/
│   ├── server/                                      # Express 5 REST API, mssql pool, error mapper & unit tests
│   └── web/                                         # React 19 + Ant Design 6 + Vite 8 web UI
├── .env.example                                     # Database connection template (copy to .env)
├── .gitattributes
├── .gitignore
├── LICENSE                                          # MIT License
└── README.md
```

---

## Contributors

**Database Systems (CO2013 / CO2014) — Group 5 (Class CC06)**  
Lecturer: **Duong Huynh Anh Duc** — Faculty of Computer Science and Engineering, HCMUT - VNU-HCM.

| Name | Student ID | Primary Responsibilities |
| --- | :---: | --- |
| **Pham Vu Khoi Nguyen** ([@nguyenpham143](https://github.com/nguyenpham143)) | `2412372` | EERD & Schema Mapping (Assignment 1); Course cluster constraints & data, Course CRUD procedures (`2.1`), Course Form modal (`3.1`), and QA review (Assignment 2) |
| **Nguyen Dinh Dang Khoa** | `2411630` | Tables DDL (`01-tables.sql`), Account cluster constraints & data, Publication trigger (`2.2.1`), full-stack integration, and final report |
| **Kieu Gia Bao** | `2410236` | Quiz cluster constraints & data, Quiz Score/Passed triggers (`2.2.2`), and Course REST API |
| **Le Bao Huy** | `2452385` | Learning cluster constraints & data, Search/Statistics procedures (`2.3`), and Course List screen (`3.2`) |
| **Nguyen Hong Huy Hoang** | `2452357` | Interaction cluster constraints & data, Streak/Completion functions (`2.4`), and Statistics screen & API (`3.3`) |

---

## Contributing

This repository preserves our completed coursework for **CO2013 / CO2014 (Semester 261)** and is open for educational reference and improvements under the MIT License:

1. **Fork** the repository and create a new branch from `main` (`git checkout -b feature/your-change`).
2. Keep changes focused and run the verification suite before opening a Pull Request:
   - Database: `python3 scripts/db.py build && python3 scripts/db.py count && python3 scripts/db.py test`
   - Server API: `npm test --prefix src/server`
   - Web UI: `npm run build --prefix src/web`
3. Open a **Pull Request** describing your motivation, changes, and test results, or file an **Issue** for bug reports and suggestions.

---

## License

This project is licensed under the [MIT License](LICENSE) — Copyright (c) 2026 nguyenpham143.
