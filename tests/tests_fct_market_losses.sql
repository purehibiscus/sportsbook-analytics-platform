SELECT
    *
FROM {{ ref('fct_market_losses') }}
WHERE total_revenue < -100000