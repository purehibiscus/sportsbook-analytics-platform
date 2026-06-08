{{
    config(
        materialized='table',
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=[
            "user_id"
        ]
    )
}}

WITH user_activity AS (
    SELECT
        user_id,
        MAX(bet_day) AS last_bet_day
        
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY user_id
)

SELECT
    user_id,
    CASE WHEN DATE_DIFF(CURRENT_DATE(), last_bet_day, DAY) <= 7
            THEN 'Active'
        WHEN DATE_DIFF(CURRENT_DATE(), last_bet_day, DAY) <= 30
            THEN 'At Risk'
        ELSE 'Churned'
    END AS lifecycle_stage
FROM user_activity

