DROP DATABASE IF EXISTS cargo_db;
CREATE DATABASE cargo_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cargo_db;

CREATE TABLE клиенты (
  id_клиента    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  имя           VARCHAR(200) NOT NULL,
  инн           VARCHAR(12) UNIQUE,
  телефон       VARCHAR(20) NOT NULL,
  почта         VARCHAR(120),
  адрес         VARCHAR(300),
  дата_создания DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT проверить_телефон_клиента CHECK (CHAR_LENGTH(телефон) >= 5)
) ENGINE=InnoDB;

CREATE TABLE водители (
  id_водителя          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  имя                  VARCHAR(150) NOT NULL,
  номер_лицензии       VARCHAR(20) NOT NULL UNIQUE,
  телефон              VARCHAR(20) NOT NULL,
  дата_трудоустройства DATE NOT NULL,
  активен              BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE автомобили (
  id_автомобиля       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  номерной_знак       VARCHAR(15) NOT NULL UNIQUE,
  модель              VARCHAR(80) NOT NULL,
  грузоподъемность_кг DECIMAL(8,2) NOT NULL,
  тип_автомобиля      ENUM('грузовик','фургон','универсал','танкер') NOT NULL DEFAULT 'грузовик',
  доступен            BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT проверка_грузоподъемности CHECK (грузоподъемность_кг > 0)
) ENGINE=InnoDB;

CREATE TABLE маршруты (
  id_маршрута         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  город_отправитель   VARCHAR(100) NOT NULL,
  город_получатель    VARCHAR(100) NOT NULL,
  расстояние_км       DECIMAL(8,2) NOT NULL,
  тариф               DECIMAL(10,2) NOT NULL,
  оценочное_кол_часов DECIMAL(6,2),
  CONSTRAINT проверка_расстояния CHECK (расстояние_км > 0),
  CONSTRAINT проверка_тарифа     CHECK (тариф >= 0)
) ENGINE=InnoDB;

CREATE TABLE заявки (
  id_заявки         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_клиента        INT UNSIGNED NOT NULL,
  описание_груза    VARCHAR(400) NOT NULL,
  вес_кг            DECIMAL(9,2) NOT NULL,
  адрес_отправителя VARCHAR(300) NOT NULL,
  адрес_доставки    VARCHAR(300) NOT NULL,
  дата_доставки     DATE NOT NULL,
  статус            ENUM('новое','назначено','в_пути','доставлено','отменено') NOT NULL DEFAULT 'новое',
  дата_создания     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT запрос_от_клиента FOREIGN KEY (id_клиента)
    REFERENCES клиенты (id_клиента) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT проверка_веса CHECK (вес_кг > 0),
  INDEX статус_по_заявке (статус),
  INDEX индекс_по_дате  (дата_доставки)
) ENGINE=InnoDB;

CREATE TABLE перевозки (
  id_перевозки  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_заявки     INT UNSIGNED NOT NULL UNIQUE,
  id_водителя   INT UNSIGNED NOT NULL,
  id_автомобиля INT UNSIGNED NOT NULL,
  id_маршрута   INT UNSIGNED NOT NULL,
  дата_старта   DATETIME NOT NULL,
  дата_финиша   DATETIME,
  цена          DECIMAL(12,2) NOT NULL,
  статус        ENUM('назначена','в_пути','доставлена','отменена') NOT NULL DEFAULT 'назначена',
  CONSTRAINT перевозка_по_заявке FOREIGN KEY (id_заявки)
    REFERENCES заявки (id_заявки) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT водитель_перевозки FOREIGN KEY (id_водителя)
    REFERENCES водители (id_водителя) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT автомобиль_перевозки FOREIGN KEY (id_автомобиля)
    REFERENCES автомобили (id_автомобиля) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT маршрут_перевозки FOREIGN KEY (id_маршрута)
    REFERENCES маршруты (id_маршрута) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT проверка_цены CHECK (цена >= 0),
  INDEX индекс_по_статусу (статус),
  INDEX индекс_по_водителю (id_водителя)
) ENGINE=InnoDB;

CREATE TABLE автомобиль_водителя (
  id_водителя   INT UNSIGNED NOT NULL,
  id_автомобиля INT UNSIGNED NOT NULL,
  назначен      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_водителя, id_автомобиля),
  CONSTRAINT закрепление_водителя FOREIGN KEY (id_водителя)
    REFERENCES водители (id_водителя) ON DELETE CASCADE,
  CONSTRAINT закрепление_автомобиля FOREIGN KEY (id_автомобиля)
    REFERENCES автомобили (id_автомобиля) ON DELETE CASCADE
) ENGINE=InnoDB;

INSERT INTO клиенты (имя, инн, телефон, почта, адрес) VALUES
('ООО «Ромашка»',      '7701234567', '+7-495-111-22-33', 'romashka@mail.ru',    'Москва, ул. Ленина, 1'),
('ИП Иванов И.И.',     '7702345678', '+7-495-222-33-44', 'ivanov@mail.ru',      'Москва, ул. Мира, 15'),
('АО «Вектор»',        '7703456789', '+7-812-333-44-55', 'vektor@mail.ru',      'Санкт-Петербург, Невский пр., 10'),
('ООО «СтройМаркет»',  '7704567890', '+7-903-444-55-66', 'stroymarket@mail.ru', 'Казань, ул. Баумана, 5'),
('ООО «ЛогистикПлюс»', '7705678901', '+7-383-555-66-77', 'logplus@mail.ru',     'Новосибирск, ул. Кирова, 20');

INSERT INTO водители (имя, номер_лицензии, телефон, дата_трудоустройства, активен) VALUES
('Петров Пётр Петрович',     'AB123456', '+7-916-100-10-10', '2020-03-15', TRUE),
('Сидоров Иван Сергеевич',   'CD234567', '+7-916-200-20-20', '2019-07-01', TRUE),
('Кузнецов Олег Иванович',   'EF345678', '+7-916-300-30-30', '2021-01-20', TRUE),
('Смирнов Алексей Петрович', 'GH456789', '+7-916-400-40-40', '2022-05-10', TRUE),
('Волков Дмитрий Олегович',  'IJ567890', '+7-916-500-50-50', '2023-09-01', FALSE);

INSERT INTO автомобили (номерной_знак, модель, грузоподъемность_кг, тип_автомобиля, доступен) VALUES
('А123ВС77', 'ГАЗ Газель',   1500.00,  'фургон',   TRUE),
('В456ЕК77', 'КамАЗ-65117',  14000.00, 'грузовик', TRUE),
('С789МН50', 'Volvo FH',     20000.00, 'грузовик', TRUE),
('Е012ОР99', 'Ford Transit', 1200.00,  'фургон',   TRUE),
('К345УХ23', 'Scania R450',  22000.00, 'грузовик', FALSE);

INSERT INTO маршруты (город_отправитель, город_получатель, расстояние_км, тариф, оценочное_кол_часов) VALUES
('Москва',          'Санкт-Петербург', 710.00,  35.00, 10.0),
('Москва',          'Казань',          820.00,  32.00, 12.0),
('Москва',          'Новосибирск',     3350.00, 28.00, 48.0),
('Санкт-Петербург', 'Москва',          710.00,  35.00, 10.0),
('Казань',          'Москва',          820.00,  32.00, 12.0);

INSERT INTO заявки (id_клиента, описание_груза, вес_кг, адрес_отправителя, адрес_доставки, дата_доставки, статус) VALUES
(1, 'Бытовая техника',              800.00,  'Москва, склад 1',      'Санкт-Петербург, склад А', '2026-12-10', 'доставлено'),
(2, 'Мебель офисная',               1200.00, 'Москва, ул. Мира, 15', 'Казань, ул. Баумана, 5',   '2026-12-12', 'доставлено'),
(3, 'Стройматериалы',               8500.00, 'Москва, склад 3',      'Новосибирск, склад Б',     '2026-12-15', 'в_пути'),
(4, 'Товары народного потребления', 600.00,  'Казань, склад 7',      'Москва, склад 2',          '2026-12-08', 'назначено'),
(5, 'Электроника',                  350.00,  'Москва, склад 4',      'Санкт-Петербург, склад В', '2026-12-11', 'новое'),
(1, 'Одежда',                       420.00,  'Москва, склад 1',      'Казань, склад 5',          '2026-12-20', 'отменено');

INSERT INTO перевозки (id_заявки, id_водителя, id_автомобиля, id_маршрута, дата_старта, дата_финиша, цена, статус) VALUES
(1, 1, 1, 1, '2026-12-05 08:00:00', '2026-12-06 14:00:00', 24850.00, 'доставлена'),
(2, 2, 2, 2, '2026-12-07 07:00:00', '2026-12-08 19:00:00', 26240.00, 'доставлена'),
(3, 3, 3, 3, '2026-12-10 06:00:00', NULL,                  93800.00, 'в_пути'),
(4, 4, 4, 5, '2026-12-08 09:00:00', NULL,                  26240.00, 'в_пути'),
(5, 2, 1, 1, '2026-12-11 08:00:00', NULL,                  24850.00, 'назначена');

INSERT INTO автомобиль_водителя (id_водителя, id_автомобиля) VALUES
(1, 1), (1, 2), (2, 2), (2, 3), (3, 3), (4, 4), (5, 5);

CREATE OR REPLACE VIEW представление_выполненные_рейсы AS
SELECT п.id_перевозки, з.id_заявки, к.имя AS клиент, в.имя AS водитель,
       а.номерной_знак AS автомобиль, м.город_отправитель AS откуда,
       м.город_получатель AS куда, м.расстояние_км,
       п.дата_старта, п.дата_финиша,
       TIMESTAMPDIFF(HOUR, п.дата_старта, п.дата_финиша) AS часов_в_пути,
       п.цена, п.статус
FROM перевозки п
JOIN заявки     з ON з.id_заявки     = п.id_заявки
JOIN клиенты    к ON к.id_клиента    = з.id_клиента
JOIN водители   в ON в.id_водителя   = п.id_водителя
JOIN автомобили а ON а.id_автомобиля = п.id_автомобиля
JOIN маршруты   м ON м.id_маршрута   = п.id_маршрута
WHERE п.статус = 'доставлена';

CREATE OR REPLACE VIEW представление_нагрузка_водителей AS
SELECT в.id_водителя, в.имя AS водитель,
       COUNT(п.id_перевозки) AS всего_перевозок,
       COALESCE(SUM(CASE WHEN п.статус='в_пути'     THEN 1 ELSE 0 END), 0) AS в_пути,
       COALESCE(SUM(CASE WHEN п.статус='доставлена' THEN 1 ELSE 0 END), 0) AS завершено,
       COALESCE(SUM(п.цена), 0) AS суммарная_выручка
FROM водители в
LEFT JOIN перевозки п ON п.id_водителя = в.id_водителя
GROUP BY в.id_водителя, в.имя;

CREATE TABLE журнал_аудита (
  id_записи         BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  дата_времени      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  пользователь      VARCHAR(100) NOT NULL,
  действие          VARCHAR(50)  NOT NULL,
  таблица           VARCHAR(100),
  id_записи_объекта BIGINT UNSIGNED,
  старые_данные     TEXT,
  новые_данные      TEXT,
  комментарий       VARCHAR(400)
) ENGINE=InnoDB;

DROP PROCEDURE IF EXISTS создать_перевозку;
DELIMITER $$
CREATE PROCEDURE создать_перевозку(
    IN p_id_заявки     INT UNSIGNED,
    IN p_id_водителя   INT UNSIGNED,
    IN p_id_автомобиля INT UNSIGNED,
    IN p_id_маршрута   INT UNSIGNED,
    IN p_дата_старта   DATETIME
)
BEGIN
    DECLARE v_тариф, v_дист, v_цена DECIMAL(12,2);
    DECLARE v_вес, v_грузоп         DECIMAL(9,2);

    SELECT тариф, расстояние_км INTO v_тариф, v_дист
      FROM маршруты WHERE id_маршрута = p_id_маршрута;

    SELECT з.вес_кг, а.грузоподъемность_кг INTO v_вес, v_грузоп
      FROM заявки з, автомобили а
     WHERE з.id_заявки = p_id_заявки
       AND а.id_автомобиля = p_id_автомобиля;

    IF v_вес > v_грузоп THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Вес груза превышает грузоподъёмность';
    END IF;

    SET v_цена = v_тариф * v_дист;

    INSERT INTO перевозки
        (id_заявки, id_водителя, id_автомобиля, id_маршрута,
         дата_старта, цена, статус)
    VALUES
        (p_id_заявки, p_id_водителя, p_id_автомобиля, p_id_маршрута,
         p_дата_старта, v_цена, 'назначена');

    UPDATE заявки SET статус = 'назначено' WHERE id_заявки = p_id_заявки;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS триггер_аудит_перевозки_ins;
DELIMITER $$
CREATE TRIGGER триггер_аудит_перевозки_ins
AFTER INSERT ON перевозки
FOR EACH ROW
BEGIN
    INSERT INTO журнал_аудита
        (пользователь, действие, таблица, id_записи_объекта, новые_данные, комментарий)
    VALUES (
        CURRENT_USER(), 'INSERT', 'перевозки', NEW.id_перевозки,
        CONCAT('заявка=', NEW.id_заявки, '; водитель=', NEW.id_водителя,
               '; авто=', NEW.id_автомобиля, '; цена=', NEW.цена),
        'Назначение водителя на перевозку'
    );
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS триггер_аудит_перевозки_upd;
DELIMITER $$
CREATE TRIGGER триггер_аудит_перевозки_upd
AFTER UPDATE ON перевозки
FOR EACH ROW
BEGIN
    IF NEW.статус <> OLD.статус OR NEW.цена <> OLD.цена THEN
        INSERT INTO журнал_аудита
            (пользователь, действие, таблица, id_записи_объекта,
             старые_данные, новые_данные, комментарий)
        VALUES (
            CURRENT_USER(), 'UPDATE', 'перевозки', NEW.id_перевозки,
            CONCAT('статус=', OLD.статус, '; цена=', OLD.цена),
            CONCAT('статус=', NEW.статус, '; цена=', NEW.цена),
            'Изменение статуса/цены перевозки'
        );
    END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS триггер_запрет_смены_тарифа;
DELIMITER $$
CREATE TRIGGER триггер_запрет_смены_тарифа
BEFORE UPDATE ON маршруты
FOR EACH ROW
BEGIN
    IF NEW.тариф <> OLD.тариф AND CURRENT_USER() LIKE 'диспетчер%' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Диспетчер не имеет права изменять тариф';
    END IF;
END$$
DELIMITER ;

DROP USER IF EXISTS 'админ'@'ЛокХост';
DROP USER IF EXISTS 'диспетчер_1'@'ЛокХост';
DROP USER IF EXISTS 'диспетчер_2'@'ЛокХост';
DROP USER IF EXISTS 'пользователь_1'@'ЛокХост';
DROP USER IF EXISTS 'пользователь_2'@'ЛокХост';
DROP USER IF EXISTS 'пользователь_3'@'ЛокХост';

DROP ROLE IF EXISTS админ;
DROP ROLE IF EXISTS диспетчер;
DROP ROLE IF EXISTS пользователь;

CREATE ROLE админ;
CREATE ROLE диспетчер;
CREATE ROLE пользователь;

GRANT ALL PRIVILEGES ON cargo_db.* TO админ;

GRANT SELECT ON cargo_db.клиенты TO диспетчер;
GRANT SELECT ON cargo_db.водители TO диспетчер;
GRANT SELECT ON cargo_db.автомобили TO диспетчер;
GRANT SELECT ON cargo_db.маршруты TO диспетчер;
GRANT SELECT ON cargo_db.автомобиль_водителя TO диспетчер;
GRANT SELECT, INSERT, UPDATE ON cargo_db.заявки TO диспетчер;
GRANT SELECT, INSERT, UPDATE ON cargo_db.перевозки TO диспетчер;
GRANT EXECUTE ON PROCEDURE cargo_db.создать_перевозку TO диспетчер;
GRANT SELECT ON cargo_db.представление_выполненные_рейсы TO диспетчер;
GRANT SELECT ON cargo_db.представление_нагрузка_водителей TO диспетчер;

GRANT SELECT ON cargo_db.клиенты TO пользователь;
GRANT SELECT ON cargo_db.водители TO пользователь;
GRANT SELECT ON cargo_db.автомобили TO пользователь;
GRANT SELECT ON cargo_db.маршруты TO пользователь;
GRANT SELECT ON cargo_db.заявки TO пользователь;
GRANT SELECT ON cargo_db.перевозки TO пользователь;
GRANT SELECT ON cargo_db.автомобиль_водителя TO пользователь;
GRANT SELECT ON cargo_db.представление_выполненные_рейсы  TO пользователь;
GRANT SELECT ON cargo_db.представление_нагрузка_водителей TO пользователь;
GRANT SELECT ON cargo_db.журнал_аудита TO пользователь;

CREATE USER 'админ'@'ЛокХост' IDENTIFIED BY 'AdminPass_2026';
CREATE USER 'диспетчер_1'@'ЛокХост' IDENTIFIED BY 'DispPass_2026!';
CREATE USER 'диспетчер_2'@'ЛокХост' IDENTIFIED BY 'DispPass_2026!';
CREATE USER 'пользователь_1'@'ЛокХост' IDENTIFIED BY 'AnalPass_2026!';
CREATE USER 'пользователь_2'@'ЛокХост' IDENTIFIED BY 'AnalPass_2026!';
CREATE USER 'пользователь_3'@'ЛокХост' IDENTIFIED BY 'AnalPass_2026!';

GRANT админ TO 'админ'@'ЛокХост';
GRANT диспетчер TO 'диспетчер_1'@'ЛокХост';
GRANT диспетчер TO 'диспетчер_2'@'ЛокХост';
GRANT пользователь TO 'пользователь_1'@'ЛокХост';
GRANT пользователь TO 'пользователь_2'@'ЛокХост';
GRANT пользователь TO 'пользователь_3'@'ЛокХост';

SET DEFAULT ROLE админ FOR 'админ'@'ЛокХост';
SET DEFAULT ROLE диспетчер FOR 'диспетчер_1'@'ЛокХост';
SET DEFAULT ROLE диспетчер FOR 'диспетчер_2'@'ЛокХост';
SET DEFAULT ROLE пользователь FOR 'пользователь_1'@'ЛокХост';
SET DEFAULT ROLE пользователь FOR 'пользователь_2'@'ЛокХост';
SET DEFAULT ROLE пользователь FOR 'пользователь_3'@'ЛокХост';

FLUSH PRIVILEGES;