# SQL Sensor Database

Relational database for IoT sensor measurements. It shows schema design
with primary and foreign keys, joins, aggregation, filtering and
analytics queries — the SQL skills used in data-driven and embedded/IoT
applications.

## Schema

```text
locations 1--n sensors 1--n measurements
```

- `locations` — rooms/buildings where sensors are installed
- `sensors` — sensor devices, each belonging to one location
- `measurements` — timestamped temperature and humidity readings

## Files

- `schema.sql` — tables, keys and constraints
- `sample_data.sql` — example locations, sensors and measurements
- `queries.sql` — analytics: averages per sensor, hottest locations,
  daily statistics, sensors without recent data, anomaly candidates

## Run

Works with SQLite, PostgreSQL or MySQL:

```bash
sqlite3 sensors.db < schema.sql
sqlite3 sensors.db < sample_data.sql
sqlite3 sensors.db < queries.sql
```

## Example query

Average temperature per sensor, hottest first:

```sql
SELECT s.name, AVG(m.temperature) AS avg_temp
FROM sensors s
JOIN measurements m ON m.sensor_id = s.id
GROUP BY s.name
ORDER BY avg_temp DESC;
```

## Compatibility

Schema and queries 1–7 run on SQLite, PostgreSQL and MySQL.
Query 8 marks the one date expression that differs per database.

## What I learned

- Modelling a real system as tables with clear relationships
- Finding silent sensors and anomaly candidates with pure SQL
- Where SQL dialects differ and how to keep queries portable

## Next steps

- ER diagram as an image in this README
- Views for the most common analytics questions
- Indexes with a before/after performance comparison

## Author

Ayoub Chafi — Applied Artificial Intelligence, specialisation
KI & Embedded Systems, FH Westküste
