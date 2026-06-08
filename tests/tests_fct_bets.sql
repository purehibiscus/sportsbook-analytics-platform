SELECT
    1
FROM {{ ref('fct_bets') }}
WHERE  total_bets IS NULL