SELECT
    cr.total_users,
    cr.retained_users AS active_users,
    cr.retention_rate,

    aub.total_bets,
    aub.avg_bets_count_per_user AS avg_bets_per_user,

    dg.daily_revenue,
    tg.total_gaming_revenue
    ucr.churn_rate,
    us.avg_session_minutes,
    gc.growth_rate

FROM {{ ref('fct_channel_retention') }} cr

LEFT JOIN {{ ref('fct_avg_user_bets_count') }} aub
    ON cr.user_id = aub.user_id

LEFT JOIN {{ ref('fct_user_churn_rate') }} ucr
    ON cr.user_id = ucr.user_id

JOIN {{ ref('fct_daily_ggr') }} dg
JOIN {{ ref('fct_total_ggr') }} tg

LEFT JOIN {{ ref('fct_growth_calculation') }} gc
    ON cr.user_id = gc.user_id

LEFT JOIN {{ ref('fct_user_sessions')}} us
    ON cr.user_id = us.user_id