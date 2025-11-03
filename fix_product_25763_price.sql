-- ============================================
-- ИСПРАВЛЕНИЕ ЦЕНЫ ТОВАРА 25763 (Арт-И24719)
-- Витрина в стиле венецианского барокко
-- Изменить цену с 150000 на 360000
-- ============================================
-- ВНИМАНИЕ: Этот скрипт ИЗМЕНИТ данные в БД!
-- Запускать ТОЛЬКО после проверки!
-- ============================================

-- Создаем бэкап перед изменениями
CREATE TABLE IF NOT EXISTS products_backup_price_25763_20251103 AS 
SELECT * FROM products WHERE id=25763;

-- Показываем что было
SELECT '=== ДО ИЗМЕНЕНИЙ ===' as step;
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
    updated_at
FROM products 
WHERE id=25763 OR model='Арт-И24719';

-- ПРИМЕЧАНИЕ: Проверьте что запись правильная!
-- Должен быть только ОДИН товар с этой ценой 150000

-- Применяем исправления
UPDATE products 
SET 
    price = 360000,
    availability = 9,  -- Забронировано
    booked_at = IFNULL(booked_at, NOW()),  -- Устанавливаем дату брони если не установлена
    booked_expire = IFNULL(booked_expire, DATE_ADD(NOW(), INTERVAL 4 DAY)),  -- Срок брони 4 дня если не установлен
    updated_at = NOW()
WHERE (id=25763 OR model='Арт-И24719') 
  AND price = 150000;  -- ТОЛЬКО товар с ценой 150000!

-- Показываем что стало
SELECT '=== ПОСЛЕ ИЗМЕНЕНИЙ ===' as step;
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
    updated_at
FROM products 
WHERE id=25763 OR model='Арт-И24719';

-- Проверяем бэкап
SELECT '=== БЭКАП (для отката если что-то пошло не так) ===' as step;
SELECT * FROM products_backup_price_25763_20251103;

SELECT '=== ГОТОВО! ===' as step;
SELECT 'Для отката выполните: UPDATE products SET price=(SELECT price FROM products_backup_price_25763_20251103), availability=(SELECT availability FROM products_backup_price_25763_20251103), booked_at=(SELECT booked_at FROM products_backup_price_25763_20251103), booked_expire=(SELECT booked_expire FROM products_backup_price_25763_20251103) WHERE id=25763;' as rollback_command;

