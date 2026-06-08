{{
    config(
        materialized='table',
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=['sport']
    )
}}

WITH avg_sport_odd AS (
    SELECT
        sport,
        bet_day,
        COUNT(*) total_bets,
        AVG(SAFE_CAST(odds_taken AS FLOAT64)) AS avg_odds,
        COUNTIF(status = 'won') AS winning_bets,
        SAFE_DIVIDE(COUNTIF(status = 'won'), COUNT(*)) AS win_rate,
        SUM(bet_amount - payout_amount) AS total_revenue
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY sport, bet_day
)

SELECT *
FROM avg_sport_odd