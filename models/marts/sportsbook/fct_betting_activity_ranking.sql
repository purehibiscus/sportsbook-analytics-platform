{{ config(
    materialized='table',
    partition_by={
        "field": "bet_day",
        "data_type": "date"
    },
    cluster_by=[
        "betting_hour"
        ]
)}}

WITH hourly_bets AS (
    SELECT
        bet_day,
        EXTRACT(HOUR FROM placed_at) AS betting_hour,
        COUNT(bet_id) AS total_bets
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY bet_date, betting_hour
),

ranked AS (
    SELECT
        *,
        RANK() OVER (
            PARTITION BY bet_date
            ORDER BY total_bets DESC
        ) AS hourly_rank
    FROM hourly_bets
)

SELECT *
FROM ranked
WHERE hourly_rank = 1