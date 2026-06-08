{{
    config(
        materialized='table',
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=['sport']
    )
}}

-- 5. What sports have the highest payout ration?
WITH sport_highest_payout_ratio AS (
     SELECT
        sport,
        bet_day,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS total_revenue
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY sport, bet_day
),
payout_ratio AS (
    SELECT
        *,
        SAFE_DIVIDE(total_payout, total_stake) AS payout_ratio,
        SAFE_DIVIDE(total_revenue, total_stake) AS hold_pct,
        RANK() OVER(PARTITION BY bet_day ORDER BY 
                    SAFE_DIVIDE(total_payout, total_stake) 
                        DESC) AS payout_ratio_rank
    FROM sport_highest_payout_ratio
)
SELECT *
FROM payout_ratio
