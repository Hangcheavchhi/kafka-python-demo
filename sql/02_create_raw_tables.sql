-- create table --

CREATE TABLE raw.order_events (
    order_id TEXT PRIMARY KEY,
    customer_id TEXT,
    amount NUMERIC(12, 2),
    status TEXT,
    created_at TIMESTAMPTZ,

    kafka_topic TEXT,
    kafka_partition INTEGER,
    kafka_offset BIGINT,

    received_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

