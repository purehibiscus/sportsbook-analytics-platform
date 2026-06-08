{% snapshot user_activity %}

{{
    config(
        target_schema='snapshots',
        unique_key='user_id',

        strategy='check',

        check_cols=[
            'is_active',
            'country',
            'device_type',
            'acquisition_channel'
        ]
    )
}}

SELECT *
FROM {{ ref('stg_users') }}

{% endsnapshot %}