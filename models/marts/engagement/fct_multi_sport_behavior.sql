{{
    config(
        materialized='table',
        partition_by={
            "field": "acquisition_month",
            "data_type": "date"
        },
        cluster_by=[
            "acquisition_channel",
            "sport",
            "country"
        ]
)}}
--7. What percentage of users bet on multiple sports?
WITH base AS (
    SELECT
        user_id,
        DATE(MIN(placed_at)) AS signup_date
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY user_id
),
user_activity AS (
    SELECT
        b.user_id,
        b.bet_day,
        b.placed_at,
        b.acquisition_channel,
        DATE_DIFF(DATE(b.placed_at), base.signup_date, DAY) AS day_n
    FROM {{ ref('int_bets_enriched') }} b
    JOIN base
        ON b.user_id = base.user_id
),
cohort_size AS (
    SELECT
        signup_date,
        COUNT(DISTINCT user_id) AS cohort_size
    FROM base
    GROUP BY signup_date
),
retention AS (
    SELECT
        base.signup_date,
        day_n,
        COUNT(DISTINCT ua.user_id) AS retained_users
    FROM user_activity ua
    JOIN base
        ON ua.user_id = base.user_id
    GROUP BY signup_date, day_n
)
SELECT
    r.signup_date,
    r.day_n,
    r.retained_users,
    c.cohort_size,
    SAFE_DIVIDE(
        r.retained_users, c.cohort_size
    ) AS retention_rate
FROM retention r
JOIN cohort_size c
    ON r.signup_date = c.signup_date
ORDER BY signup_date, day_n