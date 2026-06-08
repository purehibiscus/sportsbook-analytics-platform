{{
    config(
        materialized='table',
        cluster_by=[
            "user_id"
        ]
    )
}}

--8. What percentage of users generate 80% of revenue?
WITH user_revenue AS (
    SELECT
      user_id,
      SUM(bet_amount - payout_amount) AS total_revenue
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY user_id
  ),
  ranked_users AS (
    SELECT
      user_id,
      total_revenue,
      SUM(total_revenue) OVER (
        ORDER BY total_revenue DESC 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_revenue,
      SUM(total_revenue) OVER () AS garnd_total_revenue,
      ROW_NUMBER() OVER (ORDER BY total_revenue DESC) AS user_rank,
      COUNT(*) OVER () AS total_users
    FROM user_revenue
    WHERE total_revenue > 0
), 
pareto_calc AS (
    SELECT
        user_id,
        total_revenue,
        cumulative_revenue,
        garnd_total_revenue,
        total_users,

        SAFE_DIVIDE(
        COUNTIF(cumulative_revenue grand_total_revenue) AS cumulative_share, 
        SAFE_DIVIDE(user_rank, total_users) AS user_share
        
    FROM ranked_users  
),
final AS (
    SELECT
        *,
        CASE WHEN cumulative_share <= 0. THEN 1 ELSE 0
            END AS contributes_to_80pct_revenue,
    FROM pareto_calc
)
SELECT
    COUNT(DISTINCT CASE WHEN contributes_to_80pct_revenue = 1 THE user_id END)
        AS users_making_80pct_revenue,
    COUNT(DISTINCT user_id) AS total_users,
    SAFE_DIVIDE(
        COUNT(DISTINCT CASE WHEN contributes_to_80pct_revenue = 1 THE user_id END),
        COUNT(DISTINCT user_id)
    ) AS pct_users_genrating_80pct_revenue

FROM final