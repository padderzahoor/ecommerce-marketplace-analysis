/*
================================================================================
KPI 2 | RETENTION — 90-Day Repeat Purchase Rate (%)
================================================================================
Formula  : (Customers with a 2nd order within 90 days of 1st order /
            Total customers in cohort) × 100
Cohort   : Grouped by the month of a customer's very first order (birth_month)
Tables   : orders, customers
Date Range: 2017-01-01 → 2018-08-31 (excludes incomplete boundary months)
================================================================================
*/

WITH

-- Step 1: Map each order to a unique customer and cast purchase date to DATE
customer_orders AS (
    SELECT
        o.customer_id,
        c.customer_unique_id,                   -- deduplication key across orders
        o.purchase_at::DATE AS order_date
    FROM orders     AS o
    JOIN customers  AS c ON o.customer_id = c.customer_id
),

-- Step 2: Assign each customer their first-ever order date (birth_date)
-- Window function avoids a self-join and keeps one row per order
customer_with_birth_date AS (
    SELECT
        customer_unique_id,
        order_date,
        MIN(order_date) OVER (PARTITION BY customer_unique_id) AS birth_date
    FROM customer_orders
    -- Restrict to analysis window; exclude records outside the date range
    WHERE order_date > '2016-12-31'
      AND order_date < '2018-09-01'
),

-- Step 3: Calculate days between each order and the customer's birth_date;
-- flag orders that qualify as a repeat event (1–90 days after first purchase)
repeat_flags AS (
    SELECT
        customer_unique_id,
        order_date,
        birth_date,
        (order_date - birth_date)               AS days_since_first_order,
        CASE
            WHEN (order_date - birth_date) > 0
             AND (order_date - birth_date) <= 90
            THEN 1
            ELSE 0
        END                                     AS is_90d_repeat_event
    FROM customer_with_birth_date
),

-- Step 4: Promote the repeat flag to the customer level using MAX();
-- if any order for this customer is a qualifying repeat, they are a "repeater"
customer_repeat_status AS (
    SELECT
        customer_unique_id,
        order_date,
        birth_date,
        DATE_TRUNC('month', birth_date)::DATE   AS birth_month,     -- cohort key
        MAX(is_90d_repeat_event) OVER (PARTITION BY customer_unique_id) AS customer_is_repeater
    FROM repeat_flags
),

-- Step 5: Aggregate by birth cohort month to calculate the retention rate
cohort_retention AS (
    SELECT
        birth_month,
        COUNT(DISTINCT customer_unique_id)                                              AS total_cohort_size,
        COUNT(DISTINCT CASE WHEN customer_is_repeater = 1 THEN customer_unique_id END)  AS unique_repeaters,
        ROUND(
            100.0
            * COUNT(DISTINCT CASE WHEN customer_is_repeater = 1 THEN customer_unique_id END)
            / COUNT(DISTINCT customer_unique_id),
        2)                                                                              AS retention_rate_pct
    FROM customer_repeat_status
    GROUP BY birth_month
    ORDER BY birth_month
)

-- Final output: 90-day repeat purchase rate by customer cohort month
SELECT *
FROM cohort_retention;