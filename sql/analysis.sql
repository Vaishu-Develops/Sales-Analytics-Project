-- ============================================================================
-- SUPERSTORE SALES ANALYTICS: 25 SQL INTERVIEW QUERIES
-- ============================================================================
-- Table: superstore
-- Columns:
--   row_id, order_id, order_date, ship_date, ship_mode, customer_id,
--   customer_name, segment, country, city, state, postal_code, region,
--   product_id, category, sub_category, product_name, sales
-- Dialect: PostgreSQL (standard ANSI SQL; easily adaptable to MySQL/SQL Server)
-- ============================================================================


-- ----------------------------------------------------------------------------
-- 1. Aggregate Functions & KPI Baseline
-- Business Question: What are the overall business KPIs (Total Sales, Total
-- Orders, Total Customers, Average Line-Item Sales, Min/Max Sale)?
-- ----------------------------------------------------------------------------
SELECT
    ROUND(SUM(sales)::numeric, 2)             AS total_sales,
    COUNT(DISTINCT order_id)                  AS total_orders,
    COUNT(DISTINCT customer_id)               AS total_customers,
    COUNT(*)                                  AS total_line_items,
    ROUND(AVG(sales)::numeric, 2)             AS avg_line_item_sales,
    ROUND(MIN(sales)::numeric, 2)             AS min_sale,
    ROUND(MAX(sales)::numeric, 2)             AS max_sale
FROM superstore;


-- ----------------------------------------------------------------------------
-- 2. GROUP BY: Category Revenue Breakdown
-- Business Question: How much total revenue and what percentage of orders does
-- each product Category generate?
-- ----------------------------------------------------------------------------
SELECT
    category,
    COUNT(DISTINCT order_id)                  AS unique_orders,
    ROUND(SUM(sales)::numeric, 2)             AS total_sales,
    ROUND(AVG(sales)::numeric, 2)             AS avg_sale
FROM superstore
GROUP BY category
ORDER BY total_sales DESC;


-- ----------------------------------------------------------------------------
-- 3. GROUP BY + HAVING: High-Revenue States
-- Business Question: Which states have generated more than $100,000 in total
-- sales?
-- ----------------------------------------------------------------------------
SELECT
    state,
    COUNT(DISTINCT order_id)                  AS total_orders,
    ROUND(SUM(sales)::numeric, 2)             AS total_sales
FROM superstore
GROUP BY state
HAVING SUM(sales) > 100000
ORDER BY total_sales DESC;


-- ----------------------------------------------------------------------------
-- 4. GROUP BY + HAVING: Repeat High-Value Customers
-- Business Question: Which customers have placed at least 10 unique orders and
-- spent over $5,000 in total?
-- ----------------------------------------------------------------------------
SELECT
    customer_id,
    customer_name,
    COUNT(DISTINCT order_id)                  AS order_count,
    ROUND(SUM(sales)::numeric, 2)             AS lifetime_sales
FROM superstore
GROUP BY customer_id, customer_name
HAVING COUNT(DISTINCT order_id) >= 10
   AND SUM(sales) > 5000
ORDER BY lifetime_sales DESC;


-- ----------------------------------------------------------------------------
-- 5. CASE WHEN: Order Size Tiering
-- Business Question: How are line items distributed across Small (<$50),
-- Medium ($50–$250), and Large (>$250) transaction tiers?
-- ----------------------------------------------------------------------------
SELECT
    CASE
        WHEN sales < 50 THEN 'Small (< $50)'
        WHEN sales BETWEEN 50 AND 250 THEN 'Medium ($50 - $250)'
        ELSE 'Large (> $250)'
    END                                       AS order_tier,
    COUNT(*)                                  AS line_item_count,
    ROUND(SUM(sales)::numeric, 2)             AS total_sales
FROM superstore
GROUP BY order_tier
ORDER BY total_sales DESC;


-- ----------------------------------------------------------------------------
-- 6. CASE WHEN + Aggregate: Pivoted Regional Sales by Category
-- Business Question: What is the total sales for each Category broken down
-- side-by-side across all four Regions?
-- ----------------------------------------------------------------------------
SELECT
    category,
    ROUND(SUM(CASE WHEN region = 'West'    THEN sales ELSE 0 END)::numeric, 2) AS west_sales,
    ROUND(SUM(CASE WHEN region = 'East'    THEN sales ELSE 0 END)::numeric, 2) AS east_sales,
    ROUND(SUM(CASE WHEN region = 'Central' THEN sales ELSE 0 END)::numeric, 2) AS central_sales,
    ROUND(SUM(CASE WHEN region = 'South'   THEN sales ELSE 0 END)::numeric, 2) AS south_sales,
    ROUND(SUM(sales)::numeric, 2)                                              AS total_sales
FROM superstore
GROUP BY category
ORDER BY total_sales DESC;


-- ----------------------------------------------------------------------------
-- 7. CASE WHEN: Shipping SLA Compliance
-- Business Question: What percentage of orders are shipped within 3 days
-- (Fast) vs. 4+ days (Standard/Slow)?
-- ----------------------------------------------------------------------------
SELECT
    CASE
        WHEN (ship_date - order_date) <= 3 THEN 'Fast (<= 3 Days)'
        ELSE 'Standard/Slow (4+ Days)'
    END                                       AS delivery_speed,
    COUNT(DISTINCT order_id)                  AS order_count,
    ROUND(SUM(sales)::numeric, 2)             AS total_sales
FROM superstore
GROUP BY delivery_speed;


-- ----------------------------------------------------------------------------
-- 8. Subquery (Scalar): Above-Average Orders
-- Business Question: Which individual line items exceed the overall average
-- line-item sale value?
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    customer_name,
    category,
    sub_category,
    ROUND(sales::numeric, 2)                  AS sales
FROM superstore
WHERE sales > (SELECT AVG(sales) FROM superstore)
ORDER BY sales DESC
LIMIT 20;


-- ----------------------------------------------------------------------------
-- 9. Subquery (Derived Table): Average Order Value (AOV) by Segment
-- Business Question: What is the true Average Order Value (AOV) per Segment
-- (aggregating line items to the order_id level first)?
-- ----------------------------------------------------------------------------
SELECT
    segment,
    COUNT(order_id)                           AS total_orders,
    ROUND(AVG(order_total)::numeric, 2)       AS avg_order_value
FROM (
    SELECT
        order_id,
        segment,
        SUM(sales) AS order_total
    FROM superstore
    GROUP BY order_id, segment
) AS order_summary
GROUP BY segment
ORDER BY avg_order_value DESC;


-- ----------------------------------------------------------------------------
-- 10. Subquery (IN): Customers Buying Both Technology and Furniture
-- Business Question: Which customers have purchased from both the Technology
-- and Furniture categories?
-- ----------------------------------------------------------------------------
SELECT DISTINCT
    customer_id,
    customer_name
FROM superstore
WHERE category = 'Technology'
  AND customer_id IN (
      SELECT customer_id
      FROM superstore
      WHERE category = 'Furniture'
  )
ORDER BY customer_name;


-- ----------------------------------------------------------------------------
-- 11. CTE: Top 5 Cities by Revenue Share (%)
-- Business Question: What are the top 5 cities by total sales, and what
-- percentage of total company revenue does each represent?
-- ----------------------------------------------------------------------------
WITH city_sales AS (
    SELECT
        city,
        state,
        SUM(sales) AS total_sales
    FROM superstore
    GROUP BY city, state
),
grand_total AS (
    SELECT SUM(sales) AS company_sales FROM superstore
)
SELECT
    c.city,
    c.state,
    ROUND(c.total_sales::numeric, 2)                                   AS total_sales,
    ROUND((c.total_sales / g.company_sales * 100)::numeric, 2)         AS pct_of_total_sales
FROM city_sales c
CROSS JOIN grand_total g
ORDER BY c.total_sales DESC
LIMIT 5;


-- ----------------------------------------------------------------------------
-- 12. CTE + HAVING: Cities Above Regional Average Sales
-- Business Question: Which cities generate more total sales than the average
-- city in the dataset?
-- ----------------------------------------------------------------------------
WITH city_totals AS (
    SELECT
        city,
        region,
        SUM(sales) AS total_sales
    FROM superstore
    GROUP BY city, region
)
SELECT
    city,
    region,
    ROUND(total_sales::numeric, 2)            AS total_sales
FROM city_totals
WHERE total_sales > (SELECT AVG(total_sales) FROM city_totals)
ORDER BY total_sales DESC
LIMIT 15;


-- ----------------------------------------------------------------------------
-- 13. Window Function (RANK): Ranking Sub-Categories by Sales
-- Business Question: How does each Sub-Category rank overall by total sales?
-- ----------------------------------------------------------------------------
SELECT
    sub_category,
    category,
    ROUND(SUM(sales)::numeric, 2)             AS total_sales,
    RANK() OVER (ORDER BY SUM(sales) DESC)    AS sales_rank
FROM superstore
GROUP BY sub_category, category
ORDER BY sales_rank;


-- ----------------------------------------------------------------------------
-- 14. Window Function (DENSE_RANK): Top 3 Sub-Categories per Category
-- Business Question: What are the top 3 best-selling Sub-Categories within
-- each Category?
-- ----------------------------------------------------------------------------
WITH subcat_ranked AS (
    SELECT
        category,
        sub_category,
        ROUND(SUM(sales)::numeric, 2) AS total_sales,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY SUM(sales) DESC
        ) AS cat_rank
    FROM superstore
    GROUP BY category, sub_category
)
SELECT
    category,
    sub_category,
    total_sales,
    cat_rank
FROM subcat_ranked
WHERE cat_rank <= 3
ORDER BY category, cat_rank;


-- ----------------------------------------------------------------------------
-- 15. Window Function (ROW_NUMBER): First Order Date per Customer
-- Business Question: When did each customer place their very first order, and
-- what was the first product they bought?
-- ----------------------------------------------------------------------------
WITH customer_orders AS (
    SELECT
        customer_id,
        customer_name,
        order_id,
        order_date,
        product_name,
        sales,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_date ASC, row_id ASC
        ) AS order_seq
    FROM superstore
)
SELECT
    customer_id,
    customer_name,
    order_id                                  AS first_order_id,
    order_date                                AS first_order_date,
    product_name                              AS first_product,
    ROUND(sales::numeric, 2)                  AS first_item_sales
FROM customer_orders
WHERE order_seq = 1
ORDER BY first_order_date ASC
LIMIT 20;


-- ----------------------------------------------------------------------------
-- 16. Window Function (ROW_NUMBER): Top-Selling Product per Region
-- Business Question: Which single product generated the highest total sales
-- in each Region?
-- ----------------------------------------------------------------------------
WITH regional_products AS (
    SELECT
        region,
        product_name,
        SUM(sales) AS total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY region
            ORDER BY SUM(sales) DESC
        ) AS rn
    FROM superstore
    GROUP BY region, product_name
)
SELECT
    region,
    product_name,
    ROUND(total_sales::numeric, 2)            AS total_sales
FROM regional_products
WHERE rn = 1
ORDER BY total_sales DESC;


-- ----------------------------------------------------------------------------
-- 17. Window Function (Running Total): Cumulative Monthly Sales
-- Business Question: What is the cumulative (running total) revenue month by
-- month across the entire 2015–2018 timeline?
-- ----------------------------------------------------------------------------
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS sales_month,
        SUM(sales)                            AS monthly_revenue
    FROM superstore
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT
    sales_month,
    ROUND(monthly_revenue::numeric, 2)        AS monthly_revenue,
    ROUND(SUM(monthly_revenue) OVER (
        ORDER BY sales_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )::numeric, 2)                            AS cumulative_revenue
FROM monthly_sales
ORDER BY sales_month;


-- ----------------------------------------------------------------------------
-- 18. Window Function (LAG): Month-over-Month (MoM) Sales Growth %
-- Business Question: What is the Month-over-Month (MoM) revenue growth rate?
-- ----------------------------------------------------------------------------
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS sales_month,
        SUM(sales)                            AS monthly_revenue
    FROM superstore
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT
    sales_month,
    ROUND(monthly_revenue::numeric, 2)        AS current_month_sales,
    ROUND(LAG(monthly_revenue) OVER (
        ORDER BY sales_month
    )::numeric, 2)                            AS prev_month_sales,
    ROUND((
        (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY sales_month))
        / NULLIF(LAG(monthly_revenue) OVER (ORDER BY sales_month), 0) * 100
    )::numeric, 2)                            AS mom_growth_pct
FROM monthly_sales
ORDER BY sales_month;


-- ----------------------------------------------------------------------------
-- 19. Window Function (LAG): Year-over-Year (YoY) Annual Growth %
-- Business Question: How did annual sales grow Year-over-Year from 2015 to 2018?
-- ----------------------------------------------------------------------------
WITH annual_sales AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::int    AS order_year,
        SUM(sales)                            AS total_sales
    FROM superstore
    GROUP BY EXTRACT(YEAR FROM order_date)
)
SELECT
    order_year,
    ROUND(total_sales::numeric, 2)            AS total_sales,
    ROUND(LAG(total_sales) OVER (
        ORDER BY order_year
    )::numeric, 2)                            AS prev_year_sales,
    ROUND((
        (total_sales - LAG(total_sales) OVER (ORDER BY order_year))
        / NULLIF(LAG(total_sales) OVER (ORDER BY order_year), 0) * 100
    )::numeric, 2)                            AS yoy_growth_pct
FROM annual_sales
ORDER BY order_year;


-- ----------------------------------------------------------------------------
-- 20. Window Function (Moving Average): 3-Month Rolling Average Sales
-- Business Question: What is the 3-month rolling average of monthly sales to
-- smooth out seasonal spikes?
-- ----------------------------------------------------------------------------
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS sales_month,
        SUM(sales)                            AS monthly_revenue
    FROM superstore
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT
    sales_month,
    ROUND(monthly_revenue::numeric, 2)        AS monthly_revenue,
    ROUND(AVG(monthly_revenue) OVER (
        ORDER BY sales_month
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    )::numeric, 2)                            AS rolling_3m_avg
FROM monthly_sales
ORDER BY sales_month;


-- ----------------------------------------------------------------------------
-- 21. Window Function (SUM OVER PARTITION): Customer Share of Segment Revenue
-- Business Question: For the top 10 customers, what percentage of their
-- respective Segment's total revenue do they represent?
-- ----------------------------------------------------------------------------
WITH cust_seg AS (
    SELECT
        customer_id,
        customer_name,
        segment,
        SUM(sales) AS customer_sales
    FROM superstore
    GROUP BY customer_id, customer_name, segment
)
SELECT
    customer_id,
    customer_name,
    segment,
    ROUND(customer_sales::numeric, 2)         AS customer_sales,
    ROUND((customer_sales / SUM(customer_sales) OVER (
        PARTITION BY segment
    ) * 100)::numeric, 2)                     AS pct_of_segment_sales
FROM cust_seg
ORDER BY customer_sales DESC
LIMIT 10;


-- ----------------------------------------------------------------------------
-- 22. CTE + Window Function (NTILE): Customer Spend Quartiles
-- Business Question: How can we segment all 793 customers into 4 spend
-- quartiles (VIP, High, Medium, Low) based on lifetime sales?
-- ----------------------------------------------------------------------------
WITH customer_ltv AS (
    SELECT
        customer_id,
        customer_name,
        SUM(sales) AS lifetime_sales
    FROM superstore
    GROUP BY customer_id, customer_name
),
quartiles AS (
    SELECT
        customer_id,
        customer_name,
        lifetime_sales,
        NTILE(4) OVER (ORDER BY lifetime_sales DESC) AS spend_quartile
    FROM customer_ltv
)
SELECT
    spend_quartile,
    CASE spend_quartile
        WHEN 1 THEN 'Tier 1: VIP (Top 25%)'
        WHEN 2 THEN 'Tier 2: High'
        WHEN 3 THEN 'Tier 3: Medium'
        WHEN 4 THEN 'Tier 4: Low (Bottom 25%)'
    END                                       AS customer_tier,
    COUNT(*)                                  AS customer_count,
    ROUND(SUM(lifetime_sales)::numeric, 2)    AS tier_total_sales,
    ROUND(AVG(lifetime_sales)::numeric, 2)    AS tier_avg_sales
FROM quartiles
GROUP BY spend_quartile
ORDER BY spend_quartile;


-- ----------------------------------------------------------------------------
-- 23. CTE + Window Function (LEAD): Days Between Consecutive Orders
-- Business Question: For repeat customers, what is the average number of days
-- between consecutive orders?
-- ----------------------------------------------------------------------------
WITH distinct_orders AS (
    SELECT DISTINCT
        customer_id,
        order_id,
        order_date
    FROM superstore
),
order_gaps AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        LEAD(order_date) OVER (
            PARTITION BY customer_id
            ORDER BY order_date
        ) - order_date AS days_to_next_order
    FROM distinct_orders
)
SELECT
    ROUND(AVG(days_to_next_order)::numeric, 2) AS avg_days_between_orders,
    MIN(days_to_next_order)                    AS min_days_between_orders,
    MAX(days_to_next_order)                    AS max_days_between_orders
FROM order_gaps
WHERE days_to_next_order IS NOT NULL;


-- ----------------------------------------------------------------------------
-- 24. GROUP BY + HAVING: Multi-Item Orders Analysis
-- Business Question: How many orders contain 5 or more line items, and what is
-- their combined revenue?
-- ----------------------------------------------------------------------------
WITH large_orders AS (
    SELECT
        order_id,
        COUNT(*)   AS item_count,
        SUM(sales) AS order_total
    FROM superstore
    GROUP BY order_id
    HAVING COUNT(*) >= 5
)
SELECT
    COUNT(*)                                  AS multi_item_order_count,
    ROUND(SUM(order_total)::numeric, 2)       AS combined_sales,
    ROUND(AVG(order_total)::numeric, 2)       AS avg_large_order_value
FROM large_orders;


-- ----------------------------------------------------------------------------
-- 25. CTE + DENSE_RANK: Top 2 States per Region by Revenue
-- Business Question: Which 2 states lead total sales in each of the 4 Regions?
-- ----------------------------------------------------------------------------
WITH state_region_sales AS (
    SELECT
        region,
        state,
        SUM(sales) AS total_sales,
        DENSE_RANK() OVER (
            PARTITION BY region
            ORDER BY SUM(sales) DESC
        ) AS region_rank
    FROM superstore
    GROUP BY region, state
)
SELECT
    region,
    state,
    ROUND(total_sales::numeric, 2)            AS total_sales,
    region_rank
FROM state_region_sales
WHERE region_rank <= 2
ORDER BY region, region_rank;

