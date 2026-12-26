"""Load the data into PostgreSQL, run every query and save the results.

Set DATABASE_URL if your server is not the default below.
"""
import os
import zipfile
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd
import psycopg

ROOT = Path(__file__).parent
URL = os.environ.get("DATABASE_URL", "postgresql://postgres:postgres@localhost:5432/flights")
TABLES = ["airlines", "airports", "planes", "weather", "flights"]


def open_csv(name):
    path = ROOT / "data" / f"{name}.csv"
    if path.exists():
        return path.open("rb")
    archive = zipfile.ZipFile(path.with_suffix(".csv.zip"))
    return archive.open(f"{name}.csv")


def load(connection):
    connection.execute((ROOT / "sql" / "00_schema.sql").read_text(encoding="utf-8"))
    for name in TABLES:
        command = f"COPY {name} FROM STDIN WITH (FORMAT csv, HEADER true, NULL 'NA')"
        with open_csv(name) as source, connection.cursor().copy(command) as copy:
            while chunk := source.read(1 << 20):
                copy.write(chunk)
        rows = connection.execute(f"SELECT COUNT(*) FROM {name}").fetchone()[0]
        print(f"{name}: {rows:,} rows")
    connection.execute("ANALYZE")


def query(connection, name):
    cursor = connection.execute((ROOT / "sql" / f"{name}.sql").read_text(encoding="utf-8"))
    return pd.DataFrame(cursor.fetchall(), columns=[c.name for c in cursor.description])


def main():
    with psycopg.connect(URL) as connection:
        load(connection)
        results = {f.stem: query(connection, f.stem) for f in sorted((ROOT / "sql").glob("0[1-9]*.sql"))}
    (ROOT / "results").mkdir(exist_ok=True)
    for name, table in results.items():
        table.to_csv(ROOT / "results" / f"{name}.csv", index=False)
        print(f"\n{name}\n{table.to_string(index=False)}")
    plot(results)


def plot(results):
    hours, chain = results["02_delay_by_hour"], results["04_delay_propagation"]
    fig, axes = plt.subplots(1, 2, figsize=(11, 4), gridspec_kw={"width_ratios": [1.3, 1]})
    axes[0].bar(hours["hour"], hours["late_pct"].astype(float), color="#5c7c8a")
    axes[0].set(xlabel="Scheduled hour", ylabel="% leaving over 15 min late", title="Delays build up through the day")
    axes[0].set_xticks(hours["hour"][::3])
    labels = chain["previous_flight"].str[3:]
    axes[1].barh(labels, chain["late_pct"].astype(float), color="#d1495b")
    axes[1].invert_yaxis()
    axes[1].set(xlabel="% leaving over 15 min late", title="...and pass to the aircraft's next flight")
    for ax in axes:
        ax.spines[["top", "right"]].set_visible(False)
    plt.tight_layout()
    plt.savefig(ROOT / "docs" / "delays.png", dpi=150)


if __name__ == "__main__":
    main()
