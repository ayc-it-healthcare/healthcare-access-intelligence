# Week 2 — Database Setup and Technical Documentation

**Project:** AYC IT Healthcare — Healthcare Access Intelligence Platform  
**Role:** Database and Business Intelligence Engineer  
**Prepared:** November 25, 2026  
**Status:** Preliminary local implementation; CDPH and CDC PLACES data loaded

## 1. Purpose

This document updates the Week 1 database setup documentation to record the changes made during Week 2. I continued validating the CDPH healthcare facility data, added fields to distinguish facility status and parent-child relationships, and imported CDC PLACES community health estimates into PostgreSQL. I then tested the updated database with SQL queries and expanded the Power BI dashboard to explore both datasets.

This document focuses on the **work completed and how it was verified**. Detailed column definitions are in `week2_table_field_documentation.md`, while the remaining decisions and recommendations are in `week2_implementation_recommendations.md`.

The database is still a local development version, not a shared production database. It is intended for healthcare access analysis and remains separate from the department's broader operational database architecture.

## 2. Development Environment

- **Database management system:** PostgreSQL 18.6
- **Administration tool:** pgAdmin 4
- **Environment:** Local development instance
- **Database name:** `ayc_healthcare_access`
- **PostgreSQL schema:** `public`
- **Tables currently created:** 7 (five core tables and two staging tables)
- **Shared team database:** Not yet confirmed

The database connection and table structure were verified in pgAdmin 4. I confirmed that the database contains seven tables, including 27 columns in `healthcare_facilities` and 14 columns in `community_health_indicators`. I also checked the constraints on `community_health_indicators` using a PostgreSQL query.

## 3. Tables and Current Data Status

The database now contains five core tables and two staging tables. The CDPH and CDC PLACES datasets are both present in their respective staging and analytical tables.

| Table | Purpose | Records |
|---|---|---:|
| `data_sources` | Stores source information for CDPH and CDC PLACES | 2 |
| `geographic_areas` | Stores geographic identifiers and boundary reference information | 0 |
| `healthcare_facilities` | Stores structured CDPH healthcare facility records | 14,921 |
| `community_health_indicators` | Stores structured CDC PLACES community health estimates | 362,792 |
| `hrsa_shortage_areas` | Reserved for HRSA shortage-area records | 0 |
| `staging_cdph_facilities` | Preserves imported CDPH source fields for checking | 14,921 |
| `staging_cdc_places_2025_ca` | Preserves imported CDC PLACES source fields for checking | 362,792 |

These counts were confirmed through SQL during Week 2. Staging and analytical counts should **not** be added together because they represent the same source records at different steps of the loading process.

The `data_sources` table now has two entries: CDPH (`source_id = 1`, **Verified**) and CDC PLACES (`source_id = 2`, **Preliminary**). The CDC PLACES import covers **9,070 Census tract IDs**, **58 California counties**, and **40 health measures**. Its **2025 release** contains observations from **2022 and 2023**.

The 14,921 CDPH records include one Oregon branch record, identified by county FIPS `41015`. I kept this record in the database and excluded it from California-only county summaries. These are source facility records, not a finalized count of active facilities.

## 4. Primary Keys and Relationships

The five core tables retain the primary keys established in Week 1:

| Table | Primary key |
|---|---|
| `data_sources` | `source_id` |
| `healthcare_facilities` | `facid` |
| `community_health_indicators` | `indicator_id` |
| `hrsa_shortage_areas` | `shortage_area_id` |
| `geographic_areas` | Composite key: `geography_type`, `geoid`, `boundary_vintage_year` |

`healthcare_facilities`, `community_health_indicators`, `geographic_areas`, and `hrsa_shortage_areas` each have a `source_id` foreign key referencing `data_sources`. The staging tables are kept separately and do not have primary or foreign keys in the current setup.

During Week 2, I added four fields to `healthcare_facilities`: `isfacmain`, `is_open`, `license_active`, and `certified_only`. These distinguish a main facility, an OPEN operational status, an ACTIVE license status, and a certified-only category. They are separate indicators rather than one combined active-facility definition.

The source field `parent_facid` identifies the `facid` of a related parent facility, but PostgreSQL does not currently enforce it as a foreign key. In the current data, **2,294 facilities** have a parent reference; **2,292** match a facility in the table and **2** do not. I kept these relationships visible instead of automatically merging child facilities with their parents.

I confirmed the following unique constraint on `community_health_indicators`:

```sql
UNIQUE (source_id, geography_type, geoid, release_year, measure_code, estimate_type)
```

This prevents duplicate combinations of these six fields. It does not include `observation_year` or `boundary_vintage_year`; the possible effect on future imports is explained in `week2_table_field_documentation.md`. The current import passed its duplicate checks.

## 5. Data Ingestion and Reporting

### CDPH facility data

The original CDPH data remains in `staging_cdph_facilities`, while `healthcare_facilities` contains the structured records. During Week 2, I used `facid` to match records between those tables and populate the four additional facility fields. The original status and licensing text fields were retained so the new indicators can be checked against their source values.

### CDC PLACES data

The CDC PLACES loading process followed these steps:

1. Created `staging_cdc_places_2025_ca` with the **24 source columns stored as text**, preserving identifiers and original values for validation.
2. Imported the 2025-release California Census tract CSV into staging using pgAdmin.
3. Checked tract and county identifiers, missing measure IDs, duplicate records, prevalence values, and confidence intervals.
4. Registered CDC PLACES in `data_sources` as `source_id = 2` and loaded the validated rows into `community_health_indicators`.
5. Converted `location_id` to `geoid`, `measure_id` to `measure_code`, `year` to `observation_year`, and the prevalence and confidence interval fields to numeric values. The descriptive estimate type **Crude prevalence** was stored as `crude`, as required by the table constraint.
6. Kept `release_year = 2025` and left `boundary_vintage_year` as `NULL` because the Census tract boundary version has not been confirmed.
7. Checked the loaded records against staging, including the total record count, measure and tract coverage, and confidence interval values.

The staging records were retained after loading. These steps were completed manually using PostgreSQL and pgAdmin; they are **not yet an automated import process**.

### SQL analysis and Power BI

I tested **11 SQL queries** in `week2_AYC_Healthcare_Queries.sql`. They cover facility counts, types, licensing status, main/non-main records, parent relationships, health indicator summaries, and database table counts. The newer queries include:

- **Query 9:** Summarizes CDC PLACES health measures by observation year.
- **Query 10:** Compares CDPH facility counts and CDC PLACES obesity estimates by county FIPS, producing results for **all 58 California counties**. Alpine appears with zero matching CDPH facility records.
- **Query 11:** Confirms record counts in the four main analytical/reference tables, including the two that remain empty.

I expanded `AYC_Healthcare_Dashboard.pbix` beyond the Week 1 facility overview. The report now includes a page with two Azure Maps visuals: one for CDPH facility locations and one for CDC PLACES Census tract health estimates. County and other filters let users explore both datasets, and the health map includes prevalence categories and a tooltip with the selected indicator, estimated prevalence, county, and Census tract ID.

**Current data sources:** Power BI reads CDPH facility data from local PostgreSQL and CDC PLACES data from the CSV. The report does not currently use `community_health_indicators` as its CDC PLACES source.

## 6. Testing and Verification

The following checks were completed during Week 2.

| Check | Verified result |
|---|---|
| PostgreSQL structure | 7 tables; 27 facility columns; 14 community health columns |
| CDPH facility IDs | 14,921 records with unique, non-null `facid` values |
| Main/non-main facilities | 12,715 main (`Y`); 2,206 non-main (`N`) |
| CDPH operational status | All 14,921 marked OPEN |
| CDPH license status | 13,225 ACTIVE; 338 inactive; 1,358 blank |
| CDPH certified-only category | 1,109 records |
| Parent references | 2,294 recorded; 2,292 matched and 2 unmatched |
| Parent coordinate comparisons | Among matched pairs, 284 identical coordinates and 2,008 different coordinates |
| CDC PLACES staging and main tables | 362,792 records in each |
| CDC PLACES coverage | 58 counties, 9,070 tracts, 40 measures |
| CDC PLACES observation years | 45,342 records for 2022; 317,450 for 2023 |
| CDC PLACES identifiers and duplicates | 0 invalid tract IDs, 0 invalid county FIPS codes, 0 missing measure IDs, and 0 duplicate tract/measure/year/estimate-type groups |
| CDC PLACES numeric and interval checks | 0 invalid or missing prevalence values, 0 missing confidence intervals, and 0 estimates outside their reported intervals |
| Geographic and HRSA tables | 0 records in each |

These results confirm the listed checks, but they do not mean every source value has been independently verified. For example, two facilities with identical stored coordinates are not necessarily at the same verified physical location. Similarly, CDC PLACES percentages are **model-based estimates**, not direct counts of people with a condition.

I made a database backup before the Week 2 CDPH schema changes.

## 7. Technical Assumptions and Considerations

### Geographic identifiers

County FIPS codes and Census tract GEOIDs are stored as text to preserve leading zeros. Query 10 compares the datasets at the **county level** using FIPS codes; it does not assign facility coordinates to Census tracts. The community health table currently uses `census_tract` as its geography type, while `geographic_areas` uses `tract`. No tract-level geographic relationship has been created.

### Reporting periods

The CDC PLACES **2025 release** contains observations from **2022 and 2023**. The `boundary_vintage_year` field remains `NULL` because the Census tract boundary version has not been verified. These dates describe different things and should not be treated as interchangeable.

### Interpreting results

A facility record count is not a confirmed measure of healthcare access, and parent and child records can both appear in the source. Similarly, the county-level averages in Query 10 are **unweighted averages of Census tract estimates**, not population-weighted county prevalence estimates.

## 8. Remaining Work

Outstanding decisions and recommendations are documented in `week2_implementation_recommendations.md` and the team's Technical Dependencies & Open Issues Log Tracker. This document focuses on the database implementation and the checks completed during Week 2.

## 9. File Organization

Project files continue to follow the AYC Data Science Department's shared directory conventions:

- `src/database/`: Database schemas, updates, and SQL scripts.
- `data/raw/`: Original source CSV files.
- `data/processed/`: Cleaned and transformed datasets, if exported.
- `data/reference/`: Dataset definitions, registries, and geographic reference files.
- `visualizations/`: Exported dashboards, maps, and charts.
- `documentation/`: Technical documentation, ERD exports, and coordination notes.

The editable ERD (`AYC_Healthcare_ERD.pgerd`) and Power BI report (`AYC_Healthcare_Dashboard.pbix`) keep their working filenames because they will continue to change. Weekly snapshots and documents use a week prefix, such as `week2_AYC_Healthcare_Queries.sql`.

This document should be stored as:

`documentation/week2_database_documentation.md`
