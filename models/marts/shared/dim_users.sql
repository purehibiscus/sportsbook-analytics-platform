SELECT
    b.user_id,
    b.country,
    b.acquisition_channel,
    u.is_active,
    DATETIME(u.signup_at) AS signup_date

FROM {{ ref('int_bets_enriched') }} b

LEFT JOIN {{ ref('stg_users') }} u
    ON b.user_id = u.user_id