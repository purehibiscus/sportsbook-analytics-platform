{{
    config(
        materialized='table',
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=[
            "bet_day", "acquisition_channel"
        ]
    )
}}

WITH acquisition_channel_with_best_retention AS (
    SELECT
        bet_day,
        acquisition_channel,
        COUNT(DISTINCT user_id) AS total_users,
        COUNT(DISTINCT CASE 
                WHEN is_active = TRUE THEN user_id 
                END) AS retained_users,
        SAFE_DIVIDE(
            COUNT(DISTINCT CASE 
                WHEN is_active = TRUE THEN user_id 
            END), 
            COUNT(DISTINCT user_id)) AS retention_rate

    FROM {{ ref('int_bets_enriched') }}
    GROUP BY bet_day, acquisition_channel
),
ranked AS (
    SELECT *,
        RANK() OVER (
            ORDER BY retention_rate DESC 
                ) AS acquisition_channel_ranking

    FROM acquisition_channel_with_best_retention
)

SELECT *
FROM ranked