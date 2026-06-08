SELECT
    promo_id,
    DENSE_RANK() OVER (ORDER BY promo_id ASC) AS promo_id,
    promo_type,
    bonus_amount
FROM {{ ref('int_user_metrics') }}