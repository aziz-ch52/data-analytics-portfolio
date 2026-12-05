-- ============================================================================
-- File: 04_advanced_queries.sql
-- Purpose: Window functions, MoM growth, category rankings, and RFM segmentation
-- ============================================================================

USE retail_orders_db;

-- 1. Monthly Revenue Trend with Month-over-Month (MoM) Growth & Running Total
WITH monthly_sales AS (
    SELECT
        order_month,
        COUNT(order_id)             AS total_orders,
        ROUND(SUM(net_revenue), 2)  AS monthly_revenue
    FROM fact_orders
    WHERE order_status != 'Cancelled'
    GROUP BY order_month
)
SELECT
    order_month,
    total_orders,
    monthly_revenue,
    LAG(monthly_revenue) OVER (ORDER BY order_month)                        AS prev_month_revenue,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY order_month)) * 100.0
        / NULLIF(LAG(monthly_revenue) OVER (ORDER BY order_month), 0), 2
    )                                                                       AS mom_growth_pct,
    SUM(monthly_revenue) OVER (ORDER BY order_month)                        AS cumulative_revenue
FROM monthly_sales
ORDER BY order_month;

-- 2. Top 3 Products Within Each Category (DENSE_RANK Partitioning)
WITH product_rankings AS (
    SELECT
        p.category,
        p.sub_category,
        p.product_name,
        COUNT(f.order_id)                                                   AS total_orders,
        ROUND(SUM(f.net_revenue), 2)                                        AS product_revenue,
        ROUND(
            SUM(f.net_revenue) * 100.0
            / SUM(SUM(f.net_revenue)) OVER (PARTITION BY p.category), 2
        )                                                                   AS category_share_pct,
        DENSE_RANK() OVER (
            PARTITION BY p.category
            ORDER BY SUM(f.net_revenue) DESC
        )                                                                   AS category_rank
    FROM fact_orders f
    JOIN dim_products p ON f.product_id = p.product_id
    GROUP BY p.category, p.sub_category, p.product_name
)
SELECT *
FROM product_rankings
WHERE category_rank <= 3
ORDER BY category, category_rank;

-- 3. Customer RFM (Recency, Frequency, Monetary) Value Segmentation
WITH customer_metrics AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.state,
        DATEDIFF((SELECT MAX(order_date) FROM fact_orders), MAX(f.order_date))   AS recency_days,
        COUNT(f.order_id)                                                       AS frequency,
        ROUND(SUM(f.net_revenue), 2)                                            AS monetary_value
    FROM fact_orders f
    JOIN dim_customers c ON f.customer_id = c.customer_id
    WHERE f.order_status = 'Delivered'
    GROUP BY c.customer_id, c.customer_name, c.state
),
rfm_scores AS (
    SELECT
        *,
        NTILE(4) OVER (ORDER BY recency_days ASC)   AS r_score,
        NTILE(4) OVER (ORDER BY frequency DESC)     AS f_score,
        NTILE(4) OVER (ORDER BY monetary_value DESC) AS m_score
    FROM customer_metrics
)
SELECT
    CASE
        WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Champions'
        WHEN f_score >= 3 AND m_score >= 2                  THEN 'Loyal Customers'
        WHEN r_score <= 2 AND monetary_value >= 25000       THEN 'At-Risk High Spenders'
        ELSE 'Standard / Occasional'
    END                                 AS customer_segment,
    COUNT(customer_id)                  AS customer_count,
    ROUND(AVG(recency_days), 1)         AS avg_recency_days,
    ROUND(AVG(frequency), 1)            AS avg_orders,
    ROUND(SUM(monetary_value), 2)       AS segment_revenue
FROM rfm_scores
GROUP BY customer_segment
ORDER BY segment_revenue DESC;

-- 4. Pareo (80/20) Revenue Concentration Across Products
WITH product_pareto AS (
    SELECT
        p.product_name,
        p.category,
        ROUND(SUM(f.net_revenue), 2) AS product_revenue,
        ROUND(
            SUM(SUM(f.net_revenue)) OVER (ORDER BY SUM(f.net_revenue) DESC) * 100.0
            / SUM(SUM(f.net_revenue)) OVER (), 2
        ) AS cumulative_revenue_pct
    FROM fact_orders f
    JOIN dim_products p ON f.product_id = p.product_id
    GROUP BY p.product_name, p.category
)
SELECT
    product_name,
    category,
    product_revenue,
    cumulative_revenue_pct,
    CASE WHEN cumulative_revenue_pct <= 80.0 THEN 'Core 80% Driver' ELSE 'Long Tail' END AS pareto_tier
FROM product_pareto
ORDER BY product_revenue DESC;