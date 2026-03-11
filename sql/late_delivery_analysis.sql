/*
================================================================================
KPI 4 | OPERATIONS — Late Delivery Rate (%)
================================================================================
Formula    : (Delivered orders where actual delivery > estimated delivery /
              Total delivered orders) × 100
MoM Change : % change in late delivery rate vs. the prior month
Date Range : 2017-01-01 → 2018-08-31 (excludes incomplete boundary months)
Table      : orders
================================================================================
*/

WITH

-- Step 1: Select delivery dates; exclude nulls and out-of-range records
-- Only rows with a confirmed delivery date are relevant
deliveries_cleaned AS (
    SELECT
        estimated_delivery_date     AS edd,
        delivered_customer_at       AS delivery_date
    FROM orders
    WHERE delivered_customer_at IS NOT NULL
      AND delivered_customer_at >= '2016-12-31'
      AND delivered_customer_at <  '2018-09-01'
),

-- Step 2: Flag orders where actual delivery exceeded the estimated date;
-- NULL (non-late) is intentional so COUNT() skips on-time deliveries
deliveries_flagged AS (
    SELECT
        edd,
        delivery_date,
        CASE
            WHEN delivery_date > edd THEN 'late'
        END                                             AS late_flag,
        DATE_TRUNC('month', delivery_date)::DATE        AS delivery_month
    FROM deliveries_cleaned
),

-- Step 3: Aggregate total and late deliveries per month
monthly_delivery_counts AS (
    SELECT
        delivery_month,
        COUNT(delivery_date)    AS total_deliveries,
        COUNT(late_flag)        AS late_deliveries          -- NULLs excluded by COUNT()
    FROM deliveries_flagged
    GROUP BY delivery_month
),

-- Step 4: Calculate late delivery percentage per month
late_delivery_rate AS (
    SELECT
        delivery_month,
        total_deliveries,
        late_deliveries,
        ROUND((100 * late_deliveries)::NUMERIC / total_deliveries, 2)   AS late_delivery_pct
    FROM monthly_delivery_counts
    ORDER BY delivery_month
),

-- Step 5: Compute MoM % change in the late delivery rate using LAG();
-- NULLIF prevents division-by-zero when the prior month's rate is 0
late_delivery_mom_change AS (
    SELECT
        *,
        ROUND(
            (
                100.0 * (
                    late_delivery_pct
                    - LAG(late_delivery_pct) OVER (ORDER BY delivery_month)
                )
            )
            / NULLIF(LAG(late_delivery_pct) OVER (ORDER BY delivery_month), 0),
        2)  AS late_delivery_pct_mom_change
    FROM late_delivery_rate
    ORDER BY delivery_month
)

-- Final output: Monthly late delivery rate with MoM change
SELECT *
FROM late_delivery_mom_change;