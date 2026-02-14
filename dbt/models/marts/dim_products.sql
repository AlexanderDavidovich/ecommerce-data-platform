SELECT
    product_id,
    product_category_name    AS category_name,
    category_name_english,
    product_weight_g         AS weight_g,
    product_photos_qty       AS photos_qty
FROM {{ ref('stg_products') }}
