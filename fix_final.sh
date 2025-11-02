#!/bin/bash

# Финальный скрипт для исправления всех проблем
PROJECT_PATH="/var/www/wood/data/www/dev.woodstream.online"
STORAGE_PATH="$PROJECT_PATH/storage"
LOG_FILE="$STORAGE_PATH/logs/laravel.log"
WEB_USER="www-data"

echo "=== Финальное исправление ==="
echo ""

cd "$PROJECT_PATH" || exit 1

# 1. Устанавливаем более открытые права на storage
echo "1. Устанавливаем права на storage (777 для директорий, 666 для файлов)..."
sudo chown -R "$WEB_USER:$WEB_USER" "$STORAGE_PATH"
sudo find "$STORAGE_PATH" -type d -exec chmod 777 {} \;
sudo find "$STORAGE_PATH" -type f -exec chmod 666 {} \;
echo "   ✅ Права установлены"
echo ""

# 2. Создаем laravel.log с максимальными правами
echo "2. Создаем laravel.log..."
sudo rm -f "$LOG_FILE"
sudo touch "$LOG_FILE"
sudo chown "$WEB_USER:$WEB_USER" "$LOG_FILE"
sudo chmod 666 "$LOG_FILE"
echo "   ✅ laravel.log создан с правами 666"
echo ""

# 3. Создаем структуру директорий для кэша (включая вложенные)
echo "3. Создаем структуру директорий для кэша..."
CACHE_DATA_DIR="$STORAGE_PATH/framework/cache/data"
sudo mkdir -p "$CACHE_DATA_DIR"

# Создаем все возможные комбинации поддиректорий (00-ff)
for i in {0..9} {a..f}; do
    for j in {0..9} {a..f}; do
        DIR="$CACHE_DATA_DIR/$i$i/$i$j"
        sudo mkdir -p "$DIR"
        sudo chown "$WEB_USER:$WEB_USER" "$DIR"
        sudo chmod 777 "$DIR"
    done
done
echo "   ✅ Структура кэша создана"
echo ""

# 4. Устанавливаем права на все директории storage рекурсивно
echo "4. Финальная установка прав..."
sudo chown -R "$WEB_USER:$WEB_USER" "$STORAGE_PATH"
sudo find "$STORAGE_PATH" -type d -exec chmod 777 {} \;
sudo find "$STORAGE_PATH" -type f -exec chmod 666 {} \;
echo "   ✅ Все права установлены"
echo ""

# 5. Проверяем PHP и расширения
echo "5. Проверяем PHP и расширения..."
PHP_VERSION=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')
echo "   PHP версия: $PHP_VERSION"

# Проверяем доступные пакеты для XML
if apt-cache search "php.*xml" | grep -q "^php.*xml"; then
    echo "   Доступные пакеты XML:"
    apt-cache search "php.*xml" | grep "^php.*xml" | head -5
fi

# Пробуем найти установленный PHP и его расширения
if [ -d "/opt/php$PHP_VERSION" ]; then
    echo "   PHP установлен в /opt/php$PHP_VERSION"
    if [ -f "/opt/php$PHP_VERSION/lib/php/extensions/no-debug-non-zts-*/dom.so" ]; then
        echo "   ✅ DOM расширение найдено"
    else
        echo "   ⚠️  DOM расширение не найдено"
        echo "   Попробуйте найти в: /opt/php$PHP_VERSION/lib/php/extensions/"
    fi
fi

# Проверяем через php -m
if php -m | grep -q "^dom$"; then
    echo "   ✅ DOMDocument доступен через php -m"
else
    echo "   ❌ DOMDocument НЕ доступен"
    echo ""
    echo "   Попробуйте установить:"
    echo "     apt-cache search php.*xml"
    echo "     или"
    echo "     find /opt -name '*dom*' -o -name '*xml*'"
fi
echo ""

# 6. Проверяем запись в лог
echo "6. Тестируем запись в laravel.log..."
sudo -u "$WEB_USER" bash -c "echo 'Test $(date)' >> $LOG_FILE" 2>&1
if [ $? -eq 0 ]; then
    echo "   ✅ Запись успешна!"
    sudo -u "$WEB_USER" bash -c "echo '' > $LOG_FILE" 2>&1
else
    echo "   ❌ Запись НЕ работает!"
    echo "   Проверьте SELinux или другие ограничения безопасности"
fi
echo ""

# 7. Финальная информация
echo "=== ГОТОВО! ==="
echo ""
echo "Проверьте:"
echo "  ls -la $LOG_FILE"
echo "  ls -la $STORAGE_PATH/framework/cache/data/ | head -10"
echo ""
echo "Если DOMDocument не работает, найдите правильный пакет:"
echo "  apt-cache search php | grep xml"
echo "  или"
echo "  find /opt -name '*xml*.so' -o -name '*dom*.so'"

