# Real-Time E-Commerce Data Engineering Pipeline

## Goal
Build a small local data engineering pipeline that simulates incoming e-commerce order events, streams them through Apache Kafka, stores them in PostgreSQL, transforms them into warehouse tables, and makes them available for BI reporting.

## Current stack
- Python: event producer and consumer
- Apache Kafka 4.4: event streaming (KRaft mode)
- PostgreSQL 19: raw storage, transformations, and analytics warehouse
- pgAdmin: database administration and SQL execution
- Power BI: planned analytics/reporting layer

## Current pipeline
Python producer -> Kafka topic `ecommerce-orders` -> Python consumer -> PostgreSQL `raw.order_events` -> `stg.order_events_clean` -> `analytics.dim_customers` and `analytics.fact_orders`.

## Current test
A test event (`ORDER-001`) was produced, consumed, inserted into PostgreSQL, transformed to staging, and loaded into the warehouse. The data quality check returned one record, zero missing order IDs, zero invalid amounts, and zero missing customer IDs.

## Scope note
This is a learning project using simulated events. It is not yet a production-grade distributed system.
A local learning project demonstrating event streaming with Apache Kafka, ingestion with Python, storage and transformation with PostgreSQL, and a planned Power BI reporting layer.

## Architecture

Python Producer -> Kafka (`ecommerce-orders`) -> Python Consumer -> PostgreSQL (`raw` -> `stg` -> `analytics`) -> Power BI

## Project layout

```text
kafka-python-demo/
├── docs/
├── log/
├── powerbi/
├── screenshot/
├── sql/
├── run_pipline.py
├── consumer.py
├── producer.py
└── README.md
```

## SQL execution order

1. `01_create_schemas.sql`
2. `02_create_raw_tables.sql`
3. `03_create_staging.sql`
4. `04_transform_raw_to_staging.sql`
5. `05_data_quality_checks.sql`
6. `06_create_warehouse.sql`
7. `07_load_dimensions.sql`
8. `08_load_facts.sql`
9. `09_warehouse_validation.sql`
10. `110_incremental_raw_to_staging.sql`
11. `11_incremental_load_dimensions.sql`
12. `12_incremental_load_facts.sql`
13. `13_create_quarantine.sql`
14. `14_validate_and_quarantine.sql`
15. `15_create_pipeline_run_history.sql`
16. `16_pipeline_monitoring.sql`
17. `17_create_powerbi_views.sql`

These scripts document the database work already performed. Scripts 1–3 create objects; scripts 4, 7, and 8 load/transform data; scripts 5 and 9 validate it.

## Current status

- Kafka broker and topic configured locally.
- Python producer and consumer tested.
- Kafka events successfully inserted into PostgreSQL.
- Raw-to-staging transformation tested.
- Customer dimension and order fact tables created and loaded.
- Multi-event testing and Power BI integration done.

# Setup and Run Notes

## Local prerequisites
- Java installed and available through `JAVA_HOME`
- Apache Kafka extracted under `D:\data-engineering\kafka_2.13-4.4.0`
- PostgreSQL running locally
- Python virtual environment at `D:\data-engineering\kafka-env`

## Python packages
```powershell
python -m pip install confluent-kafka "psycopg[binary]"
```

## Start Kafka
Make sure to set a default 1 GB heap:
$env:KAFKA_HEAP_OPTS = "-Xmx1G -Xms1G"
```powershell
cd "D:\data-engineering\kafka_2.13-4.4.0"
.\bin\windows\kafka-server-start.bat .\config\server.properties
```

Keep the broker terminal open while producing or consuming messages.

## Database
Database: `ecommerce_streaming`

Schemas: `raw`, `stg`, `analytics`

See the numbered SQL scripts in `../sql/`. Run schema/table creation scripts before transformation and loading scripts.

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