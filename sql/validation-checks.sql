-- =============================================
-- SauceDemo Validation Checks
-- Run AFTER schema.sql has been executed
-- and test data/orders exist in the database.
--
-- EXPECTED RESULT: All queries return 0 rows.
-- Any rows returned = a bug.
-- =============================================
 
-- =============================================
-- CHECK 1: Order total accuracy
-- Compares the total stored on the order
-- against the sum of its line items.
-- Should return 0 rows.
-- =============================================
SELECT
    o.id          AS order_id,
    o.total       AS recorded_total,
    COALESCE(SUM(oi.line_total), 0) AS computed_total,
    ABS(o.total - COALESCE(SUM(oi.line_total), 0)) AS difference
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.id
GROUP BY o.id, o.total
HAVING ABS(o.total - COALESCE(SUM(oi.line_total), 0)) > 0.01;
 
 
-- =============================================
-- CHECK 2: No negative inventory
-- Products should never have stock below zero.
-- Should return 0 rows.
-- =============================================
SELECT
    p.id,
    p.name,
    p.stock_qty AS current_stock,
    COALESCE(SUM(oi.quantity), 0) AS total_sold,
    (p.stock_qty - COALESCE(SUM(oi.quantity), 0)) AS effective_stock
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.id
GROUP BY p.id, p.name, p.stock_qty
HAVING p.stock_qty < 0
   OR (p.stock_qty - COALESCE(SUM(oi.quantity), 0)) < 0;
 
 
-- =============================================
-- CHECK 3a: Orphaned order items (missing product)
-- Line items that reference a deleted product.
-- Should return 0 rows.
-- =============================================
SELECT
    oi.id AS order_item_id,
    oi.order_id,
    oi.product_id AS missing_product_id
FROM order_items oi
LEFT JOIN products p ON p.id = oi.product_id
WHERE p.id IS NULL;
 
 
-- =============================================
-- CHECK 3b: Orphaned order items (missing order)
-- Line items that reference a deleted order.
-- Should return 0 rows.
-- =============================================
SELECT
    oi.id AS order_item_id,
    oi.order_id AS missing_order_id,
    oi.product_id
FROM order_items oi
LEFT JOIN orders o ON o.id = oi.order_id
WHERE o.id IS NULL;
 
 
-- =============================================
-- CHECK 3c: Cart items referencing deleted products
-- Should return 0 rows.
-- =============================================
SELECT
    ci.id AS cart_item_id,
    ci.user_id,
    ci.product_id AS missing_product_id
FROM cart_items ci
LEFT JOIN products p ON p.id = ci.product_id
WHERE p.id IS NULL;
 
 
-- =============================================
-- CHECK 4: Unit price mismatch
-- Compares the price stored at order time
-- against the current product price.
-- (Only flags if prices never changed.
--  Use with caution after price updates.)
-- =============================================
SELECT
    oi.id AS order_item_id,
    oi.order_id,
    p.name AS product_name,
    oi.unit_price AS price_at_order_time,
    p.price AS current_product_price,
    ABS(oi.unit_price - p.price) AS price_difference
FROM order_items oi
JOIN products p ON p.id = oi.product_id
WHERE ABS(oi.unit_price - p.price) > 0.01
ORDER BY price_difference DESC;
 
 
-- =============================================
-- CHECK 5: Locked users with active orders
-- Locked users should not have pending
-- or processing orders.
-- Should return 0 rows.
-- =============================================
SELECT
    u.id AS user_id,
    u.username,
    u.is_locked,
    o.id AS order_id,
    o.status AS order_status,
    o.created_at
FROM users u
JOIN orders o ON o.user_id = u.id
WHERE u.is_locked = TRUE
  AND o.status IN ('pending', 'processing');
 
 
-- =============================================
-- CHECK 6: Cart not cleared after checkout
-- Users with completed orders should not
-- have leftover items in their cart.
-- Should return 0 rows.
-- =============================================
SELECT
    u.id AS user_id,
    u.username,
    COUNT(DISTINCT o.id) AS completed_orders,
    COUNT(ci.id) AS items_still_in_cart
FROM users u
JOIN orders o ON o.user_id = u.id AND o.status = 'complete'
JOIN cart_items ci ON ci.user_id = u.id
GROUP BY u.id, u.username
HAVING COUNT(ci.id) > 0;
 
 
-- =============================================
-- CHECK 7: Duplicate orders within 60 seconds
-- Same user, same total, very close in time.
-- May indicate double-submit bug.
-- Should return 0 rows.
-- =============================================
SELECT
    o1.id AS first_order,
    o2.id AS second_order,
    o1.user_id,
    o1.total AS order_total,
    EXTRACT(EPOCH FROM (o2.created_at - o1.created_at)) AS seconds_between
FROM orders o1
JOIN orders o2 ON
    o1.user_id = o2.user_id
    AND o1.id < o2.id
    AND ABS(o1.total - o2.total) < 0.01
    AND (o2.created_at - o1.created_at) < INTERVAL '60 seconds';
 
 
-- =============================================
-- CHECK 8: QA Summary Dashboard
-- This one RETURNS data on purpose.
-- Use it for a quick health check.
-- =============================================
SELECT
    (SELECT COUNT(*) FROM orders) AS total_orders,
    (SELECT COUNT(*) FROM orders WHERE status = 'complete') AS completed_orders,
    (SELECT COUNT(*) FROM orders WHERE status = 'pending') AS pending_orders,
    (SELECT COUNT(*) FROM orders WHERE status = 'cancelled') AS cancelled_orders,
    (SELECT COUNT(*) FROM products WHERE stock_qty < 0) AS negative_stock_count,
    (SELECT COUNT(*) FROM order_items oi
     LEFT JOIN products p ON p.id = oi.product_id
     WHERE p.id IS NULL) AS orphaned_items_count,
    (SELECT COUNT(*) FROM users WHERE is_locked = TRUE) AS locked_users_count,
    (SELECT COALESCE(SUM(total), 0) FROM orders WHERE status = 'complete') AS total_revenue,
    (SELECT COUNT(*) FROM cart_items) AS active_cart_items,
    (SELECT COUNT(*) FROM products) AS total_products,
    (SELECT COUNT(*) FROM users) AS total_users;
 