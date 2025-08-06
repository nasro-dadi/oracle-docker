#!/bin/bash

# Oracle Database Performance Monitor
# This script shows key performance metrics

set -e

# Load environment variables
source .env

echo "=== Oracle Database Performance Monitor ==="
echo "Date: $(date)"
echo ""

# Database sessions
echo "1. Active Sessions:"
docker exec oracle-db sqlplus -s system/${ORACLE_PWD}@//localhost:1521/XE <<< "
SET PAGESIZE 20
COL username FORMAT A15
COL program FORMAT A20
COL status FORMAT A10

SELECT username, program, status, COUNT(*) as session_count
FROM v\$session 
WHERE username IS NOT NULL
GROUP BY username, program, status
ORDER BY session_count DESC;
"

# Memory usage
echo ""
echo "2. Memory Usage (SGA):"
docker exec oracle-db sqlplus -s system/${ORACLE_PWD}@//localhost:1521/XE <<< "
SET PAGESIZE 20
COL component FORMAT A25
COL current_size_mb FORMAT 999,999

SELECT component, ROUND(current_size/1024/1024) as current_size_mb
FROM v\$sga_dynamic_components
WHERE current_size > 0
ORDER BY current_size DESC;
"

# Top SQL by executions
echo ""
echo "3. Top SQL Statements (by executions):"
docker exec oracle-db sqlplus -s system/${ORACLE_PWD}@//localhost:1521/XE <<< "
SET PAGESIZE 10
COL sql_text FORMAT A50
COL executions FORMAT 999,999

SELECT SUBSTR(sql_text,1,50) as sql_text, executions
FROM v\$sql
WHERE executions > 0
ORDER BY executions DESC
FETCH FIRST 5 ROWS ONLY;
"

# Database size
echo ""
echo "4. Database Size:"
docker exec oracle-db sqlplus -s system/${ORACLE_PWD}@//localhost:1521/XE <<< "
SELECT ROUND(SUM(bytes)/1024/1024/1024,2) as size_gb
FROM (
    SELECT bytes FROM v\$datafile
    UNION ALL
    SELECT bytes FROM v\$tempfile
    UNION ALL
    SELECT bytes FROM v\$log
);
"

echo ""
echo "=== Performance Monitor Complete ==="
