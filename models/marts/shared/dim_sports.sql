SELECT
    DENSE_RANK() OVER (ORDER BY sport ASC) AS sport_id,
    sport
FROM {{ ref('int_bets_enriched') }}