
-- Latest pipeline executions
SELECT
    run_id,
    status,
    started_at,
    finished_at,
    EXTRACT(
        EPOCH FROM (finished_at - started_at)
    ) AS duration_seconds,
    raw_orders,
    staging_orders,
    quarantined_orders,
    dimension_customers,
    fact_orders,
    error_message
FROM analytics.pipeline_runs
ORDER BY started_at DESC
LIMIT 20;


-- Current data quality summary
SELECT
    (SELECT COUNT(*) FROM raw.order_events)
        AS raw_orders,

    (SELECT COUNT(*) FROM stg.order_events_clean)
        AS staging_orders,

    (SELECT COUNT(*) FROM raw.quarantined_order_events)
        AS quarantined_orders,

    (SELECT COUNT(*) FROM analytics.fact_orders)
        AS warehouse_orders;


-- Quarantine breakdown by validation reason
SELECT
    error AS validation_issue,
    COUNT(*) AS affected_orders
FROM raw.quarantined_order_events q,
LATERAL UNNEST(q.validation_errors) AS error
GROUP BY error
ORDER BY affected_orders DESC;
