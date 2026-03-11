/*
================================================================================
KPI 1 | GROWTH — Month-over-Month (MoM) Revenue Growth (%)
================================================================================
Formula : ((Revenue_M − Revenue_M-1) / Revenue_M-1) × 100
Revenue  : SUM(payment_value) for delivered orders, grouped by purchase_at month
Tables   : orders, order_payments
================================================================================
*/

WITH

-- Step 1: Join orders with payments to get order status and payment value
order_payments_joined AS (
    SELECT
        o.purchase_at,
        o.order_status,
        p.payment_value
    FROM orders             AS o
    JOIN order_payments     AS p ON o.order_id = p.order_id
),

-- Step 2: Extract year and month; filter to delivered orders only
delivered_monthly AS (
    SELECT
        EXTRACT(YEAR  FROM purchase_at) AS yr,
        EXTRACT(MONTH FROM purchase_at) AS mo,
        payment_value                   AS payment
    FROM order_payments_joined
    WHERE order_status = 'delivered'
),

-- Step 3: Exclude incomplete 2016 data (dataset starts mid-year)
filtered_dates AS (
    SELECT *
    FROM delivered_monthly
    WHERE yr > 2016
),

-- Step 4: Aggregate monthly revenue and pull the previous month's total
-- using LAG(); default to current month when no prior row exists (first month)
monthly_revenue AS (
    SELECT
        yr,
        mo,
        SUM(payment)                                                    AS month_sum,
        LAG(SUM(payment), 1, SUM(payment)) OVER (ORDER BY yr, mo)      AS prev_sum
    FROM filtered_dates
    GROUP BY yr, mo
    ORDER BY yr, mo
),

-- Step 5: Calculate absolute change and percentage change; round for readability
mom_growth AS (
    SELECT
        yr,
        mo,
        ROUND(month_sum)                                    AS month_revenue,
        ROUND(prev_sum)                                     AS prev_month_revenue,
        ROUND(month_sum - prev_sum)                         AS revenue_change,
        ROUND((100.0 * (month_sum - prev_sum)) / prev_sum)  AS mom_growth_pct
    FROM monthly_revenue
)

-- Final output: MoM revenue growth by year and month
SELECT *
FROM mom_growth
;