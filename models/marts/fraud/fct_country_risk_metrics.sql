{{
    config(
        materialized='table',
        cluster_by=[
            "country"
        ]
    )
}}

-- 8. Which countries have higher suspicious activity rates?
WITH country_activity AS (
    SELECT
        country,
        COUNT(DISTINCT user_id) AS total_users,
        COUNT(bet_id) AS total_bets,
        SUM(bet_amount) AS total_stake,
        COUNTIF(bet_amount > 500) AS high_value_bets,
        COUNTIF(bet_amount > 1000) AS extreme_bets,
        COUNT(DISTINCT CASE
                    WHEN bet_amount > 500 THEN user_id
                        END) AS suspicious_users
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY country
),
scored AS (
    SELECT
        *,
        SAFE_DIVIDE(high_value_bets, total_bets) AS high_value_bet_rate,
        SAFE_DIVIDE(extreme_bets, total_bets) AS extreme_bet_rate,
        SAFE_DIVIDE(suspicious_users, total_users) AS suspicious_user_rate,
        (
            SAFE_DIVIDE(high_value_bets, total_bets) * 0.4 +
            SAFE_DIVIDE(extreme_bets, total_bets) * 0.4 +
            SAFE_DIVIDE(suspicious_users, total_users) * 0.2
        ) AS country_risk_activity
)

SELECT *
FROM scored