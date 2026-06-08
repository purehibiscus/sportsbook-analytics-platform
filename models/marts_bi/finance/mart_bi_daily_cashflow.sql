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
    deposits,
    withdrawals,
    total_revenue AS net_cashflow
FROM {{ ref('fct_daily_cashflow') }}

{% if is_incremental() %}
    WHERE DATE(placed_at) >
    (SELECT MAX(bet_day) FROM {{ this }})
    {% endif % }