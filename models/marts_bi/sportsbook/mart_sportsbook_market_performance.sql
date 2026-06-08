SELECT
    oa.sport,
    oa.league,
    oa.market_type,
    oa.total_bets,
    oa.sportsbook_win_rate,

    sp.payout_ratio,
    sv.hold_pct AS hold_percentage

FROM {{ ref('fct_odds_analysis') }} oa

LEFT JOIN {{ ref('fct_sport_payout_ratio') }} sp
    ON oa.sport = sp.sport

LEFT JOIN {{ ref('fct_sport_volatility') }} sv
    ON oa.sport = sv.aport