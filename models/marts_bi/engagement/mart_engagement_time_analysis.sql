SELECT
    pb.betting_hour AS peak_hour,
    pb.total_bets,
    pb.total_users,
    avs.avg_stake_size AS avg_bets_size,
    bf.betting_hour_rank AS peak_hour_rank

FROM {{ ref('fct_peak_betting_hours') }} pb

LEFT JOIN {{ ref('fct_avg_user_stake') }} avs
    ON pb.user_id = avs.user_id

LEFT JOIN {{ ref('fct_betting_frequency') }} bf
    ON pb.user_id = bf.user_id