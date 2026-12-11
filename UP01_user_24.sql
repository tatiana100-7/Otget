-- Вариант 24. «Учёт компьютерной техники учебного заведения»
-- Создание 6 таблиц. Выполнять в pgAdmin 4: ПКМ по UP01_user_24 → Query Tool → F5.

-- 1. Должности
CREATE TABLE positions (
    position_id   SERIAL PRIMARY KEY,
    position_name VARCHAR(50) NOT NULL UNIQUE
);

-- 2. Сотрудники
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    position_id INTEGER NOT NULL REFERENCES positions(position_id)
);

-- 3. Справочник статусов
CREATE TABLE statuses (
    status_id    SERIAL PRIMARY KEY,
    status_name  VARCHAR(50) NOT NULL UNIQUE,
    status_group VARCHAR(20) NOT NULL CHECK (status_group IN ('Техника', 'Ремонт'))
);

-- 4. Кабинеты
CREATE TABLE cabinets (
    cabinet_id              SERIAL PRIMARY KEY,
    cabinet_number          VARCHAR(20) NOT NULL UNIQUE,
    responsible_employee_id INTEGER NOT NULL REFERENCES employees(employee_id)
);

-- 5. Единицы техники
CREATE TABLE equipment_units (
    equipment_id            SERIAL PRIMARY KEY,
    equipment_name          VARCHAR(100) NOT NULL,
    inventory_number        VARCHAR(50)  NOT NULL UNIQUE,
    manufacturer            VARCHAR(100),
    purchase_date           DATE,
    status_id               INTEGER NOT NULL REFERENCES statuses(status_id),
    cabinet_id              INTEGER REFERENCES cabinets(cabinet_id),
    responsible_employee_id INTEGER REFERENCES employees(employee_id),
    technician_id           INTEGER REFERENCES employees(employee_id)
);

-- 6. Записи о ремонте
CREATE TABLE repair_records (
    repair_id           SERIAL PRIMARY KEY,
    equipment_id        INTEGER NOT NULL REFERENCES equipment_units(equipment_id),
    received_date       DATE NOT NULL,          -- дата поступления на ремонт
    completed_date      DATE,                   -- дата окончания; NULL, если ремонт не завершён
    problem_description TEXT,
    status_id           INTEGER NOT NULL REFERENCES statuses(status_id),
    technician_id       INTEGER REFERENCES employees(employee_id),
    repair_cost         NUMERIC(10,2) DEFAULT 0,
    CHECK (completed_date IS NULL OR completed_date >= received_date)
);
-- Вариант 24. Тестовые данные: по 10 записей в каждой из 6 таблиц (после create_tables.sql).
-- Выполнять в pgAdmin 4: ПКМ по UP01_user_24 → Query Tool → F5.

-- 1. Должности (10)
INSERT INTO positions (position_id, position_name) VALUES
    (1,  'Сотрудник'),
    (2,  'Техник'),
    (3,  'Преподаватель'),
    (4,  'Лаборант'),
    (5,  'Завуч'),
    (6,  'Директор'),
    (7,  'Секретарь'),
    (8,  'Методист'),
    (9,  'Системный администратор'),
    (10, 'Заведующий кабинетом');

-- 2. Статусы (10): группа «Техника» — 1,2,3,4,5; группа «Ремонт» — 6,7,8,9,10
INSERT INTO statuses (status_id, status_name, status_group) VALUES
    (1,  'Исправна',         'Техника'),
    (2,  'Неисправна',       'Техника'),
    (3,  'На ремонте',       'Техника'),
    (4,  'Списана',          'Техника'),
    (5,  'В резерве',        'Техника'),
    (6,  'Принят',           'Ремонт'),
    (7,  'В процессе',       'Ремонт'),
    (8,  'Завершён',         'Ремонт'),
    (9,  'Ожидает запчасти', 'Ремонт'),
    (10, 'Отменён',          'Ремонт');

-- 3. Сотрудники (10): 1–7 ответственные, 8–10 техники (должность 2)
INSERT INTO employees (employee_id, full_name, position_id) VALUES
    (1,  'Иванов И.И.',   1),
    (2,  'Петров П.П.',   3),
    (3,  'Сидоров С.С.',  4),
    (4,  'Кузнецов А.А.', 10),
    (5,  'Смирнова Е.В.', 3),
    (6,  'Васильев Д.Н.', 1),
    (7,  'Попова О.В.',   5),
    (8,  'Козлов А.С.',   2),
    (9,  'Белов Р.Д.',    2),
    (10, 'Орлова М.Н.',   2);

-- 4. Кабинеты (10): один сотрудник может отвечать за несколько кабинетов
INSERT INTO cabinets (cabinet_id, cabinet_number, responsible_employee_id) VALUES
    (1,  '101', 1),
    (2,  '102', 2),
    (3,  '103', 3),
    (4,  '201', 4),
    (5,  '202', 5),
    (6,  '203', 6),
    (7,  '301', 7),
    (8,  '302', 1),
    (9,  '303', 2),
    (10, '401', 3);

-- 5. Техника (10): status_id, cabinet_id, ответственный сотрудник, закреплённый техник
INSERT INTO equipment_units
    (equipment_id, equipment_name, inventory_number, manufacturer, purchase_date,
     status_id, cabinet_id, responsible_employee_id, technician_id) VALUES
    (1,  'Компьютер', 'ПК-001', 'HP',      '2022-09-01', 1, 1,  1, 8),
    (2,  'Ноутбук',   'ПК-002', 'Lenovo',  '2023-03-15', 2, 2,  2, 9),
    (3,  'Монитор',   'ПК-003', 'Samsung', '2022-11-10', 1, 3,  3, 10),
    (4,  'Компьютер', 'ПК-004', 'Acer',    '2021-06-20', 3, 4,  4, 8),
    (5,  'Принтер',   'ПК-005', 'Canon',   '2023-01-12', 1, 5,  5, 9),
    (6,  'Ноутбук',   'ПК-006', 'ASUS',    '2024-02-25', 1, 6,  6, 10),
    (7,  'Монитор',   'ПК-007', 'LG',      '2022-08-14', 3, 7,  7, 8),
    (8,  'Компьютер', 'ПК-008', 'Dell',    '2023-04-18', 1, 8,  1, 9),
    (9,  'Принтер',   'ПК-009', 'Epson',   '2021-12-05', 3, 9,  2, 10),
    (10, 'Ноутбук',   'ПК-010', 'Acer',    '2024-05-11', 1, 10, 3, 8);

-- 6. Записи о ремонте (10): дата окончания пуста, если ремонт не завершён
--    статусы ремонта: 6 Принят, 7 В процессе, 8 Завершён
INSERT INTO repair_records
    (repair_id, equipment_id, received_date, completed_date, problem_description,
     status_id, technician_id, repair_cost) VALUES
    (1,  1,  '2026-01-15', '2026-01-17', 'Замена вентилятора',              8, 8,  1200.00),
    (2,  2,  '2026-02-10', NULL,         'Не включается ноутбук',           6, 9,  2500.00),
    (3,  3,  '2026-03-05', '2026-03-08', 'Проблема с изображением',         8, 10,  900.00),
    (4,  4,  '2026-04-12', NULL,         'Не работает блок питания',        7, 8,  1800.00),
    (5,  5,  '2026-05-20', '2026-05-21', 'Замятие бумаги в принтере',       8, 9,   700.00),
    (6,  6,  '2026-06-08', '2026-06-11', 'Повреждение клавиатуры',          8, 10, 1500.00),
    (7,  7,  '2026-07-14', NULL,         'Не работает подсветка монитора',  7, 8,  1100.00),
    (8,  8,  '2026-08-19', '2026-08-24', 'Замена жёсткого диска',           8, 9,  3200.00),
    (9,  9,  '2026-09-22', NULL,         'Не захватывает бумагу',           7, 10,  850.00),
    (10, 10, '2026-10-15', '2026-10-16', 'Неисправность разъёма питания',   8, 8,  1300.00);

-- Сдвигаем счётчики SERIAL, чтобы новые записи получали id 11, 12 и т.д. без конфликта
SELECT setval(pg_get_serial_sequence('positions',       'position_id'),  (SELECT MAX(position_id)  FROM positions));
SELECT setval(pg_get_serial_sequence('statuses',        'status_id'),    (SELECT MAX(status_id)    FROM statuses));
SELECT setval(pg_get_serial_sequence('employees',       'employee_id'),  (SELECT MAX(employee_id)  FROM employees));
SELECT setval(pg_get_serial_sequence('cabinets',        'cabinet_id'),   (SELECT MAX(cabinet_id)   FROM cabinets));
SELECT setval(pg_get_serial_sequence('equipment_units', 'equipment_id'), (SELECT MAX(equipment_id) FROM equipment_units));
SELECT setval(pg_get_serial_sequence('repair_records',  'repair_id'),    (SELECT MAX(repair_id)    FROM repair_records));