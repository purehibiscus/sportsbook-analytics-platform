--6. What percentage of users never place a second bet?
WITH users_bet_counts AS (
    SELECT
        user_id,
        COUNT(bet_id) AS total_bets
    FROM  {{ ref('int_bets_enriched') }}
    GROUP BY user_id
)
SELECT
    *,
    CASE 
        WHEN total_bets = 1 THEN 'one_time_users'
        WHEN total_bets = 2 THEN 'two_time_users'
        ELSE 'repeat_users'
    END AS user_segment,
    COUNT(*) AS users
FROM users_bet_counts
GROUP BY 1 
