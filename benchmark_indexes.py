"""Measured before/after comparison for indexes.sql.

Generates a deterministic larger data set in a temporary SQLite
database, times two typical queries without the extra indexes,
then creates the indexes and times the same queries again.
Times depend on the machine, so run it yourself to reproduce:

    python3 benchmark_indexes.py
"""

import random
import sqlite3
import statistics
import tempfile
import time
from datetime import datetime, timedelta
from pathlib import Path

SENSORS = 20
READINGS_PER_SENSOR = 10_000  # 200,000 measurements in total
RUNS = 15

QUERIES = {
    "hot readings (temperature > 34)": (
        "SELECT COUNT(*), ROUND(AVG(temperature), 2) "
        "FROM measurements WHERE temperature > 34"
    ),
    "one day across all sensors": (
        "SELECT COUNT(*), ROUND(AVG(temperature), 2) FROM measurements "
        "WHERE measured_at >= '2026-06-15 00:00:00' "
        "AND measured_at < '2026-06-16 00:00:00'"
    ),
}


def build_database(path: Path) -> sqlite3.Connection:
    here = Path(__file__).parent
    conn = sqlite3.connect(path)
    conn.executescript((here / "schema.sql").read_text())
    # schema.sql's sensor/time index stays: it is part of the base schema.
    conn.execute("INSERT INTO locations VALUES (1, 'Lab', 'Main Building')")
    conn.executemany(
        "INSERT INTO sensors VALUES (?, ?, 'climate', 1)",
        [(i, f"Sensor-{i:02d}") for i in range(1, SENSORS + 1)],
    )
    rng = random.Random(42)
    start = datetime(2026, 1, 1)
    rows = []
    measurement_id = 1
    for sensor_id in range(1, SENSORS + 1):
        for step in range(READINGS_PER_SENSOR):
            moment = start + timedelta(minutes=30 * step)
            # Mostly mild, occasionally hot, so temperature > 34 is selective.
            temperature = round(rng.gauss(22, 3), 2)
            if rng.random() < 0.01:
                temperature = round(rng.uniform(34.5, 38), 2)
            rows.append(
                (
                    measurement_id,
                    sensor_id,
                    moment.strftime("%Y-%m-%d %H:%M:%S"),
                    temperature,
                    round(rng.uniform(30, 70), 2),
                )
            )
            measurement_id += 1
    conn.executemany("INSERT INTO measurements VALUES (?, ?, ?, ?, ?)", rows)
    conn.commit()
    return conn


def time_query(conn: sqlite3.Connection, sql: str) -> tuple[float, tuple]:
    result = conn.execute(sql).fetchone()
    times = []
    for _ in range(RUNS):
        begin = time.perf_counter()
        conn.execute(sql).fetchone()
        times.append((time.perf_counter() - begin) * 1000)
    return statistics.median(times), result


def plan(conn: sqlite3.Connection, sql: str) -> str:
    rows = conn.execute("EXPLAIN QUERY PLAN " + sql).fetchall()
    return "; ".join(row[3] for row in rows)


def main() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        conn = build_database(Path(tmp) / "bench.db")
        total = conn.execute("SELECT COUNT(*) FROM measurements").fetchone()[0]
        print(f"Measurements: {total} ({SENSORS} sensors, seed 42)")
        print(f"Median of {RUNS} runs per query, milliseconds.\n")

        before = {}
        for name, sql in QUERIES.items():
            ms, result = time_query(conn, sql)
            before[name] = ms
            print(f"BEFORE  {name}: {ms:.2f} ms  result={result}")
            print(f"        plan: {plan(conn, sql)}")

        here = Path(__file__).parent
        conn.executescript((here / "indexes.sql").read_text())
        conn.execute("ANALYZE")
        conn.commit()
        print()

        for name, sql in QUERIES.items():
            ms, result = time_query(conn, sql)
            speedup = before[name] / ms if ms else float("inf")
            print(f"AFTER   {name}: {ms:.2f} ms  result={result}  ({speedup:.1f}x faster)")
            print(f"        plan: {plan(conn, sql)}")


if __name__ == "__main__":
    main()
