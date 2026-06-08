{{
    config(
        materialized='incremental',
        unique_key='bet_day',
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        }
    )
}}

--1. What is the total gross gaming revenue by day?
WITH daily_gross_gaming_revenue AS (
    SELECT
        bet_day,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS total_revenue
    FROM {{ ref('int_bets_enriched') }}
    
{% if is_incremental() %}
        WHERE DATE(placed_at) >
        (SELECT MAX(bet_day) FROM {{ this }})
{% endif %}

GROUP BY bet_day
)

SELECT
    bet_day,
    total_stake,
    total_payout,
    total_revenue

FROM daily_gross_gaming_revenue
