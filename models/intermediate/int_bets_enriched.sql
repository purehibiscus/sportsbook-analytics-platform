{{
    config(
        materialized='incremental',
        unique_key=['bet_id','user_id', 'event_id'],

        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=[
            "user_id"
        ]
    )
}}

SELECT
    b.bet_id, 
    b.user_id, 
    b.event_id, 
    b.bet_amount,
    b.odds_taken, 
    b.bet_type AS market_type, 
    b.status,
    b.placed_at, 
    DATE(b.placed_at) AS bet_day,
    
    u.country, 
    u.device_type, 
    u.acquisition_channel,
    
    e.sport, 
    e.league,

    u.is_active,
    u.signup_at,
    
-- payout calculation
CASE 
    WHEN b.status = 'won' 
        THEN COALESCE(b.bet_amount * b.odds_taken, 0)
    ELSE 0
END AS payout_amount,

-- sportsbook profit
CASE
    WHEN b.status = 'lost' 
        THEN b.bet_amount
    ELSE 0
END AS profit_from_user,

-- settled flag
CASE
    WHEN b.status IN ('won', 'lost') 
        THEN 1
    ELSE 0
END AS settled_bet_flag

FROM {{ ref('stg_bets') }} b
LEFT JOIN {{ ref('stg_users') }} u
ON b.user_id = u.user_id
LEFT JOIN {{ ref('stg_events') }} e
ON b.event_id = e.event_id