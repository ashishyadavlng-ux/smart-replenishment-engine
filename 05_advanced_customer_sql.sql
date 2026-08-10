-- ADVANCED CUSTOMER ANALYTICS
-- SQL interview / portfolio queries

-- 1. Second purchase date for every customer
WITH orders AS (
    SELECT
        customer_id,
        DATE(invoice_date) AS order_date,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY DATE(invoice_date)
        ) AS rn
    FROM (
        SELECT DISTINCT customer_id, invoice_no, invoice_date
        FROM sales
    )
)
SELECT customer_id, order_date AS second_purchase_date
FROM orders
WHERE rn = 2;

-- 2. Days between first and second purchase
WITH orders AS (
    SELECT
        customer_id,
        DATE(invoice_date) AS order_date,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY DATE(invoice_date)
        ) AS rn
    FROM (
        SELECT DISTINCT customer_id, invoice_no, invoice_date
        FROM sales
    )
),
first_second AS (
    SELECT
        customer_id,
        MAX(CASE WHEN rn = 1 THEN order_date END) AS first_order,
        MAX(CASE WHEN rn = 2 THEN order_date END) AS second_order
    FROM orders
    GROUP BY customer_id
)
SELECT
    customer_id,
    first_order,
    second_order,
    JULIANDAY(second_order) - JULIANDAY(first_order) AS days_to_second_order
FROM first_second
WHERE second_order IS NOT NULL;

-- 3. Customer RFM-style metrics
WITH customer_metrics AS (
    SELECT
        customer_id,
        MAX(DATE(invoice_date)) AS last_purchase_date,
        COUNT(DISTINCT invoice_no) AS frequency,
        SUM(net_sales) AS monetary
    FROM sales
    GROUP BY customer_id
)
SELECT
    customer_id,
    last_purchase_date,
    frequency,
    monetary
FROM customer_metrics
ORDER BY monetary DESC;

-- 4. Customers inactive for 90+ days
WITH customer_last_purchase AS (
    SELECT
        customer_id,
        MAX(DATE(invoice_date)) AS last_purchase_date
    FROM sales
    GROUP BY customer_id
)
SELECT
    customer_id,
    last_purchase_date,
    JULIANDAY('now') - JULIANDAY(last_purchase_date) AS inactive_days
FROM customer_last_purchase
WHERE JULIANDAY('now') - JULIANDAY(last_purchase_date) >= 90
ORDER BY inactive_days DESC;

-- 5. Customers buying from multiple categories
SELECT
    customer_id,
    COUNT(DISTINCT category) AS category_count
FROM sales
GROUP BY customer_id
HAVING COUNT(DISTINCT category) > 1
ORDER BY category_count DESC;

-- 6. Most popular category for each customer
WITH category_sales AS (
    SELECT
        customer_id,
        category,
        SUM(net_sales) AS sales
    FROM sales
    GROUP BY customer_id, category
),
ranked AS (
    SELECT *,
           RANK() OVER (
               PARTITION BY customer_id
               ORDER BY sales DESC
           ) AS rnk
    FROM category_sales
)
SELECT customer_id, category, sales
FROM ranked
WHERE rnk = 1
ORDER BY customer_id;
