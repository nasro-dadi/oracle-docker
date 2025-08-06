#!/bin/bash

# Oracle Database Backup Script
# This script creates a logical backup using Oracle Data Pump (expdp)

set -e

# Load environment variables
source .env

# Configuration
BACKUP_DIR="./backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="oracle_backup_${TIMESTAMP}.dmp"
LOG_FILE="oracle_backup_${TIMESTAMP}.log"

# Create backup directory if it doesn't exist
mkdir -p "$BACKUP_DIR"

echo "Starting Oracle database backup..."
echo "Backup file: $BACKUP_FILE"
echo "Log file: $LOG_FILE"

# Create a temporary directory in container and set up directory object
echo "Setting up backup directory..."
docker exec oracle-db bash -c "
mkdir -p /tmp/backup
chmod 777 /tmp/backup
"

# Create directory object in Oracle and grant permissions
echo "Creating Oracle directory object..."
docker exec oracle-db sqlplus -s sys/${ORACLE_PWD}@XEPDB1 as sysdba <<EOF
CREATE OR REPLACE DIRECTORY BACKUP_DIR AS '/tmp/backup';
GRANT READ, WRITE ON DIRECTORY BACKUP_DIR TO ${APP_USER};
GRANT READ, WRITE ON DIRECTORY BACKUP_DIR TO PUBLIC;
EXIT;
EOF

# Verify directory object exists
echo "Verifying directory object..."
docker exec oracle-db sqlplus -s sys/${ORACLE_PWD}@XEPDB1 as sysdba <<EOF
SELECT directory_name, directory_path FROM dba_directories WHERE directory_name = 'BACKUP_DIR';
EXIT;
EOF

# Create backup using expdp (Data Pump Export)
echo "Starting export..."
docker exec oracle-db bash -c "
expdp ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1 \
    SCHEMAS=${APP_USER} \
    DIRECTORY=BACKUP_DIR \
    DUMPFILE=${BACKUP_FILE} \
    LOGFILE=${LOG_FILE} \
    COMPRESSION=ALL
"

# Copy backup files from container to host
echo "Copying backup files to host..."
docker cp oracle-db:/tmp/backup/${BACKUP_FILE} "${BACKUP_DIR}/"
docker cp oracle-db:/tmp/backup/${LOG_FILE} "${BACKUP_DIR}/"

# Clean up files from container
docker exec oracle-db rm -f /tmp/backup/${BACKUP_FILE}
docker exec oracle-db rm -f /tmp/backup/${LOG_FILE}

echo "Backup completed successfully!"
echo "Files saved to: ${BACKUP_DIR}/"
echo "- ${BACKUP_FILE}"
echo "- ${LOG_FILE}"

# Optional: Remove old backups (keep last N days)
RETENTION_DAYS=${BACKUP_RETENTION_DAYS:-7}
find "$BACKUP_DIR" -name "oracle_backup_*.dmp" -mtime +${RETENTION_DAYS} -delete
find "$BACKUP_DIR" -name "oracle_backup_*.log" -mtime +${RETENTION_DAYS} -delete

echo "Old backups cleaned up (kept last ${RETENTION_DAYS} days)"
