/*
================================================================================
KPI 5 | SELLER STABILITY — Top 10 Seller Revenue Share (%)
================================================================================
Formula    : (Revenue from top 10 sellers / Total platform revenue) × 100
Revenue    : SUM(payment_value) for delivered orders
Ranking    : Sellers ranked by monthly revenue using DENSE_RANK()
Date Range : 2017-01-01 onwards (excludes incomplete 2016 data)
Tables     : orders, order_payments, order_items
================================================================================
*/

WITH

-- Step 1a: Pre-aggregate payments at order level to handle split/multiple payments
payments_agg AS (
    SELECT
        order_id,
        SUM(payment_value)  AS total_payment
    FROM order_payments
    GROUP BY order_id
),

-- Step 1b: Filter orders to delivered status and truncate to purchase month
orders_filtered AS (
    SELECT
        order_id,
        DATE_TRUNC('month', purchase_at)::DATE  AS purchase_month
    FROM orders
    WHERE order_status = 'delivered'
      AND EXTRACT(YEAR FROM purchase_at) > 2016
),

-- Step 1c: Extract seller per order item for the seller-level aggregation
order_sellers AS (
    SELECT
        order_id,
        seller_id
    FROM order_items
),

-- Step 2: Join all three sources to produce one row per order × seller
orders_with_revenue AS (
    SELECT
        o.order_id,
        o.purchase_month,
        p.total_payment,
        i.seller_id
    FROM orders_filtered     AS o
    JOIN payments_agg        AS p ON o.order_id = p.order_id
    JOIN order_sellers       AS i ON o.order_id = i.order_id
),

-- Step 3: Aggregate revenue by seller per month and rank sellers;
-- DENSE_RANK() ensures no rank gaps when sellers are tied
seller_monthly_revenue AS (
    SELECT
        purchase_month,
        seller_id,
        ROUND(SUM(total_payment)::NUMERIC, 2)                                       AS seller_revenue,
        DENSE_RANK() OVER (PARTITION BY purchase_month ORDER BY SUM(total_payment) DESC) AS revenue_rank
    FROM orders_with_revenue
    GROUP BY purchase_month, seller_id
),

-- Step 4: Label the top 10 sellers per month;
-- NULL for sellers outside the top 10 allows SUM() to skip them in Step 5
seller_revenue_tagged AS (
    SELECT
        seller_id,
        purchase_month,
        seller_revenue,
        revenue_rank,
        CASE
            WHEN revenue_rank <= 10 THEN seller_revenue
        END AS top_10_revenue                               -- NULL for sellers ranked > 10
    FROM seller_monthly_revenue
    ORDER BY purchase_month, revenue_rank
),

-- Step 5: Sum total platform revenue and top 10 revenue per month
monthly_revenue_totals AS (
    SELECT
        purchase_month,
        SUM(seller_revenue)     AS total_platform_revenue,
        SUM(top_10_revenue)     AS top_10_total_revenue     -- NULLs excluded by SUM()
    FROM seller_revenue_tagged
    GROUP BY purchase_month
    ORDER BY purchase_month
),

-- Step 6: Calculate the revenue share percentage held by the top 10 sellers
top10_revenue_share AS (
    SELECT
        purchase_month,
        total_platform_revenue,
        top_10_total_revenue,
        ROUND((100 * top_10_total_revenue) / total_platform_revenue, 2)  AS top_10_revenue_share_pct
    FROM monthly_revenue_totals
    ORDER BY purchase_month
)

-- Final output: Monthly revenue share of the top 10 sellers
SELECT *
FROM top10_revenue_share;