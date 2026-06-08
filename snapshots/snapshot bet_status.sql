{% snapshot bet_status %}

{{
    config(
        target_schema='snapshots',
        unique_key='bet_id',
        strategy='check',
        check_cols=['status']
    )
}}

SELECT 
    bet_id,
    user_id,
    status,
    placed_at
FROM {{ ref('stg_bets') }}

{% endsnapshot %}