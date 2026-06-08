{{
    config(
        materialized='table',
        cluster_by=[
            "acquisition_channel"
        ]
    )
}}

WITH acquisition_channel_churn_rate AS (
    SELECT
        bet_day,
        acquisition_channel,
        COUNT(DISTINCT user_id) AS total_users,
        COUNT(DISTINCT CASE
            WHEN is_active = FALSE THEN user_id
            END) AS churned_users
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY bet_day, acquisition_channel
)

SELECT *,
    SAFE_DIVIDE(
            churned_users, total_users) AS churn_rate
FROM acquisition_channel_churn_rate

