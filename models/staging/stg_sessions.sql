SELECT
    {{dbt_utils.generate_surrogate_key(['session_id']) }} AS session_sk,

    LOWER(TRIM(device)) AS device,
    session_id,
    user_id,
    TIMESTAMP(session_start) AS session_start,
    TIMESTAMP(session_end) AS session_end
    
FROM {{ source('betting_dw', 'bronze_sessions') }}
WHERE session_id IS NOT NULL