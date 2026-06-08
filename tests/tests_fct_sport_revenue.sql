SELECT
    COUNT(*) AS row_count
FROM {{ ref('fct_sport_revenue') }}
HAVING COUNT(*) < 1
WHERE  total_bets IS NULL