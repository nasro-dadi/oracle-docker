#!/bin/bash

# Oracle Docker Management Script
# This script provides easy management of Oracle Docker setup

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
load_env_vars() {
    if [ -f ".env" ]; then
        # Read .env file line by line to avoid command substitution issues
        while IFS= read -r line; do
            # Skip comments and empty lines
            if [[ ! "$line" =~ ^#.*$ ]] && [[ -n "$line" ]]; then
                # Extract variable name and value
                if [[ "$line" =~ ^([A-Z_]+)=(.*)$ ]]; then
                    var_name="${BASH_REMATCH[1]}"
                    var_value="${BASH_REMATCH[2]}"
                    # Export the variable
                    export "$var_name"="$var_value"
                fi
            fi
        done < .env
    fi
}

show_help() {
    echo -e "${BLUE}Oracle Docker Management Script${NC}"
    echo ""
    echo "Usage: $0 [COMMAND]"
    echo ""
    echo "Commands:"
    echo "  start              Start Oracle and backup scheduler"
    echo "  stop               Stop all services"
    echo "  restart            Restart all services"
    echo "  status             Show service status"
    echo "  logs               Show Oracle logs"
    echo "  backup-logs        Show backup scheduler logs"
    echo "  backup-config      Show backup configuration"
    echo "  backup-now         Run manual backup"
    echo "  health-check       Run database health check"
    echo "  performance        Show performance metrics"
    echo "  connect            Connect to Oracle as SYS"
    echo "  connect-app        Connect to Oracle as application user"
    echo "  list-backups       List available backups"
    echo "  clean-old-backups  Remove backups older than 7 days"
    echo "  init-test-data     Initialize database with 4 test tables and sample data"
    echo "  test-queries       Run sample queries on test data"
    echo "  view-tables        View test table structures and data"
    echo "  connection-info    Show database connection information"
    echo ""
}

start_services() {
    echo -e "${GREEN}Starting Oracle Database and Backup Scheduler...${NC}"
    docker compose up -d
    echo -e "${GREEN}Services started successfully!${NC}"
    echo "- Oracle Database will be available on port 1521"
    echo "- Automated backups scheduled daily at 2:00 AM"
}

stop_services() {
    echo -e "${YELLOW}Stopping all services...${NC}"
    docker compose down
    echo -e "${GREEN}Services stopped successfully!${NC}"
}

restart_services() {
    echo -e "${YELLOW}Restarting all services...${NC}"
    docker compose down
    docker compose up -d
    echo -e "${GREEN}Services restarted successfully!${NC}"
}

show_status() {
    echo -e "${BLUE}=== Service Status ===${NC}"
    docker compose ps
    
    echo -e "\n${BLUE}=== Container Health ===${NC}"
    if docker exec oracle-db echo "Oracle DB accessible" > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Oracle Database: Running${NC}"
    else
        echo -e "${RED}❌ Oracle Database: Not accessible${NC}"
    fi
    
    if docker exec oracle-backup-cron echo "Backup scheduler accessible" > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Backup Scheduler: Running${NC}"
    else
        echo -e "${RED}❌ Backup Scheduler: Not accessible${NC}"
    fi
    
    # Show backup configuration
    load_env_vars
    echo -e "\n${BLUE}=== Backup Configuration ===${NC}"
    echo "Schedule: ${BACKUP_SCHEDULE:-0 2 * * *} (cron format)"
    echo "Retention: ${BACKUP_RETENTION_DAYS:-7} days"
    
    # Explain the schedule
    case "${BACKUP_SCHEDULE:-0 2 * * *}" in
        "0 2 * * *") echo "→ Daily at 2:00 AM UTC" ;;
        "0 */6 * * *") echo "→ Every 6 hours" ;;
        "0 2 * * 0") echo "→ Weekly on Sunday at 2:00 AM UTC" ;;
        "0 2,14 * * *") echo "→ Twice daily at 2:00 AM and 2:00 PM UTC" ;;
        *) echo "→ Custom schedule" ;;
    esac
}

show_logs() {
    echo -e "${BLUE}=== Oracle Database Logs ===${NC}"
    docker compose logs -f oracle-db
}

show_backup_logs() {
    echo -e "${BLUE}=== Backup Scheduler Logs ===${NC}"
    docker compose logs backup-cron
    
    if [ -f "./backups/cron.log" ]; then
        echo -e "\n${BLUE}=== Cron Backup Log ===${NC}"
        tail -20 ./backups/cron.log
    fi
}

show_backup_config() {
    echo -e "${BLUE}=== Backup Configuration ===${NC}"
    
    # Load environment variables
    load_env_vars
    
    # Display current configuration
    echo "Schedule: ${BACKUP_SCHEDULE:-0 2 * * *}"
    echo "Retention: ${BACKUP_RETENTION_DAYS:-7} days"
    echo ""
    
    # Explain the schedule
    schedule="${BACKUP_SCHEDULE:-0 2 * * *}"
    case "$schedule" in
        "0 2 * * *")
            echo "Explanation: Daily backups at 2:00 AM"
            ;;
        "0 1 * * 0")
            echo "Explanation: Weekly backups on Sunday at 1:00 AM"
            ;;
        "0 3 1 * *")
            echo "Explanation: Monthly backups on the 1st at 3:00 AM"
            ;;
        *)
            echo "Explanation: Custom schedule - $schedule"
            echo "Format: minute hour day month day-of-week"
            ;;
    esac
    
    echo ""
    echo -e "${GREEN}To change configuration:${NC}"
    echo "1. Edit the .env file"
    echo "2. Run: $0 restart"
}

run_backup() {
    echo -e "${GREEN}Running manual backup...${NC}"
    docker exec oracle-backup-cron /scripts/container-backup.sh
    echo -e "${GREEN}Manual backup completed!${NC}"
}

run_health_check() {
    echo -e "${BLUE}Running health check...${NC}"
    ./scripts/health-check.sh
}

run_performance() {
    echo -e "${BLUE}Running performance monitor...${NC}"
    ./scripts/performance-monitor.sh
}

connect_sys() {
    load_env_vars
    echo -e "${GREEN}Connecting to Oracle as SYS user...${NC}"
    docker exec -it oracle-db sqlplus sys/${ORACLE_PWD}@XEPDB1 as sysdba
}

connect_app() {
    load_env_vars
    echo -e "${GREEN}Connecting to Oracle as application user...${NC}"
    docker exec -it oracle-db sqlplus ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1
}

list_backups() {
    echo -e "${BLUE}=== Available Backups ===${NC}"
    ls -la ./backups/*.dmp 2>/dev/null || echo "No backup files found"
    
    echo -e "\n${BLUE}=== Backup Summary ===${NC}"
    backup_count=$(ls ./backups/*.dmp 2>/dev/null | wc -l)
    echo "Total backups: $backup_count"
    
    if [ $backup_count -gt 0 ]; then
        latest_backup=$(ls -t ./backups/*.dmp 2>/dev/null | head -1)
        echo "Latest backup: $(basename $latest_backup)"
        echo "Size: $(du -h $latest_backup | cut -f1)"
    fi
}

clean_old_backups() {
    echo -e "${YELLOW}Cleaning old backups (older than 7 days)...${NC}"
    deleted_count=0
    
    for file in ./backups/oracle_backup_*.dmp; do
        if [ -f "$file" ] && find "$file" -mtime +7 | grep -q .; then
            echo "Deleting: $(basename $file)"
            rm "$file"
            ((deleted_count++))
        fi
    done
    
    for file in ./backups/export_*.log; do
        if [ -f "$file" ] && find "$file" -mtime +7 | grep -q .; then
            echo "Deleting: $(basename $file)"
            rm "$file"
            ((deleted_count++))
        fi
    done
    
    echo -e "${GREEN}Cleaned up $deleted_count old backup files${NC}"
}

init_test_data() {
    echo -e "${GREEN}Initializing test data (4 tables with sample data)...${NC}"
    
    # Check if Oracle is running
    if ! docker exec oracle-db echo "Oracle DB accessible" > /dev/null 2>&1; then
        echo -e "${RED}❌ Oracle Database is not running. Please start it first with: $0 start${NC}"
        return 1
    fi
    
    load_env_vars
    
    echo "Creating tables: customers, products, orders, order_items"
    echo "Inserting sample data..."
    
    # Execute the test data script
    docker exec -i oracle-db sqlplus ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1 < ./db-init/02_test_data.sql
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Test data initialized successfully!${NC}"
        echo ""
        echo -e "${BLUE}Created:${NC}"
        echo "- 4 tables: customers, products, orders, order_items"
        echo "- 4 sequences for auto-incrementing IDs"
        echo "- 2 views for reporting: customer_order_summary, product_sales_summary"
        echo "- 8 indexes for better performance"
        echo "- 28 test records across all tables"
        echo ""
        echo -e "${YELLOW}Run test queries with: $0 test-queries${NC}"
    else
        echo -e "${RED}❌ Failed to initialize test data${NC}"
        return 1
    fi
}

run_test_queries() {
    echo -e "${GREEN}Running test queries on the database...${NC}"
    
    # Check if Oracle is running
    if ! docker exec oracle-db echo "Oracle DB accessible" > /dev/null 2>&1; then
        echo -e "${RED}❌ Oracle Database is not running. Please start it first with: $0 start${NC}"
        return 1
    fi
    
    # Run the test queries script
    ./scripts/test-queries.sh
}

view_test_tables() {
    echo -e "${GREEN}Viewing test table structures and data...${NC}"
    
    # Check if Oracle is running
    if ! docker exec oracle-db echo "Oracle DB accessible" > /dev/null 2>&1; then
        echo -e "${RED}❌ Oracle Database is not running. Please start it first with: $0 start${NC}"
        return 1
    fi
    
    load_env_vars
    
    echo "Connecting to Oracle and showing table information..."
    echo ""
    
    # Execute the view tables script
    docker exec -i oracle-db sqlplus -s ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1 < ./scripts/view-test-tables.sql
}

show_connection_info() {
    echo -e "${BLUE}=== Oracle Database Connection Information ===${NC}"
    echo ""
    
    # Load environment variables
    load_env_vars
    
    # Check if Oracle is running
    if docker exec oracle-db echo "Oracle DB accessible" > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Oracle Database Status: Running${NC}"
    else
        echo -e "${RED}❌ Oracle Database Status: Not Running${NC}"
        echo -e "${YELLOW}Start with: $0 start${NC}"
        echo ""
    fi
    
    echo -e "${BLUE}Connection Details:${NC}"
    echo "Host: localhost"
    echo "Port: 1521"
    echo "Service Name: XEPDB1"
    echo "SID: XE"
    echo ""
    
    echo -e "${BLUE}User Accounts:${NC}"
    echo "SYS User (Admin):"
    echo "  Username: SYS"
    echo "  Password: ${ORACLE_PWD}"
    echo "  Role: SYSDBA"
    echo "  Connect: $0 connect"
    echo ""
    echo "Application User:"
    echo "  Username: ${APP_USER}"
    echo "  Password: ${APP_USER_PASSWORD}"
    echo "  Database: XEPDB1"
    echo "  Connect: $0 connect-app"
    echo ""
    
    echo -e "${BLUE}Connection Strings:${NC}"
    echo "JDBC URL: jdbc:oracle:thin:@localhost:1521:XEPDB1"
    echo "Easy Connect: localhost:1521/XEPDB1"
    echo "SQL*Plus: ${APP_USER}/${APP_USER_PASSWORD}@localhost:1521/XEPDB1"
    echo ""
    
    echo -e "${BLUE}External Client Commands:${NC}"
    echo "Docker SQL*Plus (SYS): docker exec -it oracle-db sqlplus sys/${ORACLE_PWD}@XEPDB1 as sysdba"
    echo "Docker SQL*Plus (App): docker exec -it oracle-db sqlplus ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1"
    echo ""
    
    if command -v sqlplus > /dev/null 2>&1; then
        echo "Host SQL*Plus (SYS): sqlplus sys/${ORACLE_PWD}@localhost:1521/XEPDB1 as sysdba"
        echo "Host SQL*Plus (App): sqlplus ${APP_USER}/${APP_USER_PASSWORD}@localhost:1521/XEPDB1"
    else
        echo -e "${YELLOW}Note: SQL*Plus not installed on host. Use Docker commands above.${NC}"
    fi
    
    echo ""
    echo -e "${BLUE}Quick Actions:${NC}"
    echo "• Initialize test data: $0 init-test-data"
    echo "• Run test queries: $0 test-queries"
    echo "• View full connection guide: cat CONNECTION_GUIDE.md"
}

# Main script logic
case "${1:-}" in
    start)
        start_services
        ;;
    stop)
        stop_services
        ;;
    restart)
        restart_services
        ;;
    status)
        show_status
        ;;
    logs)
        show_logs
        ;;
    backup-logs)
        show_backup_logs
        ;;
    backup-config)
        show_backup_config
        ;;
    backup-now)
        run_backup
        ;;
    health-check)
        run_health_check
        ;;
    performance)
        run_performance
        ;;
    connect)
        connect_sys
        ;;
    connect-app)
        connect_app
        ;;
    list-backups)
        list_backups
        ;;
    clean-old-backups)
        clean_old_backups
        ;;
    init-test-data)
        init_test_data
        ;;
    test-queries)
        run_test_queries
        ;;
    view-tables)
        view_test_tables
        ;;
    connection-info)
        show_connection_info
        ;;
    help|--help|-h)
        show_help
        ;;
    "")
        show_help
        ;;
    *)
        echo -e "${RED}Error: Unknown command '$1'${NC}"
        echo ""
        show_help
        exit 1
        ;;
esac
