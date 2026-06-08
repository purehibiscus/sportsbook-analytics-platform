WITH user_metrics AS (
    SELECT
        user_id,
        AVG(bet_amount) AS avg_stake_per_bet,
        SUM(bet_amount - payout_amount) AS net_revenue
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY user_id
),
final AS (
    SELECT
        COUNT(*) AS total_users,
        AVG(avg_stake_per_bet) AS avg_stake_size,
        AVG(net_revenue) AS avg_revenue_per_user
    FROM user_metrics
)
SELECT *
FROM final