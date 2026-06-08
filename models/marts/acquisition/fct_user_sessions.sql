WITH session_metrics AS (

    SELECT
        user_id,
        COUNT(session_id) AS total_sessions,
        AVG(TIMESTAMP_DIFF(session_end, session_start, MINUTE)) AS avg_session_minutes

    FROM {{ ref('stg_sessions') }}

    GROUP BY user_id
),
user_revenue AS (

    SELECT
        user_id,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS total_revenue

    FROM {{ ref('int_bets_enriched') }}

    GROUP BY user_id
)
SELECT
    s.user_id,
    s.total_sessions,
    s.avg_session_minutes,

    r.total_stake,
    r.total_payout,
    r.total_revenue

FROM session_metrics s
LEFT JOIN user_revenue r
    ON s.user_id = r.user_id