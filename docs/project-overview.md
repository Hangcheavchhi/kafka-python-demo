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
