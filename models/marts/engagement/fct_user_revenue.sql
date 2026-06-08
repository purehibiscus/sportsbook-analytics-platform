{{
    config(
        materialized='table',
        cluster_by=[
            "user_id"
        ]
    )
}}

WITH user_revenue AS (
    SELECT
      user_id,
      SUM(bet_amount - payout_amount) AS total_revenue
    FROM {{ ref('int_bets_enriched') }} 
    GROUP BY user_id
  )
  SELECT
    user_id,
    total_revenue,
    RAN() OVER( ORDER BY total_revenue DESC) AS revenue_rank
FROM user_revenue

