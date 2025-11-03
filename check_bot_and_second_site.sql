-- ============================================
-- ПРОВЕРКА ДЛЯ БОТА И ВТОРОГО САЙТА
-- Проверяем структуру БД и последние товары
-- ============================================

-- 1. Проверяем индексы таблицы products (важно для бота)
SELECT '=== ИНДЕКСЫ ТАБЛИЦЫ PRODUCTS ===' as check_type;
SHOW INDEX FROM products;

-- 2. Проверяем последние 20 товаров (по ID, для понимания новых товаров)
SELECT '=== ПОСЛЕДНИЕ 20 ТОВАРОВ (по ID DESC) ===' as check_type;
SELECT 
    id, 
    model, 
    name,
    price,
    availability,
    online,
    created_at,
    updated_at
FROM products 
ORDER BY id DESC
LIMIT 20;

-- 3. Проверяем последние товары (по дате создания) - те что бот не видит
SELECT '=== ПОСЛЕДНИЕ 20 ТОВАРОВ (по дате создания) ===' as check_type;
SELECT 
    id, 
    model, 
    name,
    price,
    availability,
    online,
    created_at,
    updated_at
FROM products 
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
ORDER BY created_at DESC
LIMIT 20;

-- 4. Проверяем товары с availability != 9 (не забронированные) для понимания что должно быть в боте
SELECT '=== ТОВАРЫ ДОСТУПНЫЕ ДЛЯ БОТА (availability != 9) ===' as check_type;
SELECT 
    id, 
    model, 
    name,
    price,
    availability,
    online,
    created_at
FROM products 
WHERE availability != 9
  AND online = 1
ORDER BY id DESC
LIMIT 20;

-- 5. Проверяем структуру таблицы products (столбцы)
SELECT '=== СТРУКТУРА ТАБЛИЦЫ PRODUCTS ===' as check_type;
DESCRIBE products;

-- 6. Проверяем есть ли товар 25763 и его данные
SELECT '=== ТОВАР 25763 (Арт-И24719) ===' as check_type;
SELECT 
    id, 
    model, 
    name,
    price,
    special,
    availability,
    booked_by,
    booked_at,
    booked_expire,
    online,
    avatar,
    images,
    created_at,
    updated_at
FROM products 
WHERE id = 25763;

