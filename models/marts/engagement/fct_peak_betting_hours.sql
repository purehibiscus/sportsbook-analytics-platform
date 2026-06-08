{{
    config(
        materialized='table',
        partition_by={
            "field": "acquisition_month",
            "data_type": "date"
        },
        cluster_by=[
            "acquisition_channel", 
            "country"
        ]
    )
}}

--2. What times of day have the most betting activity?
WITH monthly_acquisition AS (
    SELECT
        acquisition_channel,
        DATE_TRUNC(placed_at, MONTH) AS acquisition_month,
        COUNT(DISTINCT user_id) AS total_users,
        COUNT(DISTINCT CASE 
            WHEN is_active = TRUE THEN user_id 
        END) AS retained_users
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY 1, 2
),
growth AS (
    SELECT
        *,
        LAG(total_users) OVER (
            PARTITION BY acquisition_channel 
            ORDER BY acquisition_month
        ) AS previous_month_users,

        SAFE_DIVIDE(retained_users, total_users) AS retention_rate
    FROM monthly_acquisition
)

SELECT
    *,
    SAFE_DIVIDE(
        total_users - previous_month_users,
        previous_month_users
    ) AS growth_rate,
    RANK() OVER (
        PARTITION BY acquisition_month
        ORDER BY retention_rate DESC
    ) AS retention_ranking
FROM growth

