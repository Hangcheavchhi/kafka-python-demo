
# Data Quality and Monitoring

## Objective
Detect invalid incoming records, prevent them from entering
the analytics warehouse, and monitor ETL execution.

## Data Quality Rules

- Order ID must not be empty.
- Customer ID must not be empty.
- Amount must not be NULL or negative.
- Status must belong to the accepted status list.
- Order creation timestamp must exist.

## Quarantine

Invalid records are preserved in:
raw.quarantined_order_events

The table stores original record fields, Kafka metadata,
validation errors, and detection time.

## Pipeline Monitoring

Execution history is stored in:
analytics.pipeline_runs

Each run records its status, timestamps, table counts,
and error information.

## Validation

Tested with:
- Six valid orders.
- One deliberately invalid order.

Expected result:
- Seven raw records.
- Six staging records.
- One quarantined record.
- Six warehouse fact records.

## Limitations

- Quarantined records require manual review.
- The current quarantine process does not automatically
  repair or replay invalid records.
- Monitoring currently relies on PostgreSQL queries
  and application logs.
