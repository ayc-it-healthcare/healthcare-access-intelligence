-- AYC IT Healthcare — Week 2: CDPH schema extension
-- Run ONLY AFTER making a fresh database backup and reviewing validation.
-- Does not delete or replace original CDPH staging data.
-- Does not impose a final definition of "active facility".

BEGIN;

-- Keep the original main/non-main indicator in the analytical table.
-- The three boolean columns are descriptive flags, NOT a final composite
-- active-facility indicator; license/certification definitions still need review.
ALTER TABLE public.healthcare_facilities
    ADD COLUMN IF NOT EXISTS isfacmain VARCHAR(1),
    ADD COLUMN IF NOT EXISTS is_open BOOLEAN,
    ADD COLUMN IF NOT EXISTS license_active BOOLEAN,
    ADD COLUMN IF NOT EXISTS certified_only BOOLEAN;

-- Populate from original staging fields using FACID as the identifier.
-- NULL for unknown/blank source values is intentional; this avoids
-- incorrectly equating missing license status with inactive license status.
UPDATE public.healthcare_facilities AS f
SET
    isfacmain = CASE
        WHEN UPPER(BTRIM(s.isfacmain)) IN ('Y', 'N')
        THEN UPPER(BTRIM(s.isfacmain))
        ELSE NULL
    END,
    is_open = CASE
        WHEN NULLIF(BTRIM(s.fac_status_type_code), '') IS NULL THEN NULL
        WHEN UPPER(BTRIM(s.fac_status_type_code)) = 'OPEN' THEN TRUE
        ELSE FALSE
    END,
    license_active = CASE
        WHEN NULLIF(BTRIM(s.license_status_description), '') IS NULL THEN NULL
        WHEN UPPER(BTRIM(s.license_status_description)) = 'ACTIVE' THEN TRUE
        ELSE FALSE
    END,
    certified_only = CASE
        WHEN NULLIF(BTRIM(s.licensed_certified), '') IS NULL THEN NULL
        WHEN UPPER(BTRIM(s.licensed_certified)) = 'CERTIFIED ONLY' THEN TRUE
        ELSE FALSE
    END
FROM public.staging_cdph_facilities AS s
WHERE f.facid = BTRIM(s.facid);

COMMIT;

-- VERIFY: These summaries should be compared with the staging query outputs.
-- Do not force values to match if the actual source data differs.
SELECT
    COUNT(*) AS total_facilities,
    COUNT(*) FILTER (WHERE isfacmain = 'Y') AS main_facilities,
    COUNT(*) FILTER (WHERE isfacmain = 'N') AS non_main_facilities,
    COUNT(*) FILTER (WHERE is_open IS TRUE) AS open_facilities,
    COUNT(*) FILTER (WHERE license_active IS TRUE) AS active_license_status,
    COUNT(*) FILTER (WHERE license_active IS NULL) AS license_status_unknown,
    COUNT(*) FILTER (WHERE certified_only IS TRUE) AS certified_only_facilities
FROM public.healthcare_facilities;

-- NOTE:
-- * Keep source status strings and parent_facid as well as these flags.
-- * Do not delete out-of-state records from the database.
-- * Do not use license_active alone as final is_active_facility.
-- * Revise the ERD and documentation after verifying these changes.
