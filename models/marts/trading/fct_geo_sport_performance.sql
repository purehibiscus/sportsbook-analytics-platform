{{
    config(
        materialized='table',
        cluster_by=[
            "country", "sport"
        ]
    )
}}

--4. What sports are most popular by country?
WITH popular_sports_by_country AS (
    SELECT
        country,
        sport,
        bet_day,
        COUNT(*) AS total_bets,
        COUNT(DISTINCT user_id) AS total_users,
        SUM(bet_amount) AS total_stake,
        SUM(payout_amount) AS total_payout,
        SUM(bet_amount - payout_amount) AS ggr,
        COUNTIF(status = 'won') AS winning_bets,
        SAFE_DIVIDE(COUNTIF(status = 'won'), COUNT(*)) AS win_rate
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY country, sport, bet_day
)
SELECT *
FROM popular_sports_by_country

