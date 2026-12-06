-- Create the customer dimension --

CREATE TABLE analytics.dim_customers (
    customer_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id TEXT UNIQUE NOT NULL,
    first_seen_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    last_seen_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Create the order fact table --

CREATE TABLE analytics.fact_orders (
    order_id TEXT PRIMARY KEY,
    customer_key BIGINT REFERENCES analytics.dim_customers(customer_key),
    amount NUMERIC(12, 2) NOT NULL,
    status TEXT,
    order_created_at TIMESTAMPTZ,
    loaded_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    source_topic TEXT,
    source_partition INTEGER,
    source_offset BIGINT
);

