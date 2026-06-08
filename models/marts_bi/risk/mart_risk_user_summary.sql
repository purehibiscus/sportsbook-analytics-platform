SELECT
    wr.user_id,
    wr.win_rate,

    fu.fraud_pct AS fraud_score,

    pts.payout_to_stake_ratio,
    sib.minutes_between_bets AS bet_time_velocity,
    crm.flagged_bets AS risk_flag

FROM {{ ref('fct_user_win_risk') }} wr

LEFT JOIN {{ ref('fct_fraudulent_users') }} fu
    ON se.user_id = fu.user_id

LEFT JOIN {{ ref('fct_country_risk_metrics') }} crm
    ON wr.user_id = crm.user_id

LEFT JOIN {{ ref('fct_payout_to_stake_ratio') }} pts
    ON wr.user_id = pts.user_id

LEFT JOIN {{ ref('fct_short_interval_bets') }} sib
    ON wr.user_id = sib.user_id