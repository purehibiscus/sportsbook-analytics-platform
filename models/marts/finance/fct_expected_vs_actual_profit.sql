{{
    config(
        materialized='table',
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        }
    )
}}

-- 7. What is the expected vs actual profitability?
WITH daily_profitability_metrics AS (
    SELECT
        bet_day,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS total_revenue,
        bet_amount * (1 / odds_taken) AS expected_payout,
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY bet_day
)
SELECT
    *,
    SAFE_DIVIDE(
        total_revenue, total_stake
    ) AS hold_pct,
    SAFE_DIVIDE(
        total_payout, total_stake
    ) AS payout_pct
FROM daily_profitability_metrics
