--8. What is the lifetime value (LTV) per user?
WITH ltv_per_user AS (
    SELECT
        user_id,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS total_revenue
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY user_id
)

SELECT  
    *
FROM ltv_per_user