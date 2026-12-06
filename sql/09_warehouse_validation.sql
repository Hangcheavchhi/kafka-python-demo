-- Check customers --

SELECT *
FROM analytics.dim_customers;

-- Check orders --

SELECT *
FROM analytics.fact_orders;

-- Test the relationship --

SELECT
    f.order_id,
    d.customer_id,
    f.amount,
    f.status,
    f.order_created_at
FROM analytics.fact_orders f
LEFT JOIN analytics.dim_customers d
    ON f.customer_key = d.customer_key;

