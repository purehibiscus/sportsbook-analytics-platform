{{
    config(
        materialized='table',
        partition_by={
            "field": "acquisition_month",
            "data_type": "date"
        },
        cluster_by=[
            "acquisition_channel"
        ]
    )
}}

--6. Which acquisition channels create the best retention and growth?
WITH monthly_acquisition AS (
    SELECT
        acquisition_channel,
        --TIMESTAMP_TRUNC(signup_at, MONTH) AS signup_cohort,
        DATE_TRUNC(created_at, MONTH) AS acquisition_month,
        COUNT(DISTINCT user_id) AS total_users,
        COUNT(DISTINCT CASE WHEN is_active = TRUE THEN user_id END) AS active_users

    FROM {{ ref('int_bets_enriched') }} 
    GROUP BY acquisition_channel, acquisition_month
),
-- what is the growth rate by acquisition channels?
growth_rate AS (
    SELECT  
        *,
        LAG(total_users) OVER (
            PARTITION BY acquisition_channel ORDER BY acquisition_month
                ) AS previous_month_users,
        SAFE_DIVIDE(active_users, total_users) AS active_user_rate
    FROM monthly_acquisition
)
SELECT 
    acquisition_channel,
    acquisition_month,
    total_users,
    active_users,
    previous_month_users,

    SAFE_DIVIDE(total_users - previous_month_users), 
                NULLIF(previous_month_users, 0) AS growth_rate,
    active_user_rate,
    RANK() OVER (
        PARTITION BY acquisition_month 
        ORDER BY active_user_rate DESC
        ) AS retention_ranking

FROM growth_rate