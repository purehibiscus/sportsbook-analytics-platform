{{
    config(
        materialized='table',
        partition_by={
            "field": "signup_date",
            "data_type": "date"
        },
        cluster_by=[
            "signup_date"
        ]
    )
}}

WITH user_first_activity AS (
    SELECT
        user_id,
        DATE(MIN(placed_at)) AS signup_date
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY user_id
),
user_return_activity AS (
    SELECT  
        ufa.user_id,
        ufa.signup_date, 
        DATE(b.placed_at) AS activity_date,
        DATE_DIFF(DATE(b.placed_at), 
                    ufa.signup_date, DAY) AS days_since_signup
    FROM {{ ref('int_bets_enriched') }} b
   INNER JOIN user_first_activity ufa
        ON b.user_id = ufa.user_id
),
user_retention AS (
    SELECT
        signup_date,
        COUNT(DISTINCT user_id) AS cohort_size,
        COUNT(DISTINCT CASE 
            WHEN days_since_signup = 1 THEN user_id
            END) AS day_1_retained,
        COUNT(DISTINCT CASE 
            WHEN days_since_signup = 7 THEN user_id
            END) AS day_7_retained,
        COUNT(DISTINCT CASE 
            WHEN days_since_signup = 30 THEN user_id
            END) AS day_30_retained
    FROM user_return_activity
    GROUP BY signup_date
)

SELECT
    signup_date,
    cohort_size,
    
    day_1_retained,
    SAFE_DIVIDE(day_1_retained, cohort_size) AS day_1_retention_rate,
    
    day_7_retained,
    SAFE_DIVIDE(day_7_retained, cohort_size) AS day_7_retention_rate,
    
    day_30_retained,
    SAFE_DIVIDE(day_30_retained, cohort_size) AS day_30_retention_rate,

FROM user_retention 
