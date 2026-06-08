{{
    config(
        materialized='table',
        cluster_by=[
            "league"
        ]
    )
}}

WITH profitable_leagues AS (
    SELECT
        league,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS total_revenue
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY league
)
SELECT
    league,
    total_stake,
    total_payout,
    total_revenue,
    SAFE_DIVIDE(
        total_revenue,
        total_stake
    ) AS hold_pct,
    RANK() OVER(
        ORDER BY total_revenue DESC) AS league_profit_ranking
FROM profitable_leagues


