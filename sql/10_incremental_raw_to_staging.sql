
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
    TRIM(r.order_id),
    NULLIF(TRIM(r.customer_id), ''),
    r.amount,
    LOWER(TRIM(r.status)),
    r.created_at,
    r.received_at,
    r.kafka_topic,
    r.kafka_partition,
    r.kafka_offset
FROM raw.order_events r
WHERE r.order_id IS NOT NULL
  AND TRIM(r.order_id) <> ''
  AND r.customer_id IS NOT NULL
  AND TRIM(r.customer_id) <> ''
  AND r.amount IS NOT NULL
  AND r.amount >= 0
  AND r.status IS NOT NULL
  AND LOWER(TRIM(r.status)) IN (
      'created',
      'paid',
      'shipped',
      'delivered',
      'cancelled',
      'returned'
  )
  AND r.created_at IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM raw.quarantined_order_events q
      WHERE q.order_id = r.order_id
  )
  AND NOT EXISTS (
      SELECT 1
      FROM stg.order_events_clean s
      WHERE s.order_id = TRIM(r.order_id)
  )
ON CONFLICT (order_id) DO NOTHING
RETURNING order_id;
