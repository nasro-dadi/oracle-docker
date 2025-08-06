#!/bin/bash

# Oracle Database Backup Script using Oracle Export (exp) utility
# This approach is more compatible with Oracle XE containers

set -e

# Load environment variables
source .env

# Configuration
BACKUP_DIR="./backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="oracle_backup_${TIMESTAMP}.dmp"

# Create backup directory if it doesn't exist
mkdir -p "$BACKUP_DIR"

echo "Starting Oracle database backup using classic exp utility..."
echo "Backup file: $BACKUP_FILE"

# Use the classic exp utility instead of expdp
docker exec oracle-db bash -c "
exp ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1 \
    file=/tmp/${BACKUP_FILE} \
    owner=${APP_USER} \
    log=/tmp/export_${TIMESTAMP}.log \
    compress=y \
    statistics=none
"

# Copy backup file from container to host
echo "Copying backup file to host..."
docker cp oracle-db:/tmp/${BACKUP_FILE} "${BACKUP_DIR}/"
docker cp oracle-db:/tmp/export_${TIMESTAMP}.log "${BACKUP_DIR}/"

# Clean up files from container
docker exec oracle-db rm -f /tmp/${BACKUP_FILE}
docker exec oracle-db rm -f /tmp/export_${TIMESTAMP}.log

echo "Backup completed successfully!"
echo "Files saved to: ${BACKUP_DIR}/"
echo "- ${BACKUP_FILE}"
echo "- export_${TIMESTAMP}.log"

# Optional: Remove old backups (keep last 7 days)
find "$BACKUP_DIR" -name "oracle_backup_*.dmp" -mtime +7 -delete
find "$BACKUP_DIR" -name "export_*.log" -mtime +7 -delete

echo "Old backups cleaned up (kept last 7 days)"
