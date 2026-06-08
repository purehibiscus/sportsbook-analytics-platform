SELECT
    de.device_type,
    de.acquisition_channel,
    de.total_users,
    us.avg_sessions,
    avu.avg_bets_per_user,
    ms.multi_sport_pct

FROM {{ ref('fct_device_engagement') }} de

LEFT JOIN {{ ref('fct_user_sessions') }} us
    ON de.user_id = us.user_id

LEFT JOIN {{ ref('fct_avg_user_bets_count') }} avu
    ON de.user_id = avu.user_id

LEFT JOIN {{ ref('fct_multi_sport_behavior') }} ms
    ON de.user_id = ms.user_id