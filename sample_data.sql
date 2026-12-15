INSERT INTO locations VALUES (1, 'Lab A', 'Main Building');
INSERT INTO locations VALUES (2, 'Server Room', 'Main Building');
INSERT INTO locations VALUES (3, 'Greenhouse', 'Campus');

INSERT INTO sensors VALUES (1, 'Temp-01', 'temperature', 1);
INSERT INTO sensors VALUES (2, 'Temp-02', 'temperature', 2);
INSERT INTO sensors VALUES (3, 'Climate-01', 'climate', 3);

INSERT INTO measurements VALUES (1, 1, '2026-12-15 08:00:00', 21.5, 45.0);
INSERT INTO measurements VALUES (2, 1, '2026-12-15 09:00:00', 22.1, 44.2);
INSERT INTO measurements VALUES (3, 1, '2026-12-15 10:00:00', 23.0, 43.5);
INSERT INTO measurements VALUES (4, 2, '2026-12-15 08:00:00', 26.4, 38.0);
INSERT INTO measurements VALUES (5, 2, '2026-12-15 09:00:00', 27.2, 37.1);
INSERT INTO measurements VALUES (6, 2, '2026-12-15 10:00:00', 31.8, 35.0);
INSERT INTO measurements VALUES (7, 3, '2026-12-15 08:00:00', 19.8, 72.0);
INSERT INTO measurements VALUES (8, 3, '2026-12-15 09:00:00', 20.6, 70.5);
INSERT INTO measurements VALUES (9, 3, '2026-12-15 10:00:00', 21.9, 68.9);
