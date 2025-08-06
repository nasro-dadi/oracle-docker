#!/bin/bash

# Oracle Database Restore Script using Oracle Import (imp) utility

set -e

# Check if backup file is provided
if [ $# -eq 0 ]; then
    echo "Usage: $0 <backup_file.dmp>"
    echo "Available backups:"
    ls -la ./backups/*.dmp 2>/dev/null || echo "No backup files found in ./backups/"
    exit 1
fi

BACKUP_FILE="$1"
BACKUP_DIR="./backups"

# Check if backup file exists
if [ ! -f "${BACKUP_DIR}/${BACKUP_FILE}" ]; then
    echo "Error: Backup file '${BACKUP_DIR}/${BACKUP_FILE}' not found!"
    exit 1
fi

# Load environment variables
source .env

echo "Starting Oracle database restore using classic imp utility..."
echo "Backup file: $BACKUP_FILE"

# Copy backup file to container
echo "Copying backup file to container..."
docker cp "${BACKUP_DIR}/${BACKUP_FILE}" oracle-db:/tmp/

# Warning prompt
echo "WARNING: This will overwrite existing data for user '${APP_USER}'!"
read -p "Are you sure you want to continue? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "Restore cancelled."
    exit 0
fi

# Import using imp utility
echo "Importing data..."
docker exec oracle-db bash -c "
imp ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1 \
    file=/tmp/${BACKUP_FILE} \
    fromuser=${APP_USER} \
    touser=${APP_USER} \
    log=/tmp/import_$(date +%Y%m%d_%H%M%S).log \
    ignore=y
"

# Clean up backup file from container
docker exec oracle-db rm -f /tmp/${BACKUP_FILE}

echo "Restore completed successfully!"
