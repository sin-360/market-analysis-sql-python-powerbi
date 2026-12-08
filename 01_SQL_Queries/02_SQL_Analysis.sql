/*
PROJECT: CDACL-006 Market Analysis
PURPOSE: SQL analysis of product performance and customer purchasing behaviour.
DATABASE: project_orders
COMPATIBILITY: MySQL 5.7.43
*/

USE project_orders;

-- SECTION 2: REQUIRED SQL ANALYSIS (20 QUESTIONS)

-- Q01. Top 10 aisles by number of products
SELECT
    a.aisle_id,
    a.aisle,
    COUNT(p.product_id) AS product_count
FROM products p
JOIN aisles a
    ON p.aisle_id = a.aisle_id
GROUP BY
    a.aisle_id,
    a.aisle
ORDER BY product_count DESC
LIMIT 10;

-- Q02. Unique departments
SELECT COUNT(DISTINCT department_id) AS unique_departments
FROM departments;

-- Q03. Distribution of products across departments
SELECT
    d.department_id,
    d.department,
    COUNT(p.product_id) AS product_count,
    ROUND(
        100.0 * COUNT(p.product_id) /
        (SELECT COUNT(*) FROM products),
        2
    ) AS pct_of_products
FROM products p
JOIN departments d
    ON p.department_id = d.department_id
GROUP BY
    d.department_id,
    d.department
ORDER BY product_count DESC;

-- Q04. Top 10 products with the highest reorder rates
-- (Assumption: products must have at least 100 orders to avoid one-off products dominating the ranking)
SELECT
    p.product_id,
    p.product_name,
    COUNT(*) AS times_ordered,
    SUM(op.reordered) AS reorder_count,
    ROUND(AVG(op.reordered) * 100, 2) AS reorder_rate_pct
FROM order_products_train op
JOIN products p
    ON op.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name
HAVING COUNT(*) >= 100
ORDER BY
    reorder_rate_pct DESC,
    times_ordered DESC
LIMIT 10;

-- Q05. Number of unique users
SELECT
    COUNT(DISTINCT user_id) AS unique_users
FROM orders;

-- Q06. Average days between orders per user
-- NULL values for first orders are automatically ignored by AVG()
SELECT
    user_id,
    ROUND(AVG(days_since_prior_order), 2) AS avg_days_between_orders
FROM orders
GROUP BY user_id
ORDER BY user_id;

-- Q07. Peak ordering hours
SELECT
    order_hour_of_day,
    COUNT(*) AS order_count
FROM orders
GROUP BY order_hour_of_day
ORDER BY order_count DESC
LIMIT 5;

-- Q08. Orders by day of week
-- order_dow is numeric (0-6); the data dictionary does not say which day is 0.
SELECT
    order_dow,
    COUNT(*) AS order_count
FROM orders
GROUP BY order_dow
ORDER BY order_dow;

-- Q09. Top 10 most ordered products
SELECT
    p.product_id,
    p.product_name,
    COUNT(*) AS times_ordered
FROM order_products_train op
JOIN products p
    ON op.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY times_ordered DESC
LIMIT 10;

-- Q10. Users by department

SELECT
    d.department,
    COUNT(DISTINCT o.user_id) AS unique_users
FROM order_products_train op
JOIN orders o
    ON op.order_id = o.order_id
JOIN products p
    ON op.product_id = p.product_id
JOIN departments d
    ON p.department_id = d.department_id
GROUP BY d.department
ORDER BY unique_users DESC;

-- Q11. Average products per order
SELECT
    ROUND(AVG(items), 2) AS avg_products_per_order
FROM (
    SELECT
        order_id,
        COUNT(*) AS items
    FROM order_products_train
    GROUP BY order_id
) order_summary;

-- Most reordered = highest total reorder count within each department.
-- Ties are included.

-- Q12. Most reordered products in each department

SELECT
    d.department,
    pr.product_name,
    pr.reorder_count
FROM
(
    SELECT
        p.department_id,
        p.product_id,
        p.product_name,
        SUM(op.reordered) AS reorder_count
    FROM order_products_train op
    JOIN products p
        ON op.product_id = p.product_id
    GROUP BY
        p.department_id,
        p.product_id,
        p.product_name
) pr
JOIN departments d
    ON pr.department_id = d.department_id
LEFT JOIN
(
    SELECT
        p.department_id,
        p.product_id,
        SUM(op.reordered) AS reorder_count
    FROM order_products_train op
    JOIN products p
        ON op.product_id = p.product_id
    GROUP BY
        p.department_id,
        p.product_id
) higher
    ON pr.department_id = higher.department_id
    AND higher.reorder_count > pr.reorder_count
WHERE higher.product_id IS NULL
ORDER BY d.department, pr.reorder_count DESC;

-- Q13. Products that were reordered more than once.
SELECT
    COUNT(*) AS products_reordered_more_than_once
FROM (
    SELECT
        product_id
    FROM order_products_train
    GROUP BY product_id
    HAVING SUM(reordered) > 1
) reordered_products;

-- Q14. Average products added to cart per order
SELECT
    ROUND(AVG(max_cart_position), 2) AS avg_products_added_to_cart
FROM (
    SELECT
        order_id,
        MAX(add_to_cart_order) AS max_cart_position
    FROM order_products_train
    GROUP BY order_id
) cart_summary;

-- Q15. Orders by hour
SELECT
    order_hour_of_day,
    COUNT(*) AS order_count
FROM orders
GROUP BY order_hour_of_day
ORDER BY order_hour_of_day;

-- Q16. Distribution of order sizes
SELECT items AS products_in_order, COUNT(*) AS number_of_orders
FROM (
    SELECT order_id, COUNT(*) AS items
    FROM order_products_train
    GROUP BY order_id
) t
GROUP BY items
ORDER BY items;

-- Q17. Average Reorder Rate by Aisle
SELECT
    a.aisle,
    COUNT(*) AS times_ordered,
    ROUND(AVG(op.reordered) * 100, 2) AS avg_reorder_rate_pct
FROM order_products_train op
JOIN products p
    ON op.product_id = p.product_id
JOIN aisles a
    ON p.aisle_id = a.aisle_id
GROUP BY a.aisle
ORDER BY avg_reorder_rate_pct DESC;

-- Q18. average order size by day of the week
SELECT
    o.order_dow,
    ROUND(AVG(order_size), 2) AS avg_products_per_order,
    COUNT(*) AS number_of_orders
FROM orders o
JOIN (
    SELECT
        order_id,
        COUNT(*) AS order_size
    FROM order_products_train
    GROUP BY order_id
) order_summary
    ON o.order_id = order_summary.order_id
GROUP BY o.order_dow
ORDER BY o.order_dow;

-- Q19. Top 10 users with the highest number of orders
SELECT
    user_id,
    COUNT(order_id) AS total_orders
FROM orders
WHERE user_id IS NOT NULL
GROUP BY user_id
ORDER BY total_orders DESC, user_id ASC
LIMIT 10;

-- Q20. Products per aisle and Department
SELECT
    d.department,
    a.aisle,
    COUNT(*) AS product_count
FROM products p
JOIN aisles a
    ON p.aisle_id = a.aisle_id
JOIN departments d
    ON p.department_id = d.department_id
GROUP BY
    d.department,
    a.aisle
ORDER BY
    d.department,
    product_count DESC;

-- ===================== BONUS: marketing / behaviour insights =====================

-- B01 — Department reorder rate
SELECT
    d.department,
    COUNT(*) AS items_ordered,
    ROUND(AVG(op.reordered), 4) AS reorder_rate
FROM order_products_train op
JOIN products p
    ON op.product_id = p.product_id
JOIN departments d
    ON p.department_id = d.department_id
GROUP BY d.department
ORDER BY reorder_rate DESC;

-- B02 — Reorder rate by cart position
SELECT
    CASE
        WHEN add_to_cart_order <= 3 THEN '01-03'
        WHEN add_to_cart_order <= 6 THEN '04-06'
        WHEN add_to_cart_order <= 10 THEN '07-10'
        WHEN add_to_cart_order <= 20 THEN '11-20'
        ELSE '21+'
    END AS cart_position,
    COUNT(*) AS items,
    ROUND(AVG(reordered), 4) AS reorder_rate
FROM order_products_train
GROUP BY 1
ORDER BY 1;

-- B03 — Days since prior order distribution
SELECT
    days_since_prior_order,
    COUNT(*) AS order_count
FROM orders
WHERE days_since_prior_order IS NOT NULL
GROUP BY days_since_prior_order
ORDER BY days_since_prior_order;

-- B04 — Orders by day of week and hour
SELECT
    order_dow,
    order_hour_of_day,
    COUNT(*) AS order_count
FROM orders
GROUP BY order_dow, order_hour_of_day
ORDER BY order_dow, order_hour_of_day;
