-- =====================================================
-- Question 5 - Product Ratio Analysis
-- =====================================================

-- Remove temporary tables if they already exist
DROP TABLE IF EXISTS temp_product_sales CASCADE;
DROP TABLE IF EXISTS temp_product_inventory CASCADE;
DROP TABLE IF EXISTS temp_product_ratio CASCADE;
DROP TABLE IF EXISTS temp_top10_ratio CASCADE;

---------------------------------------------------------
-- Step 1
-- Calculate total sales quantity for each product
---------------------------------------------------------

CREATE TEMP TABLE temp_product_sales AS
SELECT
    product_id,
    SUM(quantity) AS total_sales
FROM order_items
GROUP BY product_id;

---------------------------------------------------------
-- Step 2
-- Calculate total inventory quantity for each product
---------------------------------------------------------

CREATE TEMP TABLE temp_product_inventory AS
SELECT
    product_id,
    SUM(quantity) AS total_inventory
FROM inventory
GROUP BY product_id;

---------------------------------------------------------
-- Step 3
-- Calculate Sales / Inventory Ratio
---------------------------------------------------------

CREATE TEMP TABLE temp_product_ratio AS
SELECT
    p.product_id,
    p.product_name,

    COALESCE(ps.total_sales, 0) AS total_sales,

    COALESCE(pi.total_inventory, 0) AS total_inventory,

    CASE
        WHEN COALESCE(pi.total_inventory, 0) = 0 THEN 0
        ELSE ROUND(
            COALESCE(ps.total_sales, 0)::NUMERIC
            / pi.total_inventory,
            4
        )
    END AS sales_inventory_ratio

FROM products p

LEFT JOIN temp_product_sales ps
    ON p.product_id = ps.product_id

LEFT JOIN temp_product_inventory pi
    ON p.product_id = pi.product_id;

---------------------------------------------------------
-- Step 4
-- Calculate the 90th percentile (Top 10%)
---------------------------------------------------------

CREATE TEMP TABLE temp_top10_ratio AS
SELECT
    percentile_cont(0.90)
    WITHIN GROUP (ORDER BY sales_inventory_ratio) AS ratio_limit
FROM temp_product_ratio;

---------------------------------------------------------
-- Step 5
-- Display products in the Top 10%
---------------------------------------------------------

SELECT
    pr.product_id,
    pr.product_name,
    pr.total_sales,
    pr.total_inventory,
    pr.sales_inventory_ratio

FROM temp_product_ratio pr

CROSS JOIN temp_top10_ratio tr

WHERE pr.sales_inventory_ratio >= tr.ratio_limit

ORDER BY
    pr.sales_inventory_ratio DESC,
    pr.product_name;