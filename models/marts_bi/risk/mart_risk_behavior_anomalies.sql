SELECT
    se.event_id,
    se.suspicious_bets AS anomaly_score,

    crm.flagged_bets AS flagged_at,
    
    fu.suspicious_users
FROM {{ REF('fct_suspicious_events') }} se

LEFT JOIN {{ ref('fct_country_risk_metrics') }} crm
    ON se.user_id = crm.user_id

LEFT JOIN {{ ref('fct_fraudulent_users') }} fu
    ON se.user_id = fu.user_id