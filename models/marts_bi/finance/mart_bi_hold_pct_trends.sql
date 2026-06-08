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
    sv.hold_pct,
    sv.total_stake AS volatility,
    eap.payout_ratio
FROM {{ ref('fct_sport_revenue') }} sv

JOIN {{ ref('fct_expected_vs_actual_profit') }} eap

{% if is_incremental() %}
    WHERE DATE(placed_at) >
    (SELECT MAX(bet_day) FROM {{ this }})
    {% endif % }