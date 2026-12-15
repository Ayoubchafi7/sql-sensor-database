# SQL Sensor Database

Relational database project for IoT sensor measurements. It demonstrates
schema design with primary and foreign keys, joins, aggregation, filtering,
views and analytics queries — the SQL skills used in data-driven and
embedded/IoT applications.

## Schema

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

## Author

Ayoub Chafi — Applied Artificial Intelligence, specialisation Embedded Systems.

## Architecture

```text
locations 1--n sensors 1--n measurements
```

## Compatibility

Schema and queries 1-7 run on SQLite, PostgreSQL and MySQL.
Query 8 marks the one date expression that differs per database.
