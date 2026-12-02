#!/usr/bin/env python3
"""Build, test and inspect the BTL2 database U0Learning through sqlcmd.

Usage (from the repository root):
    python3 tools/chay_btl2.py dung            run btl2/sql/00 to 09 in file name order
    python3 tools/chay_btl2.py test [file]     for each test file: rebuild, load the harness, run it
    python3 tools/chay_btl2.py dem             count the rows of every table, flag tables under 5 rows
    python3 tools/chay_btl2.py demo <file>     run one file of btl2/sql/demo and print its output

Connection settings come from btl2/.env (see btl2/.env.example). The password
reaches sqlcmd through SQLCMDPASSWORD, never on the command line. Every mode
exits with code 1 when sqlcmd reports an error or a test prints a FAIL line.
Works on macOS and Windows: paths use pathlib and sqlcmd is called directly.
"""

import argparse
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BTL2 = ROOT / "btl2"
SQL_DIR = BTL2 / "sql"
TEST_DIR = SQL_DIR / "tests"
DEMO_DIR = SQL_DIR / "demo"
HARNESS = TEST_DIR / "test-00-harness.sql"
ENV_FILE = BTL2 / ".env"

DB_NAME = "U0Learning"
EXPECTED_TABLES = 25
MIN_ROWS = 5
TIMEOUT_SECONDS = 600

# -b stops at the first error and sets a non zero exit code.
# -I turns QUOTED_IDENTIFIER on, needed by filtered unique indexes (spec 3).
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


def load_env():
    """Read KEY=VALUE lines of btl2/.env without printing any value."""
    if not ENV_FILE.exists():
        die("btl2/.env not found. Copy btl2/.env.example to btl2/.env and fill in the sa password.")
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
            die(f"{key} in btl2/.env contains # without quotes, and the web server would read only the part "
                "before it. Put the value in single quotes, for example KEY='abc#123'.")
        values[key] = value
    missing = [k for k in ("BTL2_DB_SERVER", "BTL2_DB_USER", "BTL2_DB_PASSWORD") if not values.get(k)]
    if missing:
        die("btl2/.env has no value for " + ", ".join(missing) + ".")
    if values.get("BTL2_DB_NAME", DB_NAME) != DB_NAME:
        die(f"BTL2_DB_NAME in btl2/.env must be {DB_NAME}, the name created by 00-database.sql.")
    return values


def is_go_sqlcmd(exe):
    """True for go-sqlcmd, which answers --version with a line such as "Version: 1.10.0". The older ODBC
    sqlcmd.exe that SQL Server setup puts on PATH rejects --version with a non zero exit code. Any
    "Version:" line counts, so a later go-sqlcmd is never mistaken for the ODBC one."""
    try:
        proc = subprocess.run([exe, "--version"], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=30)
    except (OSError, subprocess.TimeoutExpired):
        return False
    return proc.returncode == 0 and re.search(rb"Version:\s*v?\d", proc.stdout) is not None


class Sqlcmd:
    def __init__(self, settings):
        self.exe = shutil.which("sqlcmd")
        if not self.exe:
            die("sqlcmd not found on PATH. Install go-sqlcmd as in spec section 3.")
        # The SQL files are UTF-8 without a byte order mark. go-sqlcmd reads them as UTF-8. The ODBC
        # sqlcmd reads them in the Windows code page unless told otherwise, which would garble the
        # Vietnamese names of the sample data, so it gets -f 65001 (UTF-8 in and out).
        self.flags = list(SQLCMD_FLAGS)
        if not is_go_sqlcmd(self.exe):
            self.flags += ["-f", "65001"]
            print(f"NOTE: {self.exe} is the ODBC sqlcmd, not go-sqlcmd; running it with -f 65001 (UTF-8).",
                  file=sys.stderr)
        self.server = settings["BTL2_DB_SERVER"]
        self.user = settings["BTL2_DB_USER"]
        self.env = dict(os.environ, SQLCMDPASSWORD=settings["BTL2_DB_PASSWORD"])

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


def mode_dung(sql, quiet=False):
    """Run 00 to 09 in name order; 00 runs in master because it drops U0Learning."""
    files = build_files()
    for path in files:
        database = "master" if path.name.startswith("00-") else DB_NAME
        code, output = sql.run(file=path, database=database)
        if not quiet or code != 0:
            print(f"== {path.name}")
            show(output)
        if code != 0:
            print(f"ERROR: sqlcmd stopped in btl2/sql/{path.name} (exit code {code}).")
            return False
    if not quiet:
        print(f"dung: {len(files)} files ran without error.")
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
            die(f"no test file named {Path(only).name} in btl2/sql/tests.")
    if not HARNESS.exists():
        die("btl2/sql/tests/test-00-harness.sql is missing.")

    total_pass = total_fail = 0
    broken = []
    for path in tests:
        print(f"== {path.name}")
        if not mode_dung(sql, quiet=True):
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
            print(f"ERROR: sqlcmd stopped in btl2/sql/tests/{path.name} (exit code {code}).")

    print(f"test: {len(tests)} files, {total_pass} PASS, {total_fail} FAIL, {len(broken)} with SQL errors.")
    return total_fail == 0 and not broken


def mode_dem(sql):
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
    print(f"dem: {len(counts)} of {EXPECTED_TABLES} tables, {len(short)} under {MIN_ROWS} rows.")
    return len(counts) == EXPECTED_TABLES and not short


def mode_demo(sql, name):
    path = Path(name)
    if not path.is_file():
        path = DEMO_DIR / path.name
    if not path.is_file():
        die(f"no demo file named {Path(name).name} in btl2/sql/demo.")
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

    parser = argparse.ArgumentParser(description="Build, test and inspect the BTL2 database U0Learning.")
    sub = parser.add_subparsers(dest="mode", required=True)
    sub.add_parser("dung", help="run btl2/sql/00 to 09 in file name order")
    p_test = sub.add_parser("test", help="rebuild, load the harness and run each test file")
    p_test.add_argument("file", nargs="?", help="run only this file of btl2/sql/tests")
    sub.add_parser("dem", help="count rows of every table")
    p_demo = sub.add_parser("demo", help="run one file of btl2/sql/demo")
    p_demo.add_argument("file")
    args = parser.parse_args()

    sql = Sqlcmd(load_env())
    if args.mode == "dung":
        ok = mode_dung(sql)
    elif args.mode == "test":
        ok = mode_test(sql, args.file)
    elif args.mode == "dem":
        ok = mode_dem(sql)
    else:
        ok = mode_demo(sql, args.file)
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
