SELECT
    COUNT(*) AS row_count
FROM {{ ref('fct_daily_ggr') }}
HAVING COUNT(*) < 1
WHERE  total_bets IS NULL