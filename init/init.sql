
CREATE SCHEMA IF NOT EXISTS stg;

CREATE TABLE IF NOT EXISTS stg.earthquakes (
    event_id TEXT PRIMARY KEY,
    magnitude NUMERIC(5, 2),
    place TEXT,
    event_time TIMESTAMPTZ,
    updated_at TIMESTAMPTZ,
    longitude DOUBLE PRECISION,
    latitude DOUBLE PRECISION,
    depth_km DOUBLE PRECISION,
    magnitude_type TEXT,
    felt INTEGER,
    alert TEXT,
    status TEXT,
    tsunami BOOLEAN,
    significance INTEGER,
    source_network TEXT,
    event_type TEXT,
    event_url TEXT
);
