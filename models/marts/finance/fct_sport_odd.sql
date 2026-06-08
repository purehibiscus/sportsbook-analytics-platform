WITH avg_sport_odd AS (
    SELECT
        sport,
        AVG(odds_taken) AS avg_odds
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY sport
)

SELECT 
    sport,
    avg_odds

FROM   avg_sport_odd
