/*
PROJECT: CDACL-006 Market Analysis
PURPOSE: Validate data quality and check table relationships before analysis.
DATABASE: project_orders
COMPATIBILITY: MySQL 5.7.43

NOTE: This file checks data quality and relationships. It does not modify or delete data.
*/

USE project_orders;

SHOW TABLES;

/* ============================================================
   DATA CLEANING & VALIDATION
   Checks data quality and table relationships. Review results before analysis.
   ============================================================ */

-- V01. Row counts for all tables used by this project
SELECT 'aisles' AS table_name, COUNT(*) AS row_count FROM aisles
UNION ALL
SELECT 'departments', COUNT(*) FROM departments
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_products_train', COUNT(*) FROM order_products_train;

-- V02. Review column names and data types
DESCRIBE aisles;
DESCRIBE departments;
DESCRIBE products;
DESCRIBE orders;
DESCRIBE order_products_train;

-- V03. Duplicate primary/business key checks (expected result: zero rows)
SELECT aisle_id, COUNT(*) AS occurrences
FROM aisles GROUP BY aisle_id HAVING COUNT(*) > 1;

SELECT department_id, COUNT(*) AS occurrences
FROM departments GROUP BY department_id HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*) AS occurrences
FROM products GROUP BY product_id HAVING COUNT(*) > 1;

SELECT order_id, COUNT(*) AS occurrences
FROM orders GROUP BY order_id HAVING COUNT(*) > 1;

-- V04. Missing required values in dimension and order tables
SELECT
    SUM(aisle_id IS NULL) AS null_aisle_id,
    SUM(aisle IS NULL OR TRIM(aisle) = '') AS blank_aisle_name
FROM aisles;

SELECT
    SUM(department_id IS NULL) AS null_department_id,
    SUM(department IS NULL OR TRIM(department) = '') AS blank_department_name
FROM departments;

SELECT
    SUM(product_id IS NULL) AS null_product_id,
    SUM(product_name IS NULL OR TRIM(product_name) = '') AS blank_product_name,
    SUM(aisle_id IS NULL) AS null_aisle_id,
    SUM(department_id IS NULL) AS null_department_id
FROM products;

SELECT
    SUM(order_id IS NULL) AS null_order_id,
    SUM(user_id IS NULL) AS null_user_id,
    SUM(order_number IS NULL) AS null_order_number,
    SUM(order_dow IS NULL) AS null_order_dow,
    SUM(order_hour_of_day IS NULL) AS null_order_hour
FROM orders;

SELECT
    SUM(order_id IS NULL) AS null_order_id,
    SUM(product_id IS NULL) AS null_product_id,
    SUM(add_to_cart_order IS NULL) AS null_cart_position,
    SUM(reordered IS NULL) AS null_reordered_flag
FROM order_products_train;

-- V05. Duplicate order/product pairs (expected result: zero rows if each pair is unique)
SELECT order_id, product_id, COUNT(*) AS occurrences
FROM order_products_train
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;

-- V06. Referential integrity checks
-- Checks 1-2 (products -> aisles/departments): expected result is zero rows.
-- Check 3 (order_products_train -> products) and check 4 (order_products_train -> orders)
-- return rows: these are the known gaps explained in the Data Note
-- (133 product_ids missing from products; 69,322 order_ids with no match in orders).
SELECT p.product_id, p.aisle_id
FROM products p
LEFT JOIN aisles a ON p.aisle_id = a.aisle_id
WHERE a.aisle_id IS NULL;

SELECT p.product_id, p.department_id
FROM products p
LEFT JOIN departments d ON p.department_id = d.department_id
WHERE d.department_id IS NULL;

SELECT op.order_id, op.product_id
FROM order_products_train op
LEFT JOIN products p ON op.product_id = p.product_id
WHERE p.product_id IS NULL;

SELECT op.order_id, op.product_id
FROM order_products_train op
LEFT JOIN orders o ON op.order_id = o.order_id
WHERE o.order_id IS NULL;

-- V07. Value-range checks (expected result: zero rows)
SELECT order_id, order_dow
FROM orders
WHERE order_dow < 0 OR order_dow > 6;

SELECT order_id, order_hour_of_day
FROM orders
WHERE order_hour_of_day < 0 OR order_hour_of_day > 23;

SELECT order_id, product_id, reordered
FROM order_products_train
WHERE reordered NOT IN (0, 1);

SELECT order_id, product_id, add_to_cart_order
FROM order_products_train
WHERE add_to_cart_order < 1;

-- Note: days_since_prior_order can be NULL for a user's first order; this is valid.

-- End of validation checks.
