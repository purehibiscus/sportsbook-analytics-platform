-- 6. Which events have suspicious betting spies?
WITH suspicious_betting AS (
    SELECT
        event_id,
        COUNT(DISTINCT user_id) AS total_users,
        COUNT(bet_id) AS total_bets,
        SUM(bet_amount) AS total_stake,
        COUNTIF(bet_amount > 500) AS suspicious_bets
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY event_id
)

SELECT 
    event_id,
    total_users,
    total_bets,
    total_stake,
    suspicious_bets,
    SAFE_DIVIDE(suspicious_bets, total_bets) AS suspicious_bet_ratio
FROM suspicious_betting