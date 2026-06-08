{{
    config(
        materialized='table',
        cluster_by=[
            "device_type"
        ]
    )
}}
-- Which device types have higher engagement?
WITH device_type_with_highest_engagement AS (
    SELECT
        device_type,
        COUNT(bet_id) AS total_bets,
        COUNT(DISTINCT user_id) AS total_users,
        COUNT(DISTINCT bet_day) AS active_days,
        SAFE_DIVIDE(
            COUNT(bet_id),
            COUNT(DISTINCT bet_day)) AS bets_per_active_day,
        SAFE_DIVIDE(
            COUNT(bet_id),
            COUNT(DISTINCT user_id)
        ) AS avg_bets_per_user
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY device_type
),
raned AS (
    SELECT
        *,
        RANK() OVER(
            ORDER BY avg_bets_per_user DESC) AS engagement_rank
    FROM device_type_with_highest_engagement
)
SELECT *
FROM device_type_with_highest_engagement
