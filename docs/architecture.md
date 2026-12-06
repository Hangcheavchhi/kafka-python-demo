# Architecture Notes

## Event flow
1. The Python producer serializes an order event as JSON.
2. Kafka stores the event in topic `ecommerce-orders`.
3. The Python consumer reads the event.
4. The consumer inserts the event and Kafka metadata into PostgreSQL `raw.order_events`.
5. SQL transforms raw records into `stg.order_events_clean`.
6. SQL loads customer and order data into `analytics.dim_customers` and `analytics.fact_orders`.

## Data layers
- `raw`: landing area; preserves the incoming event fields and Kafka topic/partition/offset.
- `stg`: standardized records used for downstream transformations.
- `analytics`: dimensional model for reporting.

## Delivery and duplicate handling
The consumer commits the PostgreSQL transaction before committing the Kafka offset. If the database insert succeeds but the offset commit fails, Kafka may redeliver the event. The raw table primary key and `ON CONFLICT` behavior provide basic duplicate protection by `order_id`.

This is a basic at-least-once ingestion pattern, not an atomic transaction spanning Kafka and PostgreSQL.


```mermaid
flowchart TD
    A["Python Producer"] -->|Publish order events| B["Apache Kafka"]
    B -->|Consume messages| C["Python Consumer"]
    C -->|Insert events| D[("PostgreSQL Raw Layer")]
    D --> E["Scheduled ETL<br/>Every 5 Minutes"]
    E --> F["Data Quality Validation"]
    F -->|Invalid records| G(["Quarantine Table"])
    F -->|Valid records| H(["Staging Layer"])
    H --> I["Load Dimensions"]
    H --> J["Load Facts"]
    I --> K(["Analytics Warehouse"])
    J --> K
    K --> L["Reporting Views"]
    L --> M["Power BI Dashboard"]
```
