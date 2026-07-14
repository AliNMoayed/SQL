-- =====================================================
-- Question 4 - Customer Analysis
-- =====================================================

-- Remove temporary tables if they already exist
DROP TABLE IF EXISTS temp_order_total CASCADE;
DROP TABLE IF EXISTS temp_customer_summary CASCADE;
DROP TABLE IF EXISTS temp_average_purchase CASCADE;

---------------------------------------------------------
-- Step 1
-- Calculate total amount of each order
---------------------------------------------------------

CREATE TEMP TABLE temp_order_total AS
SELECT
    order_id,
    SUM(quantity * unit_price) AS order_total
FROM order_items
GROUP BY order_id;

---------------------------------------------------------
-- Step 2
-- Calculate purchase statistics for each customer
---------------------------------------------------------

CREATE TEMP TABLE temp_customer_summary AS
SELECT
    c.customer_id,
    c.customer_name,

    COUNT(o.order_id) AS total_orders,

    COALESCE(SUM(t.order_total), 0) AS total_purchase,

    COALESCE(AVG(t.order_total), 0) AS average_order_amount

FROM customers c

INNER JOIN orders o
    ON c.customer_id = o.customer_id

INNER JOIN temp_order_total t
    ON o.order_id = t.order_id

GROUP BY
    c.customer_id,
    c.customer_name;

---------------------------------------------------------
-- Step 3
-- Calculate average purchase of all customers
---------------------------------------------------------

CREATE TEMP TABLE temp_average_purchase AS
SELECT
    AVG(total_purchase) AS average_purchase
FROM temp_customer_summary;

---------------------------------------------------------
-- Step 4
-- Display customers whose purchases are above average
---------------------------------------------------------

SELECT
    cs.customer_id,
    cs.customer_name,
    cs.total_purchase,
    cs.total_orders,
    ROUND(cs.average_order_amount, 2) AS average_order_amount

FROM temp_customer_summary cs

CROSS JOIN temp_average_purchase ap

WHERE cs.total_purchase > ap.average_purchase

ORDER BY
    cs.total_purchase DESC,
    cs.customer_name;