#!/bin/bash

# Oracle Database Restore Script
# This script restores a logical backup using Oracle Data Pump (impdp)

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

echo "Starting Oracle database restore..."
echo "Backup file: $BACKUP_FILE"

# Copy backup file to container
echo "Copying backup file to container..."
docker exec oracle-db mkdir -p /tmp/backup
docker cp "${BACKUP_DIR}/${BACKUP_FILE}" oracle-db:/tmp/backup/

# Create directory object if it doesn't exist
docker exec oracle-db sqlplus -s sys/${ORACLE_PWD}@XEPDB1 as sysdba <<EOF
CREATE OR REPLACE DIRECTORY BACKUP_DIR AS '/tmp/backup';
EXIT;
EOF

# Warning prompt
echo "WARNING: This will drop and recreate the user '${APP_USER}' and all their data!"
read -p "Are you sure you want to continue? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "Restore cancelled."
    exit 0
fi

# Drop and recreate user (to ensure clean restore)
echo "Recreating user ${APP_USER}..."
docker exec oracle-db sqlplus -s sys/${ORACLE_PWD}@XEPDB1 as sysdba <<EOF
DROP USER ${APP_USER} CASCADE;
CREATE USER ${APP_USER} IDENTIFIED BY ${APP_USER_PASSWORD};
GRANT CONNECT, RESOURCE TO ${APP_USER};
GRANT CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE TO ${APP_USER};
ALTER USER ${APP_USER} QUOTA 100M ON USERS;
GRANT READ, WRITE ON DIRECTORY BACKUP_DIR TO ${APP_USER};
EXIT;
EOF

# Restore using impdp (Data Pump Import)
echo "Importing data..."
docker exec oracle-db bash -c "
impdp ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1 \
    SCHEMAS=${APP_USER} \
    DIRECTORY=BACKUP_DIR \
    DUMPFILE=${BACKUP_FILE} \
    LOGFILE=restore_$(date +%Y%m%d_%H%M%S).log
"

# Clean up backup file from container
docker exec oracle-db rm -f /tmp/backup/${BACKUP_FILE}

echo "Restore completed successfully!"
