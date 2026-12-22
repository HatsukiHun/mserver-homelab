#!/bin/bash
DATE=$(date +%F)
BACKUP_DIR="$HOME/backups/vaultwarden"
mkdir -p "$BACKUP_DIR"

sqlite3 "$HOME/vaultwarden/vw-data/db.sqlite3" ".backup '$BACKUP_DIR/db-$DATE.sqlite3'"

tar -czf "$BACKUP_DIR/vw-backup-$DATE.tar.gz" \
  -C "$BACKUP_DIR" "db-$DATE.sqlite3" \
  -C "$HOME/vaultwarden/vw-data" config.json rsa_key.pem rsa_key.pub.pem attachments sends 2>/dev/null

rm -f "$BACKUP_DIR/db-$DATE.sqlite3"
find "$BACKUP_DIR" -name "vw-backup-*.tar.gz" -mtime +14 -delete
