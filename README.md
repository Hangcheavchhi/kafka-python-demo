# Real-Time E-Commerce Data Engineering Pipeline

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

These scripts document the database work already performed. Scripts 1–3 create objects; scripts 4, 7, and 8 load/transform data; scripts 5 and 9 validate it.

## Current status

- Kafka broker and topic configured locally.
- Python producer and consumer tested.
- Kafka events successfully inserted into PostgreSQL.
- Raw-to-staging transformation tested.
- Customer dimension and order fact tables created and loaded.
- Multi-event testing and Power BI integration remain planned.
