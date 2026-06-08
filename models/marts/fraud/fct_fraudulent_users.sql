WITH user_flags AS (
    SELECT
        u.user_id,
        u.promo_type,
        u.is_active,
        MAX(b.acquisition_channel) AS acquisition_channel
    FROM {{ ref('int_user_metrics') }} u
    LEFT JOIN {{ ref('int_bets_enriched') }} b
        ON u.user_id = b.user_id
    GROUP BY
        u.user_id,
        u.promo_type,
        u.is_active
),
classified AS (
    SELECT
        user_id,
        CASE 
            WHEN promo_type IN ('bonus', 'freebet')
                 AND is_active = TRUE
                 AND acquisition_channel IN ('referral', 'ads')
            THEN 1 ELSE 0
        END AS fraud_flag
    FROM user_flags
)
SELECT
    COUNTIF(fraud_flag = 1) AS suspicious_users,
    COUNT(*) AS total_users,
    SAFE_DIVIDE(COUNTIF(fraud_flag = 1), COUNT(*)) AS fraud_pct
FROM classified