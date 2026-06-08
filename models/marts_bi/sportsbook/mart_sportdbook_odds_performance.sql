SELECT
    oa.odds_bucket,
    oa.total_bets,
    oa.win_rate,
    
    sp.payout_ratio
    
FROM {{ ref('fct_odds_analysis') }} oa

LEFT JOIN {{ ref('fct_sport_payout_ratio') }} sp
    ON oa.sport = sp.sport