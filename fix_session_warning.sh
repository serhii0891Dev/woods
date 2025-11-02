#!/bin/bash

# Скрипт для исправления предупреждения session.gc_maxlifetime
# Использование: sudo ./fix_session_warning.sh

echo "=== Исправление предупреждения session.gc_maxlifetime ==="
echo ""

# Находим php.ini
PHP_INI=$(php -i | grep -i "Loaded Configuration File" | awk '{print $5}')

if [ -z "$PHP_INI" ]; then
    PHP_INI="/etc/php/$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')/apache2/php.ini"
    if [ ! -f "$PHP_INI" ]; then
        PHP_INI="/etc/php/$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')/fpm/php.ini"
    fi
    if [ ! -f "$PHP_INI" ]; then
        PHP_INI="/etc/php.ini"
    fi
fi

echo "📋 Найден php.ini: $PHP_INI"

if [ ! -f "$PHP_INI" ]; then
    echo "❌ Ошибка: Не найден php.ini файл"
    echo ""
    echo "Найдите файл php.ini вручную:"
    echo "php -i | grep 'Loaded Configuration File'"
    exit 1
fi

# Создаём бэкап
BACKUP="${PHP_INI}.backup_$(date +%Y%m%d_%H%M%S)"
cp "$PHP_INI" "$BACKUP"
echo "✅ Создан бэкап: $BACKUP"
echo ""

# Ищем текущее значение
CURRENT_VALUE=$(grep -E "^session.gc_maxlifetime" "$PHP_INI" | head -1)

if [ -z "$CURRENT_VALUE" ]; then
    echo "⚠️  Настройка session.gc_maxlifetime не найдена в php.ini"
    echo "Добавляем разумное значение (2 часа = 7200 секунд)..."
    echo "" >> "$PHP_INI"
    echo "; Session garbage collection maximum lifetime (2 hours)" >> "$PHP_INI"
    echo "session.gc_maxlifetime = 7200" >> "$PHP_INI"
    echo "✅ Добавлено: session.gc_maxlifetime = 7200"
else
    echo "📝 Текущее значение: $CURRENT_VALUE"
    
    # Проверяем, не слишком ли большое значение
    VALUE=$(echo "$CURRENT_VALUE" | grep -oE '[0-9]+')
    if [ -n "$VALUE" ] && [ "$VALUE" -gt 86400 ]; then  # больше суток
        echo "⚠️  Обнаружено слишком большое значение: $VALUE"
        echo "Заменяем на разумное значение (2 часа = 7200 секунд)..."
        
        # Заменяем значение
        sed -i "s/^session.gc_maxlifetime.*/session.gc_maxlifetime = 7200/" "$PHP_INI"
        echo "✅ Исправлено: session.gc_maxlifetime = 7200"
    else
        echo "✅ Значение выглядит нормально: $VALUE секунд"
    fi
fi

echo ""
echo "=== Перезапуск PHP-FPM или Apache ==="
echo ""

# Пытаемся перезапустить PHP-FPM
if systemctl is-active --quiet php*-fpm 2>/dev/null || systemctl is-active --quiet php-fpm 2>/dev/null; then
    echo "Перезапускаем PHP-FPM..."
    sudo systemctl restart php*-fpm 2>/dev/null || sudo systemctl restart php-fpm 2>/dev/null
    echo "✅ PHP-FPM перезапущен"
elif systemctl is-active --quiet apache2 2>/dev/null; then
    echo "Перезапускаем Apache..."
    sudo systemctl restart apache2
    echo "✅ Apache перезапущен"
elif systemctl is-active --quiet httpd 2>/dev/null; then
    echo "Перезапускаем httpd..."
    sudo systemctl restart httpd
    echo "✅ httpd перезапущен"
else
    echo "⚠️  Не удалось автоматически перезапустить веб-сервер"
    echo "Перезапустите вручную:"
    echo "  sudo systemctl restart php*-fpm"
    echo "  или"
    echo "  sudo systemctl restart apache2"
fi

echo ""
echo "=== Проверка ==="
php -i | grep "session.gc_maxlifetime" | head -1

echo ""
echo "=== ГОТОВО! ==="
echo ""
echo "Если проблема сохраняется, проверьте также:"
echo "  1. .htaccess файлы (могут переопределять ini настройки)"
echo "  2. Другие php.ini файлы в /etc/php/*/mods-available/"
echo ""
echo "Для отката:"
echo "  sudo cp $BACKUP $PHP_INI"

