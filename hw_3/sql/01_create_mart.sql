BEGIN;

CREATE SCHEMA IF NOT EXISTS dm;

CREATE TABLE IF NOT EXISTS dm.earthquake_daily_stats (
    event_date DATE NOT NULL,
    magnitude_group TEXT NOT NULL,
    earthquake_count BIGINT NOT NULL,
    max_magnitude DOUBLE PRECISION,
    PRIMARY KEY (event_date, magnitude_group)
);

TRUNCATE TABLE dm.earthquake_daily_stats;

INSERT INTO dm.earthquake_daily_stats (
    event_date,
    magnitude_group,
    earthquake_count,
    max_magnitude
)
SELECT
    (event_time AT TIME ZONE 'UTC')::date AS event_date,
    CASE
        WHEN magnitude IS NULL THEN 'unknown'
        WHEN magnitude < 2 THEN 'below 2'
        WHEN magnitude < 4 THEN '2-4'
        WHEN magnitude < 6 THEN '4-6'
        ELSE '6 and above'
    END AS magnitude_group,
    COUNT(*) AS earthquake_count,
    MAX(magnitude) AS max_magnitude
FROM ods.earthquakes
WHERE event_time IS NOT NULL
    AND event_type = 'earthquake'
GROUP BY 1, 2;

COMMIT;