WITH user_activity AS (

    SELECT
        user_id,
        DATE(MIN(placed_at)) AS signup_date,
        DATE(MAX(placed_at)) AS last_activity_date,

        COUNT(*) AS total_bets

    FROM {{ ref('int_bets_enriched') }}

    GROUP BY user_id
),

user_lifecycle AS (

    SELECT
        user_id,
        signup_date,
        last_activity_date,

        DATE_DIFF(last_activity_date, signup_date, DAY) AS active_lifespan_days,

        CASE 
            WHEN DATE_DIFF(CURRENT_DATE(), last_activity_date, DAY) <= 7 THEN 'active'
            WHEN DATE_DIFF(CURRENT_DATE(), last_activity_date, DAY) <= 30 THEN 'dormant'
            ELSE 'churned'
        END AS lifecycle_status

    FROM user_activity
)

SELECT *
FROM user_lifecycle