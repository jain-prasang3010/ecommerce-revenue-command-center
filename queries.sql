-- 1. Calculating Month-over-Month (MoM) Revenue Growth using CTEs
WITH MonthlyRevenue AS (
    SELECT 
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
        ROUND(SUM(p.payment_value), 2) AS revenue
    FROM orders o
    JOIN order_payments p ON o.order_id = p.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1
),
RevenueLag AS (
    SELECT 
        month,
        revenue,
        LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue
    FROM MonthlyRevenue
)
SELECT 
    month,
    revenue,
    prev_month_revenue,
    ROUND(((revenue - prev_month_revenue) / prev_month_revenue) * 100, 2) AS mom_growth_percentage
FROM RevenueLag;


-- 2. Regional Revenue Trends (Aggregations and Joins)
-- Analyzes sales across different customer states to uncover regional insights
SELECT 
    c.customer_state AS region,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(p.payment_value), 2) AS total_revenue
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_payments p ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 3 DESC;


-- 3. Pareto Analysis: Identifying the Top 20% of Products Driving ~60% of Revenue
-- Uses subqueries, CTEs, and Window Functions for optimized data extraction
WITH ProductRevenue AS (
    SELECT 
        oi.product_id,
        p.product_category_name AS category,
        ROUND(SUM(oi.price), 2) AS product_revenue
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1, 2
),
RankedProducts AS (
    SELECT 
        product_id,
        category,
        product_revenue,
        SUM(product_revenue) OVER () AS total_revenue,
        ROW_NUMBER() OVER (ORDER BY product_revenue DESC) AS sales_rank,
        COUNT(product_id) OVER () AS total_products
    FROM ProductRevenue
),
ParetoCalculation AS (
    SELECT 
        product_id,
        category,
        product_revenue,
        SUM(product_revenue) OVER (ORDER BY product_revenue DESC) AS cumulative_revenue,
        total_revenue,
        sales_rank,
        total_products
    FROM RankedProducts
)
-- Returns the subset of top-performing products (Top 20%)
SELECT 
    product_id,
    category,
    product_revenue,
    cumulative_revenue,
    ROUND((cumulative_revenue / total_revenue) * 100, 2) AS running_revenue_pct
FROM ParetoCalculation
WHERE sales_rank <= (total_products * 0.2)
ORDER BY sales_rank ASC;