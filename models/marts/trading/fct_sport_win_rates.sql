{{
    config(
        materialized='table',
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=[
            "sport"
            ]
    )
}}

WITH sport_win_rate AS (
    SELECT
        sport,
        bet_day,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS total_revenue,
        COUNT(*) AS total_bets,
        COUNTIF(status = 'won') AS winning_bets,
        SAFE_DIVIDE(
            COUNTIF(status = 'won'),
            COUNT(*)
        ) AS win_rate
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY sport, bet_day
)

SELECT *
FROM sport_win_rate