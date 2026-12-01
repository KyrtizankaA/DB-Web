-- Платная автопарковка. Выполните в пустой базе PostgreSQL.
-- По материалам курса СурГУ: https://surgu.needcode.ru/practices/3

-- Клиенты
CREATE TABLE clients (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE
);

-- Автомобили клиентов
CREATE TABLE cars (
    id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(id),
    plate_number VARCHAR(15) NOT NULL UNIQUE,
    brand VARCHAR(50) NOT NULL
);

-- Парковки с почасовым тарифом в рублях
CREATE TABLE parking_lots (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    address VARCHAR(150) NOT NULL,
    hourly_rate NUMERIC(8, 2) NOT NULL CHECK (hourly_rate > 0)
);

-- Места на парковках
CREATE TABLE parking_spaces (
    id SERIAL PRIMARY KEY,
    parking_lot_id INTEGER NOT NULL REFERENCES parking_lots(id),
    space_number INTEGER NOT NULL CHECK (space_number > 0),
    UNIQUE (parking_lot_id, space_number)
);

-- Въезд и выезд автомобиля. Пустое время выезда означает, что машина ещё на месте.
CREATE TABLE parking_sessions (
    id SERIAL PRIMARY KEY,
    car_id INTEGER NOT NULL REFERENCES cars(id),
    space_id INTEGER NOT NULL REFERENCES parking_spaces(id),
    entered_at TIMESTAMP NOT NULL,
    exited_at TIMESTAMP,
    CHECK (exited_at > entered_at)
);

-- Один платёж за парковочную сессию
CREATE TABLE payments (
    id SERIAL PRIMARY KEY,
    session_id INTEGER NOT NULL UNIQUE REFERENCES parking_sessions(id),
    amount NUMERIC(8, 2) NOT NULL CHECK (amount > 0),
    paid_at TIMESTAMP NOT NULL
);

-- Пример данных для пустой базы
INSERT INTO clients (full_name, phone) VALUES
    ('Анна Иванова', '+70000000001'),
    ('Илья Петров', '+70000000002');

INSERT INTO cars (client_id, plate_number, brand) VALUES
    (1, 'А123ВС196', 'Lada'),
    (2, 'В456ОР196', 'Kia');

INSERT INTO parking_lots (name, address, hourly_rate) VALUES
    ('Центральная', 'Екатеринбург, ул. Мира, 10', 100.00);

INSERT INTO parking_spaces (parking_lot_id, space_number) VALUES (1, 1), (1, 2), (1, 3);

INSERT INTO parking_sessions (car_id, space_id, entered_at, exited_at) VALUES
    (1, 1, '2026-11-25 09:00', '2026-11-25 10:00'),
    (2, 2, '2026-11-25 10:15', NULL);

INSERT INTO payments (session_id, amount, paid_at) VALUES (1, 100.00, '2026-11-25 10:00');

-- Свободные места
SELECT l.name, s.space_number, l.hourly_rate
FROM parking_spaces AS s
JOIN parking_lots AS l ON l.id = s.parking_lot_id
LEFT JOIN parking_sessions AS ps ON ps.space_id = s.id AND ps.exited_at IS NULL
WHERE ps.id IS NULL
ORDER BY l.name, s.space_number;

-- Платежи с номерами автомобилей
SELECT c.plate_number, p.amount, p.paid_at
FROM payments AS p
JOIN parking_sessions AS ps ON ps.id = p.session_id
JOIN cars AS c ON c.id = ps.car_id
ORDER BY p.paid_at;
