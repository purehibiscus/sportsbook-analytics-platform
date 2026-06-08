WITH daily_cashflow AS (
    SELECT
        um.user_id,
        um.total_deposit AS deposits,
        um.total_withdrawal AS withdrawals,
        SUM(be.bet_amount - be.payout_amount) AS total_revenue
    FROM {{ ref('int_user_metrics') }} um
    LEFT JOIN {{ ref('int_bets_enriched') }} be
        ON um.user_id = be.user_id
    GROUP BY
        um.user_id,
        um.total_deposit,
        um.total_withdrawal
)
SELECT *
FROM daily_cashflow