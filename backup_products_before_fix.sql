-- ============================================
-- БЭКАП ТОВАРОВ ПЕРЕД ИСПРАВЛЕНИЕМ ONLINE
-- Создано: 03.11.2025
-- ============================================
-- Этот скрипт создает бэкап таблицы products
-- ВСЕ товары, которые будут изменены (online = 0 -> online = 1)
-- ============================================

-- Создаем таблицу бэкапа
CREATE TABLE IF NOT EXISTS products_backup_online_fix_20251103 AS 
SELECT * FROM products 
WHERE online = 0 
  AND availability != 9 
  AND availability != 5;

-- Проверяем количество товаров в бэкапе
SELECT '=== БЭКАП СОЗДАН ===' as status;
SELECT COUNT(*) as backup_count FROM products_backup_online_fix_20251103;

-- Показываем примеры товаров в бэкапе
SELECT '=== ПРИМЕРЫ ТОВАРОВ В БЭКАПЕ (первые 10) ===' as info;
SELECT 
    id, 
    model, 
    name,
    price,
    availability,
    online,
    created_at
FROM products_backup_online_fix_20251103
ORDER BY id DESC
LIMIT 10;

-- Команда для отката (выполнить если что-то пошло не так)
SELECT '=== КОМАНДА ДЛЯ ОТКАТА ===' as info;
SELECT CONCAT(
    'UPDATE products p ',
    'INNER JOIN products_backup_online_fix_20251103 b ON p.id = b.id ',
    'SET p.online = b.online, p.updated_at = b.updated_at;'
) as rollback_command;

