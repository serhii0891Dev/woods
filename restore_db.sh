#!/bin/bash

if [ -z "$1" ]; then
    echo "Usage: ./restore_db.sh backup_file.sql"
    echo "Example: ./restore_db.sh storage/backups/backup_new_woodstream_2025-01-20_15-30-45.sql"
    exit 1
fi

BACKUP_FILE="$1"

if [ ! -f "$BACKUP_FILE" ]; then
    echo "✗ Backup file not found: $BACKUP_FILE"
    exit 1
fi

if [ -f .env ]; then
    export $(grep -v '^#' .env | grep -v '^$' | xargs)
fi

BACKUP_FILENAME=$(basename "$BACKUP_FILE")
if [[ "$BACKUP_FILENAME" =~ backup_prod_(.+)_[0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{2}-[0-9]{2}-[0-9]{2}\.sql ]]; then
    DB_NAME_FROM_FILE="${BASH_REMATCH[1]}"
elif [[ "$BACKUP_FILENAME" =~ backup_(.+)_[0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{2}-[0-9]{2}-[0-9]{2}\.sql ]]; then
    DB_NAME_FROM_FILE="${BASH_REMATCH[1]}"
else
    DB_NAME_FROM_FILE=""
fi

if [ "$APP_ENV" = "local" ]; then
    DB_NAME="${DB_NAME_FROM_FILE:-${DB_DATABASE:-new_woodstre}}"
    DB_HOST="${DB_HOST:-85.198.119.37}"
    DB_PORT="${DB_PORT:-3306}"
    DB_USER="${DB_USERNAME:-new_woodstre}"
    DB_PASS="${DB_PASSWORD:-yHQhKKgWh8QbRcXk}"
    DB_LABEL="production connection (dev)"
else
    DB_NAME="${DB_NAME_FROM_FILE:-${PROD_DB_DATABASE:-new_woodstream}}"
    DB_HOST="${PROD_DB_HOST:-85.198.119.37}"
    DB_PORT="${PROD_DB_PORT:-3306}"
    DB_USER="${PROD_DB_USERNAME:-new_woodstre}"
    DB_PASS="${PROD_DB_PASSWORD:-yHQhKKgWh8QbRcXk}"
    DB_LABEL="production"
fi

echo "⚠ WARNING: This will overwrite database ($DB_LABEL): $DB_NAME"
echo "Backup file: $BACKUP_FILE"
read -p "Are you sure? Type 'YES' to continue: " confirm

if [ "$confirm" != "YES" ]; then
    echo "Restore cancelled."
    exit 0
fi

echo "Restoring database from: $BACKUP_FILE"
echo "Target database ($DB_LABEL): $DB_NAME"
echo "Host: $DB_HOST"

# Фильтруем предупреждения mysqldump из файла бэкапа
grep -v "^mysqldump:" "$BACKUP_FILE" | grep -v "^Warning:" | mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" 2>/dev/null

if [ $? -eq 0 ]; then
    echo "✓ Restore completed successfully!"
else
    echo "✗ Restore failed!"
    exit 1
fi

