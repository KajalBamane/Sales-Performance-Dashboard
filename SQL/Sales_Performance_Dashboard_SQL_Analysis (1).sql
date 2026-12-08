
USE sales_performance;

SELECT DATABASE() AS current_database;

SHOW TABLES;

DESCRIBE users;
DESCRIBE products;
DESCRIBE sessions;
DESCRIBE interactions;
DESCRIBE purchases;
DESCRIBE reviews;

-- Check row counts after successful CSV import
SELECT 'users' AS table_name, COUNT(*) AS total_records FROM users
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sessions', COUNT(*) FROM sessions
UNION ALL
SELECT 'interactions', COUNT(*) FROM interactions
UNION ALL
SELECT 'purchases', COUNT(*) FROM purchases
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews;


-- =========================================================
-- 2. SALES PERFORMANCE / KPI ANALYSIS
-- Required confirmed columns: total_amount, order_id, user_id, quantity
-- =========================================================

-- 2.1 Total Revenue
SELECT SUM(total_amount) AS total_revenue
FROM purchases;

-- 2.2 Total Orders
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM purchases;

-- 2.3 Total Customers who placed orders
SELECT COUNT(DISTINCT user_id) AS total_customers
FROM purchases;

-- 2.4 Average Order Value
SELECT
    SUM(total_amount) / NULLIF(COUNT(DISTINCT order_id), 0) AS average_order_value
FROM purchases;

-- 2.5 Total Products Sold (quantity)
SELECT SUM(quantity) AS total_products_sold
FROM purchases;


-- =========================================================
-- 3. TIME-BASED SALES ANALYSIS
-- Required confirmed column: purchases.order_date
-- =========================================================

-- 3.1 Monthly Revenue Trend
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    SUM(total_amount) AS monthly_revenue
FROM purchases
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;

-- 3.2 Monthly Orders Trend
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    COUNT(DISTINCT order_id) AS total_orders
FROM purchases
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;


-- =========================================================
-- 4. CUSTOMER ANALYSIS
-- Required confirmed columns: purchases.user_id, users.user_id, users.country
-- Verify users.user_id with DESCRIBE users before running.
-- =========================================================

-- 4.1 Orders and Revenue by Country
SELECT
    u.country,
    COUNT(DISTINCT p.order_id) AS total_orders,
    SUM(p.total_amount) AS total_revenue,
    COUNT(DISTINCT p.user_id) AS total_customers
FROM purchases AS p
JOIN users AS u
    ON p.user_id = u.user_id
GROUP BY u.country
ORDER BY total_revenue DESC;

-- 4.2 Top 5 Customers by Revenue
SELECT
    user_id,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(total_amount) AS total_revenue
FROM purchases
GROUP BY user_id
ORDER BY total_revenue DESC
LIMIT 5;


-- =========================================================
-- 5. PRODUCT ANALYSIS
-- Confirmed products columns: product_id, product_name, category,
-- subcategory, brand, price, rating_avg, review_count,
-- stock_quantity, date_added.
-- =========================================================

-- 5.1 Products by Subcategory (catalogue count)
SELECT
    subcategory,
    COUNT(*) AS total_products
FROM products
GROUP BY subcategory
ORDER BY total_products DESC;

-- 5.2 Average Price by Category
SELECT
    category,
    ROUND(AVG(price), 2) AS average_price
FROM products
GROUP BY category
ORDER BY average_price DESC;

-- 5.3 Top Rated Products
-- Excludes products without a rating.
SELECT
    product_name,
    category,
    subcategory,
    rating_avg,
    review_count
FROM products
WHERE rating_avg IS NOT NULL
ORDER BY rating_avg DESC, review_count DESC
LIMIT 10;

-- 5.4 Products with Low Stock
SELECT
    product_id,
    product_name,
    stock_quantity
FROM products
WHERE stock_quantity <= 10
ORDER BY stock_quantity ASC;

-- 5.5 Product Inventory Summary
SELECT
    category,
    COUNT(*) AS total_products,
    SUM(stock_quantity) AS total_stock
FROM products
GROUP BY category
ORDER BY total_stock DESC;


-- =========================================================
-- 6. DEVICE / SESSION ANALYSIS
-- Required confirmed column: sessions.device_type
-- =========================================================

-- 6.1 Session Count by Device Type
SELECT
    device_type,
    COUNT(*) AS total_sessions
FROM sessions
GROUP BY device_type
ORDER BY total_sessions DESC;


-- =========================================================
-- 7. CUSTOMER REVIEW ANALYSIS
-- Required confirmed columns: reviews.review_id, reviews.review_date
-- =========================================================

-- 7.1 Total Reviews
SELECT COUNT(review_id) AS total_reviews
FROM reviews;

-- 7.2 Monthly Review Trend
SELECT
    DATE_FORMAT(review_date, '%Y-%m') AS review_month,
    COUNT(review_id) AS total_reviews
FROM reviews
GROUP BY DATE_FORMAT(review_date, '%Y-%m')
ORDER BY review_month;


-- =========================================================
-- 8. INTERACTIONS TABLE - SCHEMA-LED EXPLORATION
-- The exact interactions columns have not been confirmed.
-- Inspect the schema first, then build analysis using actual column names.
-- =========================================================

DESCRIBE interactions;
SELECT * FROM interactions LIMIT 10;



