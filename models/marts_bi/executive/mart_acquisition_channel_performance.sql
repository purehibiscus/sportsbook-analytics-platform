SELECT
    ap.acquisition_channel,
    ap.total_users,
    crr.retained_users AS active_users,
    crr.retention_rate,
    avs.avg_revenue_per_user

FROM {{ ref('fct_acquisition_performancel') }} ap

LEFT JOIN {{ ref('fct_channel_retention_rate') }} crr
    ON ap.user_id = crr.user_id

LEFT JOIN {{ ref('fct_avg_user_stake') }} avs
    ON ap.user_id = avs.user_id
