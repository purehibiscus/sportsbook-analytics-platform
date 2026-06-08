WITH promo_users AS (

    SELECT DISTINCT
        up.user_id

    FROM {{ ref('stg_user_promotions') }} up

    INNER JOIN {{ ref('stg_promotions') }} p
        ON up.promo_id = p.promo_id

    WHERE p.promo_type IN ('bonus', 'freebet')

),

all_users AS (

    SELECT DISTINCT user_id
    FROM {{ ref('stg_users') }}
),

final AS (

    SELECT
        COUNT(DISTINCT pu.user_id) AS promo_users,
        COUNT(DISTINCT au.user_id) AS total_users,

        SAFE_DIVIDE(
            COUNT(DISTINCT pu.user_id),
            COUNT(DISTINCT au.user_id)
        ) AS promo_user_pct

    FROM all_users au
    LEFT JOIN promo_users pu
        ON au.user_id = pu.user_id

)

SELECT *
FROM final