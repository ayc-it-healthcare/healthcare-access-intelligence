# Healthcare Access Intelligence

**Where in California is healthcare hardest to reach, and why?**

Healthcare Access Intelligence is AYC IT Healthcare's first research and technical development initiative ("Project A"). It brings together public data on healthcare facilities, federally designated shortage areas, and community health outcomes, and links them to a common geography so the gaps can be mapped, measured, and explained.

The project is run jointly by the **Data Science** and **Healthcare Research** departments: research defines the questions, verifies the sources, and sets the validation rules; data science builds the pipeline, the database, and the analysis on top of it.

> **Status:** in progress (fall 2026). This repository holds the code, schema, analysis notebooks, and documentation. Raw data is not committed; every dataset is public and can be re-downloaded with the pipeline.

## What's here

```
src/ingestion/     Reproducible acquisition pipeline (Python)
src/database/      PostgreSQL schema, CDPH schema update, and analysis queries
config/            Source manifest
notebooks/         Validation, CDC PLACES processing, and HRSA shortage analysis
visualizations/    Power BI dashboard export and analysis charts
reports/           Automated metadata-discrepancy and data-quality reports (JSON)
docs/              Architecture, integration plan, database and pipeline docs, quality standards
research/          Healthcare Research deliverables: classification framework, validation, handoff
```

## How it works

**1. Acquisition (`src/ingestion/`).** `sources.toml` lists 12 public sources: CDPH licensed facilities, CDC PLACES, HRSA shortage areas (primary care, dental, and mental health HPSAs, MUA/Ps, health center sites), and Census TIGER/Line counties and tracts. For each one, `ingest.py`:
- saves the original file **unchanged** into `data/raw/<source>/<UTC date>/` and never overwrites;
- writes a provenance record (URL, final URL after redirects, HTTP status, size, **SHA-256**) to `download_log.jsonl`;
- pages through live ArcGIS services in object-ID order into a temporary folder, renamed only after every page is saved, and checks that the saved count matches the count the service reports.

`run_sources.py` adds retries with exponential backoff for network and 5xx errors, format checks (zip integrity, CSV-not-HTML), and a status log for every attempt. `compare_versions.py` and `check_hash.py` detect when a source changed between runs.

**2. Database (`src/database/`).** A PostgreSQL schema with five core tables (`data_sources`, `healthcare_facilities`, `geographic_areas`, `hrsa_shortage_areas`, `community_health_indicators`) and staging tables. Every row traces back to the `data_sources` record it came from. See the [ERD](docs/database/erd.png) and the [field documentation](docs/database/table_field_documentation.md).

**3. Analysis (`notebooks/`).** CDC PLACES county processing, HRSA shortage-area analysis (designation counts, geographic distribution, and correlation of the IMU score with socio-demographic factors), schema-coverage gap analysis, and import validation.

**4. Dashboard (`visualizations/dashboard/`).** A Power BI view of California facility locations and health-indicator prevalence by census tract, filterable by county, facility type, licensing status, and indicator.

**5. Research (`research/`).** The facility classification framework, source verification, cross-dataset consistency and validation checks, a QA checklist, and the research-to-technical handoff package the pipeline is built against.

![Healthcare Access Dashboard](visualizations/dashboard/healthcare_access_dashboard.png)

## Run the pipeline

```
python -m venv .venv
.venv\Scripts\activate            # Windows; use source .venv/bin/activate elsewhere
pip install -r requirements.txt
python src/ingestion/run_sources.py --all
```

Python 3.11 or newer. Downloads land in `data/` (git-ignored). More detail: [data acquisition guide](docs/pipeline/data-acquisition-README.md).

## Team & credits

| Person | Role | Contribution |
|---|---|---|
| **Youssef Dessouky** | Project Director · Co-Founder & CTO | Scoped the initiative and directed it across both departments |
| Chisom Eze | Chief Data Officer | Leads the Data Science department |
| Abraham Duran | Chief Operating Officer | Leads the Healthcare Research department |
| Lily Bui | Data Science intern | Acquisition pipeline (`src/ingestion/`), provenance logging, validation notebook, pipeline docs |
| Lauren Yee | Data Science intern | PostgreSQL schema, ERD, analysis queries, Power BI dashboard, database docs |
| Tirth Gandhi | Data Science intern | HRSA shortage analysis, source manifest, metadata and quality reports, research direction |
| Wenfei Guo | Data Science intern | Technical architecture, integration plan, data-quality standards, CDC PLACES processing |
| Aleksandra G. | Healthcare Research intern | Source verification, validation checklists, cross-dataset consistency, QA, research-to-technical handoff |
| Saron Asefa | Healthcare Research intern | Facility classification framework, data-quality review, supplementary sources, validation and reconciliation |

Each file is committed under the name of the person who wrote it, so `git log` shows who built what. See [CONTRIBUTORS.md](CONTRIBUTORS.md).

## Data sources

All inputs are public: [CDPH](https://data.chhs.ca.gov/) licensed healthcare facilities, [CDC PLACES](https://www.cdc.gov/places/), [HRSA](https://data.hrsa.gov/) shortage designations and health center sites, and [U.S. Census TIGER/Line](https://www.census.gov/geographies/mapping-files/time-series/geo/tiger-line-file.html) boundaries. No patient data is used.

© 2026 AYC IT Healthcare LLC. All rights reserved. Shared for reference.
