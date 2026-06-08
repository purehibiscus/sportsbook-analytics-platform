SELECT
   DENSE_RANK() OVER (ORDER BY league ASC) AS league_id,
    league
FROM {{ ref('int_bets_enriched') }}