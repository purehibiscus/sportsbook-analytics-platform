WITH avg_bet_per_user AS (
    SELECT
        COUNT(DISTINCT user_id) AS total_users,
        SUM(bet_amount) AS total_stake,
        SAFE_DIVIDE(
            SUM(bet_amount - payout_amount),
            COUNT(DISTINCT user_id) 
            ) AS revenue_per_user
    FROM {{ ref('int_bets_enriched') }}
)

SELECT *
FROM avg_bet_per_user