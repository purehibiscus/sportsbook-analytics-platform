WITH session_metrics AS (
    SELECT
        user_id,
        COUNT(DISTINCT session_id) AS total_sessions
    FROM {{ ref('stg_sessions') }}
    GROUP BY user_id
),
transaction_metrics AS (
    SELECT
        user_id,
        SUM(CASE WHEN transaction_type = 'deposit' THEN amount ELSE 0 END) AS total_deposit,
        SUM(CASE WHEN transaction_type = 'withdrawal' THEN amount ELSE 0 END) AS total_withdrawal
    FROM {{ ref('stg_transactions') }}
    GROUP BY user_id
),
user_promotion_metrics AS (
    SELECT
        user_id,
        COUNT(DISTINCT promo_id) AS total_promo
    FROM {{ ref('stg_user_promotions') }}
    GROUP BY user_id
),
promotions AS (
    SELECT
        promo_id,
        promo_type,
        bonus_amount,
        start_date,
        end_date
    FROM {{ ref('stg_promotions') }}
)
SELECT
    u.user_id,
    p.promo_id,
    p.promo_type,
    p.bonus_amount,
    COALESCE(s.total_sessions, 0) AS total_sessions,
    COALESCE(t.total_deposit, 0) AS total_deposit,
    COALESCE(t.total_withdrawal, 0) AS total_withdrawal,
    COALESCE(up.total_promo_id, 0) AS total_promo_count,
    COALESCE(p.bonus_amount, 0) AS total_promo

FROM {{ ref('stg_users') }} AS u

JOIN session_metrics AS s
    ON u.user_id = s.user_id

JOIN transaction_metrics AS t
    ON u.user_id = t.user_id

JOIN promotion_metrics AS up
    ON u.user_id = up.user_id

CROSS JOIN promotions AS p
    ON up.promo_id = p.promo_id