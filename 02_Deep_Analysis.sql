--created a new table with all data in one across both years using UNION ALL
SELECT *
INTO dbo.liquor_sales
FROM (
    SELECT * FROM dbo.iowa_liquor_sales_2024_1261_rows_part_0001
    UNION ALL
    SELECT * FROM dbo.iowa_liquor_sales_2024_1261_rows_part_0002
    UNION ALL
    SELECT * FROM dbo.iowa_liquor_sales_2024_1261_rows_part_0003
    UNION ALL
    SELECT * FROM dbo.iowa_liquor_sales_2024_1261_rows_part_0004
    UNION ALL
    SELECT * FROM dbo.iowa_liquor_sales_2024_1261_rows_part_0005
    UNION ALL
    SELECT * FROM dbo.iowa_liquor_sales_2025_1262_rows_part_0001
    UNION ALL
    SELECT * FROM dbo.iowa_liquor_sales_2025_1262_rows_part_0002
    UNION ALL
    SELECT * FROM dbo.iowa_liquor_sales_2025_1262_rows_part_0003
    UNION ALL
    SELECT * FROM dbo.iowa_liquor_sales_2025_1262_rows_part_0004
) AS combined;

–KPIS
SELECT  CAST(SUM(sales_dollars)/SUM(sales_liters) as decimal (10,2)) AS price_per_liter,
        COUNT(DISTINCT Category_Name) AS category,
        COUNT(DISTINCT Vendor_Name) AS vendors,
        CAST(SUM(sales_liters) AS decimal(18,2)) AS total_liters,
        SUM(sales_bottles) AS total_bottles,
        COUNT(DISTINCT county_name) AS counties,
        MIN(YEAR(ordered_on))AS earliest_year,
        MAX(YEAR(ordered_on)) AS latest_year
FROM  [dbo].[liquor_sales]


--Vendor by share 2024 vs 2025 that lost most sales share
--Look at worst vendors with largest drop in sales change
WITH raw_vendor_sums AS (
SELECT  vendor_name,
        SUM(CASE WHEN YEAR(ordered_on) = 2024 THEN sales_dollars END) AS sales_2024,
        SUM(CASE WHEN YEAR(ordered_on) = 2025 THEN sales_dollars END) AS sales_2025,
        SUM(CASE WHEN YEAR(ordered_on) = 2024 THEN sales_liters END) AS liters_2024,
        SUM(CASE WHEN YEAR(ordered_on) = 2025 THEN sales_liters END) AS liters_2025
FROM  [dbo].[liquor_sales]
WHERE  YEAR(ordered_on) IN (2024, 2025)
GROUP BY	vendor_name
),
vendor_sales_liters AS (
SELECT  Vendor_Name,
        sales_2024,
        sales_2025,
        liters_2024,
        liters_2025,
        (sales_2024 / NULLIF(liters_2024, 0)) AS price_per_liters_2024,
        (sales_2025 / NULLIF(liters_2025, 0)) AS price_per_liters_2025
FROM  raw_vendor_sums
),
totals AS (
SELECT  SUM(CASE WHEN YEAR(ordered_on) = 2024 THEN sales_dollars END) AS total_2024,
        SUM(CASE WHEN YEAR(ordered_on) = 2025 THEN sales_dollars END) AS total_2025,
        SUM(CASE WHEN YEAR(ordered_on) = 2024 THEN sales_liters END) AS volume_2024,
        SUM(CASE WHEN YEAR(ordered_on) = 2025 THEN sales_liters END) AS volume_2025
FROM  [dbo].[liquor_sales]
)
SELECT  TOP 3 
        v.Vendor_Name,
        ROUND(v.sales_2024/1000, 2) AS sales_2024_thousands,
        ROUND(v.sales_2025/1000, 2) AS sales_2025_thousands,
        ROUND(CAST(100.0 * v.sales_2024 AS DECIMAL(18,6)) / t.total_2024, 2) AS market_share2024,
        ROUND(CAST(100.0 * v.sales_2025 AS DECIMAL(18,6)) / t.total_2025, 2) AS market_share2025,
        ROUND(100.0 * (CAST(v.sales_2025 AS DECIMAL(18,6)) / NULLIF(t.total_2025, 0) - CAST(v.sales_2024 AS DECIMAL(18,6)) / NULLIF(t.total_2024, 0)), 2) AS sales_share_change_pts,
        ROUND(100.0 * (CAST(v.liters_2025 AS DECIMAL(18,6)) / NULLIF(t.volume_2025, 0) - CAST(v.liters_2024 AS DECIMAL(18,6)) / NULLIF(t.volume_2024, 0)), 2) AS liters_share_change_pts,
        ROUND(v.price_per_liters_2025 - v.price_per_liters_2024, 2) AS price_change_per_liter,
        v.price_per_liters_2025 AS current2025_price_liter
FROM  vendor_sales_liters v
CROSS JOIN  totals t
WHERE  v.sales_2024 IS NOT NULL
AND  v.sales_2025 IS NOT NULL
ORDER BY  sales_share_change_pts ASC;
-- FIFTH GENERATION INC ltd had the largest drop in sales share of -4.2 pts and a drop in volume of -4.25% while having a $0.12 drop in price per liter
-- DIAGEO AMERICAS (-0.86 pts) and PHILLIPS BEVERAGE (-0.73 pts) both had an increase per liter price yet both saw drop in sales and volume share
-- This shows that the worst sale share vendor is having a hard time keeping up despite selling products with minimal price increase level.
-- the current price is $19 for FIFTH GENERATION, however PHILLUPS BEVERAGE is priced at $11 per liter yet still among the top declining market share vendors.

--Vendors who gained the most market share (2024-2025)
WITH raw_vendor_sums AS (
SELECT  vendor_name,
        SUM(CASE WHEN YEAR(ordered_on) = 2024 THEN sales_dollars END) AS sales_2024,
        SUM(CASE WHEN YEAR(ordered_on) = 2025 THEN sales_dollars END) AS sales_2025,
        SUM(CASE WHEN YEAR(ordered_on) = 2024 THEN sales_liters END) AS liters_2024,
        SUM(CASE WHEN YEAR(ordered_on) = 2025 THEN sales_liters END) AS liters_2025
FROM  dbo.liquor_sales
WHERE  YEAR(ordered_on) IN (2024, 2025)
GROUP BY  vendor_name
),
vendor_sales_liters AS (
SELECT  vendor_name,
        sales_2024,
        sales_2025,
        liters_2024,
        liters_2025,
        sales_2024 / NULLIF(liters_2024, 0) AS price_per_liter_2024,
        sales_2025 / NULLIF(liters_2025, 0) AS price_per_liter_2025
FROM  raw_vendor_sums
),
totals AS (
SELECT  SUM(CASE WHEN YEAR(ordered_on) = 2024 THEN sales_dollars END) AS total_2024,
        SUM(CASE WHEN YEAR(ordered_on) = 2025 THEN sales_dollars END) AS total_2025,
        SUM(CASE WHEN YEAR(ordered_on) = 2024 THEN sales_liters END) AS volume_2024,
        SUM(CASE WHEN YEAR(ordered_on) = 2025 THEN sales_liters END) AS volume_2025
FROM  dbo.liquor_sales
)
SELECT  TOP 3
        v.vendor_name,
        ROUND(v.sales_2024 / 1000.0, 2) AS sales_2024_thousands,
        ROUND(v.sales_2025 / 1000.0, 2) AS sales_2025_thousands,
        ROUND(100.0 * v.sales_2024 / NULLIF(t.total_2024, 0), 2) AS market_share_2024,
        ROUND(100.0 * v.sales_2025 / NULLIF(t.total_2025, 0), 2) AS market_share_2025,
        ROUND(100.0 * (v.sales_2025 / NULLIF(t.total_2025, 0) - v.sales_2024 / NULLIF(t.total_2024, 0)), 2) AS sales_share_change_pts,
        ROUND(100.0 * (v.liters_2025 / NULLIF(t.volume_2025, 0) - v.liters_2024 / NULLIF(t.volume_2024, 0)), 2) AS liters_share_change_pts,
        ROUND(v.price_per_liter_2025 - v.price_per_liter_2024, 2) AS price_change_per_liter,
        ROUND(v.price_per_liter_2025, 2) AS current_2025_price_per_liter
FROM  vendor_sales_liters v
CROSS JOIN  totals t
WHERE  v.sales_2024 IS NOT NULL
AND  v.sales_2025 IS NOT NULL
ORDER BY  sales_share_change_pts DESC;
--Sazerac Co Inc has the largest increase in sales share of 2.11 pts and volume of 2.8% with a $0.06 increase price per liter
--USDP / UNITED STATES DISTILLED PRODUCTS CO had a the biggest decrease in price per liter of any vendor of nearly  $20 with an increase in sales share (0.64 pts) and volume share (1.12%) meaning this vendor took a massive price cut to boost volume and market share.
--These top performing sales share vendors typically have a lower price per liter range of (11-15)

-- Dive into FIFTH GENERATION INC. to understand its sales share changes
WITH raw_vendor_sums AS (
SELECT  vendor_name,
        category_name,
        SUM(CASE WHEN YEAR(ordered_on) = 2024 THEN sales_dollars END) AS sales_2024,
        SUM(CASE WHEN YEAR(ordered_on) = 2025 THEN sales_dollars END) AS sales_2025,
        SUM(CASE WHEN YEAR(ordered_on) = 2024 THEN sales_liters END) AS liters_2024,
        SUM(CASE WHEN YEAR(ordered_on) = 2025 THEN sales_liters END) AS liters_2025
FROM  dbo.liquor_sales
WHERE  YEAR(ordered_on) IN (2024, 2025)
GROUP BY  vendor_name, category_name
),
vendor_sales_liters AS (
SELECT  vendor_name,
        category_name,
        sales_2024,
        sales_2025,
        liters_2024,
        liters_2025,
        sales_2024 / NULLIF(liters_2024, 0) AS price_per_liter_2024,
        sales_2025 / NULLIF(liters_2025, 0) AS price_per_liter_2025
FROM  raw_vendor_sums
),
totals AS (
SELECT  category_name,
        SUM(CASE WHEN YEAR(ordered_on) = 2024 THEN sales_dollars END) AS total_2024,
        SUM(CASE WHEN YEAR(ordered_on) = 2025 THEN sales_dollars END) AS total_2025,
        SUM(CASE WHEN YEAR(ordered_on) = 2024 THEN sales_liters END) AS volume_2024,
        SUM(CASE WHEN YEAR(ordered_on) = 2025 THEN sales_liters END) AS volume_2025
FROM  dbo.liquor_sales
GROUP BY  category_name
)
SELECT  v.category_name,
        ROUND(v.sales_2024 / 1000.0, 2) AS sales_2024_thousands,
        ROUND(v.sales_2025 / 1000.0, 2) AS sales_2025_thousands,
        ROUND(100.0 * v.sales_2024 / NULLIF(t.total_2024, 0), 2) AS market_share_2024,
        ROUND(100.0 * v.sales_2025 / NULLIF(t.total_2025, 0), 2) AS market_share_2025, 
        ROUND(100.0 * (v.sales_2025 / NULLIF(t.total_2025, 0) - v.sales_2024 / NULLIF(t.total_2024, 0)), 2) AS sales_share_change_pts,
        ROUND(100.0 * (v.liters_2025 / NULLIF(t.volume_2025, 0) - v.liters_2024 / NULLIF(t.volume_2024, 0)), 2) AS liters_share_change_pts,
        ROUND(v.price_per_liter_2025 - v.price_per_liter_2024, 2) AS price_change_per_liter,
        ROUND(v.price_per_liter_2025, 2) AS current_2025_price_per_liter
FROM  vendor_sales_liters v
JOIN  totals t
ON  t.category_name = v.category_name
WHERE  v.sales_2024 IS NOT NULL
AND  v.sales_2025 IS NOT NULL
AND  v.vendor_name LIKE '%FIFTH GENERATION%'
ORDER BY  sales_share_change_pts ASC;
--In AMERICAN VODKAS, FIFTH GENERATION sales share fell -28.36 pts and its volume share fell 17.4% between 2024 and 2025, the largest and only category share drop among this vendor. Price per liter rose slightly ($0.12) to $19.

-- Store count change and current price comparison
WITH vendor_yearly AS (
SELECT  vendor_name,
        YEAR(ordered_on) AS sales_year,
        COUNT(DISTINCT store_no) AS store_count,
        SUM(sales_dollars) AS total_sales,
        SUM(sales_liters) AS total_liters
FROM  dbo.liquor_sales
WHERE  YEAR(ordered_on) IN (2024, 2025)
AND   vendor_name IN ('SAZERAC COMPANY  INC', 'FIFTH GENERATION INC')
GROUP BY    vendor_name, YEAR(ordered_on)
)
SELECT  vendor_name,
        MAX(CASE WHEN sales_year = 2024 THEN store_count END) AS stores_2024,
        MAX(CASE WHEN sales_year = 2025 THEN store_count END) AS stores_2025,
        MAX(CASE WHEN sales_year = 2025 THEN store_count END) - MAX(CASE WHEN sales_year = 2024 THEN store_count END) AS store_change,
        ROUND(100.0 * (MAX(CASE WHEN sales_year = 2025 THEN store_count END) - MAX(CASE WHEN sales_year = 2024 THEN store_count END)) / NULLIF( MAX(CASE WHEN sales_year = 2024 THEN store_count END), 0), 2) AS store_change_pct,
        ROUND(MAX(CASE WHEN sales_year = 2025 THEN total_sales END) / NULLIF(MAX(CASE WHEN sales_year = 2025 THEN total_liters END), 0), 2) AS price_per_liter_2025
FROM  vendor_yearly
GROUP BY  vendor_name
ORDER BY  vendor_name;
-- Fifth Generation lost 3.01% of its store reach (63 stores) while averaging $19.08/L, compared to Sazerac, which gained 3.83% (82 stores) at $14.55/L. This suggests a possible relationship between higher pricing and declining store reach.

-- Liters per store change and 2025 price comparison
WITH vendor_yearly AS (
SELECT  vendor_name,
        YEAR(ordered_on) AS sales_year,
        COUNT(DISTINCT store_no) AS store_count,
        SUM(sales_liters) AS total_liters,
        SUM(sales_dollars) AS total_sales
FROM  dbo.liquor_sales
WHERE  YEAR(ordered_on) IN (2024, 2025)
AND  vendor_name IN ('SAZERAC COMPANY  INC', 'FIFTH GENERATION INC')
GROUP BY  vendor_name, YEAR(ordered_on)
),
vendor_metrics AS (
SELECT  vendor_name,
        sales_year,
        total_liters / NULLIF(store_count, 0) AS liters_per_store,
        total_sales / NULLIF(total_liters, 0) AS price_per_liter
FROM  vendor_yearly
)
SELECT  vendor_name,
        ROUND(MAX(CASE WHEN sales_year = 2024 THEN liters_per_store END), 2) AS liters_per_store_2024,
        ROUND(MAX(CASE WHEN sales_year = 2025 THEN liters_per_store END), 2) AS liters_per_store_2025,
        ROUND(MAX(CASE WHEN sales_year = 2025 THEN liters_per_store END) - MAX(CASE WHEN sales_year = 2024 THEN liters_per_store END), 2) AS liters_per_store_change,
        ROUND(100.0 * (MAX(CASE WHEN sales_year = 2025 THEN liters_per_store END) - MAX(CASE WHEN sales_year = 2024 THEN liters_per_store END)) / NULLIF(MAX(CASE WHEN sales_year = 2024 THEN liters_per_store END), 0), 2) AS liters_per_store_change_pct,
        ROUND(MAX(CASE WHEN sales_year = 2025 THEN price_per_liter END), 2) AS price_per_liter_2025
FROM  vendor_metrics
GROUP BY  vendor_name
ORDER BY  vendor_name;
--Fifth Generation experienced a 60.36% decline in average liters sold per store from 2024 to 2025, while Sazerac increased by 3.43%. Combined with Fifth Generation's declining store count, this suggests weakening sales volume and distribution reach compared to Sazerac.

-- American Vodka: Vendor Market Share Change & 2025 Pricing
WITH vendor_yearly AS (
SELECT  vendor_name,
        YEAR(ordered_on) AS sales_year,
        SUM(sales_dollars) AS total_sales,
        SUM(sales_liters) AS total_liters
FROM  dbo.liquor_sales
WHERE  YEAR(ordered_on) IN (2024, 2025)
AND  category_name = 'AMERICAN VODKAS'
GROUP BY  vendor_name, YEAR(ordered_on)
),
category_totals AS (
SELECT  YEAR(ordered_on) AS sales_year,
        SUM(sales_dollars) AS category_sales
FROM  dbo.liquor_sales
WHERE  YEAR(ordered_on) IN (2024, 2025)
AND  category_name = 'AMERICAN VODKAS'
GROUP BY  YEAR(ordered_on)
),
vendor_metrics AS (
SELECT  v.vendor_name,
        v.sales_year,
        v.total_sales,
        ROUND(v.total_sales / NULLIF(v.total_liters, 0), 2) AS price_per_liter,
        100.0 * v.total_sales / NULLIF(t.category_sales, 0) AS market_share
FROM  vendor_yearly v
JOIN  category_totals t
ON  v.sales_year = t.sales_year
)
SELECT  vendor_name,
        ROUND(MAX(CASE WHEN sales_year = 2024 THEN market_share END), 2) AS market_share_2024,
        ROUND(MAX(CASE WHEN sales_year = 2025 THEN market_share END), 2) AS market_share_2025,
        ROUND(MAX(CASE WHEN sales_year = 2025 THEN market_share END) - MAX(CASE WHEN sales_year = 2024 THEN market_share END), 2) AS market_share_change_pts,
        MAX(CASE WHEN sales_year = 2025 THEN price_per_liter END) AS price_per_liter_2025
FROM  vendor_metrics
GROUP BY  vendor_name
ORDER BY  market_share_change_pts DESC;
--Fifth Generation Inc. experienced the largest American Vodka market share decline (-28.36 percentage points), 
while Sazerac gained 3.88 percentage points. Fifth Generation also had a higher average 2025 price per liter ($19.08 vs. $7.46).
Further investigation is needed to determine whether pricing or distribution contributed to the 
decline.
