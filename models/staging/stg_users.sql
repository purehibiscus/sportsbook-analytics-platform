SELECT
  {% snapshot snap_users %}

  {{
    config(
      target_schema='snapshots',
      unique_key='user_id',
      strategy='timestamp',
      updated_at='signup_at'
    )
  }}

  {{dbt_utils.generate_surrogate_key(['user_id']) }} AS user_sk,
  
  user_id,
  signup_at,
  country,
  device_type,
  acquisition_channel,
  CAST(is_active_cleaned AS BOOL) AS is_active
FROM (
        SELECT
        user_id,
        TIMESTAMP(signup_at) AS signup_at,
        country,
        LOWER(TRIM(device_type)) AS device_type,
        LOWER(TRIM(acquisition_channel)) AS acquisition_channel,
        CAST(is_active AS STRING) AS is_active,
        CASE
            WHEN CAST(is_active AS STRING) = 'yes' THEN TRUE
            WHEN CAST(is_active AS STRING) = 'no' THEN FALSE
        END AS is_active_cleaned
        FROM {{ source('betting_dw', 'bronze_users') }}
        
)t1
WHERE user_id IS NOT NULL

{ % endsnapshot %}