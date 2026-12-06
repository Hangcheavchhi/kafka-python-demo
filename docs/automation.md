
# Data Pipeline Automation

## Objective

Automate the ETL process using Python and Windows Task Scheduler.

## Architecture

Kafka Consumer
    -> PostgreSQL Raw Layer
    -> Python ETL Orchestrator
    -> Staging Layer
    -> Analytics Dimension
    -> Analytics Fact Table

## Implementation

The Python orchestrator executes:

1. 10_incremental_raw_to_staging.sql
2. 11_incremental_load_dimensions.sql
3. 12_incremental_load_facts.sql

The scripts execute sequentially within a single PostgreSQL transaction.

## Logging

Pipeline logs are stored in:

logs/pipeline.log

The logs include:
- Pipeline start and completion
- SQL execution status
- Number of affected rows
- Data validation results
- Errors and exceptions

## Scheduling

Windows Task Scheduler executes the Python pipeline every five minutes.

The task uses:
- Python virtual environment
- PostgreSQL password file
- Project directory as the working directory

## Error Handling

If an ETL step fails, the database transaction is rolled back.

The error is recorded in the pipeline log.

## Limitations

- Scheduling currently depends on the Windows machine being available.
- Kafka ingestion and ETL scheduling are separate processes.
- The current incremental logic handles new orders, not order updates.
- A failed scheduled run is logged but does not automatically retry.
