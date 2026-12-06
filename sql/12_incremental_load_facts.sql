INSERT INTO analytics.fact_orders (
    order_id,
    customer_key,
    amount,
    status,
    order_created_at,
    source_topic,
    source_partition,
    source_offset
)
SELECT
    s.order_id,
    d.customer_key,
    s.amount,
    s.status,
    s.created_at,
    s.source_topic,
    s.source_partition,
    s.source_offset
FROM stg.order_events_clean s
LEFT JOIN analytics.dim_customers d
    ON s.customer_id = d.customer_id
WHERE NOT EXISTS (
    SELECT 1
    FROM analytics.fact_orders f
    WHERE f.order_id = s.order_id
);