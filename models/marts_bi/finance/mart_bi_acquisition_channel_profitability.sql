SELECT
    tg.total_revenue,
    crr.user_id AS user_account,
    crr.retention_rate,
    ul.ltv
    
FROM {{ ref('fct_total_ggr') }} tg

JOIN {{ ref('fct_channel_retention_rate') }} crr
    
LEFT JOIN {{ ref('fct_user_ltv') }} ul
    ON crr.user_id = ul.user_id