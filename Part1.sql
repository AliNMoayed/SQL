-- ==========================================
-- Drop tables if they already exist
-- ==========================================

DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS inventory CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS warehouses CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS suppliers CASCADE;
DROP TABLE IF EXISTS categories CASCADE;


-- ==========================================
-- Categories
-- ==========================================

CREATE TABLE categories
(
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);


-- ==========================================
-- Suppliers
-- ==========================================

CREATE TABLE suppliers
(
    supplier_id SERIAL PRIMARY KEY,
    supplier_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100) UNIQUE
);


-- ==========================================
-- Products
-- ==========================================

CREATE TABLE products
(
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,

    category_id INTEGER NOT NULL,
    supplier_id INTEGER NOT NULL,

    unit_price NUMERIC(12,2) NOT NULL,

    CONSTRAINT chk_product_price
        CHECK (unit_price > 0),

    CONSTRAINT fk_products_category
        FOREIGN KEY (category_id)
        REFERENCES categories(category_id),

    CONSTRAINT fk_products_supplier
        FOREIGN KEY (supplier_id)
        REFERENCES suppliers(supplier_id)
);


-- ==========================================
-- Warehouses
-- ==========================================

CREATE TABLE warehouses
(
    warehouse_id SERIAL PRIMARY KEY,
    warehouse_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL
);


-- ==========================================
-- Inventory
-- ==========================================

CREATE TABLE inventory
(
    warehouse_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,

    quantity INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT pk_inventory
        PRIMARY KEY (warehouse_id, product_id),

    CONSTRAINT chk_inventory_quantity
        CHECK (quantity >= 0),

    CONSTRAINT fk_inventory_warehouse
        FOREIGN KEY (warehouse_id)
        REFERENCES warehouses(warehouse_id),

    CONSTRAINT fk_inventory_product
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);


-- ==========================================
-- Customers
-- ==========================================

CREATE TABLE customers
(
    customer_id SERIAL PRIMARY KEY,

    customer_name VARCHAR(150) NOT NULL,

    phone VARCHAR(20) UNIQUE,

    email VARCHAR(100) UNIQUE
);


-- ==========================================
-- Orders
-- ==========================================

CREATE TABLE orders
(
    order_id SERIAL PRIMARY KEY,

    customer_id INTEGER NOT NULL,

    order_date DATE NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);


-- ==========================================
-- Order Items
-- ==========================================

CREATE TABLE order_items
(
    order_item_id SERIAL PRIMARY KEY,

    order_id INTEGER NOT NULL,

    product_id INTEGER NOT NULL,

    quantity INTEGER NOT NULL,

    unit_price NUMERIC(12,2) NOT NULL,

    CONSTRAINT chk_order_item_quantity
        CHECK (quantity > 0),

    CONSTRAINT chk_order_item_price
        CHECK (unit_price > 0),

    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_order_items_product
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);