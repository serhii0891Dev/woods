#!/bin/bash

# Скрипт для установки XML расширения для PHP 8.3
echo "=== Установка XML расширения для PHP 8.3 ==="
echo ""

# Проверяем версию PHP CLI
PHP_CLI_VERSION=$(php -v | head -1 | grep -oP 'PHP \K[0-9]+\.[0-9]+')
echo "PHP CLI версия: $PHP_CLI_VERSION"

# Находим все установленные версии PHP
echo "Установленные версии PHP:"
ls -d /etc/php/*/ 2>/dev/null | grep -oP '/\K[0-9]+\.[0-9]+'
echo ""

# 1. Пробуем установить php8.3-xml
echo "1. Попытка установки php8.3-xml..."
sudo apt-get update 2>&1 | grep -v "GPG error" | head -5

if sudo apt-get install php8.3-xml -y 2>&1; then
    echo "   ✅ php8.3-xml установлен"
    INSTALLED=1
else
    echo "   ⚠️  Пакет php8.3-xml не найден"
    
    # Пробуем общий пакет
    echo "   Пробуем установить php-xml..."
    if sudo apt-get install php-xml -y 2>&1; then
        echo "   ✅ php-xml установлен"
        INSTALLED=1
    else
        echo "   ❌ Не удалось установить"
        INSTALLED=0
    fi
fi
echo ""

# 2. Проверяем наличие расширений
echo "2. Проверяем наличие расширений..."

# Ищем расширения для PHP 8.3
EXT_DIRS=(
    "/usr/lib/php/20230831"  # PHP 8.3 extension directory
    "/usr/lib/php/$(php -r 'echo PHP_VERSION_ID >= 80300 ? "20230831" : "20220829";')"
)

for ext_dir in "${EXT_DIRS[@]}"; do
    if [ -d "$ext_dir" ]; then
        echo "   Проверяем: $ext_dir"
        ls -la "$ext_dir" | grep -E 'dom|xml' | head -5
        
        if [ -f "$ext_dir/dom.so" ]; then
            echo "   ✅ Найден dom.so в $ext_dir"
            DOM_PATH="$ext_dir/dom.so"
        fi
        if [ -f "$ext_dir/xml.so" ]; then
            echo "   ✅ Найден xml.so в $ext_dir"
            XML_PATH="$ext_dir/xml.so"
        fi
    fi
done

# Проверяем через php -i
EXTENSION_DIR=$(php -r "echo ini_get('extension_dir');")
echo "   Extension dir (из php -i): $EXTENSION_DIR"
if [ -f "$EXTENSION_DIR/dom.so" ]; then
    echo "   ✅ Найден dom.so в $EXTENSION_DIR"
    DOM_PATH="$EXTENSION_DIR/dom.so"
fi
if [ -f "$EXTENSION_DIR/xml.so" ]; then
    echo "   ✅ Найден xml.so в $EXTENSION_DIR"
    XML_PATH="$EXTENSION_DIR/xml.so"
fi
echo ""

# 3. Находим php.ini для веб-сервера
echo "3. Находим php.ini для веб-сервера..."
PHP_INIS=(
    "/etc/php/8.3/apache2/php.ini"
    "/etc/php/8.3/fpm/php.ini"
    "/etc/php/8.3/cli/php.ini"
)

WEB_PHP_INI=""
for ini in "${PHP_INIS[@]}"; do
    if [ -f "$ini" ]; then
        echo "   Найден: $ini"
        if [[ "$ini" != *"cli"* ]]; then
            if [ -z "$WEB_PHP_INI" ]; then
                WEB_PHP_INI="$ini"
            fi
        fi
    fi
done

# Если не нашли, используем первый доступный (не CLI)
if [ -z "$WEB_PHP_INI" ]; then
    for ini in "${PHP_INIS[@]}"; do
        if [ -f "$ini" ] && [[ "$ini" != *"cli"* ]]; then
            WEB_PHP_INI="$ini"
            break
        fi
    done
fi

if [ -z "$WEB_PHP_INI" ]; then
    WEB_PHP_INI="/etc/php/8.3/apache2/php.ini"
fi

echo "   Используем для веб-сервера: $WEB_PHP_INI"
echo ""

# 4. Добавляем расширения в php.ini
if [ -f "$WEB_PHP_INI" ]; then
    echo "4. Настраиваем php.ini..."
    
    # Создаем бэкап
    BACKUP="${WEB_PHP_INI}.backup_$(date +%Y%m%d_%H%M%S)"
    sudo cp "$WEB_PHP_INI" "$BACKUP"
    echo "   ✅ Создан бэкап: $BACKUP"
    
    # Раскомментируем или добавляем extension=dom
    if grep -q "^;extension=dom" "$WEB_PHP_INI"; then
        sudo sed -i 's/^;extension=dom/extension=dom/' "$WEB_PHP_INI"
        echo "   ✅ Раскомментирован extension=dom"
    elif grep -q "^extension=dom" "$WEB_PHP_INI"; then
        echo "   ✅ extension=dom уже включен"
    else
        echo "extension=dom" | sudo tee -a "$WEB_PHP_INI" > /dev/null
        echo "   ✅ Добавлен extension=dom"
    fi
    
    # Раскомментируем или добавляем extension=xml
    if grep -q "^;extension=xml" "$WEB_PHP_INI"; then
        sudo sed -i 's/^;extension=xml/extension=xml/' "$WEB_PHP_INI"
        echo "   ✅ Раскомментирован extension=xml"
    elif grep -q "^extension=xml" "$WEB_PHP_INI"; then
        echo "   ✅ extension=xml уже включен"
    else
        echo "extension=xml" | sudo tee -a "$WEB_PHP_INI" > /dev/null
        echo "   ✅ Добавлен extension=xml"
    fi
    
    # Также для libxml если нужно
    if grep -q "^;extension=libxml" "$WEB_PHP_INI"; then
        sudo sed -i 's/^;extension=libxml/extension=libxml/' "$WEB_PHP_INI"
        echo "   ✅ Раскомментирован extension=libxml"
    fi
else
    echo "   ⚠️  php.ini не найден: $WEB_PHP_INI"
fi
echo ""

# 5. Перезапускаем веб-сервер
echo "5. Перезапускаем веб-сервер..."
if systemctl is-active --quiet php*-fpm 2>/dev/null; then
    PHP_FPM_SERVICE=$(systemctl list-units --type=service | grep php.*fpm | awk '{print $1}' | head -1)
    if [ -n "$PHP_FPM_SERVICE" ]; then
        echo "   Перезапускаем $PHP_FPM_SERVICE..."
        sudo systemctl restart "$PHP_FPM_SERVICE"
        echo "   ✅ $PHP_FPM_SERVICE перезапущен"
    fi
elif systemctl is-active --quiet apache2 2>/dev/null; then
    echo "   Перезапускаем Apache..."
    sudo systemctl restart apache2
    echo "   ✅ Apache перезапущен"
else
    echo "   ⚠️  Не удалось определить веб-сервер"
fi
echo ""

# 6. Проверяем результат
echo "6. Проверяем результат..."
if php -m | grep -q "^dom$"; then
    echo "   ✅ DOMDocument доступен в CLI!"
else
    echo "   ⚠️  DOMDocument недоступен в CLI"
fi

# Создаем тестовый файл для проверки через веб-сервер
echo ""
echo "Для проверки через веб-сервер создайте файл:"
echo "  echo '<?php phpinfo(); ?>' > /var/www/wood/data/www/dev.woodstream.online/public/test_phpinfo.php"
echo "Откройте в браузере и проверьте секцию 'dom'"
echo "После проверки удалите: rm /var/www/wood/data/www/dev.woodstream.online/public/test_phpinfo.php"
echo ""

echo "=== ГОТОВО! ==="

