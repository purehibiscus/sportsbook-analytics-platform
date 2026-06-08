SELECT
    sc.signup_date,
    sc.signup_cohort AS cohort_month,
    sc.total_users,
    ua.day_1_retained AS DAU,
    ua.day_7_retained AS WAU,
    ua.day_30_retained AS MAU,
    uc.churn_rate,
    sc.retention_rate
FROM {{ ref('fct_signup_cohorts') }} sc

LEFT JOIN {{ ref('fct_user_activity') }} ua
    ON sc.user_id = ua.user_id

LEFT JOIN {{ ref('fct_user_churn_rate') }} uc
    ON sc.user_id = uc.user_id