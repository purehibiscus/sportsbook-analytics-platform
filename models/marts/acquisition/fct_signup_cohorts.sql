{{
    config(
        materialized='table',
        partition_by={
            "field": "signup_cohort",
            "data_type": "date"
        },
        cluster_by=[
            "months_since_signup"
        ]
    )
}}

--3. Which signup cohorts retain the longest?
WITH user_cohorts AS (
    SELECT
        user_id,
        DATE_TRUNC(DATE(signup_at), MONTH) AS signup_cohort
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY user_id, signup_cohort

),
user_activity AS (
    SELECT DISTINCT
        user_id,
        DATE_TRUNC(DATE(placed_at), MONTH) AS activity_month
    FROM {{ ref('int_bets_enriched') }}
),
cohort_activity AS (
    SELECT
        uc.signup_cohort,

        ua.activity_month,

        DATE_DIFF(
            ua.activity_month,
            uc.signup_cohort,
            MONTH
        ) AS months_since_signup,

        uc.user_id
    FROM user_cohorts uc

INNER JOIN user_activity ua
    ON uc.user_id = ua.user_id

WHERE ua.activity_month >= uc.signup_cohort

),
cohort_sizes AS (
    SELECT
        signup_cohort,
        COUNT(DISTINCT user_id) AS cohort_size
    FROM user_cohorts
    GROUP BY signup_cohort
),
retention AS (
    SELECT
        signup_cohort,
        months_since_signup,
        COUNT(DISTINCT user_id) AS retained_users
    FROM cohort_activity
    GROUP BY signup_cohort, months_since_signup

)
SELECT 
    r.signup_cohort,
    r.months_since_signup,

    cs.cohort_size,

    r.retained_users,

    SAFE_DIVIDE(
        r.retained_users,
        cs.cohort_size
    ) AS retention_rate

FROM retention r
INNER JOIN cohort_sizes cs
    ON r.signup_cohort = cs.signup_cohort

ORDER BY signup_cohort, months_since_signup