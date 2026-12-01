-- 1. Facilities by county
SELECT
    county_fips,
    county_name,
    COUNT(*) AS facility_count
FROM healthcare_facilities
WHERE county_fips LIKE '06%'
GROUP BY county_fips, county_name
ORDER BY facility_count DESC;

-- 2. Facilities by type
SELECT
    facility_type_description,
    COUNT(*) AS facility_count
FROM healthcare_facilities
WHERE facility_type_description IS NOT NULL
GROUP BY facility_type_description
ORDER BY facility_count DESC;

-- 3. Facilities by licensing status
SELECT
    licensed_certified,
    COUNT(*) AS facility_count
FROM healthcare_facilities
GROUP BY licensed_certified
ORDER BY facility_count DESC;

-- 4. Licensing status by county
SELECT
    county_name,
    licensed_certified,
    COUNT(*) AS facility_count
FROM healthcare_facilities
GROUP BY county_name, licensed_certified
ORDER BY county_name, facility_count DESC;

-- 5. Licensed and certified facilities in Los Angeles County
SELECT
    f.facility_name,
    f.city,
    f.county_name,
    d.dataset_name
FROM healthcare_facilities AS f
JOIN data_sources AS d
    ON f.source_id = d.source_id
WHERE f.county_name = 'LOS ANGELES'
    AND f.licensed_certified = 'LICENSED AND CERTIFIED'
ORDER BY f.facility_name
LIMIT 20;

-- 6. Main and non-main facilities by county
SELECT
    county_fips,
    county_name,
    COUNT(*) AS total_facilities,
    COUNT(*) FILTER (WHERE isfacmain = 'Y') AS main_facilities,
    COUNT(*) FILTER (WHERE isfacmain = 'N') AS non_main_facilities,
    COUNT(*) FILTER (WHERE isfacmain IS NULL) AS unknown_main_status
FROM public.healthcare_facilities
WHERE county_fips LIKE '06%'
GROUP BY county_fips, county_name
ORDER BY total_facilities DESC;

-- 7. License status by certification category
SELECT
    COALESCE(licensed_certified, '[BLANK/NULL]') AS licensing_category,
    COUNT(*) AS total_records,
    COUNT(*) FILTER (WHERE is_open IS TRUE) AS open_records,
    COUNT(*) FILTER (WHERE license_active IS TRUE) AS active_license_status,
    COUNT(*) FILTER (WHERE license_active IS FALSE) AS inactive_license_status,
    COUNT(*) FILTER (WHERE license_active IS NULL) AS missing_license_status,
    COUNT(*) FILTER (WHERE certified_only IS TRUE) AS certified_only_records
FROM public.healthcare_facilities
GROUP BY COALESCE(licensed_certified, '[BLANK/NULL]')
ORDER BY total_records DESC;

-- 8. Facility and parent relationships
SELECT
    child.facid AS facility_facid,
    child.facility_name AS facility_name,
    child.isfacmain,
    child.parent_facid,
    parent.facility_name AS parent_name,
    CASE WHEN parent.facid IS NULL
         THEN 'Parent not found in current table'
         ELSE 'Parent matched'
    END AS parent_match_status
FROM public.healthcare_facilities AS child
LEFT JOIN public.healthcare_facilities AS parent
    ON child.parent_facid = parent.facid
WHERE NULLIF(BTRIM(child.parent_facid), '') IS NOT NULL
ORDER BY child.facid;

-- 9. Community Health Indicator Summary
SELECT
    measure_name,
    observation_year,
    COUNT(*) AS census_tract_records,
    ROUND(AVG(prevalence_pct), 2)
        AS avg_tract_prevalence_pct,
    MIN(prevalence_pct) AS min_prevalence_pct,
    MAX(prevalence_pct) AS max_prevalence_pct
FROM public.community_health_indicators
WHERE source_id = 2
GROUP BY
    measure_name,
    observation_year
ORDER BY
    measure_name,
    observation_year;

-- 10. Compare healthcare facilities and community health by county
WITH facility_counts AS (
    SELECT
        county_fips,
        COUNT(*) AS facility_count
    FROM public.healthcare_facilities
    WHERE county_fips LIKE '06%'
    GROUP BY county_fips
),
county_health AS (
    SELECT
        LEFT(geoid, 5) AS county_fips,
        COUNT(*) AS census_tracts,
        ROUND(AVG(prevalence_pct), 2)
            AS avg_obesity_prevalence_pct
    FROM public.community_health_indicators
    WHERE source_id = 2
      AND measure_code = 'OBESITY'
      AND observation_year = 2023
    GROUP BY LEFT(geoid, 5)
),
county_names AS (
    SELECT DISTINCT
        county_fips,
        county_name
    FROM public.staging_cdc_places_2025_ca
)
SELECT
    c.county_name,
    c.county_fips,
    COALESCE(f.facility_count, 0) AS facility_count,
    h.census_tracts,
    h.avg_obesity_prevalence_pct
FROM county_names c
LEFT JOIN facility_counts f
    ON c.county_fips = f.county_fips
LEFT JOIN county_health h
    ON c.county_fips = h.county_fips
ORDER BY c.county_name;

-- 11. Database Table Population and Integration Status
SELECT
    'healthcare_facilities' AS table_name,
    COUNT(*) AS total_records
FROM public.healthcare_facilities

UNION ALL

SELECT
    'community_health_indicators',
    COUNT(*)
FROM public.community_health_indicators

UNION ALL

SELECT
    'geographic_areas',
    COUNT(*)
FROM public.geographic_areas

UNION ALL

SELECT
    'hrsa_shortage_areas',
    COUNT(*)
FROM public.hrsa_shortage_areas;

