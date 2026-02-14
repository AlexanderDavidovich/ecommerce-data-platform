DROP TABLE IF EXISTS marts.fct_orders CASCADE;
CREATE TABLE marts.fct_orders (
    order_key               SERIAL PRIMARY KEY,
    order_id                TEXT NOT NULL,
    customer_key            INTEGER REFERENCES marts.dim_customers(customer_key),
    product_key             INTEGER REFERENCES marts.dim_products(product_key),
    date_key                INTEGER REFERENCES marts.dim_dates(date_key),
    order_status            TEXT,
    payment_type            TEXT,
    price                   DOUBLE PRECISION,
    freight_value           DOUBLE PRECISION,
    payment_value           DOUBLE PRECISION,
    review_score            INTEGER,
    delivery_days           INTEGER
)
-- GreenPlum: DISTRIBUTED BY (order_key)
;

INSERT INTO marts.fct_orders (
    order_id, customer_key, product_key, date_key,
    order_status, payment_type,
    price, freight_value, payment_value,
    review_score, delivery_days
)
SELECT
    o.order_id,
    dc.customer_key,
    dp.product_key,
    dd.date_key,
    o.order_status,
    op.payment_type,
    oi.price,
    oi.freight_value,
    op.payment_value,
    r.review_score,
    CASE
        WHEN o.order_delivered_customer_date IS NOT NULL
        THEN EXTRACT(DAY FROM (
            o.order_delivered_customer_date::TIMESTAMP -
            o.order_purchase_timestamp::TIMESTAMP
        ))::INTEGER
        ELSE NULL
    END AS delivery_days
FROM staging.orders o
JOIN staging.order_items oi
    ON o.order_id = oi.order_id AND oi.order_item_id = 1
JOIN staging.customers c
    ON o.customer_id = c.customer_id
JOIN marts.dim_customers dc
    ON c.customer_id = dc.customer_id
JOIN staging.products p
    ON oi.product_id = p.product_id
JOIN marts.dim_products dp
    ON p.product_id = dp.product_id
JOIN marts.dim_dates dd
    ON TO_CHAR(o.order_purchase_timestamp::TIMESTAMP, 'YYYYMMDD')::INTEGER = dd.date_key
LEFT JOIN staging.order_payments op
    ON o.order_id = op.order_id AND op.payment_sequential = 1
LEFT JOIN staging.order_reviews r
    ON o.order_id = r.order_id;
