-- 1. Average temperature per sensor (JOIN + GROUP BY)
SELECT s.name AS sensor, l.name AS location,
       ROUND(AVG(m.temperature), 2) AS avg_temperature,
       COUNT(*) AS measurements
FROM measurements m
JOIN sensors s   ON s.sensor_id = m.sensor_id
JOIN locations l ON l.location_id = s.location_id
GROUP BY s.sensor_id, s.name, l.location_id, l.name
ORDER BY avg_temperature DESC;

-- 2. Hottest measurement per location
SELECT l.name AS location, MAX(m.temperature) AS max_temperature
FROM measurements m
JOIN sensors s   ON s.sensor_id = m.sensor_id
JOIN locations l ON l.location_id = s.location_id
GROUP BY l.location_id, l.name
ORDER BY max_temperature DESC;

-- 3. Anomaly candidates: temperature above 30 degrees
SELECT s.name AS sensor, m.measured_at, m.temperature
FROM measurements m
JOIN sensors s ON s.sensor_id = m.sensor_id
WHERE m.temperature > 30
ORDER BY m.measured_at;

-- 4. Sensors with average humidity below 40 percent (HAVING)
SELECT s.name AS sensor, ROUND(AVG(m.humidity), 2) AS avg_humidity
FROM measurements m
JOIN sensors s ON s.sensor_id = m.sensor_id
GROUP BY s.sensor_id, s.name
HAVING AVG(m.humidity) < 40;

-- 5. Latest measurement of every sensor
SELECT s.name AS sensor, MAX(m.measured_at) AS last_measurement
FROM sensors s
LEFT JOIN measurements m ON m.sensor_id = s.sensor_id
GROUP BY s.sensor_id, s.name;

-- 6. Daily average temperature per sensor
SELECT s.name AS sensor, DATE(m.measured_at) AS day,
       ROUND(AVG(m.temperature), 2) AS avg_temperature
FROM measurements m
JOIN sensors s ON s.sensor_id = m.sensor_id
GROUP BY s.sensor_id, s.name, DATE(m.measured_at)
ORDER BY day, sensor;

-- 7. Sensors without any measurement
SELECT s.name AS sensor
FROM sensors s
LEFT JOIN measurements m ON m.sensor_id = s.sensor_id
WHERE m.measurement_id IS NULL;

-- 8. Stale sensors: no measurement in the last 24 hours
-- SQLite: datetime('now', '-1 day'); PostgreSQL: NOW() - INTERVAL '1 day';
-- MySQL: NOW() - INTERVAL 1 DAY. Adjust the marked expression per database.
SELECT s.sensor_id, s.name AS sensor, MAX(m.measured_at) AS last_measurement
FROM sensors s
LEFT JOIN measurements m ON m.sensor_id = s.sensor_id
GROUP BY s.sensor_id, s.name
HAVING MAX(m.measured_at) IS NULL
    OR MAX(m.measured_at) < datetime('now', '-1 day');
