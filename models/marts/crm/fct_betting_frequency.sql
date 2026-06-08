
--7. Which users have the highest betting frequency?

{{
    config(
        materialized='table',
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=[
            "user_id"
        ]
    )
}}

WITH betting_frequency AS (
    SELECT
        bet_day,
        user_id,
        COUNT(bet_id) AS total_bets,
        RANK() OVER (
            PARTITION BY bet_day
            ORDER BY COUNT(bet_id) DESC
        ) AS betting_rank
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY bet_day, user_id
)
SELECT *
FROM betting_frequency

   