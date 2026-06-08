{{
    config(
        materialized='table',
        cluster_by=[
            "sport"
            ]
    )
}}

--10. Which sports generate the highest volatility?
WITH daily_sport_revenue AS (
    SELECT
        sport,
        bet_day,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS daily_revenue
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY sport, placed_at
),
sport_volatility AS (
    SELECT
        sport,
        COUNT(*) AS active_days,
        AVG(daily_revenue) AS avg_daily_revenue,
        STTDEV(daily_revenue) AS revenue_volatility,
        MIN(daily_revenue) AS min_daily_revenue,
        MAX(daily_revenue) AS max_daily_revenue
    FROM daily_sport_revenue
    GROUP BY sport
)

SELECT 
    *,
    RANK() OVER(
        ORDER BY revenue_volatility DESC
    ) AS volatility_rank
FROM sport_volatility

