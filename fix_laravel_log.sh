#!/bin/bash

# Дополнительный скрипт для исправления laravel.log
# Использование: sudo ./fix_laravel_log.sh

PROJECT_PATH="/var/www/wood/data/www/dev.woodstream.online"
LOGS_PATH="$PROJECT_PATH/storage/logs"
LOG_FILE="$LOGS_PATH/laravel.log"
WEB_USER="www-data"

echo "=== Исправление laravel.log ==="
echo ""

# Удаляем файл если он существует и проблемный
if [ -f "$LOG_FILE" ]; then
    echo "Удаляем старый файл..."
    sudo rm -f "$LOG_FILE"
fi

# Убеждаемся, что директория существует и имеет правильные права
sudo mkdir -p "$LOGS_PATH"
sudo chown -R "$WEB_USER:$WEB_USER" "$LOGS_PATH"
sudo chmod -R 775 "$LOGS_PATH"

# Создаем новый файл
echo "Создаем новый laravel.log..."
sudo touch "$LOG_FILE"
sudo chown "$WEB_USER:$WEB_USER" "$LOG_FILE"
sudo chmod 664 "$LOG_FILE"

# Проверяем, что файл создан и имеет правильные права
if [ -f "$LOG_FILE" ]; then
    echo "✅ Файл создан: $LOG_FILE"
    ls -la "$LOG_FILE"
    echo ""
    
    # Пытаемся записать тестовую строку
    echo "Проверяем возможность записи..."
    sudo -u "$WEB_USER" bash -c "echo 'Test log entry' >> $LOG_FILE" 2>&1
    
    if [ $? -eq 0 ]; then
        echo "✅ Запись успешна!"
        sudo -u "$WEB_USER" bash -c "echo '' > $LOG_FILE" 2>&1
    else
        echo "❌ Ошибка записи!"
        echo "Попробуйте:"
        echo "  sudo chmod 777 $LOGS_PATH"
        echo "  sudo chmod 666 $LOG_FILE"
    fi
else
    echo "❌ Ошибка: файл не создан!"
fi

echo ""
echo "=== ГОТОВО! ==="

