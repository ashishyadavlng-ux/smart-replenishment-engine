-- =========================================
-- PROJECT : Pharma Sales Analytics Using SQL
-- DATABASE : SQLite
-- =========================================


-- =========================================
-- 1. TOTAL ROW COUNT
-- =========================================

SELECT COUNT(*) AS Total_Rows
FROM Sale_2024;


-- =========================================
-- 2. BRANCH WISE TOTAL SALES
-- =========================================

SELECT
    "Branch Name",
    SUM("Qty") AS Total_Qty
FROM Sale_2024
GROUP BY "Branch Name"
ORDER BY Total_Qty DESC;


-- =========================================
-- 3. TOP 10 SELLING ITEMS
-- =========================================

SELECT
    "Item Name",
    SUM("Qty") AS Total_Qty
FROM Sale_2024
GROUP BY "Item Name"
ORDER BY Total_Qty DESC
LIMIT 10;


-- =========================================
-- 4. DATE WISE SALES
-- =========================================

SELECT
    "Document Date",
    SUM("Qty") AS Daily_Sale
FROM Sale_2024
GROUP BY "Document Date"
ORDER BY "Document Date";


-- =========================================
-- 5. TOP 5 CUSTOMERS
-- =========================================

SELECT
    "Customer Name",
    SUM("Qty") AS Total_Qty
FROM Sale_2024
GROUP BY "Customer Name"
ORDER BY Total_Qty DESC
LIMIT 5;


-- =========================================
-- 6. BRANCH WISE TOP SELLING ITEM
-- =========================================

SELECT a.*
FROM (

    SELECT
        "Branch Name",
        "Item Name",
        SUM("Qty") AS Total_Qty

    FROM Sale_2024

    GROUP BY
        "Branch Name",
        "Item Name"

) a

WHERE Total_Qty = (

    SELECT MAX(b.Total_Qty)

    FROM (

        SELECT
            "Branch Name",
            "Item Name",
            SUM("Qty") AS Total_Qty

        FROM Sale_2024

        GROUP BY
            "Branch Name",
            "Item Name"

    ) b

    WHERE a."Branch Name" = b."Branch Name"

);


-- =========================================
-- 7. BRANCH WISE UNIQUE SKU COUNT
-- =========================================

SELECT
    "Branch Name",
    COUNT(DISTINCT "Item Name") AS SKU_Count
FROM Sale_2024
GROUP BY "Branch Name"
ORDER BY SKU_Count DESC;


-- =========================================
-- 8. LOW SELLING ITEMS (DEAD STOCK TYPE)
-- =========================================

SELECT
    "Item Name",
    SUM("Qty") AS Total_Qty
FROM Sale_2024
GROUP BY "Item Name"
HAVING SUM("Qty") < 10
ORDER BY Total_Qty;


-- =========================================
-- 9. BRANCH CONTRIBUTION %
-- =========================================

SELECT
    "Branch Name",

    SUM("Qty") AS Branch_Sale,

    ROUND(
        SUM("Qty") * 100.0 /
        (SELECT SUM("Qty") FROM Sale_2024),
    2) AS Contribution_Percent

FROM Sale_2024

GROUP BY "Branch Name"

ORDER BY Contribution_Percent DESC;


-- =========================================
-- 10. RUNNING SALES TREND
-- =========================================

SELECT

    "Document Date",

    SUM("Qty") AS Daily_Sale,

    SUM(SUM("Qty")) OVER (
        ORDER BY "Document Date"
    ) AS Running_Total

FROM Sale_2024

GROUP BY "Document Date";
