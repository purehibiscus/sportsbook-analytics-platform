SELECT 
    *
FROM {{ ref('fct_country_risk') }}
WHERE SAFE_DIVIDE(flagged_bets, total_users) > 0.20