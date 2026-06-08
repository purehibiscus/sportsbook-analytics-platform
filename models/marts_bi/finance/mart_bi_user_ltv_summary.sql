SELECT
    uvg.customer_class,
    uvg.total_stake AS lifetime_stake,
    uvg.total_revenue AS lifetime_revenue,

    us.total_sessions,
    pe.total_promo AS promotions_used
    
FROM {{ ref('fct_user_value_group') }} uvg

LEFT JOIN {{ ref('fct_user_sessions')}} us
    ON uvg.user_id = us.user_id

LEFT JOIN {{ ref('fct_promo_engagement') }} pe
    ON uvg.user_id = pe.user_id