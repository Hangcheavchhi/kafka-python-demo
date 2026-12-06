
CREATE TABLE IF NOT EXISTS analytics.pipeline_runs (
    run_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    pipeline_name TEXT NOT NULL,
    started_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    finished_at TIMESTAMPTZ,

    status TEXT NOT NULL
        CHECK (status IN ('running', 'success', 'failed')),

    raw_orders BIGINT,
    staging_orders BIGINT,
    quarantined_orders BIGINT,
    dimension_customers BIGINT,
    fact_orders BIGINT,

    error_message TEXT
);
