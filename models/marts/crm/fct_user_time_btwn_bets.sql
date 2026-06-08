WITH time_between_bets AS (
    SELECT
        user_id,
        bet_id,
        placed_at,
        TIMESTAMP_DIFF(
            placed_at,
            LAG(placed_at) OVER (
                PARTITION BY user_id
                ORDER BY placed_at
            ),
            HOUR
        ) AS hours_since_last_bet
    FROM {{ ref('int_bets_enriched') }}
)

SELECT *
FROM time_between_bets