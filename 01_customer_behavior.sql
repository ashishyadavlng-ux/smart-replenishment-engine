-- CUSTOMER BEHAVIOR & CUSTOMER ANALYTICS
-- Portfolio SQL | SQLite compatible

-- 1. Total customers
SELECT COUNT(DISTINCT customer_id) AS total_customers
FROM sales;

-- 2. Customer-wise sales
SELECT
    customer_id,
    SUM(net_sales) AS total_sales,
    COUNT(DISTINCT invoice_no) AS total_orders
FROM sales
GROUP BY customer_id
ORDER BY total_sales DESC;

-- 3. Top 10 customers by revenue
SELECT
    customer_id,
    SUM(net_sales) AS total_revenue
FROM sales
GROUP BY customer_id
ORDER BY total_revenue DESC
LIMIT 10;

-- 4. Repeat customers
SELECT
    customer_id,
    COUNT(DISTINCT invoice_no) AS order_count
FROM sales
GROUP BY customer_id
HAVING COUNT(DISTINCT invoice_no) > 1
ORDER BY order_count DESC;

-- 5. New vs repeat customers by month
WITH first_order AS (
    SELECT
        customer_id,
        MIN(DATE(invoice_date)) AS first_order_date
    FROM sales
    GROUP BY customer_id
)
SELECT
    STRFTIME('%Y-%m', s.invoice_date) AS month,
    COUNT(DISTINCT CASE
        WHEN STRFTIME('%Y-%m', f.first_order_date) = STRFTIME('%Y-%m', s.invoice_date)
        THEN s.customer_id END) AS new_customers,
    COUNT(DISTINCT CASE
        WHEN STRFTIME('%Y-%m', f.first_order_date) < STRFTIME('%Y-%m', s.invoice_date)
        THEN s.customer_id END) AS repeat_customers
FROM sales s
JOIN first_order f ON s.customer_id = f.customer_id
GROUP BY month
ORDER BY month;

-- 6. Average Order Value (AOV)
SELECT
    SUM(net_sales) * 1.0 / COUNT(DISTINCT invoice_no) AS average_order_value
FROM sales;

-- 7. Customer lifetime revenue ranking
SELECT
    customer_id,
    SUM(net_sales) AS lifetime_revenue,
    RANK() OVER (ORDER BY SUM(net_sales) DESC) AS revenue_rank
FROM sales
GROUP BY customer_id;

-- 8. Customers with declining monthly sales
WITH monthly_sales AS (
    SELECT
        customer_id,
        STRFTIME('%Y-%m', invoice_date) AS month,
        SUM(net_sales) AS monthly_revenue
    FROM sales
    GROUP BY customer_id, month
),
comparison AS (
    SELECT
        customer_id,
        month,
        monthly_revenue,
        LAG(monthly_revenue) OVER (
            PARTITION BY customer_id ORDER BY month
        ) AS previous_month_revenue
    FROM monthly_sales
)
SELECT *
FROM comparison
WHERE previous_month_revenue IS NOT NULL
  AND monthly_revenue < previous_month_revenue
ORDER BY customer_id, month;

-- 9. Customers with high order frequency but low average order value
SELECT
    customer_id,
    COUNT(DISTINCT invoice_no) AS orders,
    AVG(order_value) AS avg_order_value
FROM (
    SELECT
        customer_id,
        invoice_no,
        SUM(net_sales) AS order_value
    FROM sales
    GROUP BY customer_id, invoice_no
)
GROUP BY customer_id
HAVING orders >= 5
ORDER BY avg_order_value;

-- 10. Customer purchase frequency buckets
WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(DISTINCT invoice_no) AS orders
    FROM sales
    GROUP BY customer_id
)
SELECT
    CASE
        WHEN orders = 1 THEN '1 Order'
        WHEN orders BETWEEN 2 AND 3 THEN '2-3 Orders'
        WHEN orders BETWEEN 4 AND 5 THEN '4-5 Orders'
        ELSE '6+ Orders'
    END AS frequency_bucket,
    COUNT(*) AS customers
FROM customer_orders
GROUP BY frequency_bucket
ORDER BY customers DESC;
