{{
    config(
        materialized='table',
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=[
            "sport", "league"
        ]
    )
}}

WITH sport_volatility AS (
    SELECT
        sport,
        league,
        bet_day,
        COUNT(*) AS total_bets,
        AVG(SAFE_CAST(odds_taken AS FLOAT64)) AS avg_odds,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS ggr,
        SAFE_DIVIDE(
            SUM(bet_amount - payout_amount),
            SUM(bet_amount)
        ) AS hold_pct,
        STDDEVE_SAMP(bet_amount) AS stake_volatility,
        STDDEVE_SAMP(SAFE_CAST(odds_taken AS FLOAT64)) AS odds_volatility

    FROM {{ ref('int_bets_enriched') }}

    GROUP BY sport, league, bet_day
)

SELECT *
FROM sport_volatility