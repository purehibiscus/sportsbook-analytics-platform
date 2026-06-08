SELECT

    {{dbt_utils.generate_surrogate_key(['event_id']) }} AS events_sk,
    
    event_id,
    LOWER(sport) AS sport,
    LOWER(league) AS league,
    home_team,
    away_team,
    TIMESTAMP(start_time) AS start_time,
    country
FROM {{ source('betting_dw', 'bronze_events') }}
WHERE event_id IS NOT NULL