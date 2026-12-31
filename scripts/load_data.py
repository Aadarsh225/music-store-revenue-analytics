"""Create the tables, load every CSV in data/ and build the reporting views. Safe to rerun.

Usage: python scripts/load_data.py
Reads PGHOST, PGPORT, PGDATABASE, PGUSER and PGPASSWORD from the environment or .env.
"""
import csv
import os
import sys
from datetime import datetime
from pathlib import Path

import psycopg
from dotenv import load_dotenv
from psycopg import sql

ROOT = Path(__file__).resolve().parent.parent
# Parents before children, so foreign keys are satisfied.
TABLES = [
    "artist", "album", "genre", "media_type", "track", "employee",
    "customer", "invoice", "invoice_line", "playlist", "playlist_track",
]


def connect():
    load_dotenv(ROOT / ".env")
    names = ["PGHOST", "PGPORT", "PGDATABASE", "PGUSER", "PGPASSWORD"]
    missing = [n for n in names if not os.environ.get(n)]
    if missing:
        sys.exit(f"Missing settings: {', '.join(missing)}. Copy .env.example to .env and fill it in.")
    host, port, dbname, user, password = (os.environ[n] for n in names)
    return psycopg.connect(host=host, port=port, dbname=dbname, user=user, password=password)


def clean(column, value):
    value = value.strip()
    # The invoice file stores missing billing details as the text "None".
    if value == "" or (value == "None" and column.startswith("billing_")):
        return None
    if column in ("birthdate", "hire_date"):
        return datetime.strptime(value, "%d-%m-%Y %H:%M").date()
    return value


def load_table(cur, table):
    with open(ROOT / "data" / f"{table}.csv", encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)
        copy = sql.SQL("COPY {} ({}) FROM STDIN").format(
            sql.Identifier(table), sql.SQL(", ").join(map(sql.Identifier, reader.fieldnames))
        )
        expected = 0
        with cur.copy(copy) as out:
            for row in reader:
                out.write_row([clean(c, v) for c, v in row.items()])
                expected += 1
    loaded = cur.execute(sql.SQL("SELECT count(*) FROM {}").format(sql.Identifier(table))).fetchone()[0]
    if loaded != expected:
        raise RuntimeError(f"{table}: file has {expected} rows but {loaded} were loaded")
    print(f"{table:<15}{loaded:>6} rows")


def main():
    # One transaction: if anything fails, the previous data stays in place.
    with connect() as conn, conn.cursor() as cur:
        cur.execute((ROOT / "sql" / "01_schema.sql").read_text(encoding="utf-8"))
        cur.execute(sql.SQL("TRUNCATE {}").format(sql.SQL(", ").join(map(sql.Identifier, TABLES))))
        for table in TABLES:
            load_table(cur, table)
        cur.execute((ROOT / "sql" / "03_reporting_views.sql").read_text(encoding="utf-8"))
    print("Load complete. Reporting views are ready.")


if __name__ == "__main__":
    main()
