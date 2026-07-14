-- =====================================================
-- Question 2 - Category Analysis
-- =====================================================

-- Remove temporary tables if they already exist
DROP TABLE IF EXISTS temp_product_count CASCADE;
DROP TABLE IF EXISTS temp_category_sales CASCADE;

---------------------------------------------------------
-- Step 1
-- Count total products in each category
---------------------------------------------------------

CREATE TEMP TABLE temp_product_count AS
SELECT
    category_id,
    COUNT(product_id) AS product_count
FROM products
GROUP BY category_id;

---------------------------------------------------------
-- Step 2
-- Calculate sales information for each category
---------------------------------------------------------

CREATE TEMP TABLE temp_category_sales AS
SELECT
    p.category_id,

    COUNT(DISTINCT oi.product_id) AS sold_product_count,

    COALESCE(SUM(oi.quantity), 0) AS total_quantity_sold,

    COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_revenue

FROM products p
INNER JOIN order_items oi
    ON p.product_id = oi.product_id

GROUP BY
    p.category_id;

---------------------------------------------------------
-- Step 3
-- Display final result
---------------------------------------------------------

SELECT
    c.category_id,
    c.category_name,

    pc.product_count,

    cs.total_quantity_sold,

    cs.total_revenue

FROM categories c

INNER JOIN temp_product_count pc
    ON c.category_id = pc.category_id

INNER JOIN temp_category_sales cs
    ON c.category_id = cs.category_id

WHERE cs.sold_product_count >= 5

ORDER BY
    cs.total_revenue DESC,
    c.category_name;