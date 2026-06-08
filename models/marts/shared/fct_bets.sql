{{
    config(
        materialized='incremental',
        unique_key=[
            'bet_id', 'user_id', 'event_id'
            ],
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=[
            "user_id", "sport"
        ]
    )
}}

SELECT
   b.bet_id,
    b.user_id,
    b.event_id,

    DATE(b.placed_at) AS bet_day,
    b.placed_at,

    b.sport,
    b.league,
    
    b.country,
    b.device_type,
    b.acquisition_channel,

    u.promo_id,
    
    b.bet_amount,
    b.payout_amount,
    
    (COALSCE(b.bet_amount,0) - COALSCE(b.payout_amount,0)) AS revenue,

    b.odds_taken AS odds,
    
    p.bet_type,
    
    b.status,

    b.profit_from_user,
    b.settled_bet_flag
    
FROM {{ ref('int_bets_enriched') }} b

LEFT JOIN {{ ref('stg_user_promotions') }} u
    ON b.user_id = u.user_id

LEFT JOIN {{ ref('stg_promotions') }} p
    ON u.promo_id = p.promo_id

{% if is_incremental() %}
WHERE DATE(b.placed_at) > (SELECT MAX(bet_day) FROM {{ this }})
{% endif %}
