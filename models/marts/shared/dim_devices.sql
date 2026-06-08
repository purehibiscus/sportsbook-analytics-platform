SELECT
    DENSE_RANK() OVER (ORDER BY device_type ASC) AS device_id,
    device_type
FROM {{ ref('int_bets_enriched') }}