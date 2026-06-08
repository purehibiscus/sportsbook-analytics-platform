SELECT
    crm.country,
    crm.total_users,
    
    fu.suspicious_users,
    fu.fraud_pct AS avg_fraud_score
    
FROM {{ ref('fct_country_risk_metrics') }} crm

LEFT JOIN {{ ref('fct_fraudulent_users') }} fu
    ON se.user_id = fu.user_id