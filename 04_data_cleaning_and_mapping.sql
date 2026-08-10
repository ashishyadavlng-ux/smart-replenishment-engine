-- DATA CLEANING / MAPPING / UPDATE QUERIES
-- Examples based on the sales database work discussed previously.

-- 1. Replace NULL numeric values
UPDATE sales
SET net_sales = 0
WHERE net_sales IS NULL;

-- 2. Example Net Sales calculation
-- Use the business rule required by the project.
UPDATE sales
SET net_sales = COALESCE(amount, 0) + COALESCE(remise, 0);

-- 3. Map item category from master table
UPDATE sales
SET category = (
    SELECT ic.category
    FROM item_category ic
    WHERE ic.item_name = sales.item_name
)
WHERE EXISTS (
    SELECT 1
    FROM item_category ic
    WHERE ic.item_name = sales.item_name
);

-- 4. Clean transit suffix from location
UPDATE sales
SET location_name = REPLACE(location_name, ' - Transit', '');

-- 5. Check unmatched item names
SELECT DISTINCT s.item_name
FROM sales s
LEFT JOIN item_category ic
    ON s.item_name = ic.item_name
WHERE ic.item_name IS NULL;

-- 6. Data quality: duplicate invoice lines
SELECT
    invoice_no,
    item_name,
    COUNT(*) AS duplicate_rows
FROM sales
GROUP BY invoice_no, item_name
HAVING COUNT(*) > 1;

-- 7. Missing customer IDs
SELECT COUNT(*) AS missing_customer_ids
FROM sales
WHERE customer_id IS NULL OR TRIM(customer_id) = '';

-- 8. Basic sales data quality summary
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT invoice_no) AS invoices,
    COUNT(DISTINCT customer_id) AS customers,
    SUM(CASE WHEN invoice_date IS NULL THEN 1 ELSE 0 END) AS missing_dates,
    SUM(CASE WHEN net_sales IS NULL THEN 1 ELSE 0 END) AS missing_net_sales
FROM sales;
