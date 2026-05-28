-- =============================================
-- SauceDemo Database Schema
-- Target: PostgreSQL 15+
-- Run this FIRST before validation-checks.sql
-- =============================================
 
-- Users table
CREATE TABLE IF NOT EXISTS users (
    id          SERIAL PRIMARY KEY,
    username    VARCHAR(50) UNIQUE NOT NULL,
    password    VARCHAR(255) NOT NULL,
    is_locked   BOOLEAN DEFAULT FALSE,
    created_at  TIMESTAMP DEFAULT NOW()
);
 
-- Products / Inventory table
CREATE TABLE IF NOT EXISTS products (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    description TEXT,
    price       DECIMAL(10,2) NOT NULL CHECK (price > 0),
    image_url   VARCHAR(500),
    stock_qty   INT DEFAULT 0 CHECK (stock_qty >= 0),
    is_active   BOOLEAN DEFAULT TRUE
);
 
-- Cart items (session-based, not order-bound)
CREATE TABLE IF NOT EXISTS cart_items (
    id          SERIAL PRIMARY KEY,
    user_id     INT REFERENCES users(id) ON DELETE CASCADE,
    product_id  INT REFERENCES products(id) ON DELETE CASCADE,
    quantity    INT DEFAULT 1 CHECK (quantity > 0),
    added_at    TIMESTAMP DEFAULT NOW(),
    UNIQUE(user_id, product_id)
);
 
-- Orders (created at checkout)
CREATE TABLE IF NOT EXISTS orders (
    id              SERIAL PRIMARY KEY,
    user_id         INT REFERENCES users(id),
    first_name      VARCHAR(100) NOT NULL,
    last_name       VARCHAR(100) NOT NULL,
    postal_code     VARCHAR(20) NOT NULL,
    item_total      DECIMAL(10,2) NOT NULL,
    tax             DECIMAL(10,2) NOT NULL,
    total           DECIMAL(10,2) NOT NULL,
    status          VARCHAR(20) DEFAULT 'pending'
                    CHECK (status IN ('pending', 'processing', 'complete', 'cancelled')),
    created_at      TIMESTAMP DEFAULT NOW()
);
 
-- Order line items (snapshot of products at purchase time)
CREATE TABLE IF NOT EXISTS order_items (
    id          SERIAL PRIMARY KEY,
    order_id    INT REFERENCES orders(id) ON DELETE CASCADE,
    product_id  INT REFERENCES products(id),
    quantity    INT NOT NULL CHECK (quantity > 0),
    unit_price  DECIMAL(10,2) NOT NULL CHECK (unit_price > 0),
    line_total  DECIMAL(10,2) GENERATED ALWAYS AS (quantity * unit_price) STORED
);
 
-- Indexes for common queries
CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_cart_items_user_id ON cart_items(user_id);
CREATE INDEX IF NOT EXISTS idx_products_active ON products(is_active);
 
-- =============================================
-- Sample seed data (optional, for testing)
-- =============================================
 
-- Insert test users
INSERT INTO users (username, password, is_locked) VALUES
    ('standard_user', 'secret_sauce', FALSE),
    ('locked_out_user', 'secret_sauce', TRUE),
    ('problem_user', 'secret_sauce', FALSE),
    ('performance_glitch_user', 'secret_sauce', FALSE)
ON CONFLICT (username) DO NOTHING;
 
-- Insert sample products
INSERT INTO products (name, description, price, image_url, stock_qty) VALUES
    ('Sauce Labs Backpack', 'Carry all the things with this sleek backpack.', 29.99, '/img/backpack.jpg', 25),
    ('Sauce Labs Bike Light', 'A red light for your bike.', 9.99, '/img/bike-light.jpg', 40),
    ('Sauce Labs Bolt T-Shirt', 'Get your testing superhero t-shirt.', 15.99, '/img/bolt-shirt.jpg', 60),
    ('Sauce Labs Fleece Jacket', 'Keep warm with this fleece jacket.', 49.99, '/img/fleece.jpg', 15),
    ('Sauce Labs Onesie', 'Rib snap infant onesie.', 7.99, '/img/onesie.jpg', 50),
    ('Test.allTheThings() T-Shirt', 'This classic t-shirt.', 15.99, '/img/tshirt.jpg', 35)
ON CONFLICT DO NOTHING;
 