-- Checing for row count, freshness, null and duplicate rates
SELECT
    COUNT(*) AS row_count
FROM {{ ref('int_bets_enriched') }}
HAVING COUNT(*) < 1
WHERE  total_bets IS NULL