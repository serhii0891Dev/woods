#!/bin/bash

# Скрипт для исправления прав доступа к storage/logs
# Использование: sudo ./fix_storage_permissions.sh [путь_к_проекту]

PROJECT_PATH="${1:-/var/www/wood/data/www/dev.woodstream.online}"
STORAGE_PATH="$PROJECT_PATH/storage"
LOGS_PATH="$STORAGE_PATH/logs"

echo "=== Исправление прав доступа к storage ==="
echo "Проект: $PROJECT_PATH"
echo ""

# Проверяем существование пути
if [ ! -d "$PROJECT_PATH" ]; then
    echo "❌ Ошибка: Путь $PROJECT_PATH не существует!"
    exit 1
fi

cd "$PROJECT_PATH" || exit 1

# Определяем владельца проекта (обычно www-data или apache)
WEB_USER=$(ps aux | grep -E '[a]pache|[h]ttpd|nginx' | grep -v root | head -n 1 | awk '{print $1}')
if [ -z "$WEB_USER" ]; then
    WEB_USER="www-data"
fi

echo "📋 Определен пользователь веб-сервера: $WEB_USER"
echo ""

# Исправляем права на storage
echo "1. Устанавливаем права на storage..."
sudo chown -R "$WEB_USER:$WEB_USER" "$STORAGE_PATH"
sudo chmod -R 775 "$STORAGE_PATH"
echo "   ✅ Права установлены на $STORAGE_PATH"
echo ""

# Особое внимание к logs директории
echo "2. Устанавливаем права на storage/logs..."
sudo chown -R "$WEB_USER:$WEB_USER" "$LOGS_PATH"
sudo chmod -R 775 "$LOGS_PATH"

# Удаляем проблемные файлы логов и создаем новые с правильными правами
if [ -f "$LOGS_PATH/laravel.log" ]; then
    echo "   Удаляем старый laravel.log..."
    sudo rm -f "$LOGS_PATH/laravel.log"
fi

# Создаем новый файл лога с правильными правами
sudo touch "$LOGS_PATH/laravel.log"
sudo chown "$WEB_USER:$WEB_USER" "$LOGS_PATH/laravel.log"
sudo chmod 664 "$LOGS_PATH/laravel.log"
echo "   ✅ Файл laravel.log создан с правильными правами"
echo ""

# Проверяем остальные директории storage
echo "3. Проверяем права на другие директории storage..."
for dir in "framework/cache" "framework/sessions" "framework/views" "app/public" "app/private"; do
    if [ -d "$STORAGE_PATH/$dir" ]; then
        sudo chown -R "$WEB_USER:$WEB_USER" "$STORAGE_PATH/$dir"
        sudo chmod -R 775 "$STORAGE_PATH/$dir"
        echo "   ✅ Права установлены на $dir"
    fi
done
echo ""

# Проверяем текущие права
echo "4. Текущие права:"
ls -la "$STORAGE_PATH" | head -5
echo ""
ls -la "$LOGS_PATH" | head -5
echo ""

echo "=== ГОТОВО! ==="
echo ""
echo "Теперь проверьте работу приложения."
echo "Если проблема сохраняется, возможно нужно добавить пользователя в группу:"
echo "  sudo usermod -a -G $WEB_USER $(whoami)"

