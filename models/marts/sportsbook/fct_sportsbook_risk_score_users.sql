SELECT
    l.ltv,
    w.win_rate,
    b.bet_frequency,
    s.avg_stake_size,
    p.payout_to_stake_ratio AS payout_ratio,
    u.high_frequency_bettor AS anomaly_flag
FROM {{ ref('fct_user_ltv') }} l

LEFT JOIN {{ ref('fct_sport_win_rate') }} w
    ON l.user_id = w.user_id

LEFT JOIN {{ ref('fct_betting_frequency') }} b
    ON l.user_id = b.user_id

LEFT JOIN {{ ref('fct_avg_stake_size') }} s
    ON l.user_id = s.user_id

LEFT JOIN {{ ref('fct_payout_to_stake_ratio') }} p
    ON l.user_id = p.user_id

LEFT JOIN {{ ref('fct_user_betting_anomalies') }} u
    ON l.user_id = u.user_id

    