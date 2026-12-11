#!/usr/bin/env python3
"""Build, test, count, and demo the U0Learning SQL Server 2022 database.

Usage (from the repository root):
    python3 scripts/db.py build            run sql/00 to 09 in file name order
    python3 scripts/db.py test [file]      for each test file: rebuild, load harness, run it
    python3 scripts/db.py count            count rows of every table, flag tables under 5 rows
    python3 scripts/db.py demo <file>      run one script in sql/demo/ and print its output

Connection settings come from .env (see .env.example). The password reaches
sqlcmd through SQLCMDPASSWORD, never on the command line. Every mode exits
with code 1 when sqlcmd reports an error or a test prints a FAIL line.
Works on macOS, Linux, and Windows.
"""

import argparse
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SQL_DIR = ROOT / "sql"
TEST_DIR = SQL_DIR / "tests"
DEMO_DIR = SQL_DIR / "demo"
HARNESS = TEST_DIR / "test-00-harness.sql"
ENV_FILE = ROOT / ".env"

DB_NAME = "U0Learning"
EXPECTED_TABLES = 25
MIN_ROWS = 5
TIMEOUT_SECONDS = 600

# -b stops at the first error and sets a non-zero exit code.
# -I turns QUOTED_IDENTIFIER on, required by filtered unique indexes.
# -C trusts the local server certificate in case the connection is encrypted.
SQLCMD_FLAGS = ["-b", "-I", "-C"]

COUNT_QUERY = """SET NOCOUNT ON;
DECLARE @Sql NVARCHAR(MAX);
SELECT @Sql = STRING_AGG(CAST(N'SELECT N''' + t.name + N''' AS TableName, COUNT_BIG(*) AS RowCnt FROM dbo.'
                              + QUOTENAME(t.name) AS NVARCHAR(MAX)), N' UNION ALL ')
FROM sys.tables AS t
WHERE t.schema_id = SCHEMA_ID(N'dbo');
IF @Sql IS NOT NULL
BEGIN
    SET @Sql = N'SELECT CONCAT(N''ROW|'', TableName, N''|'', RowCnt) FROM (' + @Sql + N') AS x ORDER BY TableName;';
    EXEC sys.sp_executesql @Sql;
END;"""


def die(message):
    print(f"ERROR: {message}", file=sys.stderr)
    sys.exit(1)


def get_setting(values, primary, legacy):
    return values.get(primary) or values.get(legacy)


def load_env():
    """Read KEY=VALUE lines of .env without printing any value."""
    if not ENV_FILE.exists():
        die(".env not found. Copy .env.example to .env and fill in the sa password.")
    values = {}
    for raw in ENV_FILE.read_text(encoding="utf-8-sig").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, _, value = line.partition("=")
        key = key.strip()
        if key.startswith("export "):
            key = key[len("export "):].strip()
        value = value.strip()
        if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
            value = value[1:-1]
        elif "#" in value:
            # The Express server reads the same file with dotenv, which ends an unquoted value at #.
            die(f"{key} in .env contains # without quotes, and the web server would read only the part "
                "before it. Put the value in single quotes, for example KEY='abc#123'.")
        values[key] = value

    server = get_setting(values, "DB_SERVER", "BTL2_DB_SERVER")
    db_name = get_setting(values, "DB_NAME", "BTL2_DB_NAME") or DB_NAME
    user = get_setting(values, "DB_USER", "BTL2_DB_USER")
    password = get_setting(values, "DB_PASSWORD", "BTL2_DB_PASSWORD")

    missing = []
    if not server:
        missing.append("DB_SERVER")
    if not user:
        missing.append("DB_USER")
    if not password:
        missing.append("DB_PASSWORD")
    if missing:
        die(".env has no value for " + ", ".join(missing) + ".")
    if db_name != DB_NAME:
        die(f"DB_NAME in .env must be {DB_NAME}, the name created by sql/00-database.sql.")

    return {
        "DB_SERVER": server,
        "DB_NAME": db_name,
        "DB_USER": user,
        "DB_PASSWORD": password,
    }


def is_go_sqlcmd(exe):
    """True for go-sqlcmd, which answers --version with a line such as "Version: 1.10.0".
    The older ODBC sqlcmd.exe rejects --version with a non-zero exit code.
    """
    try:
        proc = subprocess.run([exe, "--version"], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=30)
    except (OSError, subprocess.TimeoutExpired):
        return False
    return proc.returncode == 0 and re.search(rb"Version:\s*v?\d", proc.stdout) is not None


class Sqlcmd:
    def __init__(self, settings):
        self.exe = shutil.which("sqlcmd")
        if not self.exe:
            die("sqlcmd not found on PATH. Install go-sqlcmd (e.g. winget install sqlcmd or brew install sqlcmd).")
        # The SQL files are UTF-8 without a BOM. go-sqlcmd reads them as UTF-8, whereas legacy ODBC
        # sqlcmd needs -f 65001 to preserve UTF-8 sample data.
        self.flags = list(SQLCMD_FLAGS)
        if not is_go_sqlcmd(self.exe):
            self.flags += ["-f", "65001"]
            print(f"NOTE: {self.exe} is the ODBC sqlcmd, not go-sqlcmd; running it with -f 65001 (UTF-8).",
                  file=sys.stderr)
        self.server = settings["DB_SERVER"]
        self.user = settings["DB_USER"]
        self.env = dict(os.environ, SQLCMDPASSWORD=settings["DB_PASSWORD"])

    def run(self, file=None, query=None, database=DB_NAME, extra=()):
        """Run one file or one query. Returns (exit code, combined output)."""
        cmd = [self.exe, "-S", self.server, "-U", self.user, "-d", database, *self.flags, *extra]
        cmd += ["-i", str(file)] if file is not None else ["-Q", query]
        try:
            proc = subprocess.run(cmd, env=self.env, stdout=subprocess.PIPE,
                                  stderr=subprocess.STDOUT, timeout=TIMEOUT_SECONDS)
        except subprocess.TimeoutExpired:
            return 1, f"sqlcmd did not finish within {TIMEOUT_SECONDS} seconds."
        return proc.returncode, proc.stdout.decode("utf-8", errors="replace")


def show(output):
    text = output.rstrip()
    if text:
        print(text)


def build_files():
    return sorted(p for p in SQL_DIR.glob("[0-9][0-9]-*.sql") if p.is_file())


def mode_build(sql, quiet=False):
    """Run sql/00 to 09 in name order; 00 runs in master because it drops U0Learning."""
    files = build_files()
    for path in files:
        database = "master" if path.name.startswith("00-") else DB_NAME
        code, output = sql.run(file=path, database=database)
        if not quiet or code != 0:
            print(f"== {path.name}")
            show(output)
        if code != 0:
            print(f"ERROR: sqlcmd stopped in sql/{path.name} (exit code {code}).")
            return False
    if not quiet:
        print(f"build: {len(files)} files ran without error.")
    return True


def count_marks(output):
    lines = [line.strip() for line in output.splitlines()]
    passed = sum(1 for line in lines if line.startswith("PASS:"))
    failed = sum(1 for line in lines if line.startswith("FAIL:"))
    return passed, failed


def mode_test(sql, only=None):
    tests = sorted(p for p in TEST_DIR.glob("*.sql") if p.is_file() and p.name != HARNESS.name)
    if only:
        tests = [p for p in tests if p.name == Path(only).name]
        if not tests:
            die(f"no test file named {Path(only).name} in sql/tests.")
    if not HARNESS.exists():
        die("sql/tests/test-00-harness.sql is missing.")

    total_pass = total_fail = 0
    broken = []
    for path in tests:
        print(f"== {path.name}")
        if not mode_build(sql, quiet=True):
            print("ERROR: the database could not be rebuilt, tests stopped.")
            return False
        code, output = sql.run(file=HARNESS)
        if code != 0:
            show(output)
            print("ERROR: the harness could not be loaded, tests stopped.")
            return False
        code, output = sql.run(file=path)
        show(output)
        passed, failed = count_marks(output)
        total_pass += passed
        total_fail += failed
        if code != 0:
            broken.append(path.name)
            print(f"ERROR: sqlcmd stopped in sql/tests/{path.name} (exit code {code}).")

    print(f"test: {len(tests)} files, {total_pass} PASS, {total_fail} FAIL, {len(broken)} with SQL errors.")
    return total_fail == 0 and not broken


def mode_count(sql):
    code, output = sql.run(query=COUNT_QUERY, extra=("-h", "-1", "-W"))
    if code != 0:
        show(output)
        print("ERROR: could not count rows.")
        return False
    counts = []
    for line in output.splitlines():
        parts = line.strip().split("|")
        if len(parts) == 3 and parts[0] == "ROW":
            counts.append((parts[1], int(parts[2])))

    width = max((len(name) for name, _ in counts), default=5)
    for name, rows in counts:
        flag = f"   under {MIN_ROWS}" if rows < MIN_ROWS else ""
        print(f"{name:<{width}}  {rows:>6}{flag}")
    short = [name for name, rows in counts if rows < MIN_ROWS]
    print(f"count: {len(counts)} of {EXPECTED_TABLES} tables, {len(short)} under {MIN_ROWS} rows.")
    return len(counts) == EXPECTED_TABLES and not short


def mode_demo(sql, name):
    path = Path(name)
    if not path.is_file():
        path = DEMO_DIR / path.name
    if not path.is_file():
        die(f"no demo file named {Path(name).name} in sql/demo.")
    code, output = sql.run(file=path)
    show(output)
    if code != 0:
        print(f"ERROR: sqlcmd stopped in {path.name} (exit code {code}).")
    return code == 0


def main():
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")
        except AttributeError:
            pass

    parser = argparse.ArgumentParser(description="Build, test, count, and demo the U0Learning database.")
    sub = parser.add_subparsers(dest="mode", required=True)
    sub.add_parser("build", help="run sql/00 to 09 in file name order")
    p_test = sub.add_parser("test", help="rebuild, load the harness and run each test file")
    p_test.add_argument("file", nargs="?", help="run only this file in sql/tests")
    sub.add_parser("count", help="count rows of every table")
    p_demo = sub.add_parser("demo", help="run one file in sql/demo")
    p_demo.add_argument("file")
    args = parser.parse_args()

    sql = Sqlcmd(load_env())
    if args.mode == "build":
        ok = mode_build(sql)
    elif args.mode == "test":
        ok = mode_test(sql, args.file)
    elif args.mode == "count":
        ok = mode_count(sql)
    else:
        ok = mode_demo(sql, args.file)
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
