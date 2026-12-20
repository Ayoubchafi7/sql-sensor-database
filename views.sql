-- Reusable views for the most common analytics questions.
-- Run after schema.sql (and sample_data.sql if you want example rows):
--   sqlite3 sensors.db < views.sql
-- Then query them like tables, for example:
--   SELECT * FROM sensor_averages ORDER BY avg_temperature DESC;

DROP VIEW IF EXISTS sensor_averages;
DROP VIEW IF EXISTS location_extremes;
DROP VIEW IF EXISTS latest_measurements;
DROP VIEW IF EXISTS daily_sensor_averages;
DROP VIEW IF EXISTS hot_measurements;

-- Average temperature/humidity and reading count per sensor.
CREATE VIEW sensor_averages AS
SELECT s.sensor_id,
       s.name AS sensor,
       l.name AS location,
       COUNT(m.measurement_id) AS measurements,
       ROUND(AVG(m.temperature), 2) AS avg_temperature,
       ROUND(AVG(m.humidity), 2) AS avg_humidity
FROM sensors s
JOIN locations l ON l.location_id = s.location_id
LEFT JOIN measurements m ON m.sensor_id = s.sensor_id
GROUP BY s.sensor_id, s.name, l.location_id, l.name;

-- Hottest and coldest reading seen at each location.
CREATE VIEW location_extremes AS
SELECT l.location_id,
       l.name AS location,
       COUNT(m.measurement_id) AS measurements,
       MIN(m.temperature) AS min_temperature,
       MAX(m.temperature) AS max_temperature
FROM locations l
LEFT JOIN sensors s ON s.location_id = l.location_id
LEFT JOIN measurements m ON m.sensor_id = s.sensor_id
GROUP BY l.location_id, l.name;

-- Most recent reading time per sensor (NULL if a sensor never reported).
CREATE VIEW latest_measurements AS
SELECT s.sensor_id,
       s.name AS sensor,
       MAX(m.measured_at) AS last_measurement
FROM sensors s
LEFT JOIN measurements m ON m.sensor_id = s.sensor_id
GROUP BY s.sensor_id, s.name;

-- One row per sensor and day with that day's averages.
CREATE VIEW daily_sensor_averages AS
SELECT s.sensor_id,
       s.name AS sensor,
       DATE(m.measured_at) AS day,
       COUNT(*) AS measurements,
       ROUND(AVG(m.temperature), 2) AS avg_temperature,
       ROUND(AVG(m.humidity), 2) AS avg_humidity
FROM measurements m
JOIN sensors s ON s.sensor_id = m.sensor_id
GROUP BY s.sensor_id, s.name, DATE(m.measured_at);

-- Anomaly candidates: readings above 30 degrees.
CREATE VIEW hot_measurements AS
SELECT s.name AS sensor,
       l.name AS location,
       m.measured_at,
       m.temperature,
       m.humidity
FROM measurements m
JOIN sensors s ON s.sensor_id = m.sensor_id
JOIN locations l ON l.location_id = s.location_id
WHERE m.temperature > 30;
