#!/bin/bash

if [ -f .env ]; then
    export $(grep -v '^#' .env | grep -v '^$' | xargs)
fi

BACKUP_DIR="storage/backups"
mkdir -p "$BACKUP_DIR"

TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")

DB_NAME="${PROD_DB_DATABASE:-new_woodstream}"
DB_HOST="${PROD_DB_HOST:-85.198.119.37}"
DB_PORT="${PROD_DB_PORT:-3306}"
DB_USER="${PROD_DB_USERNAME:-new_woodstre}"
DB_PASS="${PROD_DB_PASSWORD:-yHQhKKgWh8QbRcXk}"

BACKUP_FILE="$BACKUP_DIR/backup_prod_${DB_NAME}_${TIMESTAMP}.sql"

echo "Backing up PRODUCTION database: $DB_NAME"
echo "Host: $DB_HOST"
echo "User: $DB_USER"
echo "Backup file: $BACKUP_FILE"

mysqldump -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASS" \
    --single-transaction \
    --routines \
    --no-tablespaces \
    "$DB_NAME" > "$BACKUP_FILE" 2>&1

if [ $? -eq 0 ]; then
    FILE_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
    echo "✓ Backup completed successfully!"
    echo "  File: $BACKUP_FILE ($FILE_SIZE)"
    
    cd "$BACKUP_DIR" && ls -t backup_prod_*.sql 2>/dev/null | tail -n +11 | xargs -r rm -f
    echo "  Old backups cleaned (kept last 10)"
else
    echo "✗ Backup failed!"
    echo ""
    echo "Check if user '$DB_USER' has access to database '$DB_NAME'"
    echo "Or try to backup using: ./backup_db.sh (backs up the database used by 'production' connection)"
    exit 1
fi

