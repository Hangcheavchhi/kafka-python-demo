
INSERT INTO raw.quarantined_order_events (
    order_id,
    customer_id,
    amount,
    status,
    created_at,
    kafka_topic,
    kafka_partition,
    kafka_offset,
    validation_errors
)
SELECT
    r.order_id,
    r.customer_id,
    r.amount,
    r.status,
    r.created_at,
    r.kafka_topic,
    r.kafka_partition,
    r.kafka_offset,

    ARRAY_REMOVE(
        ARRAY[
            CASE
                WHEN r.order_id IS NULL
                  OR TRIM(r.order_id) = ''
                THEN 'Missing order ID'
            END,

            CASE
                WHEN r.customer_id IS NULL
                  OR TRIM(r.customer_id) = ''
                THEN 'Missing customer ID'
            END,

            CASE
                WHEN r.amount IS NULL
                THEN 'Missing order amount'
            END,

            CASE
                WHEN r.amount < 0
                THEN 'Negative order amount'
            END,

            CASE
                WHEN r.status IS NULL
                  OR LOWER(TRIM(r.status)) NOT IN (
                      'created',
                      'paid',
                      'shipped',
                      'delivered',
                      'cancelled',
                      'returned'
                  )
                THEN 'Invalid order status'
            END,

            CASE
                WHEN r.created_at IS NULL
                THEN 'Missing order creation timestamp'
            END
        ]::TEXT[],
        NULL
    )
FROM raw.order_events r
WHERE
    r.order_id IS NULL
    OR TRIM(r.order_id) = ''
    OR r.customer_id IS NULL
    OR TRIM(r.customer_id) = ''
    OR r.amount IS NULL
    OR r.amount < 0
    OR r.status IS NULL
    OR LOWER(TRIM(r.status)) NOT IN (
        'created',
        'paid',
        'shipped',
        'delivered',
        'cancelled',
        'returned'
    )
    OR r.created_at IS NULL

ON CONFLICT (order_id)
DO UPDATE SET
    customer_id = EXCLUDED.customer_id,
    amount = EXCLUDED.amount,
    status = EXCLUDED.status,
    validation_errors = EXCLUDED.validation_errors,
    detected_at = CURRENT_TIMESTAMP

RETURNING order_id, validation_errors;
