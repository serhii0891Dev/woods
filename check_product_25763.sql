-- ============================================
-- ПРОВЕРКА ТОВАРА 25763 (Арт-И24719)
-- Витрина в стиле венецианского барокко
-- ============================================
-- Этот скрипт только проверяет, ничего не изменяет
-- ============================================

-- Проверяем товар по ID
SELECT '=== ТОВАР ПО ID 25763 ===' as check_type;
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
    avatar,
    online,
    created_at,
    updated_at
FROM products 
WHERE id=25763;

-- Проверяем товар по артикулу
SELECT '=== ТОВАР ПО АРТИКУЛУ Арт-И24719 ===' as check_type;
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
    avatar,
    online,
    created_at,
    updated_at
FROM products 
WHERE model='Арт-И24719';

-- Ищем ВСЕ товары с ценой 150000 (может быть несколько)
SELECT '=== ВСЕ ТОВАРЫ С ЦЕНОЙ 150000 ===' as check_type;
SELECT 
    id, 
    model, 
    name,
    price, 
    special,
    availability,
    avatar,
    created_at
FROM products 
WHERE price = 150000
ORDER BY id DESC
LIMIT 10;

-- Ищем ВСЕ товары с ценой 360000 (проверим нет ли дубликата)
SELECT '=== ВСЕ ТОВАРЫ С ЦЕНОЙ 360000 ===' as check_type;
SELECT 
    id, 
    model, 
    name,
    price, 
    special,
    availability,
    avatar,
    created_at
FROM products 
WHERE price = 360000
ORDER BY id DESC
LIMIT 10;

-- Проверяем последние товары (для понимания какие новые не видны в боте)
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
ORDER BY created_at DESC
LIMIT 20;

