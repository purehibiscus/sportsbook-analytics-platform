--5. What are the trends in stake and payout over time?
WITH stake_payout_trends AS (
   SELECT 
        bet_day,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        COUNT(*) AS total_bets
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY  bet_day
)
SELECT
    total_stake,
    total_payout,
    total_bets,
    bet_day
FROM stake_payout_trends
ORDER BY bet_day