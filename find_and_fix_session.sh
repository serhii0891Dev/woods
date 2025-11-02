#!/bin/bash

# Быстрый поиск и исправление session.gc_maxlifetime
echo "=== Поиск проблемного значения session.gc_maxlifetime ==="
echo ""

BAD_VALUE="99999999999999999999999999999"

# 1. Ищем во всех php.ini
echo "1. Поиск в php.ini файлах..."
find /etc/php /opt/php* -name "php.ini" 2>/dev/null | while read ini_file; do
    if grep -q "$BAD_VALUE" "$ini_file" 2>/dev/null; then
        echo "   ⚠️  Найдено в: $ini_file"
        grep "$BAD_VALUE" "$ini_file"
        
        read -p "   Исправить? (y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            sudo sed -i "s/99999999999999999999999999999/7200/g" "$ini_file"
            echo "   ✅ Исправлено"
        fi
    fi
done
echo ""

# 2. Ищем в PHP-FPM pool конфигурациях
echo "2. Поиск в PHP-FPM pool конфигурациях..."
find /etc/php /opt/php* -path "*/pool.d/*.conf" -o -path "*/php-fpm.d/*.conf" 2>/dev/null | while read conf_file; do
    if [ -f "$conf_file" ] && grep -q "$BAD_VALUE" "$conf_file" 2>/dev/null; then
        echo "   ⚠️  Найдено в: $conf_file"
        grep "$BAD_VALUE" "$conf_file"
        
        read -p "   Исправить? (y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            sudo sed -i "s/99999999999999999999999999999/7200/g" "$conf_file"
            echo "   ✅ Исправлено"
        fi
    fi
done
echo ""

# 3. Ищем в .htaccess и .user.ini
echo "3. Поиск в .htaccess и .user.ini..."
find /var/www -name ".htaccess" -o -name ".user.ini" 2>/dev/null | while read file; do
    if grep -q "$BAD_VALUE" "$file" 2>/dev/null; then
        echo "   ⚠️  Найдено в: $file"
        grep "$BAD_VALUE" "$file"
        
        read -p "   Исправить? (y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            sudo sed -i "s/99999999999999999999999999999/7200/g" "$file"
            echo "   ✅ Исправлено"
        fi
    fi
done
echo ""

echo "=== ГОТОВО! ==="
echo ""
echo "После исправления перезапустите веб-сервер:"
echo "  sudo systemctl restart php*-fpm || sudo systemctl restart apache2"

