"""Load tickets.csv into SQLite, run the SQL, and write what Power BI reads."""
import math
import re
import sqlite3
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
MODEL_TABLES = ["fact_tickets", "dim_date", "dim_team", "dim_priority", "dim_agent"]


def markdown(df: pd.DataFrame) -> str:
    rows = [df.columns, ["---"] * len(df.columns)]
    rows += df.astype(object).where(df.notna(), "").values.tolist()
    return "\n".join("| " + " | ".join(str(v) for v in r) + " |" for r in rows)


def named_queries(filename: str) -> list[tuple[str, str]]:
    text = (ROOT / "sql" / filename).read_text(encoding="utf-8")
    return re.findall(r"-- name: (.+?)\n(.*?);", text, re.S)


def main() -> None:
    db = ROOT / "data" / "tickets.db"
    con = sqlite3.connect(db)
    con.create_function("sqrt", 1, math.sqrt)  # not built into every SQLite
    con.execute("DROP VIEW IF EXISTS v_tickets")
    pd.read_csv(ROOT / "data" / "tickets.csv").to_sql(
        "tickets", con, if_exists="replace", index=False)
    for title, query in named_queries("00_checks.sql"):
        bad = con.execute(query).fetchone()[0]
        if bad:
            raise SystemExit(f"Data check failed: {title} ({bad})")
    for name in ("01_views.sql", "02_star_schema.sql"):
        con.executescript((ROOT / "sql" / name).read_text(encoding="utf-8"))

    out = ROOT / "data" / "model"
    out.mkdir(parents=True, exist_ok=True)
    whole = ["response_met", "resolution_met", "age_bucket_order",
             "late_by_order", "csat"]
    for table in MODEL_TABLES:
        df = pd.read_sql(f"SELECT * FROM {table}", con)
        for col in whole:
            if col in df:
                df[col] = df[col].astype("Int64")
        df.to_csv(out / f"{table}.csv", index=False)
        print(f"{table}: {len(df)} rows")

    parts = ["# Expected numbers", "",
             "Written by `scripts/build_database.py` from `sql/03_analysis.sql`.",
             "With no slicer selected, the dashboard should show the same numbers."]
    for title, query in named_queries("03_analysis.sql"):
        parts += ["", f"## {title}", "", markdown(pd.read_sql(query, con))]
    (ROOT / "docs" / "expected_numbers.md").write_text("\n".join(parts) + "\n", encoding="utf-8")
    con.commit()
    con.close()


if __name__ == "__main__":
    main()
