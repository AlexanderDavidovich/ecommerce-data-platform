CREATE SCHEMA IF NOT EXISTS staging;

DROP TABLE IF EXISTS staging.orders CASCADE;
CREATE TABLE staging.orders (
    order_id                        TEXT,
    customer_id                     TEXT,
    order_status                    TEXT,
    order_purchase_timestamp        TEXT,
    order_approved_at               TEXT,
    order_delivered_carrier_date    TEXT,
    order_delivered_customer_date   TEXT,
    order_estimated_delivery_date   TEXT
)
-- GreenPlum: DISTRIBUTED BY (order_id)
;

DROP TABLE IF EXISTS staging.customers CASCADE;
CREATE TABLE staging.customers (
    customer_id             TEXT,
    customer_unique_id      TEXT,
    customer_zip_code_prefix INTEGER,
    customer_city           TEXT,
    customer_state          TEXT
)
-- GreenPlum: DISTRIBUTED BY (customer_id)
;

DROP TABLE IF EXISTS staging.order_items CASCADE;
CREATE TABLE staging.order_items (
    order_id                TEXT,
    order_item_id           INTEGER,
    product_id              TEXT,
    seller_id               TEXT,
    shipping_limit_date     TEXT,
    price                   DOUBLE PRECISION,
    freight_value           DOUBLE PRECISION
)
-- GreenPlum: DISTRIBUTED BY (order_id)
;

DROP TABLE IF EXISTS staging.products CASCADE;
CREATE TABLE staging.products (
    product_id                  TEXT,
    product_category_name       TEXT,
    product_name_lenght         INTEGER,
    product_description_lenght  INTEGER,
    product_photos_qty          INTEGER,
    product_weight_g            DOUBLE PRECISION,
    product_length_cm           DOUBLE PRECISION,
    product_height_cm           DOUBLE PRECISION,
    product_width_cm            DOUBLE PRECISION
)
-- GreenPlum: DISTRIBUTED BY (product_id)
;

DROP TABLE IF EXISTS staging.product_category_name_translation CASCADE;
CREATE TABLE staging.product_category_name_translation (
    product_category_name           TEXT,
    product_category_name_english   TEXT
)
-- GreenPlum: DISTRIBUTED REPLICATED
;

DROP TABLE IF EXISTS staging.order_payments CASCADE;
CREATE TABLE staging.order_payments (
    order_id                TEXT,
    payment_sequential      INTEGER,
    payment_type            TEXT,
    payment_installments    INTEGER,
    payment_value           DOUBLE PRECISION
)
-- GreenPlum: DISTRIBUTED BY (order_id)
;

DROP TABLE IF EXISTS staging.order_reviews CASCADE;
CREATE TABLE staging.order_reviews (
    review_id               TEXT,
    order_id                TEXT,
    review_score            INTEGER,
    review_comment_title    TEXT,
    review_comment_message  TEXT,
    review_creation_date    TEXT,
    review_answer_timestamp TEXT
)
-- GreenPlum: DISTRIBUTED BY (order_id)
;
