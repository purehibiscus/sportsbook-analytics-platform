WITH user_base AS (

    SELECT
        b.user_id,
        p.promo_type,
        MIN(DATE(b.placed_at)) AS first_activity_date

    FROM {{ ref('int_bets_enriched') }} b

    LEFT JOIN {{ ref('stg_user_promotions') }} up
        ON b.user_id = up.user_id

    LEFT JOIN {{ ref('stg_promotions') }} p
        ON up.promo_id = p.promo_id

    GROUP BY b.user_id, p.promo_type
),

user_retention AS (

    SELECT
        user_id,
        promo_type,
        first_activity_date,

        CASE 
            WHEN DATE_DIFF(CURRENT_DATE(), first_activity_date, DAY) >= 7
            THEN 1 ELSE 0
        END AS retained_7d_flag

    FROM user_base
),

final AS (

    SELECT
        promo_type,
        COUNT(DISTINCT user_id) AS total_users,

        COUNTIF(retained_7d_flag = 1) AS retained_users_7d,

        SAFE_DIVIDE(
            COUNTIF(retained_7d_flag = 1),
            COUNT(DISTINCT user_id)
        ) AS retention_7d_rate

    FROM user_retention

    GROUP BY promo_type
)

SELECT *
FROM final