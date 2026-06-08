SELECT
    *
FROM {{ ref('fct_user_win_risk') }}
WHERE win_rate > 0.90
    AND total_bets > 100