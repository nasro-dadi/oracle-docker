#!/bin/bash

# Oracle Database Health Check Script
# This script performs comprehensive health checks

set -e

# Load environment variables
source .env

echo "=== Oracle Database Health Check ==="
echo "Date: $(date)"
echo ""

# Check container status
echo "1. Container Status:"
docker compose ps oracle-db

# Check database connectivity
echo ""
echo "2. Database Connectivity:"
if docker exec oracle-db sqlplus -s system/${ORACLE_PWD}@//localhost:1521/XE <<< "SELECT 'Database Connected' FROM dual;" > /dev/null 2>&1; then
    echo "✅ Database connection: OK"
else
    echo "❌ Database connection: FAILED"
    exit 1
fi

# Check application user
echo ""
echo "3. Application User Status:"
if docker exec oracle-db sqlplus -s ${APP_USER}/${APP_USER_PASSWORD}@//localhost:1521/XEPDB1 <<< "SELECT 'User Connected' FROM dual;" > /dev/null 2>&1; then
    echo "✅ Application user: OK"
else
    echo "❌ Application user: FAILED"
fi

# Check database version
echo ""
echo "4. Database Version:"
docker exec oracle-db sqlplus -s system/${ORACLE_PWD}@//localhost:1521/XE <<< "SELECT banner FROM v\$version WHERE banner LIKE '%Oracle%';"

# Check tablespace usage
echo ""
echo "5. Tablespace Usage:"
docker exec oracle-db sqlplus -s system/${ORACLE_PWD}@//localhost:1521/XE <<< "
SET PAGESIZE 50
COL tablespace_name FORMAT A15
COL total_mb FORMAT 999,999
COL used_mb FORMAT 999,999
COL free_mb FORMAT 999,999
COL pct_used FORMAT 999

SELECT 
    tablespace_name,
    ROUND(SUM(bytes)/1024/1024) as total_mb,
    ROUND(SUM(bytes - NVL(free_bytes,0))/1024/1024) as used_mb,
    ROUND(SUM(NVL(free_bytes,0))/1024/1024) as free_mb,
    ROUND((SUM(bytes - NVL(free_bytes,0))/SUM(bytes))*100) as pct_used
FROM (
    SELECT tablespace_name, bytes, 0 as free_bytes FROM dba_data_files
    UNION ALL
    SELECT tablespace_name, 0, bytes FROM dba_free_space
) GROUP BY tablespace_name ORDER BY tablespace_name;
"

echo ""
echo "=== Health Check Complete ==="
