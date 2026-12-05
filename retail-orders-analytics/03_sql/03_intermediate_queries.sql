-- ============================================================================
-- File: 03_intermediate_queries.sql
-- Purpose: Discount margin impact, regional SLA logistics, and demographic analysis
-- ============================================================================

USE retail_orders_db;

-- 1. Discount Tier Impact on Volume, Revenue & Average Order Value
SELECT
    CONCAT(ROUND(discount * 100, 0), '%')           AS discount_tier,
    COUNT(order_id)                                 AS total_orders,
    ROUND(SUM(gross_revenue), 2)                    AS gross_revenue,
    ROUND(SUM(net_revenue), 2)                      AS net_revenue,
    ROUND(SUM(gross_revenue - net_revenue), 2)      AS margin_given_away,
    ROUND(AVG(net_revenue), 2)                      AS avg_order_value
FROM fact_orders
GROUP BY discount
ORDER BY discount ASC;

-- 2. State-Level Revenue, Return Rate & Delivery SLA
SELECT
    c.state,
    COUNT(f.order_id)                               AS total_orders,
    COUNT(DISTINCT f.customer_id)                   AS active_customers,
    ROUND(SUM(f.net_revenue), 2)                    AS total_net_revenue,
    ROUND(AVG(CASE WHEN f.order_status = 'Delivered' THEN f.delivery_days END), 2) AS avg_delivery_days,
    ROUND(
        SUM(CASE WHEN f.order_status IN ('Returned', 'Cancelled') THEN 1 ELSE 0 END) * 100.0
        / COUNT(f.order_id), 2
    )                                               AS return_cancel_rate_pct
FROM fact_orders f
JOIN dim_customers c ON f.customer_id = c.customer_id
GROUP BY c.state
ORDER BY total_net_revenue DESC;

-- 3. Delivery Speed vs. Customer Rating Correlation (Delivered & Returned Orders)
SELECT
    delivery_days,
    COUNT(order_id)                                                         AS order_count,
    ROUND(AVG(NULLIF(rating, 0)), 2)                                        AS avg_customer_rating,
    SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END)              AS returned_orders,
    ROUND(
        SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END) * 100.0
        / COUNT(order_id), 2
    )                                                                       AS return_rate_pct
FROM fact_orders
WHERE order_status IN ('Delivered', 'Returned')
GROUP BY delivery_days
ORDER BY delivery_days ASC;

-- 4. Customer Age Group & Gender Purchasing Behavior
SELECT
    CASE
        WHEN c.age IS NULL           THEN 'Unknown'
        WHEN c.age BETWEEN 18 AND 24 THEN '18-24 (Gen Z)'
        WHEN c.age BETWEEN 25 AND 34 THEN '25-34 (Young Adults)'
        WHEN c.age BETWEEN 35 AND 44 THEN '35-44 (Mid-Career)'
        ELSE '45+ (Senior)'
    END                                             AS age_bracket,
    c.gender,
    COUNT(DISTINCT f.customer_id)                   AS unique_customers,
    COUNT(f.order_id)                               AS total_orders,
    ROUND(SUM(f.net_revenue), 2)                    AS total_net_revenue,
    ROUND(AVG(f.net_revenue), 2)                    AS avg_order_value
FROM fact_orders f
JOIN dim_customers c ON f.customer_id = c.customer_id
GROUP BY age_bracket, c.gender
ORDER BY age_bracket, total_net_revenue DESC;

-- 5. Sub-Category Return Risk Audit (Having >= 100 Orders)
SELECT
    p.category,
    p.sub_category,
    COUNT(f.order_id)                                                       AS total_orders,
    SUM(CASE WHEN f.order_status = 'Returned' THEN 1 ELSE 0 END)            AS returned_orders,
    ROUND(
        SUM(CASE WHEN f.order_status = 'Returned' THEN 1 ELSE 0 END) * 100.0
        / COUNT(f.order_id), 2
    )                                                                       AS return_rate_pct,
    ROUND(AVG(NULLIF(f.rating, 0)), 2)                                      AS avg_rating
FROM fact_orders f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.category, p.sub_category
HAVING COUNT(f.order_id) >= 100
ORDER BY return_rate_pct DESC;