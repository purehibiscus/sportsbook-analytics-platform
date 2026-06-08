SELECT
    b.event_id,
    b.league,
    b.sport,
    e.home_team,
    e.away_team
FROM {{ ref('int_bets_enriched') }} b

LEFT JOIN {{ ref('stg_events') }} e
    ON b.event_id = e.event_id