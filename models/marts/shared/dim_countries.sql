SELECT
    country,
    DENSE_RANK() OVER (ORDER BY country ASC) AS country_id,
FROM {{ ref('int_bets_enriched') }} b