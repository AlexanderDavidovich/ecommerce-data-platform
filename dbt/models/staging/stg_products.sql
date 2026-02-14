SELECT
    p.product_id,
    p.product_category_name,
    COALESCE(t.product_category_name_english, p.product_category_name) AS category_name_english,
    p.product_weight_g,
    p.product_photos_qty
FROM staging.products p
LEFT JOIN staging.category_translation t
    ON p.product_category_name = t.product_category_name
