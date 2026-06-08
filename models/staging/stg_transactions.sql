SELECT
    {{dbt_utils.generate_surrogate_key(['transaction_id']) }} AS transaction_sk,

    transaction_id,
    user_id,
    LOWER(TRIM(transaction_type)) AS transaction_type,
    SAFE_CAST(amount AS NUMERIC) AS amount,
    LOWER(TRIM(status)) AS transaction_status,
    TIMESTAMP(created_at) AS created_at
FROM {{ source('betting_dw', 'bronze_transactions') }}
WHERE transaction_id IS NOT NULL

