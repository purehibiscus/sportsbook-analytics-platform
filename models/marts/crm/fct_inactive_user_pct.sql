WITH user_activity AS (

    SELECT
        user_id,
        MIN(DATE(placed_at)) AS first_activity_date,
        MAX(DATE(placed_at)) AS last_activity_date

    FROM {{ ref('int_bets_enriched') }}

    GROUP BY user_id
),

inactive_within_7_days AS (

    SELECT
        user_id,

        CASE 
            WHEN DATE_DIFF(last_activity_date, first_activity_date, DAY) <= 7 
            THEN 1 ELSE 0 
        END AS inactive_7d_flag

    FROM user_activity
),

final AS (

    SELECT
        COUNTIF(inactive_7d_flag = 1) AS inactive_users_7d,
        COUNT(*) AS total_users,

        SAFE_DIVIDE(
            COUNTIF(inactive_7d_flag = 1),
            COUNT(*)
        ) AS pct_inactive_7d

    FROM inactive_within_7_days
)

SELECT *
FROM final