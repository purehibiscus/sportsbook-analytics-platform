SELECT

    {{dbt_utils.generate_surrogate_key(['odds_id']) }} AS odds_sk,
    
    odds_id,
    event_id,
    LOWER(market_type) AS market_type,
    CAST(odds_value AS FLOAT64) AS odds_value,
    TIMESTAMP(recorded_at) AS recorded_at
FROM {{ source('betting_dw', 'bronze_odds_history') }}
WHERE odds_id IS NOT NULL