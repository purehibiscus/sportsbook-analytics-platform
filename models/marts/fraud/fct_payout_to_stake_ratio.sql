--10. Which users have the highest payout-to-stake ratio?
WITH highest_payout_to_stake_ratio AS (
    SELECT
        user_id,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount) AS total_stake,
        SAFE_DIVIDE(
            SUM(payout_amount),
            SUM(bet_amount)
        ) AS payout_to_stake_ratio
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY user_id
)

SELECT
    user_id,
    total_payout,
    total_stake,
    payout_to_stake_ratio
FROM highest_payout_to_stake_ratio
ORDER BY payout_to_stake_ratio DESC