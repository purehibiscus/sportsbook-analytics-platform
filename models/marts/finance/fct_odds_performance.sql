-- 3. What is the win rate by odds bucket?
{{
    config(
        materialized='table',
        cluster_by=[
            "odds_bucket"
        ]
    )
}}
WITH odds_bucket_win_rate AS (
    SELECT
       CASE
            WHEN COALESCE(SAFE_CAST(odds_taken AS FLOAT64), 0) > 4 THEN 'bucket_1'
            WHEN COALESCE(SAFE_CAST(odds_taken AS FLOAT64), 0) > 2 THEN 'bucket_2'
            ELSE 'bucket_3'
        END AS odd_bucket,
        COUNT(bet_id) AS total_bets,
        COUNTIF(status = 'won') AS winning_bets,
        SAFE_DIVIDE(
            COUNTIF(status = 'won'),
            COUNT(*)
        ) AS win_rate
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY 
        odd_bucket
)
SELECT
    odd_bucket,
    total_bets,
    winning_bets,
    win_rate

FROM odds_bucket_win_rate

