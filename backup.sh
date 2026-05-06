#!/bin/bash

set -e

DB_USER="daly"
DB_PASSWORD="1234"

BACKUP_DIR="$HOME/backups"
DATE=$(date +%Y-%m-%d_%H-%M-%S)

LOG_FILE="$BACKUP_DIR/backup.log"
mkdir -p "$BACKUP_DIR"


mysql -u $DB_USER -p$DB_PASSWORD -e "SHOW DATABASES;" \
|| { echo "Error de conexión"; exit 1; }

echo "Iniciando respaldo"
mysqldump -u $DB_USER -p$DB_PASSWORD --all-databases > "$BACKUP_DIR/backup-$DATE.sql"


openssl enc -aes-256-cbc \
-salt \
-in "$BACKUP_DIR/backup-$DATE.sql.gz" \
-out "$BACKUP_DIR/backup-$DATE.sql.gz.enc" \
-k "1234"


gzip "$BACKUP_DIR/backup-$DATE.sql"
find "$BACKUP_DIR" -type f -name "*.gz" -mtime +7 -exec rm {} \;
echo "[$DATE] Se hizo un respaldo de todas las bases de datos" >> "$LOG_FILE"
echo "Respaldo completado"