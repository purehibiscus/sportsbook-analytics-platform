--1. Who are the high-value users?
WITH high_value_users AS (
    SELECT
        user_id,
        SUM(bet_amount) total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS total_revenue,
        CASE
            WHEN SUM(bet_amount - payout_amount) > 100000 THEN 'High-value users'
            WHEN SUM(bet_amount - payout_amount) > 50000 THEN 'Middle-value users'
            ELSE 'Micro-value users'
        END AS customer_class,
        RANK() OVER(ORDER BY SUM(bet_amount - payout_amount) DESC
                ) AS revenue_rank
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY user_id
)
SELECT *
FROM high_value_users
ORDER BY total_revenue DESC