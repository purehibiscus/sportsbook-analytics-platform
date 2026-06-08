{{
    config(
        materialized='table',
        cluster_by=[
            "country"
        ]
    )
}}

--6. Which countries contribute the most revenue?
WITH country_revenue AS (
    SELECT
        country,
        ABS(SUM(bet_amount - payout_amount)) AS total_revenue
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY country
),
ranked AS (
    SELECT
        *,
        RANK() OVER(
                ORDER BY total_revenue DESC) AS country_ranking
    FROM country_revenue
)

SELECT *
FROM country_revenue


