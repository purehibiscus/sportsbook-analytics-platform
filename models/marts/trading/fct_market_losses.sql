{{
    config(
        materialized='incremental',
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=[
            "sport", 
            "league", 
            "market_type"
            ]
    )
}}


-- 6. Which markets create the largest losses for the bookmaker?
WITH markets_loss AS (
    SELECT
        sport,
        league,
        market_type,
        bet_day,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS total_revenue
    FROM {{ ref('int_bets_enriched') }} b
   
    WHERE status = 'lost'

{% if is_incremental() %}
    WHERE DATE(placed_at) >
    (SELECT MAX(bet_day) FROM {{ this }})
{% endif %}

GROUP BY sport, league, market_type
)

SELECT *
FROM markets_loss


