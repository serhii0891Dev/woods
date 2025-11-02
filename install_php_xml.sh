#!/bin/bash

# Скрипт для установки XML расширения для PHP 8.4
echo "=== Установка XML расширения для PHP 8.4 ==="
echo ""

# Проверяем версию PHP
PHP_VERSION=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')
echo "PHP версия: $PHP_VERSION"
echo ""

# 1. Пробуем установить через apt
echo "1. Попытка установки php8.4-xml через apt..."
sudo apt-get update 2>&1 | grep -v "GPG error" | head -10

if sudo apt-get install php8.4-xml -y 2>&1; then
    echo "   ✅ php8.4-xml установлен"
    INSTALLED=1
else
    echo "   ❌ Не удалось установить php8.4-xml"
    INSTALLED=0
fi
echo ""

# 2. Проверяем наличие расширений в системе
echo "2. Проверяем наличие расширений в системе..."
EXT_DIR="/usr/lib/php/20240924"

if [ -d "$EXT_DIR" ]; then
    echo "   Проверяем директорию: $EXT_DIR"
    ls -la "$EXT_DIR" | grep -E 'dom|xml' | head -10
    
    if [ -f "$EXT_DIR/dom.so" ]; then
        echo "   ✅ Найден dom.so"
        HAS_DOM=1
    else
        echo "   ❌ dom.so не найден"
        HAS_DOM=0
    fi
    
    if [ -f "$EXT_DIR/xml.so" ]; then
        echo "   ✅ Найден xml.so"
        HAS_XML=1
    else
        echo "   ❌ xml.so не найден"
        HAS_XML=0
    fi
else
    echo "   ❌ Директория $EXT_DIR не найдена"
    HAS_DOM=0
    HAS_XML=0
fi
echo ""

# 3. Находим php.ini для веб-сервера (не только cli)
echo "3. Находим php.ini для веб-сервера..."
PHP_INIS=(
    "/etc/php/8.4/apache2/php.ini"
    "/etc/php/8.4/fpm/php.ini"
    "/etc/php/8.4/cli/php.ini"
)

WEB_PHP_INI=""
for ini in "${PHP_INIS[@]}"; do
    if [ -f "$ini" ]; then
        echo "   Найден: $ini"
        if [[ "$ini" != *"cli"* ]]; then
            WEB_PHP_INI="$ini"
        fi
    fi
done

if [ -z "$WEB_PHP_INI" ]; then
    WEB_PHP_INI="/etc/php/8.4/apache2/php.ini"
    if [ ! -f "$WEB_PHP_INI" ]; then
        WEB_PHP_INI="/etc/php/8.4/fpm/php.ini"
    fi
fi

echo "   Используем для веб-сервера: $WEB_PHP_INI"
echo ""

# 4. Добавляем расширения в php.ini если они есть, но не включены
if [ "$HAS_DOM" -eq 1 ] || [ "$HAS_XML" -eq 1 ] || [ "$INSTALLED" -eq 1 ]; then
    echo "4. Проверяем php.ini на наличие расширений..."
    
    if [ -f "$WEB_PHP_INI" ]; then
        # Создаем бэкап
        BACKUP="${WEB_PHP_INI}.backup_$(date +%Y%m%d_%H%M%S)"
        sudo cp "$WEB_PHP_INI" "$BACKUP"
        echo "   ✅ Создан бэкап: $BACKUP"
        
        # Проверяем наличие строк
        if ! grep -q "^extension=dom" "$WEB_PHP_INI"; then
            echo "   Добавляем extension=dom..."
            echo "extension=dom" | sudo tee -a "$WEB_PHP_INI" > /dev/null
        else
            # Раскомментируем если закомментировано
            sudo sed -i 's/^;extension=dom/extension=dom/' "$WEB_PHP_INI"
            echo "   ✅ extension=dom уже есть или раскомментировано"
        fi
        
        if ! grep -q "^extension=xml" "$WEB_PHP_INI"; then
            echo "   Добавляем extension=xml..."
            echo "extension=xml" | sudo tee -a "$WEB_PHP_INI" > /dev/null
        else
            sudo sed -i 's/^;extension=xml/extension=xml/' "$WEB_PHP_INI"
            echo "   ✅ extension=xml уже есть или раскомментировано"
        fi
        
        if ! grep -q "^extension=libxml" "$WEB_PHP_INI"; then
            echo "   Добавляем extension=libxml..."
            echo "extension=libxml" | sudo tee -a "$WEB_PHP_INI" > /dev/null
        else
            sudo sed -i 's/^;extension=libxml/extension=libxml/' "$WEB_PHP_INI"
            echo "   ✅ extension=libxml уже есть или раскомментировано"
        fi
    fi
    echo ""
fi

# 5. Перезапускаем веб-сервер
echo "5. Перезапускаем веб-сервер..."
if systemctl is-active --quiet php*-fpm 2>/dev/null; then
    echo "   Перезапускаем PHP-FPM..."
    sudo systemctl restart php*-fpm
    echo "   ✅ PHP-FPM перезапущен"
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
    echo "   ✅ DOMDocument доступен!"
else
    echo "   ❌ DOMDocument всё ещё недоступен"
    echo ""
    echo "   Попробуйте:"
    echo "     1. Проверьте php.ini: sudo nano $WEB_PHP_INI"
    echo "     2. Убедитесь что есть строки:"
    echo "        extension=dom"
    echo "        extension=xml"
    echo "     3. Перезапустите веб-сервер"
fi

echo ""
echo "=== ГОТОВО! ==="

