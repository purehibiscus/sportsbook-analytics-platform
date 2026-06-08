-- 2. Which users place too many bets within short intervals?
WITH bets_interval AS (
    SELECT
        user_id,
        bet_id,
        placed_at,
        DATETIME_DIFF(placed_at,
            LAG(placed_at) OVER (PARTITION BY user_id 
                ORDER BY placed_at), MINUTE) AS minutes_between_bets
    FROM {{ ref('int_bets_enriched')}}
),
flagged AS (
    SELECT
        *,
        CASE
            WHEN minutes_between_bets IS NOT NULL
                AND minutes_between_bets <= 5
            THEN 1 ELSE 0
        END AS rapid_betting_flag
    FROM bets_interval
)
SELECT *
FROM flagged