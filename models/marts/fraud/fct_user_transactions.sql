-- 5. Which users have deposit and withdraw funds?
WITH wallet_flow AS (
    SELECT
        m.user_id,
        m.transaction_type,
        SUM(b.bet_amount - b.payout_amount) AS total_revenue
        
    FROM {{ ref('int_bets_enriched') }} b
    LEFT JOIN {{ ref('int_user_metrics') }} m
        ON b.user_id = m.user_id
    GROUP BY user_id, transaction_type
)

SELECT *
FROM wallet_flow