-- INVOICE / BRANDED-GENERIC ANALYSIS
-- Based on the invoice reporting work discussed previously.

-- 1. Month-wise Branded vs Generic sales
SELECT
    STRFTIME('%Y-%m', invoice_date) AS month,
    type,
    SUM(net_sales) AS net_sales
FROM sales
GROUP BY month, type
ORDER BY month, type;

-- 2. Unique invoice count by month and type
SELECT
    STRFTIME('%Y-%m', invoice_date) AS month,
    type,
    COUNT(DISTINCT invoice_no) AS unique_invoices,
    SUM(net_sales) AS net_sales
FROM sales
GROUP BY month, type
ORDER BY month, type;

-- 3. Invoice value buckets
WITH invoice_totals AS (
    SELECT
        invoice_no,
        type,
        SUM(net_sales) AS invoice_amount
    FROM sales
    GROUP BY invoice_no, type
)
SELECT
    type,
    CASE
        WHEN invoice_amount < 50 THEN '0-50'
        WHEN invoice_amount < 100 THEN '50-100'
        WHEN invoice_amount < 150 THEN '100-150'
        WHEN invoice_amount < 200 THEN '150-200'
        ELSE '200+'
    END AS amount_bucket,
    COUNT(*) AS invoice_count,
    SUM(invoice_amount) AS total_amount
FROM invoice_totals
GROUP BY type, amount_bucket
ORDER BY type, amount_bucket;

-- 4. Month + type + invoice bucket report
WITH invoice_totals AS (
    SELECT
        STRFTIME('%Y-%m', invoice_date) AS month,
        invoice_no,
        type,
        SUM(net_sales) AS invoice_amount
    FROM sales
    GROUP BY month, invoice_no, type
)
SELECT
    month,
    type,
    CASE
        WHEN invoice_amount < 50 THEN '0-50'
        WHEN invoice_amount < 100 THEN '50-100'
        WHEN invoice_amount < 150 THEN '100-150'
        WHEN invoice_amount < 200 THEN '150-200'
        ELSE '200+'
    END AS amount_bucket,
    COUNT(*) AS invoice_count,
    SUM(invoice_amount) AS amount
FROM invoice_totals
GROUP BY month, type, amount_bucket
ORDER BY month, type, amount_bucket;
