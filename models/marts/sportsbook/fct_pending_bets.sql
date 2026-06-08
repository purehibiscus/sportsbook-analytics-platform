-- 8. What percentage of bets are pending?
WITH unsettled_bets AS (
    SELECT
        COUNT(bet_id) AS total_bets,
        COUNTIF(status = 'pending') AS pending_bets
    FROM {{ ref('int_bets_enriched') }}
)
SELECT
    total_bets,
    pending_bets,
    SAFE_DIVIDE(pending_bets, total_bets) AS pending_bets_pct
FROM unsettled_bets