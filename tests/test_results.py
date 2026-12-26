"""Check the saved results against totals computed independently with pandas."""
from pathlib import Path

import pandas as pd
import pytest

ROOT = Path(__file__).parents[1]
FLIGHTS = pd.read_csv(ROOT / "data" / "flights.csv.zip")


def result(name):
    return pd.read_csv(ROOT / "results" / f"{name}.csv")


def test_counts():
    row = result("01_data_quality").iloc[0]
    assert row["flights"] == len(FLIGHTS)
    assert row["cancelled"] == FLIGHTS["dep_time"].isna().sum()


def test_delay_at_18h():
    late = result("02_delay_by_hour").set_index("hour").loc[18, "avg_delay_min"]
    assert late == pytest.approx(FLIGHTS.loc[FLIGHTS["hour"] == 18, "dep_delay"].mean(), abs=0.06)


def test_previous_flight_groups():
    legs = FLIGHTS.dropna(subset=["dep_delay", "tailnum"]).sort_values("sched_dep_time", kind="stable")
    previous = legs.groupby(["tailnum", "year", "month", "day"])["dep_delay"].shift()
    assert result("04_delay_propagation")["next_flights"].sum() == previous.notna().sum()
