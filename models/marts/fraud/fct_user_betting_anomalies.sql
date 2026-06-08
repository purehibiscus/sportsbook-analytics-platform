{{
    config(
        materialized='table',
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=[
            "user_id"
        ]
    )
}}
WITH user_daily_stats AS (
    SELECT
        user_id,
        DATE(placed_at) AS bet_day,
        SUM(bet_amount) AS total_stake,
        AVG(bet_amount) AS avg_bet,
        COUNT(bet_id) AS total_bets,
        SUM(CASE WHEN status = 'won' THEN 1 ELSE 0 END) AS wins,
        SAFE_DIVIDE(
            SUM(CASE WHEN status = 'won' THEN 1 ELSE 0 END),
            COUNT(*)
        ) AS win_rate
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY user_id, bet_day
),
scored AS (
    SELECT
        *,
        CASE 
            WHEN avg_bet > 500 THEN 1
            ELSE 0
        END AS flag_large_bettor,

        CASE 
            WHEN total_bets > 50 THEN 1
            ELSE 0
        END AS high_frequency_bettor
    FROM user_daily_stats
)

SELECT *
FROM scored