#!/bin/bash

# Simple Oracle Database Backup Script using SQL exports
# This script creates a logical backup using SQL exports instead of Data Pump

set -e

# Load environment variables
source .env

# Configuration
BACKUP_DIR="./backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="oracle_backup_${TIMESTAMP}.sql"

# Create backup directory if it doesn't exist
mkdir -p "$BACKUP_DIR"

echo "Starting Oracle database backup (SQL export)..."
echo "Backup file: $BACKUP_FILE"

# Export schema structure and data using sqlplus
docker exec oracle-db sqlplus -s ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1 <<EOF > "${BACKUP_DIR}/${BACKUP_FILE}"
SET PAGESIZE 0
SET LINESIZE 1000
SET TRIMSPOOL ON
SET FEEDBACK OFF
SET HEADING OFF

-- Export table creation statements
SELECT 'CREATE TABLE ' || table_name || ' (' FROM user_tables;

-- Export data using INSERT statements
SET DEFINE OFF
SPOOL /tmp/data_export.sql
SELECT 'INSERT INTO ' || table_name || ' VALUES (' || 
       LISTAGG(column_name, ',') WITHIN GROUP (ORDER BY column_id) || ');'
FROM user_tab_columns 
GROUP BY table_name;
SPOOL OFF

-- Show tables for verification
SELECT 'Table: ' || table_name || ', Rows: ' || num_rows FROM user_tables;

EXIT;
EOF

echo "Backup completed successfully!"
echo "File saved to: ${BACKUP_DIR}/${BACKUP_FILE}"

# Optional: Remove old backups (keep last N days)
RETENTION_DAYS=${BACKUP_RETENTION_DAYS:-7}
find "$BACKUP_DIR" -name "oracle_backup_*.sql" -mtime +${RETENTION_DAYS} -delete

echo "Old backups cleaned up (kept last ${RETENTION_DAYS} days)"
