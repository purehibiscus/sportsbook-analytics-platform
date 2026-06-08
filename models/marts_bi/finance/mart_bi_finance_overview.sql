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
    ap.total_stake,
    ap.total_payout,
    ul.ltv AS total_revenue,
    sv.hold_pct,
    cr.retained_users AS active_users,
    ss.avg_stake_sizee

FROM {{ ref('fct_acquisition_performance') }} ap

{% if is_incremental() %}
    WHERE DATE(placed_at) >
    (SELECT MAX(bet_day) FROM {{ this }})
    {% endif % }

JOIN {{ ref('fct_user_ltv')}} ul

LEFT JOIN {{ref('fct_channel_retention_rate') }} cr
    ON ul.user_id = cr.user_id

JOIN {{ ref('fct_sport_volatility') }} sv

LEFT JOIN {{ ref('fct_stake_size') }} ss
    ON ap.user_id = ss.user_id