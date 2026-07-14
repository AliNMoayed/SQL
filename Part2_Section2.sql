-- =====================================================
-- Question 3 - Top 3 Products per Warehouse
-- =====================================================

-- Remove temporary table if it already exists
DROP TABLE IF EXISTS temp_product_rank CASCADE;

---------------------------------------------------------
-- Step 1
-- Rank products inside each warehouse
---------------------------------------------------------

CREATE TEMP TABLE temp_product_rank AS
SELECT
    w.warehouse_id,
    w.warehouse_name,

    p.product_id,
    p.product_name,

    i.quantity,

    RANK() OVER
    (
        PARTITION BY w.warehouse_id
        ORDER BY i.quantity DESC
    ) AS product_rank

FROM inventory i

INNER JOIN warehouses w
    ON i.warehouse_id = w.warehouse_id

INNER JOIN products p
    ON i.product_id = p.product_id;

---------------------------------------------------------
-- Step 2
-- Display Top 3 products in each warehouse
---------------------------------------------------------

SELECT
    warehouse_name,
    product_name,
    quantity,
    product_rank
FROM temp_product_rank
WHERE product_rank <= 3
ORDER BY
    warehouse_name,
    product_rank,
    product_name;