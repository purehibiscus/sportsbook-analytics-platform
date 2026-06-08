SELECT
    {{dbt_utils.generate_surrogate_key(['promo_id']) }} AS promo_sk,
    
    promo_id,
    LOWER(promo_type) AS promo_type,
    CAST(bonus_amount AS FLOAT64) AS bonus_amount,
    TIMESTAMP(start_date) AS start_date,
    TIMESTAMP(end_date) AS end_date
FROM {{ source('betting_dw', 'bronze_promotions') }}
WHERE promo_id IS NOT NULL