# SQL Sensor Database

Relational database for IoT sensor measurements: schema, joins,
views and indexes with a measured before/after comparison.

**In 30 seconds:** problem — measurements from many sensors must stay
queryable as the table grows. Result — on 200,000 generated
measurements, the hot-readings query drops from 15.15 ms to 0.12 ms
with an index (median of 15 runs, same result rows). Start —
`sqlite3 sensors.db < schema.sql`, then `sample_data.sql`,
`views.sql` and `queries.sql`; benchmark with
`python3 benchmark_indexes.py`.

**Design decision:** indexes only on columns that real questions
filter by. Indexes speed up reads but use disk space and slow inserts
a little, so there is deliberately no index on every column.

## Schema

![ER diagram](docs/images/er_diagram.png)

```text
locations 1--n sensors 1--n measurements
```

- `locations` — rooms/buildings where sensors are installed
- `sensors` — sensor devices, each belonging to one location
- `measurements` — timestamped temperature and humidity readings

## Files

- `schema.sql` — tables, keys, constraints and the sensor/time index
- `sample_data.sql` — example locations, sensors and measurements
- `queries.sql` — analytics: averages per sensor, hottest locations,
  daily statistics, sensors without recent data, anomaly candidates
- `views.sql` — reusable views for the most common questions
- `indexes.sql` — extra indexes for temperature and time-range filters
- `benchmark_indexes.py` — measured before/after index comparison

## Run

Works with SQLite, PostgreSQL or MySQL:

```bash
sqlite3 sensors.db < schema.sql
sqlite3 sensors.db < sample_data.sql
sqlite3 sensors.db < views.sql
sqlite3 sensors.db < indexes.sql
sqlite3 sensors.db < queries.sql
```

## Views

A view is a saved query you can use like a table:

```sql
SELECT * FROM sensor_averages ORDER BY avg_temperature DESC;
SELECT * FROM hot_measurements;
```

- `sensor_averages` — average temperature/humidity per sensor
- `location_extremes` — hottest and coldest reading per location
- `latest_measurements` — most recent reading time per sensor
- `daily_sensor_averages` — one row per sensor and day
- `hot_measurements` — anomaly candidates above 30 degrees

## Indexes: measured before/after

An index is like the index at the back of a book: instead of reading
every row (a full scan), the database jumps straight to matching rows.

`benchmark_indexes.py` generates 200,000 measurements (20 sensors,
fixed seed 42) in SQLite, times two queries without the extra
indexes, then with them. Median of 15 runs, measured on my machine —
run it yourself to reproduce, your numbers will differ:

| Query | Before | After | Faster |
|---|---|---|---|
| Hot readings `temperature > 34` (2,029 rows) | 15.15 ms | 0.12 ms | about 122x |
| One day across all sensors (960 rows) | 23.67 ms | 0.43 ms | about 55x |

`EXPLAIN QUERY PLAN` shows why: before, `SCAN measurements`
(reads all 200,000 rows); after, `SEARCH ... USING INDEX`
(jumps to the matching rows). Both queries return identical results
before and after — an index changes speed, never the answer.

Honest trade-off: indexes use disk space and make inserts a little
slower, so there is no index on every column — only on columns that
real questions filter by.

```bash
python3 benchmark_indexes.py
```

## Example query

Average temperature per sensor, hottest first:

```sql
SELECT s.name, AVG(m.temperature) AS avg_temp
FROM sensors s
JOIN measurements m ON m.sensor_id = s.sensor_id
GROUP BY s.sensor_id, s.name
ORDER BY avg_temp DESC;
```

## Compatibility

Schema and queries 1–7 run on SQLite, PostgreSQL and MySQL.
Query 8 marks the one date expression that differs per database.
Views use standard SQL; `CREATE INDEX IF NOT EXISTS` in
`indexes.sql` works in SQLite and PostgreSQL (MySQL: drop the
`IF NOT EXISTS`).

## What I learned

- Modelling a real system as tables with clear relationships
- Finding silent sensors and anomaly candidates with pure SQL
- Where SQL dialects differ and how to keep queries portable
- Views save repeated questions once instead of copying queries
- An index turns a full scan into a direct search — measured above,
  not just claimed

## Next steps

- Connect the Python sensor logger so it writes into this database
- Retention: delete or archive measurements older than a year

## Author

Ayoub Chafi — Applied Artificial Intelligence, specialisation
KI & Embedded Systems, FH Westküste
