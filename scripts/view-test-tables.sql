-- SQL Commands to View and Explore Test Tables
-- Run these commands after connecting to Oracle as the application user

-- ===========================================
-- 1. LIST ALL TABLES CREATED
-- ===========================================

-- Show all tables owned by current user
SELECT
    table_name,
    num_rows,
    last_analyzed
FROM user_tables
ORDER BY table_name;

-- Show table details with comments
SELECT
    table_name,
    tablespace_name,
    status,
    num_rows
FROM user_tables
WHERE
    table_name IN (
        'CUSTOMERS',
        'PRODUCTS',
        'ORDERS',
        'ORDER_ITEMS'
    );

-- ===========================================
-- 2. VIEW TABLE STRUCTURES
-- ===========================================

-- Describe all test tables
DESC customers;

DESC products;

DESC orders;

DESC order_items;

-- Get column information for all test tables
SELECT
    table_name,
    column_name,
    data_type,
    data_length,
    nullable,
    data_default
FROM user_tab_columns
WHERE
    table_name IN (
        'CUSTOMERS',
        'PRODUCTS',
        'ORDERS',
        'ORDER_ITEMS'
    )
ORDER BY table_name, column_id;

-- ===========================================
-- 3. VIEW ALL DATA FROM EACH TABLE
-- ===========================================

-- View all customers
SELECT * FROM customers ORDER BY customer_id;

-- View all products
SELECT * FROM products ORDER BY category, product_name;

-- View all orders
SELECT * FROM orders ORDER BY order_date DESC;

-- View all order items
SELECT * FROM order_items ORDER BY order_id, order_item_id;

-- ===========================================
-- 4. VIEW TABLE RELATIONSHIPS (FOREIGN KEYS)
-- ===========================================

-- Show foreign key constraints
SELECT
    constraint_name,
    table_name,
    column_name,
    r_constraint_name,
    delete_rule
FROM
    user_cons_columns ucc
    JOIN user_constraints uc ON ucc.constraint_name = uc.constraint_name
WHERE
    uc.constraint_type = 'R'
    AND ucc.table_name IN (
        'CUSTOMERS',
        'PRODUCTS',
        'ORDERS',
        'ORDER_ITEMS'
    );

-- ===========================================
-- 5. VIEW SEQUENCES CREATED
-- ===========================================

-- Show all sequences
SELECT
    sequence_name,
    min_value,
    max_value,
    increment_by,
    last_number
FROM user_sequences
WHERE
    sequence_name LIKE '%_SEQ';

-- ===========================================
-- 6. VIEW INDEXES CREATED
-- ===========================================

-- Show all indexes on test tables
SELECT
    index_name,
    table_name,
    column_name,
    column_position
FROM user_ind_columns
WHERE
    table_name IN (
        'CUSTOMERS',
        'PRODUCTS',
        'ORDERS',
        'ORDER_ITEMS'
    )
ORDER BY
    table_name,
    index_name,
    column_position;

-- ===========================================
-- 7. VIEW CREATED VIEWS
-- ===========================================

-- Show views created for testing
SELECT view_name, text_length
FROM user_views
WHERE
    view_name IN (
        'CUSTOMER_ORDER_SUMMARY',
        'PRODUCT_SALES_SUMMARY'
    );

-- View the actual view definitions
SELECT view_name, text
FROM user_views
WHERE
    view_name IN (
        'CUSTOMER_ORDER_SUMMARY',
        'PRODUCT_SALES_SUMMARY'
    );

-- ===========================================
-- 8. QUICK DATA SUMMARY
-- ===========================================

-- Count records in each table
SELECT 'customers' AS table_name, COUNT(*) AS record_count
FROM customers
UNION ALL
SELECT 'products', COUNT(*)
FROM products
UNION ALL
SELECT 'orders', COUNT(*)
FROM orders
UNION ALL
SELECT 'order_items', COUNT(*)
FROM order_items;

-- ===========================================
-- 9. VIEW SAMPLE DATA WITH JOINS
-- ===========================================

-- Customers with their order count
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    c.country,
    COUNT(o.order_id) AS total_orders,
    NVL (SUM(o.total_amount), 0) AS total_spent
FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.country
ORDER BY total_spent DESC;

-- Products with sales information
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.price,
    p.stock_quantity,
    NVL (SUM(oi.quantity), 0) AS total_sold,
    NVL (SUM(oi.line_total), 0) AS total_revenue
FROM products p
    LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category,
    p.price,
    p.stock_quantity
ORDER BY total_revenue DESC;

-- Orders with customer and item details
SELECT
    o.order_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    o.status,
    o.total_amount,
    COUNT(oi.order_item_id) AS item_count
FROM
    orders o
    JOIN customers c ON o.customer_id = c.customer_id
    LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY
    o.order_id,
    c.first_name,
    c.last_name,
    o.order_date,
    o.status,
    o.total_amount
ORDER BY o.order_date DESC;

-- ===========================================
-- 10. VIEW DATA USING THE CREATED VIEWS
-- ===========================================

-- Use customer order summary view
SELECT * FROM customer_order_summary ORDER BY total_spent DESC;

-- Use product sales summary view
SELECT * FROM product_sales_summary ORDER BY total_revenue DESC;

-- ===========================================
-- 11. TABLE SPACE USAGE
-- ===========================================

-- Check table sizes
SELECT
    segment_name AS table_name,
    segment_type,
    bytes / 1024 / 1024 AS size_mb,
    blocks,
    extents
FROM user_segments
WHERE
    segment_name IN (
        'CUSTOMERS',
        'PRODUCTS',
        'ORDERS',
        'ORDER_ITEMS'
    )
ORDER BY bytes DESC;

-- ===========================================
-- 12. CONSTRAINTS SUMMARY
-- ===========================================

-- Show all constraints on test tables
SELECT
    constraint_name,
    table_name,
    constraint_type,
    CASE constraint_type
        WHEN 'P' THEN 'Primary Key'
        WHEN 'R' THEN 'Foreign Key'
        WHEN 'C' THEN 'Check Constraint'
        WHEN 'U' THEN 'Unique'
        ELSE constraint_type
    END AS constraint_description,
    status
FROM user_constraints
WHERE
    table_name IN (
        'CUSTOMERS',
        'PRODUCTS',
        'ORDERS',
        'ORDER_ITEMS'
    )
ORDER BY table_name, constraint_type;