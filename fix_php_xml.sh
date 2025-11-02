#!/bin/bash

# Скрипт для установки XML расширения для PHP
echo "=== Установка XML расширения для PHP ==="
echo ""

# Определяем версию PHP
PHP_VERSION=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')
echo "PHP версия: $PHP_VERSION"

# Определяем где установлен PHP
PHP_BIN=$(which php)
PHP_CONFIG=$(php -i | grep "Loaded Configuration File" | awk '{print $5}' | head -1)
echo "PHP binary: $PHP_BIN"
echo "PHP config: $PHP_CONFIG"

# Проверяем директорию расширений
EXTENSION_DIR=$(php -r "echo ini_get('extension_dir');")
echo "Extension dir: $EXTENSION_DIR"
echo ""

# Ищем XML расширения
echo "1. Поиск существующих XML расширений..."
find /opt -name '*dom*.so' 2>/dev/null | head -5
find /opt -name '*xml*.so' 2>/dev/null | head -5
echo ""

# Проверяем php.ini на наличие закомментированных расширений
echo "2. Проверяем php.ini..."
if [ -f "$PHP_CONFIG" ]; then
    if grep -q "^;extension=dom" "$PHP_CONFIG" || grep -q "^;extension=xml" "$PHP_CONFIG"; then
        echo "   ⚠️  Найдены закомментированные расширения XML/DOM"
        echo "   Раскомментируйте строки: extension=dom и extension=xml"
    elif grep -q "^extension=dom\|^extension=xml" "$PHP_CONFIG"; then
        echo "   ✅ Расширения XML/DOM уже включены в php.ini"
    else
        echo "   ⚠️  Расширения XML/DOM не найдены в php.ini"
    fi
else
    echo "   ⚠️  php.ini не найден: $PHP_CONFIG"
fi
echo ""

# Пробуем установить через apt
echo "3. Попытка установки через apt..."
MAJOR_VERSION=$(echo $PHP_VERSION | cut -d. -f1)
MINOR_VERSION=$(echo $PHP_VERSION | cut -d. -f2)

# Проверяем доступные пакеты
echo "   Проверяем доступные пакеты для PHP $MAJOR_VERSION.$MINOR_VERSION..."
apt-cache search "php$MAJOR_VERSION.*xml" 2>/dev/null | head -5

if apt-cache show "php$MAJOR_VERSION.$MINOR_VERSION-xml" >/dev/null 2>&1; then
    echo "   ✅ Пакет найден: php$MAJOR_VERSION.$MINOR_VERSION-xml"
    echo "   Установите: sudo apt-get install php$MAJOR_VERSION.$MINOR_VERSION-xml -y"
elif apt-cache show "php$MAJOR_VERSION-xml" >/dev/null 2>&1; then
    echo "   ✅ Пакет найден: php$MAJOR_VERSION-xml"
    echo "   Установите: sudo apt-get install php$MAJOR_VERSION-xml -y"
else
    echo "   ❌ Пакет не найден в apt"
fi
echo ""

# Если PHP установлен в /opt, проверяем расширения там
echo "4. Проверка расширений в /opt..."
if [ -d "/opt/php$PHP_VERSION" ]; then
    EXT_DIRS=$(find /opt/php$PHP_VERSION -type d -name "extensions" -o -name "ext" 2>/dev/null)
    for ext_dir in $EXT_DIRS; do
        echo "   Проверяем: $ext_dir"
        if [ -f "$ext_dir/dom.so" ]; then
            echo "   ✅ Найден: $ext_dir/dom.so"
            echo "   Добавьте в php.ini: extension=$ext_dir/dom.so"
        fi
        if [ -f "$ext_dir/xml.so" ]; then
            echo "   ✅ Найден: $ext_dir/xml.so"
            echo "   Добавьте в php.ini: extension=$ext_dir/xml.so"
        fi
    done
fi
echo ""

# Пробуем найти через pecl
echo "5. Проверка через PECL..."
if command -v pecl >/dev/null 2>&1; then
    echo "   ✅ PECL доступен"
    echo "   Можно установить: pecl install xml"
else
    echo "   ⚠️  PECL не установлен"
fi
echo ""

echo "=== РЕКОМЕНДАЦИИ ==="
echo ""
echo "1. Если PHP установлен из репозитория Ondrej:"
echo "   sudo apt-get update"
echo "   sudo apt-get install php$MAJOR_VERSION.$MINOR_VERSION-xml -y"
echo ""
echo "2. Если PHP в /opt, добавьте в php.ini:"
echo "   extension=dom"
echo "   extension=xml"
echo "   extension=libxml"
echo ""
echo "3. Перезапустите PHP-FPM после установки:"
echo "   sudo systemctl restart php*-fpm"
echo "   или"
echo "   sudo systemctl restart apache2"

