#!/bin/bash

# Test Query Script for Oracle Database
# This script provides sample queries to test the created tables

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

echo -e "${BLUE}=== Oracle Database Test Queries ===${NC}"
echo ""

# Load environment variables
load_env_vars

# Function to run a query
run_query() {
    local query_description="$1"
    local query="$2"
    
    echo -e "${YELLOW}$query_description${NC}"
    echo "Query: $query"
    echo ""
    
    docker exec oracle-db sqlplus -s ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1 <<EOF
SET PAGESIZE 50
SET LINESIZE 150
SET FEEDBACK OFF
SET HEADING ON
$query
EXIT;
EOF
    echo ""
    echo "-----------------------------------"
    echo ""
}

# Test queries
echo "Running test queries on the 4 tables..."
echo ""

# 1. Show all customers
run_query "1. All Customers:" "SELECT customer_id, first_name, last_name, email, country FROM customers ORDER BY customer_id;"

# 2. Show all products with stock info
run_query "2. Products with Stock Information:" "SELECT product_id, product_name, category, price, stock_quantity FROM products ORDER BY category, product_name;"

# 3. Show orders with customer names
run_query "3. Orders with Customer Information:" "SELECT o.order_id, c.first_name || ' ' || c.last_name AS customer_name, o.order_date, o.status, o.total_amount FROM orders o JOIN customers c ON o.customer_id = c.customer_id ORDER BY o.order_date DESC;"

# 4. Show order items with product details
run_query "4. Order Items with Product Details:" "SELECT oi.order_id, p.product_name, oi.quantity, oi.unit_price, oi.line_total FROM order_items oi JOIN products p ON oi.product_id = p.product_id ORDER BY oi.order_id, p.product_name;"

# 5. Customer order summary (using view)
run_query "5. Customer Order Summary:" "SELECT * FROM customer_order_summary ORDER BY total_spent DESC;"

# 6. Product sales summary (using view)
run_query "6. Product Sales Summary:" "SELECT * FROM product_sales_summary ORDER BY total_revenue DESC;"

# 7. Top selling products
run_query "7. Top 3 Best Selling Products:" "SELECT product_name, category, total_sold, total_revenue FROM product_sales_summary WHERE total_sold > 0 ORDER BY total_sold DESC FETCH FIRST 3 ROWS ONLY;"

# 8. Orders by status
run_query "8. Orders Count by Status:" "SELECT status, COUNT(*) as order_count, SUM(total_amount) as total_value FROM orders GROUP BY status ORDER BY order_count DESC;"

echo -e "${GREEN}All test queries completed!${NC}"
echo ""
echo -e "${BLUE}Additional test ideas:${NC}"
echo "- Update product stock quantities"
echo "- Insert new orders and order items"
echo "- Test foreign key constraints"
echo "- Try complex joins between all tables"
echo "- Test the generated column (line_total) in order_items"
