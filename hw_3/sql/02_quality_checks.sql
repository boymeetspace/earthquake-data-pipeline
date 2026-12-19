DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM dm.earthquake_daily_stats
    ) OR EXISTS (
        SELECT 1
        FROM dm.earthquake_daily_stats
        WHERE event_date IS NULL
            OR magnitude_group IS NULL
            OR earthquake_count IS NULL
            OR earthquake_count <= 0
    ) OR EXISTS (
        SELECT event_date, magnitude_group
        FROM dm.earthquake_daily_stats
        GROUP BY event_date, magnitude_group
        HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION 'ошибка структуры витрины';
    END IF;

    RAISE NOTICE 'проверка структуры и ключей пройдена';
END $$;


DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM (
            SELECT
                (event_time AT TIME ZONE 'UTC')::date AS event_date,
                COUNT(*) AS total,
                MAX(magnitude) AS max_magnitude
            FROM ods.earthquakes
            WHERE event_time IS NOT NULL
                AND event_type = 'earthquake'
            GROUP BY 1
        ) AS source
        FULL JOIN (
            SELECT
                event_date,
                SUM(earthquake_count) AS total,
                MAX(max_magnitude) AS max_magnitude
            FROM dm.earthquake_daily_stats
            GROUP BY event_date
        ) AS mart USING (event_date)
        WHERE source.total IS DISTINCT FROM mart.total
            OR source.max_magnitude IS DISTINCT FROM mart.max_magnitude
    ) THEN
        RAISE EXCEPTION 'показатели витрины не совпадают с ODS';
    END IF;

    RAISE NOTICE 'проверка показателей пройдена';
END $$;


SELECT
    COUNT(*) AS mart_rows,
    SUM(earthquake_count) AS total_earthquakes,
    MAX(max_magnitude) AS max_magnitude,
    MD5(
        STRING_AGG(
            ROW(event_date, magnitude_group,
                earthquake_count, max_magnitude)::text,
            '|' ORDER BY event_date, magnitude_group
        )
    ) AS checksum
FROM dm.earthquake_daily_stats;