-- SALES ANALYTICS
-- Portfolio SQL | SQLite compatible

-- 1. Month-wise sales
SELECT
    STRFTIME('%Y-%m', invoice_date) AS month,
    SUM(net_sales) AS net_sales
FROM sales
GROUP BY month
ORDER BY month;

-- 2. Location-wise monthly sales
SELECT
    STRFTIME('%Y-%m', invoice_date) AS month,
    location_name,
    SUM(net_sales) AS net_sales
FROM sales
GROUP BY month, location_name
ORDER BY month, net_sales DESC;

-- 3. Item-wise monthly sales
SELECT
    STRFTIME('%Y-%m', invoice_date) AS month,
    item_name,
    SUM(quantity) AS quantity,
    SUM(net_sales) AS net_sales
FROM sales
GROUP BY month, item_name
ORDER BY month, net_sales DESC;

-- 4. Top 10 products
SELECT
    item_name,
    SUM(quantity) AS total_qty,
    SUM(net_sales) AS total_sales
FROM sales
GROUP BY item_name
ORDER BY total_sales DESC
LIMIT 10;

-- 5. Category-wise sales
SELECT
    category,
    SUM(quantity) AS total_qty,
    SUM(net_sales) AS total_sales
FROM sales
GROUP BY category
ORDER BY total_sales DESC;

-- 6. Month-over-month growth
WITH monthly AS (
    SELECT
        STRFTIME('%Y-%m', invoice_date) AS month,
        SUM(net_sales) AS sales
    FROM sales
    GROUP BY month
)
SELECT
    month,
    sales,
    LAG(sales) OVER (ORDER BY month) AS previous_month_sales,
    ROUND(
        (sales - LAG(sales) OVER (ORDER BY month))
        * 100.0 / NULLIF(LAG(sales) OVER (ORDER BY month), 0), 2
    ) AS mom_growth_pct
FROM monthly
ORDER BY month;

-- 7. Top product in every month
WITH product_month AS (
    SELECT
        STRFTIME('%Y-%m', invoice_date) AS month,
        item_name,
        SUM(net_sales) AS sales
    FROM sales
    GROUP BY month, item_name
),
ranked AS (
    SELECT *,
           RANK() OVER (PARTITION BY month ORDER BY sales DESC) AS rnk
    FROM product_month
)
SELECT month, item_name, sales
FROM ranked
WHERE rnk = 1
ORDER BY month;

-- 8. Pareto analysis: cumulative revenue contribution
WITH product_sales AS (
    SELECT
        item_name,
        SUM(net_sales) AS sales
    FROM sales
    GROUP BY item_name
),
ranked AS (
    SELECT
        item_name,
        sales,
        SUM(sales) OVER (
            ORDER BY sales DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_sales,
        SUM(sales) OVER () AS total_sales
    FROM product_sales
)
SELECT
    item_name,
    sales,
    ROUND(cumulative_sales * 100.0 / total_sales, 2) AS cumulative_pct
FROM ranked
ORDER BY sales DESC;

-- 9. Sales by day of week
SELECT
    STRFTIME('%w', invoice_date) AS weekday_no,
    SUM(net_sales) AS sales
FROM sales
GROUP BY weekday_no
ORDER BY weekday_no;

-- 10. High-value orders
SELECT
    invoice_no,
    customer_id,
    SUM(net_sales) AS order_value
FROM sales
GROUP BY invoice_no, customer_id
HAVING SUM(net_sales) >= 200
ORDER BY order_value DESC;
