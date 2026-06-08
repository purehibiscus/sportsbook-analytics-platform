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
    ca.country,
    ca.total_revenue,

    cr.retained_users AS active_users,
    aus.avg_revenue_per_user,
    eap.payout_ratio

FROM {{ref('fct_country_activity') }} ca

LEFT JOIN {{ ref('fct_channel_retention_rate') }} cr
    ON ca.user_id = cr.user_id

LEFT JOIN {{ ref('fct_avg_user_stake') }} aus
    ON ca.user_id = aus.user_id

JOIN {{ ref('fct_expected_vs_actual_profit') }} eap

{% if is_incremental() %}
    WHERE DATE(placed_at) >
    (SELECT MAX(bet_day) FROM {{ this }})
    {% endif % }
