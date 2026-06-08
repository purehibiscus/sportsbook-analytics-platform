{{
    config(
        materialized='incremental',
        unique_key=[
            'bet_day', 'sport', 'league'
            ],
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=[
            "sport", "league"
        ]
    )
}}
WITH bets AS (
    SELECT
        bet_id,
        sport,
        league,
        bet_amount,
        payout_amount,
        bet_day,
        placed_at
    FROM {{ ref('int_bets_enriched' )}}
)
SELECT
    bet_day,
    sport,
    league,
    COUNT(bet_id) AS total_bets,
    SUM(bet_amount) AS total_stake,
    SUM(payout_amount) AS total_payout,
    SUM(bet_amount - payout_amount)) AS total_revenue,
    SAFE_DIVIDE(
        SUM(bet_amount - payout_amount),
        SUM(bet_amount)
    ) AS hold_pct
FROM bets

{% if is_incremental() %}
WHERE DATE(placed_at) > (SELECT MAX(bet_day) FROM {{ this }})
{% endif %}

GROUP BY bet_day, sport, league