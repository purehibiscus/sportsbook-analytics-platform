SELECT
    ba.bet_date,
    ba.betting_hour,
    ba.betting_hour_rank,

    sb.total_bets,
    sb.settled_bets,
    sb.settled_pct AS settlement_rate,

    pb.pending_bets_pct

FROM {{ ref('fct_betting_activity_ranking') }} ba

LEFT JOIN {{ ref('fct_settlement_bet_rate') }} sb
    ON ba.bet_id = sb.bet_id

LEFT JOIN {{ ref('fct_pending_bets') }} pb
    ON ba.bet_id = pb.bet_id

