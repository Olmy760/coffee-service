-- 1. Кофейни
CREATE TABLE coffee_shops (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    address TEXT NOT NULL,
    city VARCHAR(50) NOT NULL,
    work_hours VARCHAR(50) NOT NULL
);

-- 2. Продукты (Меню)
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL CHECK (category IN ('Кофе', 'Чай', 'Лимонад', 'Выпечка', 'Салат', 'Сэндвич', 'Пирожное')),
    price DECIMAL(10, 2) NOT NULL CHECK (price > 0),
    calories INTEGER CHECK (calories >= 0)
);

-- 3. Меню конкретной кофейни
CREATE TABLE shop_menu (
    shop_id INT REFERENCES coffee_shops(id) ON DELETE CASCADE,
    product_id INT REFERENCES products(id) ON DELETE CASCADE,
    PRIMARY KEY (shop_id, product_id)
);

-- 4. Ингредиенты
CREATE TABLE ingredients (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    unit VARCHAR(20) NOT NULL CHECK (unit IN ('мл', 'л', 'г', 'кг', 'шт')),
    min_stock DECIMAL(10, 2) NOT NULL CHECK (min_stock >= 0)
);

-- 5. Остатки ингредиентов на складе конкретной кофейни
CREATE TABLE shop_ingredients (
    shop_id INT REFERENCES coffee_shops(id) ON DELETE CASCADE,
    ingredient_id INT REFERENCES ingredients(id) ON DELETE CASCADE,
    current_stock DECIMAL(10, 2) NOT NULL CHECK (current_stock >= 0),
    PRIMARY KEY (shop_id, ingredient_id)
);

-- 6. Рецепты
CREATE TABLE recipes (
    product_id INT REFERENCES products(id) ON DELETE CASCADE,
    ingredient_id INT REFERENCES ingredients(id) ON DELETE CASCADE,
    amount DECIMAL(10, 2) NOT NULL CHECK (amount > 0),
    PRIMARY KEY (product_id, ingredient_id)
);

-- 7. Сотрудники
CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    shop_id INT REFERENCES coffee_shops(id) ON DELETE SET NULL,
    name VARCHAR(100) NOT NULL,
    position VARCHAR(50) NOT NULL CHECK (position IN ('бариста', 'менеджер', 'повар', 'уборщик')),
    hourly_rate DECIMAL(10, 2) NOT NULL CHECK (hourly_rate > 0),
    max_hours_week INT NOT NULL CHECK (max_hours_week > 0 AND max_hours_week <= 168)
);

-- 8. Смены сотрудников
CREATE TABLE shifts (
    id SERIAL PRIMARY KEY,
    employee_id INT REFERENCES employees(id) ON DELETE CASCADE,
    shift_date DATE NOT NULL,
    hours_worked DECIMAL(5, 2) NOT NULL CHECK (hours_worked >= 0 AND hours_worked <= 24)
);

-- 9. Клиенты
CREATE TABLE clients (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) UNIQUE,
    email VARCHAR(100) UNIQUE
);

-- 10. Бонусные счета
CREATE TABLE loyalty_accounts (
    client_id INT PRIMARY KEY REFERENCES clients(id) ON DELETE CASCADE,
    bonuses DECIMAL(10, 2) NOT NULL DEFAULT 0 CHECK (bonuses >= 0)
);

-- 11. Заказы
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    shop_id INT REFERENCES coffee_shops(id) ON DELETE RESTRICT,
    client_id INT REFERENCES clients(id) ON DELETE SET NULL,
    order_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_method VARCHAR(50) NOT NULL
        CHECK (payment_method IN ('наличные', 'карта', 'бонусы', 'смешанный')),
    status VARCHAR(50) NOT NULL
        CHECK (status IN ('готовится', 'готов', 'выдан', 'отменен')),
    employee_id INT REFERENCES employees(id) ON DELETE SET NULL,
    total_amount DECIMAL(10, 2) NOT NULL CHECK (total_amount >= 0)
);

-- 12. Позиции заказа
CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(id) ON DELETE CASCADE,
    product_id INT REFERENCES products(id) ON DELETE RESTRICT,
    quantity INT NOT NULL CHECK (quantity > 0),
    price_at_order DECIMAL(10, 2) NOT NULL CHECK (price_at_order >= 0)
);

-- 13. Заявки на поставку
CREATE TABLE supply_requests (
    id SERIAL PRIMARY KEY,
    shop_id INT REFERENCES coffee_shops(id) ON DELETE CASCADE,
    ingredient_id INT REFERENCES ingredients(id) ON DELETE CASCADE,
    quantity DECIMAL(10, 2) NOT NULL CHECK (quantity > 0),
    request_date DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(50) DEFAULT 'ожидание' CHECK (status IN ('ожидание', 'в пути', 'получено'))
);




-- 1. Кофейни
INSERT INTO coffee_shops (name, address, city, work_hours) VALUES
('CoffeeChain Центр', 'ул. Ленина 15', 'Москва', '07:00-22:00'),
('CoffeeChain Арбат', 'ул. Арбат 25', 'Москва', '08:00-23:00'),
('CoffeeChain Сити', 'Пресненская наб. 8', 'Москва', '07:30-22:30'),
('CoffeeChain Невский', 'Невский пр. 50', 'Санкт-Петербург', '07:00-23:00'),
('CoffeeChain Василеостровский', 'Большой пр. В.О. 18', 'Санкт-Петербург', '08:00-22:00'),
('CoffeeChain Казань', 'ул. Баумана 30', 'Казань', '08:00-22:00'),
('CoffeeChain Екатеринбург', 'ул. Вайнера 12', 'Екатеринбург', '07:30-22:30'),
('CoffeeChain Новосибирск', 'Красный пр. 45', 'Новосибирск', '08:00-22:00'),
('CoffeeChain Сочи', 'ул. Навагинская 9', 'Сочи', '07:00-23:30'),
('CoffeeChain Нижний', 'ул. Большая Покровская 20', 'Нижний Новгород', '08:00-22:00'),
('CoffeeChain Ростов', 'ул. Большая Садовая 77', 'Ростов-на-Дону', '07:30-22:30'),
('CoffeeChain Уфа', 'ул. Ленина 55', 'Уфа', '08:00-22:00'),
('CoffeeChain Красноярск', 'пр. Мира 90', 'Красноярск', '08:00-21:30'),
('CoffeeChain Воронеж', 'ул. Плехановская 33', 'Воронеж', '08:00-22:00'),
('CoffeeChain Самара', 'ул. Куйбышева 11', 'Самара', '07:30-22:30');


-- 2. Продукты

INSERT INTO products (name, category, price, calories)
SELECT
    'Продукт ' || i,
    (ARRAY[
        'Кофе', 'Чай', 'Лимонад',
        'Выпечка', 'Салат', 'Сэндвич', 'Пирожное'
    ])[1 + ((i - 1) % 7)],
    ROUND((250 + (i % 5) * 50)::numeric, 2),
    50 + (i * 17 % 400)
FROM generate_series(1, 120) AS i;


-- 3. Меню кофеен

INSERT INTO shop_menu (shop_id, product_id)
SELECT cs.id, p.id
FROM coffee_shops cs
CROSS JOIN products p
WHERE p.id <= 5
   OR (cs.id * 31 + p.id * 17) % 100 < 60;


-- 4. Ингредиенты

INSERT INTO ingredients (name, unit, min_stock)
SELECT
    'Ингредиент ' || i,
    (ARRAY['мл', 'л', 'г', 'кг', 'шт'])[1 + ((i - 1) % 5)],
    100 + i * 50
FROM generate_series(1, 60) AS i;


-- 5. Остатки на складах

INSERT INTO shop_ingredients (shop_id, ingredient_id, current_stock)
SELECT
    cs.id,
    i.id,
    CASE
        WHEN cs.id <= 3 AND i.id <= 7
            THEN ROUND((i.min_stock * 0.3)::numeric, 2)
        ELSE ROUND((i.min_stock * 2)::numeric, 2)
    END
FROM coffee_shops cs
CROSS JOIN ingredients i;


-- 6. Рецепты

INSERT INTO recipes (product_id, ingredient_id, amount)
SELECT
    p.id,
    ((p.id * 3 + n.number - 2) % 60) + 1,
    10 + p.id * n.number
FROM products p
CROSS JOIN generate_series(1, 3) AS n(number);


-- 7. Сотрудники

INSERT INTO employees (
    shop_id, name, position, hourly_rate, max_hours_week
)
SELECT
    cs.id,
    'Сотрудник ' || gs,
    CASE
        WHEN gs <= 6 THEN 'бариста'
        WHEN gs <= 8 THEN 'повар'
        ELSE 'менеджер'
    END,
    250 + (gs % 4) * 50,
    40
FROM coffee_shops cs
CROSS JOIN generate_series(1, 10) AS gs;


-- 8. Смены
-- Обычные смены

INSERT INTO shifts (employee_id, shift_date, hours_worked)
SELECT
    e.id,
    CURRENT_DATE - ((e.id + s.number * 3) % 30),
    5 + (e.id + s.number) % 4
FROM employees e
CROSS JOIN generate_series(1, 4) AS s(number);


-- Дополнительные смены

INSERT INTO shifts (employee_id, shift_date, hours_worked)
SELECT
    e.id,
    CURRENT_DATE - s.number,
    8
FROM employees e
JOIN (
    SELECT shop_id, MIN(id) AS employee_id
    FROM employees
    WHERE position = 'бариста'
    GROUP BY shop_id
) first_baristas ON first_baristas.employee_id = e.id
CROSS JOIN generate_series(0, 5) AS s(number);


-- 9. Клиенты

INSERT INTO clients (name, phone, email)
SELECT
    'Клиент ' || i,
    '+7' || (9000000000 + i)::text,
    'client' || i || '@mail.ru'
FROM generate_series(1, 200) AS i;


-- 10. Бонусные счета

INSERT INTO loyalty_accounts (client_id, bonuses)
SELECT
    id,
    ROUND((id * 13 % 1000)::numeric, 2)
FROM clients;


-- 11. Заказы

INSERT INTO orders (
    shop_id,
    client_id,
    order_time,
    payment_method,
    status,
    employee_id,
    total_amount
)
SELECT
    cs.id,
    CASE
        WHEN gs.number % 5 = 0 THEN NULL
        ELSE ((cs.id * 60 + gs.number - 2) % 200) + 1
    END,
    CURRENT_DATE
        - (gs.number % 30 + 1)
        + (7 + (gs.number * 7) % 15) * INTERVAL '1 hour',
    (ARRAY['наличные', 'карта', 'бонусы', 'смешанный'])
        [1 + ((gs.number - 1) % 4)],
    CASE
        WHEN gs.number % 10 = 0 THEN 'отменен'
        WHEN gs.number % 10 = 1 THEN 'готовится'
        WHEN gs.number % 10 = 2 THEN 'готов'
        ELSE 'выдан'
    END,
    (
        SELECT MIN(e.id)
        FROM employees e
        WHERE e.shop_id = cs.id
          AND e.position = 'бариста'
    ),
    0
FROM coffee_shops cs
CROSS JOIN generate_series(1, 60) AS gs(number);


-- 12. Позиции заказов

INSERT INTO order_items (
    order_id, product_id, quantity, price_at_order
)
SELECT
    o.id,
    ((o.id + item.number - 2) % 5) + 1,
    1 + ((o.id + item.number) % 2),
    p.price
FROM orders o
CROSS JOIN generate_series(1, 3) AS item(number)
JOIN products p
    ON p.id = ((o.id + item.number - 2) % 5) + 1;


-- Пересчитываем итоговую стоимость каждого заказа.

UPDATE orders o
SET total_amount = COALESCE((
    SELECT SUM(oi.quantity * oi.price_at_order)
    FROM order_items oi
    WHERE oi.order_id = o.id
), 0);


-- 13. Заявки на поставку

INSERT INTO supply_requests (
    shop_id, ingredient_id, quantity, request_date, status
)
SELECT
    cs.id,
    i.id,
    20 + i.id * 2,
    CURRENT_DATE - (i.id % 10),
    (ARRAY['ожидание', 'в пути', 'получено'])
        [1 + ((cs.id + i.id) % 3)]
FROM coffee_shops cs
CROSS JOIN ingredients i;



-- Запросы

SELECT
    cs.name,
    cs.city,
    ROUND(AVG(o.total_amount), 2) AS average_check
FROM coffee_shops cs
JOIN orders o ON o.shop_id = cs.id
GROUP BY cs.id, cs.name, cs.city
HAVING AVG(o.total_amount) > 500;

SELECT
    p.name,
    p.category
FROM products p
JOIN shop_menu sm ON sm.product_id = p.id
GROUP BY p.id, p.name, p.category
HAVING COUNT(DISTINCT sm.shop_id) = (
    SELECT COUNT(*) FROM coffee_shops
);

SELECT
    e.name,
    e.position,
    SUM(s.hours_worked) AS total_hours
FROM employees e
JOIN shifts s ON s.employee_id = e.id
WHERE s.shift_date >= CURRENT_DATE - 7
GROUP BY e.id, e.name, e.position
HAVING SUM(s.hours_worked) > 40;

SELECT
    i.name AS ingredient,
    cs.name AS coffee_shop,
    si.current_stock
FROM shop_ingredients si
JOIN ingredients i ON i.id = si.ingredient_id
JOIN coffee_shops cs ON cs.id = si.shop_id
WHERE si.current_stock < i.min_stock;


-- Представления

CREATE OR REPLACE VIEW popular_products AS
WITH product_sales AS (
    SELECT
        o.shop_id,
        cs.name AS coffee_shop,
        p.id AS product_id,
        p.name AS product_name,
        SUM(oi.quantity) AS quantity_sold
    FROM orders o
    JOIN coffee_shops cs ON cs.id = o.shop_id
    JOIN order_items oi ON oi.order_id = o.id
    JOIN products p ON p.id = oi.product_id
    WHERE o.order_time >= CURRENT_DATE - INTERVAL '1 month'
      AND o.status = 'выдан'
    GROUP BY o.shop_id, cs.name, p.id, p.name
),
ranked_products AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY shop_id
            ORDER BY quantity_sold DESC, product_id
        ) AS position
    FROM product_sales
)
SELECT
    coffee_shop,
    product_name,
    quantity_sold,
    position
FROM ranked_products
WHERE position <= 5;



CREATE OR REPLACE VIEW best_baristas AS
WITH served_orders AS (
    SELECT
        employee_id,
        COUNT(*) AS orders_count
    FROM orders
    WHERE status = 'выдан'
      AND order_time >= CURRENT_DATE - INTERVAL '1 month'
      AND employee_id IS NOT NULL
    GROUP BY employee_id
),
worked_hours AS (
    SELECT
        employee_id,
        SUM(hours_worked) AS total_hours
    FROM shifts
    WHERE shift_date >= CURRENT_DATE - INTERVAL '1 month'
    GROUP BY employee_id
),
barista_efficiency AS (
    SELECT
        e.shop_id,
        cs.name AS coffee_shop,
        e.id AS employee_id,
        e.name AS barista_name,
        COALESCE(so.orders_count, 0) AS orders_count,
        wh.total_hours,
        ROUND(
            COALESCE(so.orders_count, 0)::numeric /
            NULLIF(wh.total_hours, 0),
            2
        ) AS efficiency
    FROM employees e
    JOIN coffee_shops cs ON cs.id = e.shop_id
    JOIN worked_hours wh ON wh.employee_id = e.id
    LEFT JOIN served_orders so ON so.employee_id = e.id
    WHERE e.position = 'бариста'
),
ranked_baristas AS (
    SELECT *,
        DENSE_RANK() OVER (
            PARTITION BY shop_id
            ORDER BY efficiency DESC
        ) AS position
    FROM barista_efficiency
)
SELECT
    coffee_shop,
    barista_name,
    orders_count,
    total_hours,
    efficiency
FROM ranked_baristas
WHERE position = 1;



CREATE OR REPLACE VIEW ideal_coffee_hours AS
WITH hourly_revenue AS (
    SELECT
        o.shop_id,
        cs.name AS coffee_shop,

        CASE
            WHEN EXTRACT(ISODOW FROM o.order_time) BETWEEN 1 AND 5
                THEN 'Будни'
            ELSE 'Выходные'
        END AS day_type,

        EXTRACT(HOUR FROM o.order_time)::INT AS hour_of_day,

        SUM(o.total_amount) AS revenue

    FROM orders o
    JOIN coffee_shops cs ON cs.id = o.shop_id

    WHERE o.order_time >= CURRENT_DATE - INTERVAL '1 month'
      AND o.status = 'выдан'

    GROUP BY
        o.shop_id,
        cs.name,
        day_type,
        hour_of_day
),
ranked_hours AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY shop_id, day_type
            ORDER BY revenue DESC
        ) AS position
    FROM hourly_revenue
)
SELECT
    coffee_shop,
    day_type,
    LPAD(hour_of_day::TEXT, 2, '0') || ':00' AS ideal_hour,
    ROUND(revenue, 2) AS revenue
FROM ranked_hours
WHERE position = 1;


SELECT *
FROM popular_products
ORDER BY coffee_shop, position;


SELECT *
FROM best_baristas
ORDER BY coffee_shop;

SELECT *
FROM ideal_coffee_hours
ORDER BY coffee_shop, day_type;


-- Хранимые процедуры

CREATE OR REPLACE FUNCTION check_order_table(
    p_shop_id INT,
    p_product_id INT,
    p_quantity INT
) 
RETURNS TABLE(
    status TEXT,
    product_name TEXT,
    ingredient_name TEXT,
    needed DECIMAL,
    available DECIMAL,
    unit TEXT,
    alternative TEXT
) 
LANGUAGE plpgsql
AS $$
DECLARE
    prod_name VARCHAR;
    prod_category VARCHAR;
    ing_record RECORD;
    needed_amount DECIMAL;
    available_amount DECIMAL;
    alt_product VARCHAR;
    has_missing BOOLEAN := FALSE;
BEGIN
    SELECT name, category INTO prod_name, prod_category
    FROM products WHERE id = p_product_id;

    IF prod_name IS NULL THEN
        RETURN QUERY SELECT 
            'ERROR'::TEXT,
            'Продукт не найден'::TEXT,
            ''::TEXT,
            0::DECIMAL,
            0::DECIMAL,
            ''::TEXT,
            ''::TEXT;
        RETURN;
    END IF;
    
    FOR ing_record IN 
        SELECT r.ingredient_id, r.amount, i.name, i.unit
        FROM recipes r
        JOIN ingredients i ON r.ingredient_id = i.id
        WHERE r.product_id = p_product_id
    LOOP
        needed_amount := ing_record.amount * p_quantity;

        SELECT COALESCE(current_stock, 0) INTO available_amount
        FROM shop_ingredients
        WHERE shop_id = p_shop_id AND ingredient_id = ing_record.ingredient_id;

        IF available_amount < needed_amount THEN
            has_missing := TRUE;

            SELECT p2.name INTO alt_product
            FROM products p2
            JOIN shop_menu sm ON p2.id = sm.product_id
            WHERE sm.shop_id = p_shop_id
              AND p2.category = prod_category
              AND p2.id != p_product_id
            LIMIT 1;

            RETURN QUERY SELECT 
                'WARNING'::TEXT,
                prod_name::TEXT,
                ing_record.name::TEXT,
                needed_amount,
                available_amount,
                ing_record.unit::TEXT,
                COALESCE(alt_product, 'нет альтернатив')::TEXT;
        ELSE
            RETURN QUERY SELECT 
                'OK'::TEXT,
                prod_name::TEXT,
                ing_record.name::TEXT,
                needed_amount,
                available_amount,
                ing_record.unit::TEXT,
                ''::TEXT;
        END IF;
    END LOOP;

    IF NOT FOUND THEN
        RETURN QUERY SELECT 
            'ERROR'::TEXT,
            prod_name::TEXT,
            'Рецепт не найден'::TEXT,
            0::DECIMAL,
            0::DECIMAL,
            ''::TEXT,
            ''::TEXT;
    END IF;

    IF has_missing THEN
        RETURN QUERY SELECT 
            'RESULT'::TEXT,
            prod_name::TEXT,
            'ИТОГ: Нельзя оформить заказ'::TEXT,
            0::DECIMAL,
            0::DECIMAL,
            ''::TEXT,
            ''::TEXT;
    ELSE
        RETURN QUERY SELECT 
            'RESULT'::TEXT,
            prod_name::TEXT,
            'ИТОГ: Можно оформить заказ'::TEXT,
            0::DECIMAL,
            0::DECIMAL,
            ''::TEXT,
            ''::TEXT;
    END IF;
END;
$$;




CREATE OR REPLACE PROCEDURE auto_order_simple()
LANGUAGE plpgsql
AS $$
DECLARE
    low_stock RECORD;
    order_qty DECIMAL;
    orders_created INT := 0;
BEGIN

    FOR low_stock IN 
        SELECT 
            si.shop_id,
            cs.name AS shop_name,
            si.ingredient_id,
            i.name AS ingredient_name,
            i.min_stock,
            si.current_stock
        FROM shop_ingredients si
        JOIN coffee_shops cs ON si.shop_id = cs.id
        JOIN ingredients i ON si.ingredient_id = i.id
        WHERE si.current_stock < i.min_stock
    LOOP
        order_qty := low_stock.min_stock * 2 - low_stock.current_stock;

        INSERT INTO supply_requests (
            shop_id, 
            ingredient_id, 
            quantity, 
            request_date, 
            status
        ) VALUES (
            low_stock.shop_id,
            low_stock.ingredient_id,
            ROUND(order_qty::numeric, 2),
            CURRENT_DATE,
            'ожидание'
        );
        
        orders_created := orders_created + 1;

        RAISE NOTICE 'Создана заявка: кофейня "%", ингредиент "%", количество: %',
            low_stock.shop_name,
            low_stock.ingredient_name,
            ROUND(order_qty::numeric, 2);
    END LOOP;

    IF orders_created > 0 THEN
        RAISE NOTICE 'Всего создано заявок: %', orders_created;
    ELSE
        RAISE NOTICE 'Все ингредиенты в наличии. Заявки не требуются.';
    END IF;
END;
$$;