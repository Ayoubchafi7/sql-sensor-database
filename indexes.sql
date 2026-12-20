-- Extra indexes for common filters.
-- schema.sql already creates idx_measurements_sensor_time
-- (sensor_id, measured_at), which serves "readings of one sensor
-- in a time range". The indexes below serve other questions:
--
-- 1. Hot-reading / anomaly searches filter by temperature first.
CREATE INDEX IF NOT EXISTS idx_measurements_temperature
    ON measurements(temperature, measured_at);

-- 2. Time-range reports across all sensors filter by measured_at first.
CREATE INDEX IF NOT EXISTS idx_measurements_measured_at
    ON measurements(measured_at);

-- 3. "All sensors in a location" joins/filters sensors by location.
CREATE INDEX IF NOT EXISTS idx_sensors_location
    ON sensors(location_id);

-- Honest trade-off: every index makes reads faster for its question,
-- but inserts a little slower and uses extra disk space. That is why
-- there is no index on every column.
-- See benchmark_indexes.py for a measured before/after comparison.
