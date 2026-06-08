SELECT
    ca.country,
    crr.total_users,
    crr.retained_users AS active_users,
    us.avg_session,
    avs.average_stake_size

FROM {{ ref('fct_country_activity') }} ca

LEFT JOIN {{ ref('fct_channel_retention_rate') }} crr
    ON ca.user_id = crr.user_id

LEFT JOIN {{ ref('fct_user_sessions') }} us
    ON ca.user_id = us.user_id

LEFT JOIN {{ ref('fct_avg_user_stake') }} avs
    ON ca.user_id = avs.user_id