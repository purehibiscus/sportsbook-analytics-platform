WITH settled_bets AS (
    SELECT
        status,
        COUNT(bet_id) AS total_bets
    FROM {{ ref('int_bets_enriched') }}
    WHERE status IN ('lost', 'won')
    GROUP BY status
)
SELECT
    status,
    total_bets,
    SAFE_DIVIDE(
        total_bets,
        SUM(total_bets) OVER ()
    ) AS pct_of_settled_bets

FROM settled_bets