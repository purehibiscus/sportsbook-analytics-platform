WITH first_bet_after_signup AS (
    SELECT
        user_id,
        MIN(signup_at) AS signup_date,
        MIN(placed_at) AS first_bet_date,
        TIMESTAMP_DIFF(
            MIN(placed_at),
            MIN(signup_at),
            HOUR
        ) AS time_to_first_bet_hours
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY user_id
)
SELECT *
FROM first_bet_after_signup