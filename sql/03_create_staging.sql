CREATE TABLE stg.order_events_clean (
    order_id TEXT PRIMARY KEY,
    customer_id TEXT,
    amount NUMERIC(12, 2),
    status TEXT,
    created_at TIMESTAMPTZ,
    ingested_at TIMESTAMPTZ,
    source_topic TEXT,
    source_partition INTEGER,
    source_offset BIGINT
);

