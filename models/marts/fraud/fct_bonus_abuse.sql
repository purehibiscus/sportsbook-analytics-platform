{{
    config(
        materialized='table',
        cluster_by=["user_id"]
    )
}}

-- 7. Which accounts may be bonus abusers?
WITH user_bonus_activity AS (
    SELECT
        b.user_id,
        COUNT(b.bet_id) AS total_bets,
        SUM(b.bet_amount) AS total_stake,
        SUM(b.payout_amount) AS total_payout,
        SUM(b.bet_amount - b.payout_amount) AS total_revenue,
        COUNTIF(u.promo_type IN ('bonus', 'freebet')) AS bonus_bets,
        SAFE_DIVIDE(
            COUNTIF(u.promo_type IN ('bonus', 'freebet')),
            COUNT(b.bet_id)
        ) AS bonus_usage_ratio
    FROM {{ ref('int_bets_enriched') }} b
    
    LEFT JOIN {{ref('int_user_metrics') }} u
        ON b.user_id = u.user_id
    
    GROUP BY b.user_id
),
scored AS (
    SELECT
        *,
        CASE 
            WHEN bonus_usage_ratio > 0.8 THEN 'HIGH_RISK'
            WHEN bonus_usage_ratio > 0.5 THEN 'MEDIUM_RISK'
            ELSE 'LOW_RISK'
        END AS abuse_risk_level,

        SAFE_DIVIDE(total_payout, total_stake) AS payout_ratio,
        SAFE_DIVIDE(total_stake, nullif(total_bets, 0)) AS avg_stake_per_bet
FROM user_bonus_activity
)

SELECT *
FROM scored