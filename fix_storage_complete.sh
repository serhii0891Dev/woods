#!/bin/bash

# Полный скрипт для исправления всех проблем со storage
# Использование: sudo ./fix_storage_complete.sh

PROJECT_PATH="/var/www/wood/data/www/dev.woodstream.online"
STORAGE_PATH="$PROJECT_PATH/storage"
WEB_USER="www-data"

echo "=== Полное исправление storage ==="
echo "Проект: $PROJECT_PATH"
echo ""

cd "$PROJECT_PATH" || exit 1

# 1. Устанавливаем права на всю директорию storage
echo "1. Устанавливаем права на storage..."
sudo chown -R "$WEB_USER:$WEB_USER" "$STORAGE_PATH"
sudo chmod -R 775 "$STORAGE_PATH"
echo "   ✅ Права установлены"
echo ""

# 2. Создаем необходимые директории для кэша
echo "2. Создаем директории для кэша..."
CACHE_DIRS=(
    "framework/cache"
    "framework/cache/data"
    "framework/sessions"
    "framework/views"
    "framework/testing"
    "app/public"
    "app/private"
    "logs"
)

for dir in "${CACHE_DIRS[@]}"; do
    FULL_DIR="$STORAGE_PATH/$dir"
    if [ ! -d "$FULL_DIR" ]; then
        sudo mkdir -p "$FULL_DIR"
        echo "   ✅ Создана: $dir"
    fi
    sudo chown -R "$WEB_USER:$WEB_USER" "$FULL_DIR"
    sudo chmod -R 775 "$FULL_DIR"
done
echo ""

# 3. Исправляем laravel.log
echo "3. Исправляем laravel.log..."
LOG_FILE="$STORAGE_PATH/logs/laravel.log"
sudo rm -f "$LOG_FILE"
sudo touch "$LOG_FILE"
sudo chown "$WEB_USER:$WEB_USER" "$LOG_FILE"
sudo chmod 664 "$LOG_FILE"

# Проверяем запись от имени веб-сервера
sudo -u "$WEB_USER" bash -c "echo 'Test' >> $LOG_FILE" 2>&1
if [ $? -eq 0 ]; then
    echo "   ✅ laravel.log исправлен"
    sudo -u "$WEB_USER" bash -c "echo '' > $LOG_FILE" 2>&1
else
    echo "   ⚠️  Пробуем альтернативный метод..."
    sudo chmod 666 "$LOG_FILE"
    sudo chown "$WEB_USER:$WEB_USER" "$LOG_FILE"
fi
echo ""

# 4. Исправляем права на framework/cache/data (особенно важно для Laravel)
echo "4. Исправляем права на framework/cache/data..."
CACHE_DATA_DIR="$STORAGE_PATH/framework/cache/data"
sudo mkdir -p "$CACHE_DATA_DIR"
sudo chown -R "$WEB_USER:$WEB_USER" "$CACHE_DATA_DIR"
sudo chmod -R 775 "$CACHE_DATA_DIR"

# Создаем .gitignore если его нет
if [ ! -f "$CACHE_DATA_DIR/.gitignore" ]; then
    echo "*" | sudo tee "$CACHE_DATA_DIR/.gitignore" > /dev/null
    echo "!.gitignore" | sudo tee -a "$CACHE_DATA_DIR/.gitignore" > /dev/null
    sudo chown "$WEB_USER:$WEB_USER" "$CACHE_DATA_DIR/.gitignore"
fi
echo "   ✅ Права на cache/data исправлены"
echo ""

# 5. Исправляем права на все поддиректории в cache
echo "5. Рекурсивно исправляем все поддиректории..."
find "$STORAGE_PATH" -type d -exec sudo chmod 775 {} \; 2>/dev/null
find "$STORAGE_PATH" -type f -exec sudo chmod 664 {} \; 2>/dev/null
find "$STORAGE_PATH" -type d -exec sudo chown "$WEB_USER:$WEB_USER" {} \; 2>/dev/null
find "$STORAGE_PATH" -type f -exec sudo chown "$WEB_USER:$WEB_USER" {} \; 2>/dev/null
echo "   ✅ Рекурсивные права установлены"
echo ""

# 6. Проверяем установлен ли php-xml
echo "6. Проверяем PHP расширения..."
if php -m | grep -q "dom"; then
    echo "   ✅ DOMDocument доступен"
else
    echo "   ⚠️  DOMDocument не найден"
    echo "   Установите: sudo apt-get install php-xml php-dom (или для вашей версии PHP: php8.3-xml)"
fi
echo ""

# 7. Финальная проверка
echo "7. Финальная проверка прав..."
ls -la "$STORAGE_PATH" | head -5
echo ""
ls -la "$STORAGE_PATH/logs" | head -5
echo ""
ls -la "$STORAGE_PATH/framework/cache" | head -5
echo ""

echo "=== ГОТОВО! ==="
echo ""
echo "Теперь выполните:"
echo "  cd $PROJECT_PATH"
echo "  php artisan config:clear"
echo "  php artisan cache:clear"
echo ""
echo "Если DOMDocument ошибка остается:"
echo "  sudo apt-get install php8.3-xml"

