SELECT
    {{dbt_utils.generate_surrogate_key(['user_id']) }} AS user_sk,

    user_id,
    promo_id,
    TIMESTAMP(claimed_at) AS claimed_at
FROM {{ source('betting_dw', 'bronze_user_promotions') }}
WHERE user_id IS NOT NULL