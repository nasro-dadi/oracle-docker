#!/bin/sh

# Docker-based automated backup script
# This script runs inside the backup-scheduler container

set -e

echo "$(date): Starting Docker automated backup" >> /backups/docker-backup.log

# Load environment variables
source /.env

# Configuration
BACKUP_DIR="/backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="oracle_backup_${TIMESTAMP}.dmp"
LOG_FILE="export_${TIMESTAMP}.log"

echo "$(date): Backup file: $BACKUP_FILE" >> /backups/docker-backup.log

# Create a temporary directory in Oracle container and set up directory object
echo "$(date): Setting up backup directory..." >> /backups/docker-backup.log
docker exec oracle-db bash -c "
mkdir -p /tmp/backup
chmod 777 /tmp/backup
"

# Create directory object in Oracle and grant permissions
echo "$(date): Creating Oracle directory object..." >> /backups/docker-backup.log
docker exec oracle-db sqlplus -s sys/${ORACLE_PWD}@XEPDB1 as sysdba <<EOF
CREATE OR REPLACE DIRECTORY BACKUP_DIR AS '/tmp/backup';
GRANT READ, WRITE ON DIRECTORY BACKUP_DIR TO ${APP_USER};
GRANT READ, WRITE ON DIRECTORY BACKUP_DIR TO PUBLIC;
EXIT;
EOF

# Create backup using expdp (Data Pump Export)
echo "$(date): Starting export..." >> /backups/docker-backup.log
docker exec oracle-db bash -c "
expdp ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1 \
    SCHEMAS=${APP_USER} \
    DIRECTORY=BACKUP_DIR \
    DUMPFILE=${BACKUP_FILE} \
    LOGFILE=${LOG_FILE} \
    COMPRESSION=ALL
" >> /backups/docker-backup.log 2>&1

# Copy backup files from container to shared volume
echo "$(date): Copying backup files..." >> /backups/docker-backup.log
docker cp oracle-db:/tmp/backup/${BACKUP_FILE} "${BACKUP_DIR}/"
docker cp oracle-db:/tmp/backup/${LOG_FILE} "${BACKUP_DIR}/"

# Clean up files from container
docker exec oracle-db rm -f /tmp/backup/${BACKUP_FILE}
docker exec oracle-db rm -f /tmp/backup/${LOG_FILE}

echo "$(date): Backup completed successfully!" >> /backups/docker-backup.log
echo "$(date): Files saved: ${BACKUP_FILE}, ${LOG_FILE}" >> /backups/docker-backup.log

# Optional: Remove old backups (keep last 7 days)
find "$BACKUP_DIR" -name "oracle_backup_*.dmp" -mtime +7 -delete 2>/dev/null || true
find "$BACKUP_DIR" -name "export_*.log" -mtime +7 -delete 2>/dev/null || true

echo "$(date): Old backups cleaned up (kept last 7 days)" >> /backups/docker-backup.log
echo "$(date): ===== Backup process completed =====" >> /backups/docker-backup.log
