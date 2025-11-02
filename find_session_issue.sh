#!/bin/bash

# Простой поиск проблемного значения
BAD_VALUE="99999999999999999999999999999"

echo "=== Поиск проблемного значения session.gc_maxlifetime ==="
echo "Ищем: $BAD_VALUE"
echo ""

echo "1. Поиск в /etc/php/..."
grep -r "$BAD_VALUE" /etc/php/ 2>/dev/null | head -10

echo ""
echo "2. Поиск в /opt/php*/..."
grep -r "$BAD_VALUE" /opt/php*/ 2>/dev/null | head -10

echo ""
echo "3. Поиск в /var/www/..."
grep -r "$BAD_VALUE" /var/www/ 2>/dev/null | head -10

echo ""
echo "=== РЕЗУЛЬТАТЫ ==="
echo "Если найдены результаты выше, исправьте их:"
echo "  sudo sed -i 's/99999999999999999999999999999/7200/g' <путь_к_файлу>"

