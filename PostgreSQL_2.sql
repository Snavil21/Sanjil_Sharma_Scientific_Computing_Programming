CREATE EXTENSION IF NOT EXISTS postgis;

SELECT * FROM spatial_ref_sys LIMIT 10;

SELECT srid, auth_name, auth_srid, srtext, proj4text
FROM spatial_ref_sys
WHERE srid IN (4326, 3857);

SELECT * FROM geometry_columns;

SELECT * FROM ne_10m_admin_0_countries LIMIT 5;

SELECT * FROM ne_10m_populated_places_simple LIMIT 5;

SELECT * FROM ne_10m_rivers_lake_centerlines LIMIT 5;

DROP INDEX IF EXISTS ne_10m_admin_0_countries_geom_idx;

EXPLAIN ANALYZE
SELECT COUNT(*) AS intersecting_country_pairs
FROM ne_10m_admin_0_countries a
JOIN ne_10m_admin_0_countries b
  ON a.gid < b.gid AND ST_Intersects(a.geom, b.geom);

CREATE INDEX ne_10m_admin_0_countries_geom_idx
ON ne_10m_admin_0_countries
USING GIST (geom);

ANALYZE ne_10m_admin_0_countries;

EXPLAIN ANALYZE
SELECT COUNT(*) AS intersecting_country_pairs
FROM ne_10m_admin_0_countries a
JOIN ne_10m_admin_0_countries b
  ON a.gid < b.gid AND ST_Intersects(a.geom, b.geom);

SELECT
    ST_Distance(a.geom, b.geom) AS distance_geometry_degrees,
    ST_Distance(a.geom::geography, b.geom::geography) AS distance_geography_meters,
    ROUND((ST_Distance(a.geom::geography, b.geom::geography) / 1000.0)::numeric, 2) AS distance_geography_km
FROM ne_10m_admin_0_countries a, ne_10m_admin_0_countries b
WHERE a.admin = 'India' AND b.admin = 'Brazil';

SELECT COUNT(*) AS total_countries
FROM ne_10m_admin_0_countries;

SELECT name
FROM ne_10m_admin_0_countries
ORDER BY name ASC;

SELECT
    UPPER(LEFT(name, 1)) AS alphabet_group,
    COUNT(*) AS country_count,
    STRING_AGG(name, ', ' ORDER BY name) AS countries
FROM ne_10m_admin_0_countries
GROUP BY UPPER(LEFT(name, 1))
ORDER BY alphabet_group ASC;

SELECT COUNT(*) AS populated_cities_count
FROM ne_10m_populated_places_simple p
JOIN ne_10m_admin_0_countries c
  ON ST_Within(p.geom, c.geom)
WHERE c.admin = 'United States of America';

SELECT DISTINCT ON (c.admin)
    c.admin AS country,
    p.name AS most_populous_city,
    p.pop_max AS population
FROM ne_10m_populated_places_simple p
JOIN ne_10m_admin_0_countries c
  ON ST_Within(p.geom, c.geom)
WHERE c.admin IN ('India', 'China', 'United States of America')
ORDER BY c.admin, p.pop_max DESC NULLS LAST;

SELECT DISTINCT r.name AS river_name
FROM ne_10m_rivers_lake_centerlines r
JOIN ne_10m_admin_0_countries c
  ON ST_Intersects(r.geom, c.geom)
WHERE c.admin = 'India' AND r.name IS NOT NULL
ORDER BY r.name ASC;

SELECT DISTINCT
    p.name AS city_name,
    p.adm0name AS country
FROM ne_10m_populated_places_simple p
JOIN ne_10m_rivers_lake_centerlines r
  ON ST_DWithin(p.geom::geography, r.geom::geography, 10000)
ORDER BY p.adm0name, p.name;

SELECT
    a.name AS city_1,
    b.name AS city_2,
    ROUND((ST_Distance(a.geom::geography, b.geom::geography) / 1000.0)::numeric, 2) AS distance_km
FROM ne_10m_populated_places_simple a, ne_10m_populated_places_simple b
WHERE a.name = 'New Delhi' AND b.name = 'Madurai';

SELECT
    a.name AS city_1,
    b.name AS city_2,
    ROUND((ST_Distance(a.geom::geography, b.geom::geography) / 1000.0)::numeric, 2) AS distance_km
FROM ne_10m_populated_places_simple a, ne_10m_populated_places_simple b
WHERE a.name = 'New York' AND b.name = 'New Delhi';

SELECT
    a.name AS city_1,
    b.name AS city_2,
    ROUND((ST_Distance(a.geom::geography, b.geom::geography) / 1000.0)::numeric, 2) AS distance_km
FROM ne_10m_populated_places_simple a, ne_10m_populated_places_simple b
WHERE a.name = 'Madurai' AND b.name IN ('Tiruchirappalli', 'Trichy');
