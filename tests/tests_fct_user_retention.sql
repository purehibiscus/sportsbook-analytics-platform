SELECT
    COUNT(*) AS row_count
FROM {{ ref('fct_user_retention') }}
HAVING COUNT(*) < 1
WHERE  total_bets IS NULL