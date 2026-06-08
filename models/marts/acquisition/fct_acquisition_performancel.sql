--9. Which acquisition channels bring the highest-value users?
WITH aggregated_data AS (    
    SELECT
        acquisition_channel,
        COUNT(user_id) AS total_users,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS total_revenue
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY acquisition_channel
),
customer_class AS (
SELECT
    *,
    CASE
        WHEN total_revenue > 150000 THEN 'Highest-value_customers'
        WHEN total_revenue > 100000 THEN 'Middle-value_customers'
        WHEN total_revenue > 50000 THEN 'Lowest-value_customers'
        ELSE 'Micro-value_customers'
    END AS customer_class,
    RANK() OVER (
        ORDER BY total_revenue DESC) class_ranking
    FROM aggregated_data
)

SELECT *
FROM customer_class