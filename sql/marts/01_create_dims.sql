CREATE SCHEMA IF NOT EXISTS marts;

DROP TABLE IF EXISTS marts.dim_customers CASCADE;
CREATE TABLE marts.dim_customers (
    customer_key        SERIAL PRIMARY KEY,
    customer_id         TEXT NOT NULL,
    customer_unique_id  TEXT,
    customer_city       TEXT,
    customer_state      TEXT
)
-- GreenPlum: DISTRIBUTED BY (customer_key)
;

DROP TABLE IF EXISTS marts.dim_products CASCADE;
CREATE TABLE marts.dim_products (
    product_key             SERIAL PRIMARY KEY,
    product_id              TEXT NOT NULL,
    category_name           TEXT,
    category_name_english   TEXT,
    weight_g                DOUBLE PRECISION,
    photos_qty              INTEGER
)
-- GreenPlum: DISTRIBUTED BY (product_key)
;

DROP TABLE IF EXISTS marts.dim_dates CASCADE;
CREATE TABLE marts.dim_dates (
    date_key    INTEGER PRIMARY KEY,
    full_date   DATE NOT NULL,
    year        INTEGER,
    quarter     INTEGER,
    month       INTEGER,
    month_name  TEXT,
    week        INTEGER,
    day         INTEGER,
    day_name    TEXT,
    is_weekend  BOOLEAN
)
-- GreenPlum: DISTRIBUTED REPLICATED
;

INSERT INTO marts.dim_dates
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INTEGER        AS date_key,
    d                                       AS full_date,
    EXTRACT(YEAR FROM d)::INTEGER           AS year,
    EXTRACT(QUARTER FROM d)::INTEGER        AS quarter,
    EXTRACT(MONTH FROM d)::INTEGER          AS month,
    TO_CHAR(d, 'Month')                     AS month_name,
    EXTRACT(WEEK FROM d)::INTEGER           AS week,
    EXTRACT(DAY FROM d)::INTEGER            AS day,
    TO_CHAR(d, 'Day')                       AS day_name,
    EXTRACT(DOW FROM d) IN (0, 6)           AS is_weekend
FROM GENERATE_SERIES('2016-01-01'::DATE, '2019-12-31'::DATE, '1 day'::INTERVAL) d;
