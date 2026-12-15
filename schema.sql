CREATE TABLE locations (
    location_id INTEGER PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    building    VARCHAR(100)
);

CREATE TABLE sensors (
    sensor_id   INTEGER PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    sensor_type VARCHAR(50)  NOT NULL,
    location_id INTEGER      NOT NULL REFERENCES locations(location_id) ON DELETE RESTRICT
);

CREATE TABLE measurements (
    measurement_id INTEGER PRIMARY KEY,
    sensor_id      INTEGER NOT NULL REFERENCES sensors(sensor_id) ON DELETE RESTRICT,
    measured_at    TIMESTAMP NOT NULL,
    temperature    DECIMAL(5,2) NOT NULL CHECK (temperature BETWEEN -50 AND 80),
    humidity       DECIMAL(5,2) CHECK (humidity IS NULL OR humidity BETWEEN 0 AND 100),
    UNIQUE (sensor_id, measured_at)
);

CREATE INDEX idx_measurements_sensor_time
    ON measurements(sensor_id, measured_at);
