-- ============================================================================
-- File: 02_basic_queries.sql
-- Purpose: Core KPIs, order status breakdown, category & payment distribution
-- ============================================================================

USE retail_orders_db;

-- 1. Executive Headline KPIs
SELECT
    COUNT(DISTINCT order_id)                        AS total_orders,
    COUNT(DISTINCT customer_id)                     AS unique_customers,
    SUM(quantity)                                   AS total_units_sold,
    ROUND(SUM(gross_revenue), 2)                    AS total_gross_revenue,
    ROUND(SUM(net_revenue), 2)                      AS total_net_revenue,
    ROUND(SUM(gross_revenue - net_revenue), 2)      AS total_discount_given,
    ROUND(AVG(net_revenue), 2)                      AS avg_order_value
FROM fact_orders;

-- 2. Order Volume & Revenue by Order Status
SELECT
    order_status,
    COUNT(order_id)                                                     AS order_count,
    ROUND(COUNT(order_id) * 100.0 / SUM(COUNT(order_id)) OVER (), 2)    AS order_share_pct,
    ROUND(SUM(net_revenue), 2)                                          AS net_revenue,
    ROUND(AVG(NULLIF(rating, 0)), 2)                                    AS avg_rating
FROM fact_orders
GROUP BY order_status
ORDER BY order_count DESC;

-- 3. Revenue & Volume by Product Category
SELECT
    p.category,
    COUNT(f.order_id)                               AS total_orders,
    SUM(f.quantity)                                 AS units_sold,
    ROUND(SUM(f.net_revenue), 2)                    AS total_net_revenue,
    ROUND(AVG(f.net_revenue), 2)                    AS avg_order_value
FROM fact_orders f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.category
ORDER BY total_net_revenue DESC;

-- 4. Payment Method Adoption
SELECT
    payment_method,
    COUNT(order_id)                                                     AS total_orders,
    ROUND(COUNT(order_id) * 100.0 / SUM(COUNT(order_id)) OVER (), 2)    AS usage_pct,
    ROUND(SUM(net_revenue), 2)                                          AS total_net_revenue
FROM fact_orders
GROUP BY payment_method
ORDER BY total_orders DESC;

-- 5. Top 10 Highest-Grossing Products
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    SUM(f.quantity)                 AS total_units,
    ROUND(SUM(f.net_revenue), 2)    AS total_net_revenue
FROM fact_orders f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category, p.sub_category
ORDER BY total_net_revenue DESC
LIMIT 10;