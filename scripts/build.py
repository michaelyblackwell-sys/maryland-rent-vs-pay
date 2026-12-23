"""Build the Maryland rent vs. pay database and export clean tables.

Usage:  python3 scripts/build.py          (run from the project folder)

Loads data/raw/*.csv into rent_vs_pay.db (SQLite), creates the views in sql/,
runs the questions in sql/03_questions.sql, and writes the dashboard tables to data/clean/.
"""
import csv
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RAW, CLEAN, SQL = ROOT / "data" / "raw", ROOT / "data" / "clean", ROOT / "sql"
DB = ROOT / "rent_vs_pay.db"

TABLES = {  # table name -> raw csv
    "counties": "counties.csv",
    "hud_fmr": "hud_fmr.csv",
    "acs": "acs_2020_2024.csv",
    "oews_wages": "oews_wages_2025.csv",
    "tax_brackets": "tax_brackets_2026.csv",
    "assumptions": "assumptions.csv",
}


def load(con):
    for table, fname in TABLES.items():
        with open(RAW / fname, newline="") as f:
            rows = list(csv.DictReader(f))
        cols = list(rows[0].keys())
        con.executemany(
            f"INSERT INTO {table} ({','.join(cols)}) VALUES ({','.join('?' * len(cols))})",
            [[r[c] if r[c] != "" else None for c in cols] for r in rows],
        )


def export(con, query, fname):
    cur = con.execute(query)
    with open(CLEAN / fname, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow([d[0] for d in cur.description])
        w.writerows(cur.fetchall())


def main():
    DB.unlink(missing_ok=True)
    CLEAN.mkdir(parents=True, exist_ok=True)
    con = sqlite3.connect(DB)
    con.executescript((SQL / "01_schema.sql").read_text())
    load(con)
    con.executescript((SQL / "02_views.sql").read_text())
    con.commit()

    # Data checks: every jurisdiction must have rent, pay and tax rows.
    n = con.execute("SELECT COUNT(*) FROM v_county_rent_vs_pay").fetchone()[0]
    assert n == 24, f"expected 24 jurisdictions, got {n}"
    missing = con.execute(
        "SELECT county_fips FROM counties WHERE county_fips NOT IN "
        "(SELECT jurisdiction FROM tax_brackets)").fetchall()
    assert not missing, f"no local tax rate for {missing}"

    export(con, "SELECT * FROM v_county_rent_vs_pay ORDER BY rent_share_of_gross", "county_rent_vs_pay.csv")
    export(con, "SELECT * FROM v_rent_trend ORDER BY county_name, fmr_fiscal_year", "rent_trend_1br.csv")
    export(con, "SELECT * FROM v_area_pay ORDER BY entry_annual_pay DESC", "entry_pay_by_wage_area.csv")
    export(con, "SELECT * FROM oews_wages ORDER BY oews_area_code, soc_code", "wages_by_occupation.csv")
    export(con, "SELECT c.county_name, t.* FROM v_take_home t JOIN counties c USING (county_fips) "
                "ORDER BY c.county_name", "take_home_estimate.csv")
    export(con, "SELECT county_fips, gross, take_home_annual FROM v_take_home_all "
                "WHERE scenario = 'grid' ORDER BY county_fips, gross", "take_home_grid.csv")

    # Print every question's answer.
    for i, stmt in enumerate(s for s in (SQL / "03_questions.sql").read_text().split(";") if "SELECT" in s):
        cur = con.execute(stmt)
        print(f"\n--- Q{i + 1} ---")
        print(" | ".join(d[0] for d in cur.description))
        for row in cur.fetchall():
            print(" | ".join(str(v) for v in row))
    con.close()


if __name__ == "__main__":
    main()
