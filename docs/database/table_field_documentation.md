# Week 2 — Table and Field Documentation

**Project:** AYC IT Healthcare — Healthcare Access Intelligence Platform  
**Role:** Database and Business Intelligence Engineer  
**Environment:** PostgreSQL 18.6, local database `ayc_healthcare_access`, schema `public`  
**Prepared:** November 25, 2026  
**Status:** Preliminary local implementation; updated after the Week 2 CDPH changes and CDC PLACES import

## 1. Database Overview

The local PostgreSQL database contains **five core tables and two staging tables**, for **seven tables total**. It stores CDPH healthcare facility records and CDC PLACES Census tract health estimates. The staging tables keep the original imported values for checking, while the main tables store the fields needed for analysis. The geographic reference and HRSA shortage-area tables have been created but are not yet populated. This is a local development database, not a shared production environment.

| Table | Purpose | Current records |
|---|---|---:|
| `data_sources` | Source details for CDPH and CDC PLACES | 2 |
| `healthcare_facilities` | Structured CDPH facility records | 14,921 |
| `geographic_areas` | Geographic identifiers and boundary vintages | 0 |
| `community_health_indicators` | Structured CDC PLACES community health estimates | 362,792 |
| `hrsa_shortage_areas` | HRSA shortage-area records | 0 |
| `staging_cdph_facilities` | Original imported CDPH fields for inspection and validation | 14,921 |
| `staging_cdc_places_2025_ca` | Original imported CDC PLACES fields for inspection and validation | 362,792 |

These counts were confirmed through PostgreSQL queries during Week 2. The 14,921 CDPH records are facility records, **not** an approved active-facility count. They include one Oregon branch record (county FIPS `41015`); California-only summaries filter it out without removing it from the database. The CDC PLACES data covers **9,070 distinct Census tract IDs, 58 California counties, and 40 health measures**. Its **2025 release** includes observation years **2022 and 2023**.

## 2. Core Table Definitions

### 2.1 `data_sources`

Tracks source publications, reporting periods, retrieval dates, and documentation links. Two source records are now present: **CDPH** (`source_id = 1`, verification status `Verified`) and **CDC PLACES** (`source_id = 2`, verification status `Preliminary`). This keeps facility and community health records traceable to their original datasets.

**Primary key:** `source_id` (`GENERATED ALWAYS AS IDENTITY`). The four other core tables refer to this table through their `source_id` fields.

| Field | PostgreSQL type | Description |
|---|---|---|
| `source_id` | `integer` (required) | Internally generated identifier for a source dataset. Primary key. |
| `dataset_name` | `varchar(255)` (required) | Name of the dataset or source release. |
| `source_organization` | `varchar(255)` (required) | Organization responsible for publishing the data. |
| `source_url` | `text` | Web address of the original dataset. |
| `reporting_period` | `varchar(100)` | Time period represented by the source data. |
| `geographic_level` | `varchar(100)` | Geographic unit or level reported by the source. |
| `update_frequency` | `varchar(100)` | Expected release or refresh frequency. |
| `download_date` | `date` | Date the source file was retrieved. |
| `known_limitations` | `text` | Known source limitations or caveats. |
| `geographic_coverage` | `text` | Areas covered by the source. |
| `file_format` | `varchar(100)` | Original file format, such as CSV. |
| `key_fields` | `text` | Important fields or identifiers available from the source. |
| `dataset_description` | `text` | Description of dataset contents and intended use. |
| `data_dictionary_url` | `text` | Link to an authoritative source data dictionary, if available. |
| `methodology_url` | `text` | Link to source methodology, if available. |
| `data_type` | `text` | Source data category or type. |
| `verification_status` | `varchar(50)` | Status of source review or verification. |

### 2.2 `healthcare_facilities`

Structured healthcare facility records imported from CDPH, including facility identifiers, classification, operational and licensing status, and location.

**Primary key:** `facid`. **Foreign key:** `source_id` → `data_sources.source_id` (required). **Check:** `capacity >= 0`. The `parent_facid` field identifies a related parent facility when provided, but PostgreSQL does not currently require it to match another `facid`.

| Field | PostgreSQL type | Description |
|---|---|---|
| `facid` | `varchar(20)` (required) | Facility identifier from CDPH; primary key for current source records. |
| `source_id` | `integer` (required) | Required foreign key to the dataset source. |
| `facility_name` | `varchar(150)` (required) | Facility name as represented in the structured dataset. |
| `facility_type_code` | `varchar(20)` | CDPH facility type code. |
| `facility_type_description` | `varchar(100)` | Readable facility type description. |
| `facility_status_code` | `varchar(50)` | Source operational status code; populated from FAC_STATUS_TYPE_CODE. |
| `licensed_certified` | `varchar(50)` | Source licensing/certification category. |
| `license_number` | `varchar(30)` | Source license number where provided. |
| `license_status_description` | `varchar(100)` | Source license status text, including ACTIVE, inactive, or missing. |
| `aspen_facid` | `varchar(30)` | Additional facility identifier from the source. |
| `ccn` | `varchar(20)` | CMS Certification Number, stored as text; may be absent. |
| `npi` | `varchar(20)` | National Provider Identifier, stored as text; may be absent. |
| `hcai_id` | `varchar(20)` | Facility identifier associated with HCAI, if supplied. |
| `parent_facid` | `varchar(20)` | Source identifier of an associated parent facility; not currently enforced as a self-referencing foreign key. |
| `capacity` | `integer` | Reported facility capacity; cannot be negative. |
| `address` | `text` | Street address. |
| `city` | `varchar(100)` | City name. |
| `zip_code` | `varchar(5)` | Five-character ZIP code, kept as text. |
| `county_name` | `varchar(100)` | County name from the source. |
| `county_fips` | `character(5)` | Five-character county FIPS code, kept as text. |
| `latitude` | `numeric(10,7)` | Latitude in decimal degrees. |
| `longitude` | `numeric(10,7)` | Longitude in decimal degrees. |
| `data_date` | `date` (required) | Record-level source data date. |
| `isfacmain` | `varchar(1)` | Source main-facility indicator: Y or N. |
| `is_open` | `boolean` | TRUE when source FAC_STATUS_TYPE_CODE is OPEN; FALSE for other nonblank values; NULL if missing. |
| `license_active` | `boolean` | TRUE when source LICENSE_STATUS_DESCRIPTION is ACTIVE; FALSE for other nonblank values; NULL if missing. |
| `certified_only` | `boolean` | TRUE when source LICENSED_CERTIFIED is CERTIFIED ONLY; FALSE for other nonblank values; NULL if missing. |

### 2.3 `geographic_areas`

Reserved for geographic identifiers and the year of the boundary definitions used for each area.

**Composite primary key:** (`geography_type`, `geoid`, `boundary_vintage_year`). **Foreign key:** `source_id` → `data_sources.source_id` (optional). Allowed `geography_type` values are `state`, `county`, `tract`, `place`, and `zcta`; GEOID length/format is checked according to type.

| Field | PostgreSQL type | Description |
|---|---|---|
| `geography_type` | `varchar(20)` (required) | Geographic unit: state, county, tract, place, or ZCTA. |
| `geoid` | `varchar(11)` (required) | Geographic identifier stored as text to preserve leading zeros. |
| `boundary_vintage_year` | `smallint` (required) | Year of the geographic boundary definition. |
| `area_name` | `varchar(255)` | Human-readable geographic area name. |
| `state_fips` | `character(2)` | Two-character state FIPS code. |
| `county_geoid` | `character(5)` | Five-character county GEOID, where applicable; not currently a foreign key. |
| `source_id` | `integer` | Optional foreign key identifying the geographic reference source. |

### 2.4 `community_health_indicators`

Contains CDC PLACES Census tract health estimates from the 2025 California release. The imported records use `source_id = 2`, `geography_type = 'census_tract'`, `release_year = 2025`, and `estimate_type = 'crude'`. Their observation years are 2022 or 2023. `boundary_vintage_year` is still `NULL` because we have not confirmed which Census tract boundaries these estimates use. The release year and observation year do not tell us the boundary year.

**Primary key:** `indicator_id` (`GENERATED ALWAYS AS IDENTITY`). **Foreign key:** `source_id` → `data_sources.source_id` (required). 

**Unique constraint:** (`source_id`, `geography_type`, `geoid`, `release_year`, `measure_code`, `estimate_type`).

This rule prevents records with the same combination of these fields from being stored more than once. However, it does not include `observation_year` or `boundary_vintage_year`. If a future file has another observation year for an otherwise identical record, PostgreSQL may reject it. We should review this rule before importing new data.

The table accepts `crude` or `age_adjusted` as its `estimate_type`. For this import, the source label "Crude prevalence" was stored as `crude`. The prevalence and confidence-interval fields must contain values from 0 to 100 when they are not empty.

| Field | PostgreSQL type | Description |
|---|---|---|
| `indicator_id` | `integer` (required) | Internally generated primary key. |
| `source_id` | `integer` (required) | Required foreign key to the source dataset. |
| `geography_type` | `varchar(20)` (required) | Geographic unit used for the estimate; CDC PLACES records currently use `census_tract`. |
| `geoid` | `varchar(11)` (required) | 11-character Census tract identifier mapped from CDC PLACES `location_id`, stored as text. |
| `boundary_vintage_year` | `smallint` | Boundary version relevant to the estimate; currently `NULL` pending source confirmation. |
| `measure_code` | `varchar(80)` (required) | Source health measure code mapped from `measure_id` (for example, `OBESITY`). |
| `measure_name` | `varchar(255)` | Human-readable measure name. |
| `measure_category` | `varchar(100)` | Grouping or category of the measure. |
| `release_year` | `smallint` (required) | Year of the dataset release. |
| `observation_year` | `smallint` | Year represented by the estimate, mapped from the source `year` field (2022 or 2023). |
| `estimate_type` | `varchar(20)` (required) | Stored as `crude` for the currently imported CDC PLACES estimates; `age_adjusted` is also an allowed value. |
| `prevalence_pct` | `numeric(5,2)` | Reported prevalence percentage (0–100). |
| `lower_ci_pct` | `numeric(5,2)` | Lower confidence interval percentage (0–100), if available. |
| `upper_ci_pct` | `numeric(5,2)` | Upper confidence interval percentage (0–100), if available. |

### 2.5 `hrsa_shortage_areas`

Reserved for original HRSA shortage-area designations and their geographic information. The final designation-versus-component structure is still under review.

**Primary key:** `shortage_area_id` (`GENERATED ALWAYS AS IDENTITY`). **Foreign key:** `source_id` → `data_sources.source_id` (required). `source_designation_id` is separate from the primary key and is not unique; `shortage_score` cannot be negative.

| Field | PostgreSQL type | Description |
|---|---|---|
| `shortage_area_id` | `integer` (required) | Internally generated primary key for each stored row; not the original HRSA designation ID. |
| `source_id` | `integer` (required) | Required foreign key to source dataset metadata. |
| `source_designation_id` | `varchar(100)` | Original HRSA designation identifier; may repeat if multiple source records describe one designation. |
| `designation_name` | `varchar(255)` | Name of the shortage-area designation. |
| `provider_category` | `varchar(100)` | Category of providers or services covered by the designation. |
| `designation_type` | `varchar(100)` | Designation type according to the source. |
| `designation_status` | `varchar(100)` | Reported designation status. |
| `shortage_score` | `numeric(5,2)` | Reported shortage score; constrained to nonnegative values. |
| `designation_date` | `date` | Date of the designation, if provided. |
| `reporting_period` | `varchar(100)` | Reporting period represented by the source record. |
| `source_geographic_identifier` | `varchar(100)` | Original source geographic ID, preserved without an assumed cross-dataset match. |
| `geographic_description` | `text` | Text describing the designated geographic area. |
| `notes` | `text` | Supplementary source details or interpretive notes. |

## 3. Staging Tables

### 3.1 `staging_cdph_facilities`

This table keeps the imported CDPH fields using their original column names. All fields are stored as `TEXT` so they can be checked before loading selected values into `healthcare_facilities`. It has no primary or foreign key.

The key staging fields used for Week 2 validation are:

| Staging field | Used for |
|---|---|
| `facid` | Uniqueness and facility counting |
| `facname` | Original facility name |
| `fac_status_type_code` | Source open/other operational status |
| `license_status_description` | Source license status and active-license checks |
| `licensed_certified` | Licensed/certified category |
| `isfacmain` | Main/non-main classification |
| `parent_facid` | Parent reference and relationship checks |
| `fips_county_code` | Source county FIPS classification |
| `county_name` | County labels |
| `latitude / longitude` | Coordinate completeness and parent comparisons |
| `ccn / npi` | Additional identifiers and completeness checks |
| `data_date` | Source data date |

The remaining CDPH columns are retained as originally named. The raw CSV header and Healthcare Research source documentation should be used to confirm source-specific field definitions; fields should not be renamed or reinterpreted without checking them.

### 3.2 `staging_cdc_places_2025_ca`

This second staging table was created and populated during Week 2 using the **2025 CDC PLACES California Census tract CSV**. It contains **362,792 rows** and **24 source columns**, all stored as `TEXT` during import so source identifiers and values could be checked before conversion. The original CSV is preserved separately. This staging table has no primary or foreign key.

| Staging field | Used for |
|---|---|
| `location_id` | 11-digit Census tract GEOID; mapped to main-table `geoid` |
| `county_fips` | Five-character California county identifier; used to validate coverage and county-level joins |
| `county_name` | County labels, including reporting comparisons |
| `year` | Observation year (2022 or 2023) |
| `category` | Main-table `measure_category` |
| `measure` | Main-table `measure_name` |
| `measure_id` | Main-table `measure_code` |
| `data_value_type`, `data_value_type_id` | Source estimate description and code; all loaded rows are crude prevalence (`CrdPrv`) |
| `data_value` | Main-table `prevalence_pct` after numeric conversion |
| `low_confidence_limit`, `high_confidence_limit` | Main-table numeric confidence interval bounds |
| `geolocation` | Source Census tract point location; used to derive coordinates in Power BI, not stored in the main indicator table |
| `total_population`, `total_pop18plus` | Source population fields retained in staging; not imported into `community_health_indicators` |

Other source columns retained in staging include `state_abbr`, `state_desc`, `location_name`, `data_source`, `data_value_unit`, `data_value_footnote_symbol`, `data_value_footnote`, `category_id`, `short_question_text`, and the fields listed above. The main table converts selected values to the appropriate data types.

### 3.3 CDC PLACES Source-to-Target Loading

The checked staging rows were loaded into `community_health_indicators` with `source_id = 2`. Observation years were converted to `SMALLINT`, and prevalence and confidence-interval values were converted to `NUMERIC`. Census tract IDs stayed as text to preserve leading zeros. The source estimate label was converted to `crude`, and `boundary_vintage_year` was left `NULL` because the boundary year is not yet verified.

The staging rows were kept after the load. I checked that the staging and main tables contain the same number of records. The detailed validation results are in Section 6. This was a manual process using pgAdmin and SQL, not an automated import.

## 4. Relationships and Geographic Integration

| Relationship | Current implementation |
|---|---|
| `healthcare_facilities.source_id` → `data_sources.source_id` | Enforced foreign key |
| `geographic_areas.source_id` → `data_sources.source_id` | Enforced foreign key; optional source ID |
| `community_health_indicators.source_id` → `data_sources.source_id` | Enforced foreign key |
| `hrsa_shortage_areas.source_id` → `data_sources.source_id` | Enforced foreign key |
| `healthcare_facilities.parent_facid` → facility `facid` | Informational reference; no enforced self-reference |
| Community indicators → geographic reference | Future matching using geography type, GEOID, and verified boundary vintage; no foreign key yet |
| HRSA → geographic reference | Not finalized; source designation and geographic-component structure require validation |

**Identifier rule:** FACIDs, CCNs, NPIs, FIPS codes, and GEOIDs are stored as character data where appropriate so leading zeros are not lost. A matching name or field format does not by itself establish a valid cross-dataset relationship.

**Current county-level integration:** Facility counts were grouped by `healthcare_facilities.county_fips`; community health estimates were grouped by the first five characters of `community_health_indicators.geoid`. The query returned **58 California counties**, including Alpine, which had no matching records in the CDPH facility dataset. This comparison was done in SQL; it did not create a permanent database relationship or match individual facility coordinates to Census tracts. The proposed 2026 TIGER/Line GEOID comparison for Los Angeles, Orange, and Riverside is still pending.

**Geography labels:** The two tables use different labels for Census tracts: `census_tract` in the community health table and `tract` in the geographic reference table. We will need to use the same label or explicitly map between them before linking the tables.

**Reporting dates:** `download_date`, `data_date`, `release_year`, `observation_year`, `reporting_period`, and `boundary_vintage_year` refer to different dates or time periods. They should be kept separate.

## 5. Week 2 Facility Status Fields

These four fields were added to `healthcare_facilities` in Week 2. They were populated by matching each facility’s `facid` to the corresponding CDPH staging record:

| Analytical field | Source field | Interpretation |
|---|---|---|
| `isfacmain` | `ISFACMAIN` | `Y` or `N`, as supplied by CDPH |
| `is_open` | `FAC_STATUS_TYPE_CODE` | TRUE for OPEN, FALSE for a nonblank other value, NULL if blank |
| `license_active` | `LICENSE_STATUS_DESCRIPTION` | TRUE for ACTIVE, FALSE for a nonblank other value, NULL if blank |
| `certified_only` | `LICENSED_CERTIFIED` | TRUE for CERTIFIED ONLY, FALSE for another nonblank category, NULL if blank |

These fields describe **different parts of a facility’s status**. They do not yet form an approved definition of an active facility. A facility marked OPEN is not necessarily confirmed to have an active license or certification. The active-facility rule remains open under **N-13** in the team's Technical Dependencies & Open Issues Log Tracker.

## 6. Validation Findings Relevant to the Design

| Check | Current finding |
|---|---|
| FACID uniqueness in staging | 14,921 records, 14,921 distinct nonblank FACIDs |
| Main/non-main flag | 12,715 `Y`; 2,206 `N`; no blanks |
| Parent FACID | 2,294 records have a parent reference, including 88 marked main |
| Parent references | 2,292 matched facility records; 2 were not found in the current table |
| Parent-linked coordinates | 284 matched pairs have identical coordinates; 2,008 have different coordinates; none missing on either side among matched pairs |
| Facility status | All 14,921 marked OPEN in the source export |
| License status | 13,225 ACTIVE, 338 inactive, 1,358 missing |
| Certified only | 1,109 records; certification activity status not independently verified |
| Key missing fields | NPI: 7,388 blank; CCN: 6,098 blank; license status description: 1,358 blank |
| Geographic coverage | 58 distinct county FIPS codes in the CDPH file: 57 California counties (no CDPH records for Alpine) and one record for Curry County, Oregon |
| CDC PLACES staging and main records | 362,792 rows in each table after transfer |
| CDC PLACES coverage | 58 California counties; 9,070 distinct tract IDs; 40 health measures |
| CDC PLACES identifiers | 0 invalid 11-digit tract IDs; 0 invalid five-digit county FIPS values; 0 missing measure IDs |
| CDC PLACES duplicate check | 0 duplicate groups for tract + measure + observation year + estimate type |
| CDC PLACES numeric validation | 0 invalid prevalence values; 0 missing prevalence values |
| CDC PLACES interval validation | 0 missing confidence intervals; 0 estimates outside their intervals; 0 reversed intervals |
| Observation year and estimate type | 45,342 rows for 2022, 317,450 for 2023; all crude prevalence |

Blank parent, CCN, or NPI values are not automatically data errors; their expected availability depends on facility type and source definitions. The matching-coordinate check confirms equality of stored values, not location accuracy.

The CDC PLACES data passed the checks listed here, but that does not independently confirm the accuracy of CDC’s estimates or whether the Census tract boundaries match another dataset. Likewise, **13,225 ACTIVE license records** is a license-status count, not a finalized count of active facilities.

## 7. Source Files and Related Deliverables

- `health_facility_locations.csv` — original CDPH facility CSV; source-specific field descriptions should be checked against the Dataset Registry and data dictionary.
- `cdc_places_census_tract_2025_ca.csv` — the 24-column CDC PLACES CSV used for the staging import and Power BI report.
- `week2_AYC_Healthcare_Queries.sql` — current Week 2 set of 11 analytical queries, including the CDC PLACES summary, county comparison, and table-population check.
- `week1_healthcare_access_schema.sql` — Week 1 schema snapshot. This file does not include the newer CDPH fields or CDC PLACES staging table.
- `week2_cdph_schema_update.sql` — Week 2 SQL script for adding and updating the newer CDPH facility fields.
- `week2_healthcare_access_schema.sql` — complete Week 2 PostgreSQL schema export, including all seven tables, their fields, and database constraints.
- `week2_implementation_recommendations.md` — recommendations, unresolved decisions, and next steps; maintained separately to avoid repeating the action list here.
- `AYC_Healthcare_Dashboard.pbix` — the ongoing interactive Power BI dashboard.

This document records the **local, preliminary** database structure at the end of Week 2. The `geographic_areas` and `hrsa_shortage_areas` tables remain empty; tract-boundary matching and HRSA loading have not been completed. For the decisions and next steps, see `week2_implementation_recommendations.md`. Field types are based on the schema files and the recent pgAdmin screenshots. The community health unique constraint was confirmed directly in pgAdmin.