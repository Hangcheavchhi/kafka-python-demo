-- View 1 — Order details --

CREATE OR REPLACE VIEW analytics.vw_order_details AS
SELECT
    f.order_id,
    d.customer_id,
    f.amount AS order_value,
    f.status,
    f.order_created_at,
    f.loaded_at,

    CASE
        WHEN f.status IN ('paid', 'shipped', 'delivered')
        THEN f.amount
        ELSE 0
    END AS recognized_revenue,

    CASE
        WHEN f.status = 'delivered' THEN 1
        ELSE 0
    END AS is_delivered,

    CASE
        WHEN f.status IN ('cancelled', 'returned') THEN 1
        ELSE 0
    END AS is_cancelled_or_returned

FROM analytics.fact_orders f
LEFT JOIN analytics.dim_customers d
    ON f.customer_key = d.customer_key;

-- View 2 — Daily order summary --


CREATE OR REPLACE VIEW analytics.vw_daily_sales AS
SELECT
    DATE(order_created_at) AS order_date,

    COUNT(*) AS total_orders,

    SUM(order_value) AS total_order_value,

    SUM(recognized_revenue) AS recognized_revenue,

    SUM(is_delivered) AS delivered_orders,

    SUM(is_cancelled_or_returned) AS cancelled_or_returned_orders

FROM analytics.vw_order_details
GROUP BY DATE(order_created_at);

-- View 3 — Customer performance --


CREATE OR REPLACE VIEW analytics.vw_customer_summary AS
SELECT
    customer_id,

    COUNT(*) AS total_orders,

    SUM(order_value) AS total_order_value,

    SUM(recognized_revenue) AS recognized_revenue,

    AVG(order_value) AS average_order_value,

    MAX(order_created_at) AS last_order_at

FROM analytics.vw_order_details
GROUP BY customer_id;

