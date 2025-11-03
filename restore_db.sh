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

if [ "$APP_ENV" = "local" ]; then
    DB_NAME="${DB_DATABASE:-new_woodstre}"
    DB_HOST="${DB_HOST:-127.0.0.1}"
    DB_PORT="${DB_PORT:-3306}"
    DB_USER="${DB_USERNAME:-new_woodstre}"
    DB_PASS="${DB_PASSWORD:-yHQhKKgWh8QbRcXk}"
else
    DB_NAME="${PROD_DB_DATABASE:-new_woodstream}"
    DB_HOST="${PROD_DB_HOST:-85.198.119.37}"
    DB_PORT="${PROD_DB_PORT:-3306}"
    DB_USER="${PROD_DB_USERNAME:-new_woodstre}"
    DB_PASS="${PROD_DB_PASSWORD:-yHQhKKgWh8QbRcXk}"
fi

echo "⚠ WARNING: This will overwrite production database: $DB_NAME"
echo "Backup file: $BACKUP_FILE"
read -p "Are you sure? Type 'YES' to continue: " confirm

if [ "$confirm" != "YES" ]; then
    echo "Restore cancelled."
    exit 0
fi

echo "Restoring database from: $BACKUP_FILE"
echo "Target database: $DB_NAME"
echo "Host: $DB_HOST"

mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" < "$BACKUP_FILE"

if [ $? -eq 0 ]; then
    echo "✓ Restore completed successfully!"
else
    echo "✗ Restore failed!"
    exit 1
fi

