-- ==============================
-- Trading Anaytics
-- ============================== 

-- 1. What is the win rate by sport?
WITH sport_win_rate AS (
    SELECT
        sport,
        COUNT(*) AS total_bets,
        COUNTIF(status = 'won') AS winning_bets,
        SAFE_DIVIDE(
            COUNTIF(status = 'won'),
            COUNT(*)
        ) AS win_rate
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY sport
),
-- 2. What is the win rate by league?
league_win_rate AS (
    SELECT
        league, 
        COUNT(*) AS total_bets,
        COUNTIF(status = 'won') AS winning_bets,
        SAFE_DIVIDE(
            COUNTIF(status = 'won'),
            COUNT(*)
        ) AS win_rate
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY league
),
-- 3. What is the win rate by odds bucket?
odds_bucket_win_rate AS (
    SELECT
       CASE
            WHEN COALESCE(SAFE_CAST(odds_taken AS FLOAT64), 0) > 4 THEN 'bucket_1'
            WHEN COALESCE(SAFE_CAST(odds_taken AS FLOAT64), 0) > 2 THEN 'bucket_2'
            ELSE 'bucket_3'
        END AS odd_buckets,
        COUNT(bet_id) AS total_bets,
        COUNTIF(status = 'won') AS winning_bets,
        SAFE_DIVIDE(
            COUNTIF(status = 'won'),
            COUNT(*)
        ) AS win_rate
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY 
        odd_buckets
),
-- 4. Do higher odds correlate with lower win rates?
higher_odds_correlating_low_win_rate AS (
     SELECT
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
    GROUP BY odds_value_bucket
),
-- 5. What sports have the highest payout ratio?
highest_payout_ratio AS (
     SELECT
        sport,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        ABS(SUM(bet_amount - payout_amount)) AS total_revenue,
        SAFE_DIVIDE(
            SUM(payout_amount),
            SUM(bet_amount)
        ) AS payout_ratio
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY sport
),
-- 6. Which markets create the largest losses for the bookmaker?
markets_loss AS (
    SELECT
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        ABS(SUM(bet_amount - payout_amount)) AS total_revenue,
        sport,
        league,
        market_type
    FROM {{ ref('int_bets_enriched') }} b
    LEFT JOIN {{ ref('stg_odds_history') }} h
        ON b.event_id = h.event_id
    WHERE status = 'lost'
    GROUP BY sport, league, market_type
),
-- 7. What is the expected vs actual profitability?
expected_actual_profitability AS (
    SELECT
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        ABS(SUM(bet_amount - payout_amount)) AS total_revenue,
        SAFE_DIVIDE(
            SUM(payout_amount),
            SUM(bet_amount)
            ) AS payout_ratio
    FROM {{ ref('int_bets_enriched') }}
),
-- 8. What percentage of bets are settled?
settled_bets AS (
    SELECT
        COUNT(bet_id) AS total_bets,
        status AS completion_status,
        SAFE_DIVIDE(
            COUNTIF(status IN ('lost', 'won')),
            COUNT(bet_id)
            ) AS settled_pct
    FROM {{ ref('int_bets_enriched') }}
    WHERE status != 'pending'
    GROUP BY status
),
-- 9. What is the average odds taken per sport?
avg_sport_odd AS (
    SELECT
        sport,
        AVG(odds_taken) AS avg_odds
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY sport
),
--10. Which sports generate the highest volatility?
sport_volatility AS (
    SELECT
        sport,
        DATE(placed_at) AS placed_at,
        COUNT(bet_id) AS total_bets,
        AVG(odds_taken) AS avg_odds,
        SUM(bet_amount) AS total_stake,
        SAFE_DIVIDE(
            ABS(SUM(bet_amount - payout_amount)),
            SUM(bet_amount)
        ) AS hold_pct
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY sport, DATE(placed_at)
)