SELECT
    ls.user_id,
    ls.lifecycle_stage,
    fr.days_since_signup AS days_active,
    uaa.last_bet_date,
    avu.avg_bets_per_user AS engagement_score

FROM {{ ref('fct_user_lifecycle_stage') }} ls

LEFT JOIN {{ ref('fct_user_first_return_activity') }} fr
    ON ls.user_id = fr.user_id

LEFT JOIN {{ ref('fct_user_activity_after_signup') }} uaa
    ON ls.user_id = uaa.user_id

LEFT JOIN {{ ref('fct_avg_user_bets_count') }} avu
    ON ls.user_id = avu.user_id