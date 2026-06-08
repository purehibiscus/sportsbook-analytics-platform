{{
    config(
        materialized='table',
        unique_key='user_id',
        cluster_by=['user_id']
    )
}}

WITH user_win_stats AS (
    SELECT
        user_id,

        COUNT(bet_id) AS total_bets,
        COUNTIF(status = 'won') AS wins,

        SAFE_DIVIDE(
            COUNTIF(status = 'won'),
            COUNT(*)
        ) AS win_rate,

        -- consistency signal: variance proxy
        STDDEV(CASE WHEN status = 'won' THEN 1 ELSE 0 END) AS win_variability

    FROM {{ ref('int_bets_enriched') }}
    GROUP BY user_id
),

flagged_users AS (
    SELECT
        *,
        CASE 
            WHEN win_rate > 0.8 AND total_bets >= 20 THEN 1
            ELSE 0
        END AS flag_consistent_winner,

        CASE 
            WHEN win_rate > 0.8 AND total_bets >= 50 THEN 'HIGH_RISK_CONSISTENT'
            WHEN win_rate > 0.8 THEN 'CONSISTENT'
            ELSE 'NORMAL'
        END AS win_profile

    FROM user_win_stats
)
SELECT *
FROM flagged_users