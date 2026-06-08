{{
    config(
        materialized='table',
        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by=[
            "acquisition_channel"
        ]
    )
}}

--3. How many bets does the avearage user place?
WITH avg_user_bets AS (
    SELECT
        bet_day,
        acquisition_channel,
        COUNT(bet_id) AS total_bets,
        COUNT(DISTINCT user_id) AS total_users,
        SAFE_DIVIDE(
            COUNT(bet_id),
                COUNT(DISTINCT user_id) 
                ) AS avg_bets_per_user
    FROM {{ ref('int_bets_enriched') }}
    GROUP BY bet_day, acquisition_channel
)

SELECT *
FROM avg_user_bets