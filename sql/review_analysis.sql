/*
================================================================================
KPI 3 | SATISFACTION — Low Review Rate (%)
================================================================================
Formula    : (Orders with review score ≤ 2 / Total reviewed orders) × 100
Scope      : Delivered orders with a submitted review only
Date Range : 2017-01-01 → 2018-08-31 (excludes incomplete boundary months)
Tables     : orders, reviews
================================================================================
*/

WITH

-- Step 1: Join orders with reviews; filter to delivered orders within date range
-- Truncate review date to month for monthly aggregation
delivered_reviews AS (
    SELECT
        r.review_score,
        DATE_TRUNC('month', r.review_creation_date)::DATE   AS review_month
    FROM orders     AS o
    JOIN reviews    AS r ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
      AND DATE_TRUNC('month', r.review_creation_date)::DATE >= '2017-01-01'
      AND DATE_TRUNC('month', r.review_creation_date)::DATE <  '2018-09-01'
),

-- Step 2: Tag scores of 1 or 2 as low reviews using CASE;
-- NULL for scores > 2 allows COUNT() to naturally skip them in Step 3
reviews_tagged AS (
    SELECT
        review_month,
        review_score,
        CASE
            WHEN review_score <= 2 THEN review_score
        END AS low_review_score
    FROM delivered_reviews
),

-- Step 3: Count total reviews and low reviews per month
monthly_review_counts AS (
    SELECT
        review_month,
        COUNT(review_score)     AS total_reviews,
        COUNT(low_review_score) AS low_reviews           -- NULLs are ignored by COUNT()
    FROM reviews_tagged
    GROUP BY review_month
),

-- Step 4: Calculate low review percentage and order chronologically
low_review_rate AS (
    SELECT
        review_month,
        total_reviews,
        low_reviews,
        ROUND((100 * low_reviews)::NUMERIC / total_reviews, 2)  AS low_review_rate_pct
    FROM monthly_review_counts
    ORDER BY review_month
)

-- Final output: Monthly low review rate for delivered orders
SELECT *
FROM low_review_rate;