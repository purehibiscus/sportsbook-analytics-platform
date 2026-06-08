{{
    config(
        materialized='incremental',
        unique_key=['bet_id','user_id', 'event_id'],

        partition_by={
            "field": "bet_day",
            "data_type": "date"
        },
        cluster_by[
            "user_id"
        ]
    )
}}
SELECT
    {{dbt_utils.generate_surrogate_key(['bet_id']) }} AS bets_sk,

    bet_id,
    user_id,
    event_id,
    SAFE_CAST(bet_amount AS NUMERIC) AS bet_amount,
    SAFE_CAST(odds_taken AS FLOAT64) AS odds_taken,
    LOWER(TRIM(bet_type)) AS bet_type,
    TIMESTAMP(placed_at) AS placed_at,
    LOWER(TRIM(status)) AS status
FROM {{ source('betting_dw', 'bronze_bets') }}


{% if is_incremental() %}
    WHERE DATE(placed_at) >
    (SELECT MAX(bet_day) FROM {{ this }})
    {% endif % }

WHERE bet_id IS NOT NULL

