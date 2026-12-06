-- data quality check --

SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (
        WHERE order_id IS NULL OR TRIM(order_id) = ''
    ) AS missing_order_ids,
    COUNT(*) FILTER (
        WHERE amount IS NULL OR amount < 0
    ) AS invalid_amounts,
    COUNT(*) FILTER (
        WHERE customer_id IS NULL OR TRIM(customer_id) = ''
    ) AS missing_customer_ids
FROM raw.order_events;

