USE lab2;

-- 1. БД «Комп. фірма». Знайти виробників принтерів. Вивести: maker, type. Вихідні дані впорядкувати за спаданням за стовпцем maker.
SELECT DISTINCT maker, type 
FROM Product 
WHERE type = 'Printer' 
ORDER BY maker DESC;


-- 2. БД «Аеропорт». З таблиці Trip вивести інформацію про рейси, що вилітають в інтервалі часу між 12 та 17 годинами включно.
SELECT * 
FROM Trip 
WHERE HOUR(time_out) BETWEEN 12 AND 17;


-- 3. БД «Комп. фірма». Виведіть виробника, тип, модель та частоту процесора для ноутбуків, частота процесорів яких перевищує 600 МГц. Вивести: maker, type, model, speed.
SELECT p.maker, p.type, l.model, l.speed 
FROM Product p 
JOIN Laptop l ON p.model = l.model 
WHERE l.speed > 600;


-- 4. БД «Комп. фірма». Знайдіть виробників, що випускають одночасно ПК та ноутбуки (використати ключове слово ANY). Вивести maker.
SELECT DISTINCT maker 
FROM Product 
WHERE type = 'PC' 
  AND maker = ANY (SELECT maker FROM Product WHERE type = 'Laptop');


-- 5. БД «Кораблі». За Вашингтонським міжнародним договором від початку 1922 р. заборонялося будувати лінійні кораблі водотоннажністю понад 35 тис. тонн. Вкажіть кораблі, що порушили цей договір (враховувати лише кораблі з відомим роком спущення на воду, тобто з таблиці Ships). Виведіть: name, launched, displacement.
SELECT s.name, s.launched, c.displacement 
FROM Ships s 
JOIN Classes c ON s.class = c.class 
WHERE c.type = 'bb' 
  AND c.displacement > 35000 
  AND s.launched >= 1922;


-- 6. БД «Комп. фірма». Для таблиці РС вивести всю інформацію з коментарями в кожній комірці, наприклад, 'модель: 1121', 'ціна: 600,00'.
SELECT 
    CONCAT('код: ', code) AS code, 
    CONCAT('модель: ', model) AS model, 
    CONCAT('швидкість: ', speed) AS speed, 
    CONCAT('рам: ', ram) AS ram, 
    CONCAT('диск: ', hd) AS hd, 
    CONCAT('cd: ', cd) AS cd, 
    CONCAT('ціна: ', price) AS price 
FROM PC;


-- 7. БД «Аеропорт». Визначіть кількість рейсів до міста 'Moscow' для кожної дати таблиці Pass_in_trip. Вивести: date, число рейсів.
SELECT pit.date, COUNT(DISTINCT pit.trip_no) AS trips_count 
FROM Pass_in_trip pit 
JOIN Trip t ON pit.trip_no = t.trip_no 
WHERE t.town_to = 'Moscow' 
GROUP BY pit.date;


-- 8. БД «Комп. фірма». Для кожного значення швидкості ПК, що перевищує 600 МГц, визначіть середню ціну ПК із такою ж швидкістю. Вивести: speed, середня ціна.
SELECT DISTINCT p1.speed, 
       (SELECT AVG(price) FROM PC p2 WHERE p2.speed = p1.speed) AS avg_price 
FROM PC p1 
WHERE p1.speed > 600;


-- 9. БД «Комп. фірма». Для таблиці Product отримати підсумковий набір у вигляді таблиці зі стовпцями maker, printer, у якій для кожного виробника необхідно вказати, чи виробляє він ('yes'), чи ні ('no') відповідний тип продукції. У першому випадку ('yes') додатково вказати поруч у круглих дужках загальну кількість наявної (тобто, що знаходиться в таблиці Printer) продукції, наприклад, 'yes(2)'.
SELECT DISTINCT p1.maker,
       CASE
           WHEN (SELECT COUNT(*) FROM Printer pr JOIN Product p2 ON pr.model = p2.model WHERE p2.maker = p1.maker) > 0
           THEN CONCAT('yes(', (SELECT COUNT(*) FROM Printer pr JOIN Product p2 ON pr.model = p2.model WHERE p2.maker = p1.maker), ')')
           ELSE 'no'
       END AS printer
FROM Product p1;


-- 10. БД «Кораблі». Для кожного класу порахувати кількість кораблів, що входить до нього (врахувати також кораблі в таблиці Outcomes, яких немає в таблиці Ships). Вивести: class, кількість кораблів у класі.
SELECT c.class, 
       (SELECT COUNT(name) FROM (
           SELECT name, class FROM Ships
           UNION
           SELECT ship AS name, ship AS class FROM Outcomes o 
           WHERE NOT EXISTS (SELECT 1 FROM Ships s WHERE s.name = o.ship)
       ) all_ships WHERE all_ships.class = c.class) AS ship_count
FROM Classes c;