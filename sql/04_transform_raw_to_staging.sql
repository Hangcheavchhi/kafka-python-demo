INSERT INTO stg.order_events_clean (
    order_id,
    customer_id,
    amount,
    status,
    created_at,
    ingested_at,
    source_topic,
    source_partition,
    source_offset
)
SELECT
    TRIM(order_id),
    NULLIF(TRIM(customer_id), ''),
    amount,
    LOWER(TRIM(status)),
    created_at,
    received_at,
    kafka_topic,
    kafka_partition,
    kafka_offset
FROM raw.order_events
WHERE
    order_id IS NOT NULL
    AND TRIM(order_id) <> ''
    AND amount IS NOT NULL
    AND amount >= 0
ON CONFLICT (order_id)
DO UPDATE SET
    customer_id = EXCLUDED.customer_id,
    amount = EXCLUDED.amount,
    status = EXCLUDED.status,
    created_at = EXCLUDED.created_at,
    ingested_at = EXCLUDED.ingested_at,
    source_topic = EXCLUDED.source_topic,
    source_partition = EXCLUDED.source_partition,
    source_offset = EXCLUDED.source_offset;