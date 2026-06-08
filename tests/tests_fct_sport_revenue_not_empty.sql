SELECT *
FROM {{ ref('fct_sport_revenue') }}
WHERE  total_bets IS NULL

--  ROW-VOLUME MONITORING
SELECT
    COUNT(*) AS row_count
FROM {{ ref('fct_sport_revenue') }}
HAVING COUNT(*) < 1