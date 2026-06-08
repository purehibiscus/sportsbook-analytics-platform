WITH total_gross_gaming_revenue AS (
    SELECT
        bet_day,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS ggr
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY bet_day
)

SELECT
    total_stake,
    total_payout,
    ggr
FROM total_gross_gaming_revenue