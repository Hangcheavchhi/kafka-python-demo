-- Load the customer dimension --

INSERT INTO analytics.dim_customers (
    customer_id,
    first_seen_at,
    last_seen_at
)
SELECT
    customer_id,
    MIN(ingested_at),
    MAX(ingested_at)
FROM stg.order_events_clean
WHERE customer_id IS NOT NULL
GROUP BY customer_id
ON CONFLICT (customer_id)
DO UPDATE SET
    last_seen_at = GREATEST(
        analytics.dim_customers.last_seen_at,
        EXCLUDED.last_seen_at
    );

