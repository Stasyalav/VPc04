-- ============================================================
-- Учебный проект VPc04: products и orders
-- SQLite / DBeaver
--
-- ВАЖНО:
-- Файл содержит все запросы, которые использовались по ходу
-- выполнения задания, включая первоначальные и исправленные.
-- Это журнал работы, а НЕ единый скрипт для повторного запуска.
--
-- Не запускайте весь файл целиком:
-- INSERT добавят дубликаты, UPDATE изменят данные повторно,
-- DELETE удалит записи, подходящие под условия.
-- Выполняйте только нужный отдельный запрос.
-- ============================================================


-- ============================================================
-- 1. Структура таблицы products (уже создана ранее)
-- Фактические столбцы:
-- ID, Name, Description, Category, Price, SKU
-- Реальные ID товаров начинаются с 1001.
-- ============================================================

-- Проверка структуры products:
PRAGMA table_info(products);


-- ============================================================
-- 2. Создание таблицы orders
-- ============================================================

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1
        CHECK (quantity > 0),
    order_date TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'Новый',
    FOREIGN KEY (product_id) REFERENCES products(ID)
);

-- Проверка структуры orders:
PRAGMA table_info(orders);

-- Проверка внешнего ключа:
PRAGMA foreign_key_list(orders);


-- ============================================================
-- 3. Первоначальные INSERT (ИСТОРИЧЕСКИЕ, с условными ID)
-- ВНИМАНИЕ: эти значения не соответствовали реальным ID
-- товаров в products. Они сохранены здесь для истории.
-- Повторно не запускать.
-- ============================================================

-- 3 ручные вставки:
INSERT INTO orders (product_id, quantity, order_date, status)
VALUES (1, 2, '2026-12-10', 'Новый');

INSERT INTO orders (product_id, quantity, order_date, status)
VALUES (5, 1, '2026-12-11', 'Оплачен');

INSERT INTO orders (product_id, quantity, order_date, status)
VALUES (10, 3, '2026-12-12', 'Доставлен');

-- Первоначальная массовая вставка:
INSERT INTO orders (product_id, quantity, order_date, status)
VALUES
    (2, 1, '2026-12-10', 'Новый'),
    (3, 2, '2026-12-11', 'Оплачен'),
    (4, 1, '2026-12-11', 'Доставлен'),
    (6, 3, '2026-12-12', 'Новый'),
    (7, 2, '2026-12-12', 'Оплачен'),
    (8, 1, '2026-12-13', 'Новый'),
    (9, 4, '2026-12-13', 'Доставлен'),
    (11, 2, '2026-12-14', 'Оплачен'),
    (12, 1, '2026-12-14', 'Новый'),
    (13, 3, '2026-12-15', 'Оплачен');

-- Проверка количества заказов:
SELECT COUNT(*) AS total_orders
FROM orders;


-- ============================================================
-- 4. UPDATE — первоначальные учебные изменения
-- Содержат обязательный WHERE.
-- Эти запросы были выполнены до исправления набора заказов.
-- ============================================================

-- UPDATE №1: изменить статус заказа №1:
UPDATE orders
SET status = 'Оплачен'
WHERE order_id = 1;

-- UPDATE №2: изменить количество в заказе №2:
UPDATE orders
SET quantity = 5
WHERE order_id = 2;

-- UPDATE №3, первоначальный вариант через SKU:
-- Изменяет цену товара с ID = 3 на 10%.
UPDATE products
SET Price = Price * 1.10
WHERE SKU = (
    SELECT SKU
    FROM products
    WHERE ID = 3
);

-- UPDATE №3, упрощённый вариант через ID:
-- Это альтернативная запись того же изменения.
-- Не запускайте вместе с вариантом выше, иначе цена
-- увеличится на 10% дважды.
UPDATE products
SET Price = Price * 1.10
WHERE ID = 3;

-- Проверка изменений:
SELECT *
FROM orders
WHERE order_id IN (1, 2);

SELECT ID, Name, Price
FROM products
WHERE ID = 3;


-- ============================================================
-- 5. DELETE — удаление специального тестового заказа
-- ============================================================

-- Создание тестовой записи:
INSERT INTO orders (product_id, quantity, order_date, status)
VALUES (20, 1, '2026-12-01', 'Тестовый');

-- Удаление только тестовой записи:
DELETE FROM orders
WHERE status = 'Тестовый'
  AND order_date = '2026-12-01';

-- Проверка: результат должен быть пустым:
SELECT *
FROM orders
WHERE status = 'Тестовый';


-- ============================================================
-- 6. SELECT: 10 самых дорогих товаров
-- ============================================================

-- Первоначальный вариант с фильтром положительной цены:
SELECT
    ID,
    Name,
    Category,
    Price
FROM products
WHERE Price > 0
ORDER BY Price DESC
LIMIT 10;

-- Упрощённый вариант: непосредственно топ-10 по цене:
SELECT
    ID,
    Name,
    Category,
    Price
FROM products
ORDER BY Price DESC
LIMIT 10;


-- ============================================================
-- 7. Агрегация товаров по категориям
-- ============================================================

SELECT
    Category,
    COUNT(*) AS product_count,
    ROUND(AVG(Price), 2) AS average_price
FROM products
GROUP BY Category
HAVING COUNT(*) > 5
ORDER BY product_count DESC;


-- ============================================================
-- 8. LIKE — поиск по шаблону без учёта регистра
-- ============================================================

-- Первый шаблон ABC% не нашёл совпадений:
SELECT
    ID,
    Name,
    SKU,
    Price
FROM products
WHERE UPPER(SKU) LIKE 'ABC%';

-- Рабочий шаблон для фактических артикулов SKU-000001 и т. д.:
SELECT
    ID,
    Name,
    SKU,
    Price
FROM products
WHERE UPPER(SKU) LIKE 'SKU%';

-- Посмотреть несколько артикулов:
SELECT SKU
FROM products
LIMIT 10;


-- ============================================================
-- 9. JOIN — подробная информация по каждому заказу
-- Соединяем orders.product_id с products.ID.
-- ============================================================

SELECT
    orders.order_id,
    orders.order_date,
    products.Name AS product_name,
    products.Category,
    orders.quantity,
    products.Price AS unit_price,
    orders.quantity * products.Price AS total_price
FROM orders
JOIN products
    ON orders.product_id = products.ID
ORDER BY orders.order_id;


-- ============================================================
-- 10. JOIN + GROUP BY — суммы заказов по категориям
-- ============================================================

SELECT
    products.Category,
    COUNT(orders.order_id) AS order_count,
    SUM(orders.quantity) AS total_quantity,
    ROUND(SUM(orders.quantity * products.Price), 2) AS total_revenue
FROM orders
JOIN products
    ON orders.product_id = products.ID
GROUP BY products.Category
ORDER BY total_revenue DESC;


-- ============================================================
-- 11. Исправление заказов: реальные ID товаров из products
-- В products фактические ID: 1001, 1002, 1003 и т. д.
--
-- Следующие DELETE и INSERT — исторические запросы,
-- использованные при исправлении. Повторно не запускать.
-- ============================================================

-- Удаление первоначальных заказов с номерами 1–13:
DELETE FROM orders
WHERE order_id BETWEEN 1 AND 13;

-- Проверка после удаления:
SELECT COUNT(*) AS remaining_orders
FROM orders;

-- 3 ручные вставки с реальными ID:
INSERT INTO orders (product_id, quantity, order_date, status)
VALUES (1001, 2, '2026-12-10', 'Новый');

INSERT INTO orders (product_id, quantity, order_date, status)
VALUES (1005, 1, '2026-12-11', 'Оплачен');

INSERT INTO orders (product_id, quantity, order_date, status)
VALUES (1010, 3, '2026-12-12', 'Доставлен');

-- Массовая вставка с реальными ID:
INSERT INTO orders (product_id, quantity, order_date, status)
VALUES
    (1002, 1, '2026-12-10', 'Новый'),
    (1003, 2, '2026-12-11', 'Оплачен'),
    (1004, 1, '2026-12-11', 'Доставлен'),
    (1006, 3, '2026-12-12', 'Новый'),
    (1007, 2, '2026-12-12', 'Оплачен'),
    (1008, 1, '2026-12-13', 'Новый'),
    (1009, 4, '2026-12-13', 'Доставлен'),
    (1011, 2, '2026-12-14', 'Оплачен'),
    (1012, 1, '2026-12-14', 'Новый'),
    (1013, 3, '2026-12-15', 'Оплачен');


-- ============================================================
-- 12. Проверки данных и связей
-- ============================================================

-- Количество заказов:
SELECT COUNT(*) AS total_orders
FROM orders;

-- Проверка, что каждый заказ нашёл товар:
SELECT
    orders.order_id,
    orders.product_id,
    products.ID AS matched_product_id,
    products.Name
FROM orders
LEFT JOIN products
    ON orders.product_id = products.ID
WHERE products.ID IS NULL;

-- Если результат пустой, все product_id найдены в products.


-- ============================================================
-- 13. Мини-демо безопасности SQL (Python sqlite3)
--
-- Это примеры Python, а НЕ SQL-запросы для выполнения
-- в SQL Editor DBeaver. Они включены в файл как материал
-- для демонстрации параметризации.
-- ============================================================

/*
НЕБЕЗОПАСНЫЙ ВАРИАНТ — конкатенация SQL-строки в Python:

sku = input("Введите артикул: ")
query = "SELECT * FROM products WHERE SKU = '" + sku + "'"
cursor.execute(query)

Риск: пользовательский ввод напрямую включается в SQL-код.
Это может привести к SQL-инъекции.
*/

/*
ПРАВИЛЬНЫЙ ВАРИАНТ — параметризованный запрос в Python:

sku = input("Введите артикул: ")
query = "SELECT * FROM products WHERE SKU = ?"
cursor.execute(query, (sku,))

Знак ? — placeholder. Значение передаётся отдельно от SQL-кода,
поэтому ввод пользователя обрабатывается как данные.
*/
