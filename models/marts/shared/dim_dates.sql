SELECT
    DENSE_RANK() OVER (ORDER BY DATE(placed_at) ASC) AS date_id,
    DATETIME(placed_at) AS bet_date,
    EXTRACT(YEAR FROM placed_at) AS bet_year,
    EXTRACT(MONTH FROM placed_at) AS bet_month,
    EXTRACT(QUARTER FROM placed_at) AS bet_quarter,
    EXTRACT(WEEK FROM placed_at) AS bet_week,
    EXTRACT(DAYOFWEEK FROM placed_at) AS bet_weekday,
    CASE
        WHEN EXTRACT(DAYOFWEEK FROM placed_at) IN (1. 7)
        THEN 'WEEKEND'
        ELSE 'WEEKDAY'
    END AS is_weekend_label
FROM {{ ref('int_bets_enriched') }}  