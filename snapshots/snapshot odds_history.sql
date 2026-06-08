{% snapshot odds_history %}

{{
    config(
        target_schema='snapshots',
        unique_key='odds_id',

        strategy='check',

        check_cols=[
            'odds_value',
            'market_type'
        ]
    )
}}

SELECT * 
FROM {{ ref('stg_odds_history') }}

{% endsnapshot %}