
# Power BI Integration

## Objective

Connect Power BI to the PostgreSQL analytics layer
and build an interactive e-commerce reporting dashboard.

## Data Source

Database: ecommerce_streaming
Schema: analytics

Reporting views:
- vw_order_details
- vw_daily_sales
- vw_customer_summary

## Data Connectivity

PostgreSQL connector
Import mode

## DAX Measures

- Total Orders
- Total Order Value
- Recognized Revenue
- Total Customers
- Average Order Value
- Delivered Orders
- Cancellation Return Rate

## Dashboard Pages

### 1. E-Commerce Overview
- KPI cards
- Daily order value
- Orders by status
- Top customers

### 2. Customer Insights
- Customer count
- Average order value
- Customer order activity
- Top customers

### 3. Order Monitoring
- Order status distribution
- Delivered orders
- Cancellation and return rate
- Order details table

## Data Validation

Expected initial reporting data:
- 6 valid orders
- 4 customers
- 1,031.48 total order value
- 0 recognized revenue

The invalid ORDER-007 event remains quarantined
and is excluded from the reporting views.

## Refresh Strategy

Power BI Desktop uses manual refresh in Import mode.

The PostgreSQL ETL pipeline runs independently
through Windows Task Scheduler.
