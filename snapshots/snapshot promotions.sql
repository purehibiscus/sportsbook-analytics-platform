{% snapshot promotions %}

{{
    config(
        target_schema='snapshots',
        unique_key='promo_id',

        strategy='check',

        check_cols=[
            'bonus_amount',
            'promo_type',
            'start_date',
            'end_date'
        ]
    )
}}

SELECT *
FROM {{ ref('stg_promotions') }}

{% endsnapshot %}