SELECT
    *
FROM {{ ref('fct_bonus_abuse') }}
WHERE promo_used > 50