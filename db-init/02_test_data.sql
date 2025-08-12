-- Test Data Setup for Oracle Database
-- This script creates 4 tables with sample data for testing

-- Switch to pluggable database
ALTER SESSION SET CONTAINER = XEPDB1;

-- Connect as the application user
-- Note: This will be executed as the APP_USER from the init script

-- ===========================================
-- 1. CUSTOMERS TABLE
-- ===========================================
CREATE TABLE customers (
    customer_id NUMBER (10) PRIMARY KEY,
    first_name VARCHAR2 (50) NOT NULL,
    last_name VARCHAR2 (50) NOT NULL,
    email VARCHAR2 (100) UNIQUE NOT NULL,
    phone VARCHAR2 (20),
    address VARCHAR2 (200),
    city VARCHAR2 (50),
    country VARCHAR2 (50),
    created_date DATE DEFAULT SYSDATE
);

-- Create sequence for customer_id
CREATE SEQUENCE customers_seq START
WITH
    1 INCREMENT BY 1 NOCACHE;

-- ===========================================
-- 2. PRODUCTS TABLE
-- ===========================================
CREATE TABLE products (
    product_id NUMBER (10) PRIMARY KEY,
    product_name VARCHAR2 (100) NOT NULL,
    category VARCHAR2 (50),
    price NUMBER (10, 2) NOT NULL,
    stock_quantity NUMBER (8) DEFAULT 0,
    description CLOB,
    created_date DATE DEFAULT SYSDATE,
    is_active CHAR(1) DEFAULT 'Y' CHECK (is_active IN ('Y', 'N'))
);

-- Create sequence for product_id
CREATE SEQUENCE products_seq START
WITH
    1 INCREMENT BY 1 NOCACHE;

-- ===========================================
-- 3. ORDERS TABLE
-- ===========================================
CREATE TABLE orders (
    order_id NUMBER (10) PRIMARY KEY,
    customer_id NUMBER (10) NOT NULL,
    order_date DATE DEFAULT SYSDATE,
    status VARCHAR2 (20) DEFAULT 'PENDING' CHECK (
        status IN (
            'PENDING',
            'PROCESSING',
            'SHIPPED',
            'DELIVERED',
            'CANCELLED'
        )
    ),
    total_amount NUMBER (12, 2) NOT NULL,
    shipping_address VARCHAR2 (300),
    notes VARCHAR2 (500),
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
);

-- Create sequence for order_id
CREATE SEQUENCE orders_seq START
WITH
    1000 INCREMENT BY 1 NOCACHE;

-- ===========================================
-- 4. ORDER_ITEMS TABLE
-- ===========================================
CREATE TABLE order_items (
    order_item_id NUMBER (10) PRIMARY KEY,
    order_id NUMBER (10) NOT NULL,
    product_id NUMBER (10) NOT NULL,
    quantity NUMBER (5) NOT NULL,
    unit_price NUMBER (10, 2) NOT NULL,
    line_total NUMBER (12, 2) GENERATED ALWAYS AS (quantity * unit_price),
    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders (order_id),
    CONSTRAINT fk_order_items_product FOREIGN KEY (product_id) REFERENCES products (product_id)
);

-- Create sequence for order_item_id
CREATE SEQUENCE order_items_seq START
WITH
    1 INCREMENT BY 1 NOCACHE;

-- ===========================================
-- INSERT TEST DATA
-- ===========================================

-- Insert test customers
INSERT INTO
    customers (
        customer_id,
        first_name,
        last_name,
        email,
        phone,
        address,
        city,
        country
    )
VALUES (
        customers_seq.NEXTVAL,
        'John',
        'Doe',
        'john.doe@email.com',
        '+1-555-0123',
        '123 Main St',
        'New York',
        'USA'
    );

INSERT INTO
    customers (
        customer_id,
        first_name,
        last_name,
        email,
        phone,
        address,
        city,
        country
    )
VALUES (
        customers_seq.NEXTVAL,
        'Jane',
        'Smith',
        'jane.smith@email.com',
        '+1-555-0124',
        '456 Oak Ave',
        'Los Angeles',
        'USA'
    );

INSERT INTO
    customers (
        customer_id,
        first_name,
        last_name,
        email,
        phone,
        address,
        city,
        country
    )
VALUES (
        customers_seq.NEXTVAL,
        'Ahmed',
        'Hassan',
        'ahmed.hassan@email.com',
        '+20-100-1234567',
        '789 Nile St',
        'Cairo',
        'Egypt'
    );

INSERT INTO
    customers (
        customer_id,
        first_name,
        last_name,
        email,
        phone,
        address,
        city,
        country
    )
VALUES (
        customers_seq.NEXTVAL,
        'Maria',
        'Garcia',
        'maria.garcia@email.com',
        '+34-600-123456',
        '321 Barcelona Rd',
        'Madrid',
        'Spain'
    );

INSERT INTO
    customers (
        customer_id,
        first_name,
        last_name,
        email,
        phone,
        address,
        city,
        country
    )
VALUES (
        customers_seq.NEXTVAL,
        'Chen',
        'Wei',
        'chen.wei@email.com',
        '+86-138-0013-8000',
        '654 Beijing Blvd',
        'Shanghai',
        'China'
    );

-- Insert test products
INSERT INTO
    products (
        product_id,
        product_name,
        category,
        price,
        stock_quantity,
        description
    )
VALUES (
        products_seq.NEXTVAL,
        'Laptop Pro 15"',
        'Electronics',
        1299.99,
        50,
        'High-performance laptop with 16GB RAM and 512GB SSD'
    );

INSERT INTO
    products (
        product_id,
        product_name,
        category,
        price,
        stock_quantity,
        description
    )
VALUES (
        products_seq.NEXTVAL,
        'Wireless Headphones',
        'Electronics',
        199.99,
        100,
        'Noise-cancelling wireless headphones with 30-hour battery life'
    );

INSERT INTO
    products (
        product_id,
        product_name,
        category,
        price,
        stock_quantity,
        description
    )
VALUES (
        products_seq.NEXTVAL,
        'Coffee Maker Deluxe',
        'Home & Kitchen',
        89.99,
        25,
        'Programmable coffee maker with built-in grinder'
    );

INSERT INTO
    products (
        product_id,
        product_name,
        category,
        price,
        stock_quantity,
        description
    )
VALUES (
        products_seq.NEXTVAL,
        'Running Shoes',
        'Sports & Outdoors',
        129.99,
        75,
        'Lightweight running shoes with advanced cushioning technology'
    );

INSERT INTO
    products (
        product_id,
        product_name,
        category,
        price,
        stock_quantity,
        description
    )
VALUES (
        products_seq.NEXTVAL,
        'Smartphone 128GB',
        'Electronics',
        699.99,
        30,
        'Latest smartphone with 128GB storage and triple camera system'
    );

INSERT INTO
    products (
        product_id,
        product_name,
        category,
        price,
        stock_quantity,
        description
    )
VALUES (
        products_seq.NEXTVAL,
        'Office Chair',
        'Furniture',
        249.99,
        20,
        'Ergonomic office chair with lumbar support and adjustable height'
    );

INSERT INTO
    products (
        product_id,
        product_name,
        category,
        price,
        stock_quantity,
        description
    )
VALUES (
        products_seq.NEXTVAL,
        'Water Bottle',
        'Sports & Outdoors',
        24.99,
        200,
        'Insulated stainless steel water bottle, 32oz capacity'
    );

INSERT INTO
    products (
        product_id,
        product_name,
        category,
        price,
        stock_quantity,
        description
    )
VALUES (
        products_seq.NEXTVAL,
        'Cooking Pan Set',
        'Home & Kitchen',
        149.99,
        15,
        'Non-stick cooking pan set with 3 different sizes'
    );

-- Insert test orders
INSERT INTO
    orders (
        order_id,
        customer_id,
        status,
        total_amount,
        shipping_address,
        notes
    )
VALUES (
        orders_seq.NEXTVAL,
        1,
        'DELIVERED',
        1499.98,
        '123 Main St, New York, USA',
        'Express delivery requested'
    );

INSERT INTO
    orders (
        order_id,
        customer_id,
        status,
        total_amount,
        shipping_address,
        notes
    )
VALUES (
        orders_seq.NEXTVAL,
        2,
        'SHIPPED',
        219.98,
        '456 Oak Ave, Los Angeles, USA',
        'Standard shipping'
    );

INSERT INTO
    orders (
        order_id,
        customer_id,
        status,
        total_amount,
        shipping_address,
        notes
    )
VALUES (
        orders_seq.NEXTVAL,
        3,
        'PROCESSING',
        949.97,
        '789 Nile St, Cairo, Egypt',
        'International shipping'
    );

INSERT INTO
    orders (
        order_id,
        customer_id,
        status,
        total_amount,
        shipping_address,
        notes
    )
VALUES (
        orders_seq.NEXTVAL,
        1,
        'PENDING',
        274.98,
        '123 Main St, New York, USA',
        'Gift wrapping requested'
    );

INSERT INTO
    orders (
        order_id,
        customer_id,
        status,
        total_amount,
        shipping_address,
        notes
    )
VALUES (
        orders_seq.NEXTVAL,
        4,
        'DELIVERED',
        89.99,
        '321 Barcelona Rd, Madrid, Spain',
        'Left at door'
    );

-- Insert order items
-- Order 1000 items (John Doe)
INSERT INTO
    order_items (
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price
    )
VALUES (
        order_items_seq.NEXTVAL,
        1000,
        1,
        1,
        1299.99
    );

INSERT INTO
    order_items (
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price
    )
VALUES (
        order_items_seq.NEXTVAL,
        1000,
        2,
        1,
        199.99
    );

-- Order 1001 items (Jane Smith)
INSERT INTO
    order_items (
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price
    )
VALUES (
        order_items_seq.NEXTVAL,
        1001,
        2,
        1,
        199.99
    );

INSERT INTO
    order_items (
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price
    )
VALUES (
        order_items_seq.NEXTVAL,
        1001,
        7,
        1,
        24.99
    );

-- Order 1002 items (Ahmed Hassan)
INSERT INTO
    order_items (
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price
    )
VALUES (
        order_items_seq.NEXTVAL,
        1002,
        5,
        1,
        699.99
    );

INSERT INTO
    order_items (
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price
    )
VALUES (
        order_items_seq.NEXTVAL,
        1002,
        6,
        1,
        249.99
    );

-- Order 1003 items (John Doe - second order)
INSERT INTO
    order_items (
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price
    )
VALUES (
        order_items_seq.NEXTVAL,
        1003,
        4,
        2,
        129.99
    );

INSERT INTO
    order_items (
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price
    )
VALUES (
        order_items_seq.NEXTVAL,
        1003,
        7,
        6,
        24.99
    );

-- Order 1004 items (Maria Garcia)
INSERT INTO
    order_items (
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price
    )
VALUES (
        order_items_seq.NEXTVAL,
        1004,
        3,
        1,
        89.99
    );

-- ===========================================
-- CREATE SOME USEFUL VIEWS FOR TESTING
-- ===========================================

-- View: Customer order summary
CREATE OR REPLACE VIEW customer_order_summary AS
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    c.country,
    COUNT(o.order_id) AS total_orders,
    NVL (SUM(o.total_amount), 0) AS total_spent,
    MAX(o.order_date) AS last_order_date
FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.country;

-- View: Product sales summary
CREATE OR REPLACE VIEW product_sales_summary AS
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
    p.stock_quantity;

-- ===========================================
-- CREATE INDEXES FOR BETTER PERFORMANCE
-- ===========================================
CREATE INDEX idx_customers_email ON customers (email);

CREATE INDEX idx_customers_country ON customers (country);

CREATE INDEX idx_products_category ON products (category);

CREATE INDEX idx_orders_customer_id ON orders (customer_id);

CREATE INDEX idx_orders_status ON orders (status);

CREATE INDEX idx_orders_date ON orders (order_date);

CREATE INDEX idx_order_items_order_id ON order_items (order_id);

CREATE INDEX idx_order_items_product_id ON order_items (product_id);

-- ===========================================
-- COMMIT ALL CHANGES
-- ===========================================
COMMIT;

-- Display summary of created objects
SELECT 'Tables created: 4' AS summary
FROM dual
UNION ALL
SELECT 'Sequences created: 4'
FROM dual
UNION ALL
SELECT 'Views created: 2'
FROM dual
UNION ALL
SELECT 'Indexes created: 8'
FROM dual
UNION ALL
SELECT 'Test records inserted: 28'
FROM dual;

-- Show table counts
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