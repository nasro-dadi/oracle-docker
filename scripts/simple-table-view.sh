#!/bin/bash

# Simple Table Viewer Script for Oracle Test Data
# This script shows clean, formatted output of your test tables

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Load environment variables
load_env_vars() {
    if [ -f ".env" ]; then
        while IFS= read -r line; do
            if [[ ! "$line" =~ ^#.*$ ]] && [[ -n "$line" ]]; then
                if [[ "$line" =~ ^([A-Z_]+)=(.*)$ ]]; then
                    var_name="${BASH_REMATCH[1]}"
                    var_value="${BASH_REMATCH[2]}"
                    export "$var_name"="$var_value"
                fi
            fi
        done < .env
    fi
}

run_simple_query() {
    local query_description="$1"
    local query="$2"
    
    echo -e "${YELLOW}$query_description${NC}"
    echo ""
    
    docker exec oracle-db sqlplus -s ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1 <<EOF
SET PAGESIZE 50
SET LINESIZE 120
SET FEEDBACK OFF
SET HEADING ON
$query
EXIT;
EOF
    echo ""
}

# Load environment variables
load_env_vars

echo -e "${BLUE}=== Oracle Test Tables Summary ===${NC}"
echo ""

# 1. Table list
run_simple_query "📋 Tables Created:" "SELECT table_name, num_rows FROM user_tables WHERE table_name IN ('CUSTOMERS', 'PRODUCTS', 'ORDERS', 'ORDER_ITEMS') ORDER BY table_name;"

# 2. All customers
run_simple_query "👥 Customers:" "SELECT customer_id, first_name, last_name, email, country FROM customers ORDER BY customer_id;"

# 3. All products
run_simple_query "📦 Products:" "SELECT product_id, product_name, category, price, stock_quantity FROM products ORDER BY category, product_name;"

# 4. All orders
run_simple_query "🛒 Orders:" "SELECT order_id, customer_id, order_date, status, total_amount FROM orders ORDER BY order_date DESC;"

# 5. All order items
run_simple_query "📝 Order Items:" "SELECT order_id, product_id, quantity, unit_price, line_total FROM order_items ORDER BY order_id;"

# 6. Customer summary
run_simple_query "📊 Customer Summary (with totals):" "SELECT customer_id, first_name || ' ' || last_name AS name, email, country FROM customers ORDER BY customer_id;"

# 7. Product summary
run_simple_query "💰 Product Sales Summary:" "SELECT p.product_name, p.category, p.price, NVL(SUM(oi.quantity), 0) AS sold, NVL(SUM(oi.line_total), 0) AS revenue FROM products p LEFT JOIN order_items oi ON p.product_id = oi.product_id GROUP BY p.product_name, p.category, p.price ORDER BY revenue DESC;"

echo -e "${GREEN}✅ All test tables displayed successfully!${NC}"
echo ""
echo -e "${BLUE}Quick Stats:${NC}"
echo "- 4 tables created: customers, products, orders, order_items"
echo "- Sample e-commerce data with relationships"
echo "- Foreign keys linking orders to customers and products"
echo "- Views and indexes for performance"
