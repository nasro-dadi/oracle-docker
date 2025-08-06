#!/bin/sh

# Container-based backup script
# This script runs inside the backup-cron container and executes backup on Oracle container

set -e

echo "$(date): Starting container-based backup"

# Configuration
BACKUP_DIR="/backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="oracle_backup_${TIMESTAMP}.dmp"
LOG_FILE="export_${TIMESTAMP}.log"

echo "$(date): Backup file: $BACKUP_FILE"

# Install Docker client to communicate with Oracle container
if ! command -v docker > /dev/null 2>&1; then
    echo "$(date): Installing Docker client..."
    apk add --no-cache docker-cli
fi

# Check if Oracle container is accessible
if ! docker exec oracle-db echo "Oracle container accessible" > /dev/null 2>&1; then
    echo "$(date): ERROR: Cannot access Oracle container"
    exit 1
fi

echo "$(date): Oracle container is accessible"

# Create backup directory in Oracle container
echo "$(date): Setting up backup directory..."
docker exec oracle-db bash -c "mkdir -p /tmp/backup && chmod 777 /tmp/backup"

# Create directory object in Oracle
echo "$(date): Creating Oracle directory object..."
docker exec oracle-db sqlplus -s sys/${ORACLE_PWD}@XEPDB1 as sysdba <<EOF > /dev/null 2>&1
CREATE OR REPLACE DIRECTORY BACKUP_DIR AS '/tmp/backup';
GRANT READ, WRITE ON DIRECTORY BACKUP_DIR TO ${APP_USER};
EXIT;
EOF

# Create backup using expdp
echo "$(date): Starting Data Pump export..."
docker exec oracle-db bash -c "
expdp ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1 \
    SCHEMAS=${APP_USER} \
    DIRECTORY=BACKUP_DIR \
    DUMPFILE=${BACKUP_FILE} \
    LOGFILE=${LOG_FILE} \
    COMPRESSION=ALL
" > /dev/null 2>&1

# Copy backup files from Oracle container to backup volume
echo "$(date): Copying backup files..."
docker cp oracle-db:/tmp/backup/${BACKUP_FILE} "${BACKUP_DIR}/" 2>/dev/null || {
    echo "$(date): ERROR: Failed to copy backup file"
    exit 1
}

docker cp oracle-db:/tmp/backup/${LOG_FILE} "${BACKUP_DIR}/" 2>/dev/null || {
    echo "$(date): WARNING: Failed to copy log file"
}

# Clean up temporary files from Oracle container
docker exec oracle-db rm -f /tmp/backup/${BACKUP_FILE} /tmp/backup/${LOG_FILE} 2>/dev/null || true

echo "$(date): Backup completed successfully!"
echo "$(date): Files saved: ${BACKUP_FILE}"

# Clean up old backups (keep last N days based on BACKUP_RETENTION_DAYS)
RETENTION_DAYS=${BACKUP_RETENTION_DAYS:-7}
find "$BACKUP_DIR" -name "oracle_backup_*.dmp" -mtime +${RETENTION_DAYS} -delete 2>/dev/null || true
find "$BACKUP_DIR" -name "export_*.log" -mtime +${RETENTION_DAYS} -delete 2>/dev/null || true

echo "$(date): Old backups cleaned up (kept last ${RETENTION_DAYS} days)"
echo "$(date): ===== Container backup completed ====="
