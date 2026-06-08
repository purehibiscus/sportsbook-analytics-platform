-- 4. Which drivers are linked to multiple accounts?
WITH multiple_bet_account AS (
    SELECT
        user_id,
        COUNT(bet_id) AS total_multiple_bets,
        SUM(bet_amount) AS total_stake,
        AVG(bet_amount) AS avg_stake
    FROM {{ ref('int_bets_enriched') }}
    WHERE bet_type = 'multiple'
    GROUP BY user_id
)

SELECT  
    user_id,
    total_multiple_bets,
    total_stake,
    avg_stake
FROM multiple_bet_account