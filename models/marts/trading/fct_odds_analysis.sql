{{
    config(
        materialized='table',
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=[
            "sport", 
            "league", 
            "market_type", 
            "bet_day"
        ]
    )
}}


-- 3. What is the win rate by odds bucket?
WITH odd_calc AS (
    SELECT
        sport,
        league,
        market_type,
        bet_day,
        status,
        bet_amount,
        payout_amount,
        SAFE_CAST(odds_taken AS FLOAT64) AS odds
    FROM {{ ref('int_bets_enriched') }}
),
odds_bucket_win_rate AS (
    SELECT
        sport,
        league,
        market_type,
        bet_day,
        CASE
            WHEN odds > 4 THEN 'high_odds'
            WHEN odds > 2 THEN 'mid_odds'
            ELSE 'low_odds'
        END AS odd_bucket,
        COUNT(*) AS total_bets,
        COUNTIF(status = 'won') AS winning_bets,
        SAFE_DIVIDE(
            COUNTIF(status = 'won'),
            COUNT(*)
        ) AS sportsbook_win_rate,
        SUM(bet_amount - payout_amount) AS total_revenue
    FROM odd_calc
    GROUP BY 
        sport, league, market_type, bet_day, odd_bucket
)

SELECT *
FROM odds_bucket_win_rate


