# **Week 2 Data Integration Plan**

**Project:** Healthcare Access Intelligence Platform  
**Department:** Data Science, AYC IT Healthcare  
**Prepared by:** Data Science Project Lead

**Status:** Draft — Pending Team Review

---

## **1\. Objective and Scope**

### **1.1 Objective**

The objective of the Week 2 Data Integration Plan is to establish a preliminary framework for integrating four healthcare-related datasets into a consistent, validated, and reproducible analytical structure.

The plan focuses on assessing dataset readiness, identifying common geographic identifiers, defining integration and standardization requirements, and documenting technical dependencies that must be addressed before full integration can proceed.

The four primary data sources are:

1. **California Department of Public Health (CDPH):** Licensed and Certified Healthcare Facilities  
2. **Centers for Disease Control and Prevention (CDC):** PLACES — Local Data for Better Health  
3. **Health Resources and Services Administration (HRSA):** Health Professional Shortage Areas and related shortage-area data  
4. **U.S. Census Bureau:** TIGER/Line Geographic Data

The initial geographic scope covers **Los Angeles, Orange, and Riverside Counties, California**.

### **1.2 Geographic Integration Scope**

The project will follow a two-level integration strategy:

* **County-level as the baseline:** Establish county-level integration using standardized five-digit County FIPS codes.  
* **Census tract-level when feasible:** Extend integration to census tract-level analysis where geographic identifiers, spatial data, boundary compatibility, and validation results support reliable matching.

Not every dataset is expected to support tract-level integration. Geographic detail will be preserved where available, and limitations will be documented rather than forcing datasets into unsupported geographic levels.

### **1.3 Week 2 Scope and Limitations**

Week 2 focuses on integration planning, dataset coordination, and preliminary technical preparation.

Full integration of all four datasets is not assumed to be complete during this period. Implementation will proceed incrementally according to dataset readiness, validation results, and team availability.

---

## **2\. Dataset Readiness Assessment**

Dataset readiness is assessed based on acquisition, preliminary inspection, validation, processing, and database integration.

| Dataset | Current Progress | Outstanding Requirements | Readiness Assessment |
| :---- | :---- | :---- | :---- |
| CDPH Facilities | Raw data acquired; 14,921 records imported into staging and main PostgreSQL tables | Complete outstanding QA; confirm facility definitions and source-to-target consistency | Partially ready |
| CDC PLACES | 2025 county-level dataset acquired; preliminary field and geographic checks completed | Complete cleaning, field mapping, QA, and database import | Acquired; integration pending |
| HRSA Shortage Areas | Preliminary exploration and processing undertaken by the HRSA workstream; Research methodology available | Confirm record granularity, geographic mapping, processing results, and database schema compatibility | Processing in progress |
| Census TIGER/Line | 2026 California tract data acquired; geographic attributes inspected; preliminary mapping work reported | Complete and document geospatial processing; evaluate boundary compatibility and geographic joins | Partially prepared |

### **2.1 CDPH Healthcare Facilities**

The CDPH dataset contains 14,921 records and 59 columns. Preliminary acquisition checks confirmed that `FACID` values are unique in the downloaded file.

The Database & BI workstream has created PostgreSQL staging and main facility tables, each containing 14,921 records. The main table uses `FACID` as its primary key.

However, matching record counts and primary-key constraints do not establish complete data quality. Additional checks remain necessary, including missing-value analysis, source-to-target comparisons, and validation of licensing status and geographic summaries.

The interpretation of `LICENSE_STATUS_DESCRIPTION`, `FAC_STATUS_TYPE_CODE`, `ISFACMAIN`, and `PARENT_FACID` also requires clarification before finalizing facility-counting rules.

### **2.2 CDC PLACES**

The acquired 2025 CDC PLACES county-level file contains 3,143 records and 167 columns, including records for all 58 California counties.

The dataset uses `CountyFIPS` as its county identifier. Its GIS-friendly wide format differs from the long-format structure described in parts of the preliminary dataset registry.

The next steps are to confirm the required health indicators, standardize the selected fields, document relevant reporting periods, complete QA, and prepare the processed data for database integration.

### **2.3 HRSA Shortage Areas**

Preliminary HRSA exploration and processing have been reported by the HRSA workstream.

The HRSA Research Direction document emphasizes that a record may represent a designation component, facility, or another designation-related observation. Multiple records may share the same designation identifier.

Consequently, the integration process must distinguish between complete designations and their underlying records. The database design and aggregation rules must preserve the relevant relationships and avoid unintended double counting.

Further coordination with the HRSA workstream and Database & BI Engineer is required before finalizing the target structure.

### **2.4 Census TIGER/Line**

The acquired 2026 California census tract file contains 9,129 tract records. The attribute table includes `STATEFP`, `COUNTYFP`, `TRACTCE`, and the 11-character `GEOID`.

Initial attribute inspection has been completed. Preliminary county-boundary mapping work has also been reported by the geography workstream, although the complete processing and validation deliverables remain pending.

Differences between geographic boundary vintages referenced in Research documentation and the currently acquired 2026 TIGER/Line data must be assessed before tract-level integration.

---

## **3\. Integration Architecture and Strategy**

### **3.1 Proposed Data Integration Workflow**

The proposed integration workflow is:

**Raw Data → Data Validation → Processed Data → Geographic Standardization → Database Integration → Analysis and Visualization**

Each stage has a distinct purpose:

| Stage | Purpose | Expected Output |
| :---- | :---- | :---- |
| Raw Data | Preserve original downloaded files and source metadata | Immutable source datasets |
| Data Validation | Check schema, identifiers, missing values, record integrity, and geographic consistency | Documented QA findings |
| Processed Data | Apply approved cleaning and standardization rules | Reproducible processed datasets |
| Geographic Standardization | Normalize geographic identifiers and establish valid geographic relationships | Consistent geographic keys and mappings |
| Database Integration | Load validated datasets into compatible tables and relationships | Structured analytical database |
| Analysis & Visualization | Produce geographic comparisons and healthcare access indicators | Analytical tables, queries, and BI outputs |

This workflow describes the intended architecture. Its individual stages are at different levels of completion.

Original files must remain unchanged in `data/raw/`, while transformed datasets should be stored separately in `data/processed/`.

### **3.2 County-Level Integration — Baseline**

County-level integration will serve as the initial analytical foundation.

Five-digit County FIPS codes will be used as standardized geographic identifiers where the source fields are verified to represent the same county geography.

The proposed county-level integration process is:

1. Identify and validate the county identifiers in each dataset.  
2. Standardize geographic identifiers as text, preserving leading zeros.  
3. Restrict analytical outputs to Los Angeles, Orange, and Riverside Counties while retaining the original source records.  
4. Determine the appropriate record granularity and counting rules for each dataset.  
5. Create county-level analytical summaries where necessary.  
6. Join compatible county-level outputs through a validated county reference.  
7. Check unmatched records, row counts, and unexpected duplication.

CDC PLACES already provides county-level health indicators.

CDPH facility records can support county-level facility summaries after the relevant facility definitions and counting rules are confirmed.

HRSA shortage metrics require additional attention because designations and geographic components may have one-to-many relationships. County-level HRSA measures should only be produced after their interpretation and aggregation rules are established.

Census data will provide geographic reference information and support consistency checks.

### **3.3 Census Tract-Level Integration — When Feasible**

Tract-level integration will be considered when the available data support reliable geographic matching.

Potential approaches include:

* Using existing 11-character Census tract GEOIDs where they are available and validated.  
* Mapping facility coordinates to census tract boundaries through spatial joins, subject to coordinate reference system and location validation.  
* Mapping HRSA geographic components according to their documented geographic types and identifiers.  
* Evaluating boundary-vintage compatibility before combining geographic datasets from different periods.

CDPH does not currently provide a census tract identifier in the acquired facility file. Therefore, tract-level matching would require an additional geographic processing step.

The project will not assign tract-level values to datasets solely because they contain county identifiers.

Where tract-level matching is not reliable or feasible, county-level integration will remain the supported baseline.

### **3.4 Data Granularity and Join Strategy**

A critical integration requirement is to identify what each source record represents before joining datasets.

| Dataset | Preliminary Record Granularity | Integration Consideration |
| :---- | :---- | :---- |
| CDPH | Facility record | Confirm facility-counting and parent-child rules |
| CDC PLACES | County-level observation in the acquired file | Preserve indicator definitions and reporting periods |
| HRSA | Designation-related record or component, depending on source file | Preserve designation relationships and prevent double counting |
| Census TIGER/Line | Census tract geographic feature in the acquired file | Preserve GEOID and boundary vintage |

Raw facility records and HRSA component records must not be directly joined by County FIPS without considering their relationships.

For example, joining multiple facility records to multiple shortage-area records within the same county can multiply the number of rows and produce misleading counts.

The proposed approach is to retain detailed source tables and create separate, appropriately aggregated analytical outputs for county-level comparisons.

Where a one-to-many relationship is meaningful, the relationship should be preserved through suitable keys or mapping tables rather than eliminated through arbitrary deduplication.

---

## **4\. Dataset Mapping and Standardization**

### **4.1 Preliminary Geographic Mapping**

The following table identifies candidate geographic fields for integration.

| Dataset | Candidate Geographic Identifier | Geographic Level | Proposed Use |
| :---- | :---- | :---- | :---- |
| CDPH | `FIPS_COUNTY_CODE` | County | Facility-to-county mapping and aggregation |
| CDC PLACES | `CountyFIPS` | County | County-level health indicator matching |
| HRSA | Source-specific county FIPS and geographic identifiers | Varies by record and designation type | Validated county or component-level mapping |
| Census TIGER/Line | `GEOID`, `STATEFP`, `COUNTYFP`, `TRACTCE` | Census tract | Geographic reference and potential tract-level matching |

These fields are candidate mapping keys. Their formats, meanings, geographic coverage, and relationship cardinalities must be verified before production use.

### **4.2 Standardization Requirements**

Processed datasets should follow common technical conventions.

**Identifiers and data types**

* Store `FACID`, `CCN`, County FIPS, GEOID, and other relevant identifiers as text.  
* Preserve leading zeros.  
* Avoid treating identifier fields as numerical measurements.  
* Document source-specific identifiers and any standardized equivalents.

**Column naming**

* Use consistent, descriptive column names in processed outputs.  
* Preserve original source field names in mapping documentation.  
* Record renamed fields and transformations.

**Dates and reporting periods**

* Standardize date representations where practical.  
* Preserve source reporting periods, release dates, retrieval dates, and boundary vintages as distinct metadata.  
* Do not assume datasets from different reporting periods are directly comparable without documentation.

**Geographic information**

* Validate County FIPS and GEOID formats.  
* Record the geographic level associated with each dataset.  
* Verify coordinate reference systems before spatial operations.  
* Document unmatched geographic records and boundary limitations.

### **4.3 Processed Data Handoff**

CSV is the proposed handoff format for processed datasets, consistent with the Database & BI workstream's current recommendation.

Each handoff should include:

* The processed CSV file.  
* A description of its record granularity.  
* Column definitions and expected data types.  
* Primary and geographic identifiers.  
* Source and reporting-period metadata.  
* A summary of transformations and QA results.  
* Known limitations or unresolved issues.

The Database & BI Engineer will review compatibility with the preliminary PostgreSQL schema before importing additional datasets.

### **4.4 Database Schema Considerations**

The preliminary PostgreSQL implementation includes:

* `data_sources`  
* `geographic_areas`  
* `healthcare_facilities`  
* `community_health_indicators`  
* `hrsa_shortage_areas`  
* `staging_cdph_facilities`

Only the CDPH staging and main facility tables currently contain source-data records.

The schema will be reviewed as processed dataset structures become clearer.

Particular attention is required for:

* Geographic keys and boundary vintages.  
* CDC PLACES indicator representation.  
* HRSA designation-versus-component relationships.  
* Source metadata and reporting periods.  
* Primary-key and foreign-key compatibility.

Schema changes should be based on verified source structures and integration requirements rather than assumptions about the data.

---

## **5\. Data Validation and Quality Assurance**

The integration process will follow the department's existing **Data Quality Assurance Standards**, currently in draft status.

Validation should be performed at the source, transformation, and integration levels.

### **5.1 Source-Level Validation**

Dataset owners should verify, where applicable:

* Expected columns and key identifiers.  
* Data types and identifier formatting.  
* Missing values in important fields.  
* Duplicate records and repeated identifiers.  
* Geographic coverage and code validity.  
* Source versions, reporting periods, and retrieval metadata.

### **5.2 Transformation-Level Validation**

Processing workflows should:

* Compare record counts before and after significant transformations.  
* Document filtering, aggregation, renaming, and type conversions.  
* Verify that relevant source values are preserved.  
* Investigate unexpected changes in row counts or field values.  
* Retain reproducible scripts or notebooks.

**Repeated identifiers must not be automatically treated as erroneous duplicates.**

For example, repeated HRSA designation identifiers may represent valid component records. Similarly, CDPH facility relationships must be understood before applying counting or filtering rules.

Any deduplication should be supported by evidence that the affected records are unintended duplicates.

### **5.3 Integration-Level Validation**

Before accepting integrated outputs, the team should check:

* Geographic key compatibility.  
* Unmatched and invalid geographic identifiers.  
* Join cardinality and unexpected row multiplication.  
* Record counts before and after joins.  
* County coverage for the target geographic scope.  
* Reporting-period and geographic-vintage consistency.  
* Consistency between analytical summaries and validated source data.

### **5.4 QA Documentation and Escalation**

QA findings should be recorded in the relevant workstream documentation.

Issues affecting multiple workstreams, requiring Research clarification, or threatening downstream integration should be escalated to the Project Lead and recorded in the consolidated Issues & Dependencies Tracker.

Outstanding validation does not automatically require discarding a dataset. The team should document the limitation, determine its impact, and identify an appropriate next action.

---

## **6\. Implementation Plan and Ownership**

The following workstream responsibilities reflect the current project structure. Planned activities remain subject to team availability and confirmation.

| Workstream | Responsible Member | Planned Activities |
| :---- | :---- | :---- |
| Data Acquisition & Ingestion | Lily | Continue HRSA ingestion testing; coordinate with Tirth; maintain source metadata and acquisition documentation |
| CDPH Facilities | Devashree | Confirm availability; complete outstanding source-level cleaning and validation when work resumes |
| CDC PLACES | Nathan | Confirm availability and timing; proceed with cleaning and processing when coverage is established |
| HRSA Shortage Areas | Tirth | Continue processing; document record granularity, identifiers, and geographic limitations |
| Census & Geospatial | Alazijha | Complete outstanding documentation; continue geographic mapping and compatibility assessment |
| Database & BI | Lauren | Review processed-data handoff requirements, schema compatibility, and remaining database QA |
| Exploratory Data Analysis | Truman | Confirm availability and coordinate future analytical requirements |
| Project Coordination | Data Science Project Lead | Maintain integration plan, monitor dependencies, coordinate Research questions, and track workstream readiness |

### **6.1 Implementation Priorities**

**Priority 1 — Establish a consistent integration specification**

* Confirm the county-level baseline.  
* Document geographic keys and source granularity.  
* Establish processed-data handoff requirements.  
* Identify unresolved validation and schema issues.

**Priority 2 — Advance available workstreams**

* Continue CDPH database validation.  
* Continue HRSA processing and schema coordination.  
* Continue Census/geographic preparation.  
* Support CDC PLACES readiness as staffing permits.

**Priority 3 — Prepare for incremental integration testing**

Once validated processed datasets become available:

* Import them into compatible staging or analytical tables.  
* Test geographic identifiers and relationships.  
* Produce preliminary county-level outputs.  
* Compare integrated results with validated source summaries.  
* Record defects and necessary changes.

Tract-level tests will follow only where reliable geographic matching is feasible.

---

## **7\. Expected Deliverables and Next Steps**

### **7.1 Week 2 Planning Deliverables**

The expected planning outputs are:

| Deliverable | Description |
| :---- | :---- |
| Data Integration Plan | Documented integration scope, strategy, and implementation approach |
| Dataset Readiness Matrix | Current acquisition, validation, processing, and integration status |
| Preliminary Integration Mapping | Geographic identifiers, record granularity, and proposed relationships |
| Standardization & Handoff Requirements | Common conventions for processed datasets and database imports |
| Dependencies & Open Questions | Consolidated issues requiring technical or cross-department follow-up |
| Ownership & Next-Step Plan | Workstream responsibilities and prioritized implementation activities |

These are planning deliverables, not claims that all datasets have been fully processed or integrated.

### **7.2 Technical Deliverables Dependent on Workstream Progress**

The following outputs will be pursued as readiness and staffing allow:

* Additional CDPH validation results.  
* Verified HRSA processing and geographic mapping documentation.  
* CDC PLACES processed dataset and QA results.  
* Census geographic processing and compatibility checks.  
* Database schema adjustments and additional data imports.  
* Preliminary county-level integration tests.

### **7.3 Next Steps**

The immediate next steps are to:

1. Review this integration plan with the relevant workstreams.  
2. Confirm outstanding dataset definitions and technical dependencies.  
3. Update the Dataset Readiness Matrix as new work is completed.  
4. Coordinate processed-data handoffs with Database & BI.  
5. Prioritize county-level integration testing once validated datasets are available.  
6. Evaluate tract-level extensions based on geographic compatibility and available resources.

### **7.4 Expected Outcome**

The intended outcome of Week 2 is a clear, actionable integration framework that supports consistent data preparation, reliable geographic matching, and coordinated development across the Data Science Department.

The project will prioritize **county-level integration as its baseline**, while preserving the flexibility to support **tract-level analysis when feasible**.

Progress toward implementation will be evaluated based on verified technical readiness rather than assumed completion.

&nbsp;

&nbsp;