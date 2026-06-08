{{
    config(
        materialized='table',
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=[
            'sport'
            ]
    )
}}

WITH higher_odds_correlating_low_win_rate AS (
     SELECT
        sport,
        bet_day,
        CASE
            WHEN COALESCE(SAFE_CAST(odds_taken AS FLOAT64), 0) > 4 THEN 'High_odds'
            WHEN COALESCE(SAFE_CAST(odds_taken AS FLOAT64), 0) > 3 THEN 'Mid_odds'
            WHEN COALESCE(SAFE_CAST(odds_taken AS FLOAT64), 0) > 2 THEN 'Low_odds'
            ELSE 'Lowest_odds'
        END AS odds_value_bucket,
        COUNT(DISTINCT bet_id) AS total_bets,
        COUNTIF(status = 'won') AS winning_bets,
        SAFE_DIVIDE(
            COUNTIF(status = 'won'),
            COUNT(*)
        ) AS win_rate
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY sport, bet_day, odds_value_bucket
)

SELECT *
FROM higher_odds_correlating_low_win_rate
