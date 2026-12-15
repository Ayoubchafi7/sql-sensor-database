CREATE TABLE locations (
    location_id INTEGER PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    building    VARCHAR(100)
);

CREATE TABLE sensors (
    sensor_id   INTEGER PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    sensor_type VARCHAR(50)  NOT NULL,
    location_id INTEGER      NOT NULL REFERENCES locations(location_id)
);

CREATE TABLE measurements (
    measurement_id INTEGER PRIMARY KEY,
    sensor_id      INTEGER NOT NULL REFERENCES sensors(sensor_id),
    measured_at    TIMESTAMP NOT NULL,
    temperature    DECIMAL(5,2) NOT NULL,
    humidity       DECIMAL(5,2)
);

CREATE INDEX idx_measurements_sensor_time
    ON measurements(sensor_id, measured_at);
