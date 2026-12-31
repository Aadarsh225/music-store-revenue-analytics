"""Export the reporting views to exports/ as CSV files for Power BI.

Usage: python scripts/export_powerbi.py
Run scripts/load_data.py first.
"""
from psycopg import sql

from load_data import ROOT, connect

VIEWS = [
    "fact_sales", "dim_customer", "dim_track", "dim_employee", "dim_date",
    "customer_rfm", "order_type", "city_scores",
]
# These analysis files also create views that the dashboard needs.
VIEW_FILES = ["05_customer_analysis.sql", "06_catalogue_analysis.sql", "08_festival_city.sql"]


def main():
    with connect() as conn, conn.cursor() as cur:
        for name in VIEW_FILES:
            cur.execute((ROOT / "sql" / name).read_text(encoding="utf-8"))
        for view in VIEWS:
            # The first column identifies the row, so sorting by it keeps the files stable.
            query = sql.SQL("COPY (SELECT * FROM reporting.{} ORDER BY 1) TO STDOUT (FORMAT csv, HEADER)")
            with cur.copy(query.format(sql.Identifier(view))) as rows:
                data = b"".join(rows)
            (ROOT / "exports" / f"{view}.csv").write_bytes(data)
            print(f"{view:<14}{len(data):>9} bytes")


if __name__ == "__main__":
    main()
