
# Incremental Data Processing

## Objective
Improve ETL efficiency by processing only new records
instead of repeatedly loading all existing records.

## Implementation

1. Raw to Staging
   - Check whether an order already exists in staging.
   - Insert only new orders.

2. Staging to Dimension
   - Insert new customers.
   - Update last_seen_at when a customer has newer activity.

3. Staging to Fact
   - Insert only orders that do not already exist in the fact table.

## Validation

Initial state:
- 5 orders
- 3 customers

After introducing ORDER-006:
- 6 orders
- 4 customers

## Limitations

The current implementation assumes one event per order.
It does not yet handle order status updates as separate events.

The incremental SQL still scans the staging table to
identify new records. A future optimization can use
Kafka partition offsets or ETL watermarks.
