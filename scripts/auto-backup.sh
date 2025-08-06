#!/bin/bash

# Automated backup script for cron jobs
# This script performs automated backups with proper logging

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/.."

# Log file with timestamp
LOG_FILE="./backups/auto_backup_$(date +%Y%m%d).log"

echo "$(date): Starting automated backup" >> "$LOG_FILE"

# Run backup script and capture output
if ./scripts/backup.sh >> "$LOG_FILE" 2>&1; then
    echo "$(date): Backup completed successfully" >> "$LOG_FILE"
    exit 0
else
    echo "$(date): Backup failed with exit code $?" >> "$LOG_FILE"
    exit 1
fi
