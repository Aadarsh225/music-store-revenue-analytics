"""Checks on the loaded database. Run scripts/load_data.py first, then: pytest"""
import csv
import sys
from datetime import date
from decimal import Decimal
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
from load_data import TABLES, clean, connect  # noqa: E402


@pytest.fixture(scope="module")
def db():
    with connect() as conn:
        conn.read_only = True
        yield conn


def value(db, query):
    return db.execute(query).fetchone()[0]


def csv_rows(table):
    with open(ROOT / "data" / f"{table}.csv", encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


@pytest.mark.parametrize("table", TABLES)
def test_row_count_matches_csv(db, table):
    assert value(db, f"SELECT count(*) FROM {table}") == len(csv_rows(table))


@pytest.mark.parametrize("view, key, source", [
    ("fact_sales", "invoice_line_id", "invoice_line"),
    ("dim_customer", "customer_id", "customer"),
    ("dim_track", "track_id", "track"),
    ("dim_employee", "employee_id", "employee"),
])
def test_view_has_one_row_per_key(db, view, key, source):
    rows, keys = db.execute(f"SELECT count(*), count(DISTINCT {key}) FROM reporting.{view}").fetchone()
    assert rows == keys == value(db, f"SELECT count(*) FROM {source}")


def test_dim_date_has_every_day_once(db):
    rows, days, first, last = db.execute(
        "SELECT count(*), count(DISTINCT date_key), min(date_key), max(date_key) FROM reporting.dim_date"
    ).fetchone()
    assert rows == days == (last - first).days + 1


def test_every_sale_matches_all_dimensions(db):
    matched = value(db, """
        SELECT count(*) FROM reporting.fact_sales
        JOIN reporting.dim_customer USING (customer_id)
        JOIN reporting.dim_track USING (track_id)
        JOIN reporting.dim_employee USING (employee_id)
        JOIN reporting.dim_date USING (date_key)
    """)
    assert matched == value(db, "SELECT count(*) FROM invoice_line")


def test_revenue_matches_source_files(db):
    from_csv = sum(Decimal(r["unit_price"]) * int(r["quantity"]) for r in csv_rows("invoice_line"))
    assert value(db, "SELECT sum(revenue) FROM reporting.fact_sales") == from_csv
    assert value(db, "SELECT sum(total) FROM invoice") == from_csv


def test_no_quality_check_fails(db):
    results = db.execute((ROOT / "sql" / "02_quality_checks.sql").read_text(encoding="utf-8")).fetchall()
    assert results
    assert [row for row in results if row[-1] == "FAIL"] == []


@pytest.mark.parametrize("column, raw, expected", [
    ("billing_state", "None", None),
    ("name", "None", "None"),  # only billing columns use "None" for missing
    ("company", "", None),
    ("billing_city", "Prague ", "Prague"),
    ("hire_date", "01-04-2017 00:00", date(2017, 4, 1)),  # day first: 1 April, not 4 January
])
def test_clean(column, raw, expected):
    assert clean(column, raw) == expected
