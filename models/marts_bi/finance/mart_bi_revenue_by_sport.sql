{{
    config(
        materialized='incremental',
        unique_key=['bet_id','user_id', 'event_id'],

        partition_by={
            "field": "bet_id",
            "data_type": "varchar"
        },
        cluster_by[
            "user_id"
        ]
    )
}}


SELECT
    sr.sport,
    sr.total_bets AS bet_volume,
    sr.total_stake,
    sr.total_payout,
    sr.total_revenue AS profit,
    
    sv.hold_pct
   
FROM {{ ref('fct_sport_revenue') }} sr

LEFT JOIN {{ ref('fct_sport_volatility') }} sv
    ON sr.bet_id = sv.bet_id

{% if is_incremental() %}
    WHERE DATE(placed_at) >
    (SELECT MAX(bet_day) FROM {{ this }})
    {% endif % }