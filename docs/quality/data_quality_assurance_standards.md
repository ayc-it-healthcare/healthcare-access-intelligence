# **Data Quality Assurance Standards**

**AYC IT Healthcare \| Data Science Department**

**Project:** Healthcare Access Intelligence Platform  
**Status:** Draft — Pending Review

## **Purpose & Scope**

This document establishes minimum data quality assurance (QA) standards for the Healthcare Access Intelligence Platform.

The standards apply to the CDPH, CDC PLACES, HRSA, and Census TIGER/Line datasets, covering data ingestion, cleaning, geospatial processing, and database integration.

The objective is to ensure data quality, consistency, traceability, and reproducibility across different workstreams.

These standards complement the existing Technical Documentation Standards and will be implemented progressively as datasets become available and processing workflows develop.

## **1\. Minimum Data Validation Requirements**

Each dataset owner should perform and document the following checks, where applicable.

### **1.1 Schema Validation**

* Verify the presence of expected columns and key identifiers.  
* Check data types and identify unexpected or inconsistent values.  
* Identify schema drift, missing columns, and mismatches between datasets or versions.  
* Document significant schema changes and any standardization performed.  
* Verify that key identifiers (e.g., FACID, CCN, FIPS, and GEOID) are stored as text and preserve leading zeros where applicable.  
* Check that processed datasets follow documented column naming conventions and expected data types before database integration.

### **1.2 Missing Values & Duplicate Records**

* Identify missing values in key fields and report their counts or percentages.  
* Check for duplicate records and repeated identifiers.  
* Distinguish unintended duplicates from valid multiple records.  
* Document how missing values and duplicates are handled, including any assumptions or limitations.

### **1.3 Geographic Consistency**

* Verify geographic identifiers, including FIPS codes and GEOIDs, where applicable.  
* Confirm geographic coverage and aggregation levels.  
* Check coordinate reference systems (CRS) for spatial datasets.  
* Validate geographic joins and identify unmatched records.  
* Document limitations when integrating datasets with different geographic units.  
* Verify that geographic identifiers follow consistent formats and correspond to the documented geographic levels (e.g., county or census tract).  
* Identify and document geographic mismatches that may affect joins or database integration.

### **1.4 Data Integrity & Consistency**

* Compare record counts before and after major processing steps.  
* Verify that key fields and relevant values are preserved or transformed as intended.  
* Check reporting periods and dataset versions when combining data sources.  
* Investigate and document unexpected changes resulting from filtering, merging, or aggregation.  
* Verify that dataset versions and reporting periods are documented and consistent with the intended analysis.  
* Check for unexpected changes in record counts or field values during data processing and database integration.

Validation requirements should be adapted to the characteristics of each dataset. Identified issues do not necessarily require record removal, but should be assessed and documented appropriately.

## **2\. Raw & Processed Data Separation**

To maintain data integrity and reproducibility:

* Preserve original datasets in `data/raw/` without modification.  
* Store cleaned and transformed datasets in `data/processed/`.  
* Do not overwrite original source files.  
* Maintain reproducible processing scripts or notebooks.  
* Document significant transformations and reference the corresponding input and output files.

The shared directory structure and documentation conventions defined in `00_README.md` and the Technical Documentation Standards should continue to be followed.

## **3\. QA Results & Issue Reporting**

Dataset owners should document relevant QA findings in their existing technical documentation, processing scripts, or Jupyter Notebooks.

QA documentation should include, where applicable:

* Validation checks performed and their results.  
* Significant missing-value, duplicate, or schema issues.  
* Geographic or temporal inconsistencies.  
* Corrective actions and remaining limitations.  
* Outstanding questions or dependencies.

Routine issues that can be resolved within an individual workstream may remain in the corresponding technical documentation.

Issues should be reported to the Project Lead and recorded in the consolidated Issues & Dependencies Tracker when they:

* Affect multiple workstreams or downstream data integration.  
* Require coordination with other team members or the Research Department.  
* Remain unresolved and may affect project deliverables.  
* Introduce significant uncertainty about data quality or interpretation.

The tracker will be used to monitor unresolved issues, temporary solutions, and resolution status.

## **4\. Related Documentation**

* [`00_README.md`](https://docs.google.com/document/u/0/d/1rJ9GLZSONpcFnHqA1uCLJARlNKsChmyq/edit)— Shared project organization and directory conventions.  
* [`technical_documentation_standards.md`](https://docs.google.com/document/u/0/d/1Nvu8M0Qw5lcb_ke74TyBnO5QIfsn1nG_/edit)— Documentation requirements for data sources, transformations, and technical decisions.  
* [`technical_architecture_v02.md`](https://docs.google.com/document/u/0/d/1_e9zBF6wr0hwzDbbv1cZqVGgU9vsqJHU/edit)— Technical architecture and module interfaces.  
* Issues & Dependencies Tracker — Consolidated tracking of unresolved technical issues and cross-team dependencies.

These QA standards should be reviewed and updated as data processing and integration requirements become clearer.

&nbsp;