#!/bin/bash

if [ -f .env ]; then
    export $(grep -v '^#' .env | grep -v '^$' | xargs)
fi

BACKUP_DIR="storage/backups"
mkdir -p "$BACKUP_DIR"

TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")

if [ "$APP_ENV" = "local" ]; then
    DB_NAME="${DB_DATABASE:-new_woodstre}"
    DB_HOST="${DB_HOST:-85.198.119.37}"
    DB_PORT="${DB_PORT:-3306}"
    DB_USER="${DB_USERNAME:-new_woodstre}"
    DB_PASS="${DB_PASSWORD:-yHQhKKgWh8QbRcXk}"
    DB_LABEL="production connection (dev)"
else
    DB_NAME="${PROD_DB_DATABASE:-new_woodstream}"
    DB_HOST="${PROD_DB_HOST:-85.198.119.37}"
    DB_PORT="${PROD_DB_PORT:-3306}"
    DB_USER="${PROD_DB_USERNAME:-new_woodstre}"
    DB_PASS="${PROD_DB_PASSWORD:-yHQhKKgWh8QbRcXk}"
    DB_LABEL="production"
fi

BACKUP_FILE="$BACKUP_DIR/backup_${DB_NAME}_${TIMESTAMP}.sql"

echo "Backing up database ($DB_LABEL): $DB_NAME"
echo "Host: $DB_HOST"
echo "Backup file: $BACKUP_FILE"

mysqldump -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASS" \
    --single-transaction \
    --routines \
    --no-tablespaces \
    "$DB_NAME" 2>/dev/null | grep -v "^mysqldump:" | grep -v "^Warning:" > "$BACKUP_FILE"

if [ $? -eq 0 ]; then
    FILE_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
    echo "✓ Backup completed successfully!"
    echo "  File: $BACKUP_FILE ($FILE_SIZE)"
    
    cd "$BACKUP_DIR" && ls -t backup_*.sql | tail -n +11 | xargs -r rm -f
    echo "  Old backups cleaned (kept last 10)"
else
    echo "✗ Backup failed!"
    exit 1
fi

