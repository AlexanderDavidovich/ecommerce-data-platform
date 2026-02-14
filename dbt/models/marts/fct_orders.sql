SELECT
    o.order_id,
    o.customer_id,
    i.product_id,
    o.order_status,
    o.order_purchase_timestamp,
    TO_CHAR(o.order_purchase_timestamp, 'YYYYMMDD')::INTEGER AS date_key,
    i.price,
    i.freight_value,
    p.payment_type,
    p.payment_value,
    r.review_score,
    CASE
        WHEN o.order_delivered_customer_date IS NOT NULL
        THEN EXTRACT(DAY FROM (
            o.order_delivered_customer_date - o.order_purchase_timestamp
        ))::INTEGER
        ELSE NULL
    END AS delivery_days
FROM {{ ref('stg_orders') }} o
LEFT JOIN {{ ref('stg_order_items') }} i
    ON o.order_id = i.order_id AND i.order_item_id = 1
LEFT JOIN staging.order_payments p
    ON o.order_id = p.order_id AND p.payment_sequential = 1
LEFT JOIN staging.order_reviews r
    ON o.order_id = r.order_id
