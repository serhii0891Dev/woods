#!/bin/bash

# Скрипт для очистки логов и временных файлов Laravel
# Использование: ./cleanup_storage.sh [путь_к_проекту]

PROJECT_PATH="${1:-/var/www/wood/data/www/dev.woodstream.online}"
STORAGE_PATH="$PROJECT_PATH/storage"

echo "=== Очистка storage для освобождения места на диске ==="
echo "Проект: $PROJECT_PATH"
echo ""

# Проверяем существование пути
if [ ! -d "$PROJECT_PATH" ]; then
    echo "❌ Ошибка: Путь $PROJECT_PATH не существует!"
    exit 1
fi

cd "$PROJECT_PATH" || exit 1

# Показываем текущее использование места
echo "📊 Текущее использование места:"
du -sh "$STORAGE_PATH"/* 2>/dev/null | sort -h
echo ""

# 1. Очистка старых логов (старше 14 дней)
echo "1. Очистка старых логов (старше 14 дней)..."
find "$STORAGE_PATH/logs" -name "*.log" -type f -mtime +14 -delete 2>/dev/null
find "$STORAGE_PATH/logs" -name "*.log.*" -type f -mtime +14 -delete 2>/dev/null
LOGS_CLEANED=$(find "$STORAGE_PATH/logs" -name "*.log*" -type f -mtime +14 | wc -l)
echo "   ✅ Удалено старых логов: $LOGS_CLEANED"
echo ""

# 2. Очистка больших логов (если файл > 100MB, обрезаем до последних 1000 строк)
echo "2. Проверка больших логов..."
for log_file in "$STORAGE_PATH/logs"/*.log; do
    if [ -f "$log_file" ]; then
        size=$(stat -f%z "$log_file" 2>/dev/null || stat -c%s "$log_file" 2>/dev/null)
        if [ "$size" -gt 104857600 ]; then  # 100MB в байтах
            echo "   ⚠️  Большой файл обнаружен: $(basename "$log_file") ($(numfmt --to=iec-i --suffix=B "$size" 2>/dev/null || echo "${size} bytes"))"
            tail -n 1000 "$log_file" > "${log_file}.tmp" && mv "${log_file}.tmp" "$log_file"
            echo "   ✅ Файл обрезан до последних 1000 строк"
        fi
    fi
done
echo ""

# 3. Очистка кэша Laravel
echo "3. Очистка кэша Laravel..."
php artisan cache:clear 2>/dev/null && echo "   ✅ Кэш приложения очищен" || echo "   ⚠️  Не удалось очистить кэш"
php artisan view:clear 2>/dev/null && echo "   ✅ Кэш views очищен" || echo "   ⚠️  Не удалось очистить кэш views"
php artisan config:clear 2>/dev/null && echo "   ✅ Кэш конфига очищен" || echo "   ⚠️  Не удалось очистить кэш конфига"
php artisan route:clear 2>/dev/null && echo "   ✅ Кэш маршрутов очищен" || echo "   ⚠️  Не удалось очистить кэш маршрутов"
echo ""

# 4. Очистка старых скомпилированных views (старше 7 дней)
echo "4. Очистка старых скомпилированных views..."
find "$STORAGE_PATH/framework/views" -type f -mtime +7 -delete 2>/dev/null
VIEWS_CLEANED=$(find "$STORAGE_PATH/framework/views" -type f -mtime +7 2>/dev/null | wc -l)
echo "   ✅ Удалено старых views: $VIEWS_CLEANED"
echo ""

# 5. Очистка старых сессий (если используется file driver, старше 30 дней)
echo "5. Очистка старых сессий..."
if [ -d "$STORAGE_PATH/framework/sessions" ]; then
    find "$STORAGE_PATH/framework/sessions" -type f -mtime +30 -delete 2>/dev/null
    SESSIONS_CLEANED=$(find "$STORAGE_PATH/framework/sessions" -type f -mtime +30 2>/dev/null | wc -l)
    echo "   ✅ Удалено старых сессий: $SESSIONS_CLEANED"
fi
echo ""

# 6. Очистка временных файлов
echo "6. Очистка временных файлов..."
find "$STORAGE_PATH" -name "*.tmp" -type f -delete 2>/dev/null
find "$STORAGE_PATH" -name "*.temp" -type f -delete 2>/dev/null
find "$STORAGE_PATH" -name "*.backup" -type f -mtime +30 -delete 2>/dev/null
TMP_CLEANED=$(find "$STORAGE_PATH" -name "*.tmp" -o -name "*.temp" 2>/dev/null | wc -l)
echo "   ✅ Временных файлов удалено: $TMP_CLEANED"
echo ""

# 7. Показываем новое использование места
echo "📊 Использование места после очистки:"
du -sh "$STORAGE_PATH"/* 2>/dev/null | sort -h
echo ""

# 8. Показываем свободное место на диске
echo "💾 Свободное место на диске:"
df -h "$PROJECT_PATH" | tail -1 | awk '{print "   Свободно: " $4 " из " $2 " (Использовано: " $5 ")"}'
echo ""

echo "=== ГОТОВО! ==="
echo ""
echo "Если проблема сохраняется, проверьте:"
echo "  1. Размер БД (если используется SQLite)"
echo "  2. Загруженные файлы в storage/app/public"
echo "  3. Другие проекты на том же диске"

