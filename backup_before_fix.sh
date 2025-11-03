#!/bin/bash
# Бэкап базы данных перед исправлением товаров
# Создано: 03.11.2025

set -e

echo "=== СОЗДАНИЕ БЭКАПА ПЕРЕД ИСПРАВЛЕНИЕМ ТОВАРОВ ==="
echo ""

# Цвета для вывода
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Параметры подключения к БД
DB_HOST="${PROD_DB_HOST:-85.198.119.37}"
DB_USER="${PROD_DB_USERNAME:-new_woodstre}"
DB_PASS="${PROD_DB_PASSWORD:-yHQhKKgWh8QbRcXk}"
DB_NAME="${PROD_DB_DATABASE:-new_woodstream}"
BACKUP_DIR="./storage/backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/products_backup_$TIMESTAMP.sql"

# Создаем директорию для бэкапов
mkdir -p "$BACKUP_DIR"

echo -e "${YELLOW}Параметры подключения:${NC}"
echo "  Host: $DB_HOST"
echo "  Database: $DB_NAME"
echo "  User: $DB_USER"
echo ""

# Вариант 1: Бэкап только таблицы products (быстро)
echo -e "${YELLOW}1. Создание бэкапа таблицы products...${NC}"
PRODUCTS_BACKUP="$BACKUP_DIR/products_table_$TIMESTAMP.sql"
mysqldump -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" products > "$PRODUCTS_BACKUP" 2>/dev/null
if [ $? -eq 0 ]; then
    PRODUCTS_SIZE=$(du -h "$PRODUCTS_BACKUP" | cut -f1)
    echo -e "${GREEN}✅ Бэкап таблицы products создан: $PRODUCTS_BACKUP ($PRODUCTS_SIZE)${NC}"
else
    echo -e "${RED}❌ Ошибка создания бэкапа таблицы products${NC}"
    exit 1
fi

# Вариант 2: Создание таблицы бэкапа в самой БД (для быстрого отката)
echo ""
echo -e "${YELLOW}2. Создание таблицы бэкапа в БД...${NC}"
mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" <<EOF
-- Создаем таблицу бэкапа товаров которые будут изменены
CREATE TABLE IF NOT EXISTS products_backup_online_fix_$TIMESTAMP AS 
SELECT * FROM products 
WHERE online = 0 
  AND availability != 9 
  AND availability != 5;

-- Проверяем количество
SELECT COUNT(*) as backup_count FROM products_backup_online_fix_$TIMESTAMP;
EOF

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Таблица бэкапа создана в БД: products_backup_online_fix_$TIMESTAMP${NC}"
else
    echo -e "${RED}❌ Ошибка создания таблицы бэкапа${NC}"
    exit 1
fi

# Вариант 3: Полный бэкап базы (опционально, если нужен)
echo ""
read -p "Создать полный бэкап всей базы данных? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}3. Создание полного бэкапа базы данных...${NC}"
    FULL_BACKUP="$BACKUP_DIR/full_db_backup_$TIMESTAMP.sql"
    mysqldump -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" > "$FULL_BACKUP" 2>/dev/null
    if [ $? -eq 0 ]; then
        FULL_SIZE=$(du -h "$FULL_BACKUP" | cut -f1)
        echo -e "${GREEN}✅ Полный бэкап создан: $FULL_BACKUP ($FULL_SIZE)${NC}"
    else
        echo -e "${RED}❌ Ошибка создания полного бэкапа${NC}"
    fi
fi

echo ""
echo -e "${GREEN}=== БЭКАП ЗАВЕРШЕН ===${NC}"
echo ""
echo "Файлы бэкапа:"
echo "  - Таблица products: $PRODUCTS_BACKUP"
echo ""
echo "Для восстановления таблицы products:"
echo "  mysql -h $DB_HOST -u $DB_USER -p$DB_PASS $DB_NAME < $PRODUCTS_BACKUP"
echo ""
echo "Для отката изменений (из таблицы бэкапа в БД):"
echo "  mysql -h $DB_HOST -u $DB_USER -p$DB_PASS $DB_NAME <<EOF"
echo "    UPDATE products p"
echo "    INNER JOIN products_backup_online_fix_$TIMESTAMP b ON p.id = b.id"
echo "    SET p.online = b.online, p.updated_at = b.updated_at;"
echo "  EOF"
echo ""

