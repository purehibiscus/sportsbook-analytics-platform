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
        COUNT(*) AS total_bets,
        COUNTIF(status = 'won') AS winning_bets,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS ggr,
        SAFE_DIVIDE(
            COUNTIF(status = 'won'),
            COUNT(*)
        ) AS win_rate,
        SAFE_DIVIDE(
            SUM(bet_amount - payout_amount),
            SUM(bet_amount)
        ) AS hold_pct
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY sport, bet_day
)

SELECT *
FROM sport_win_rate