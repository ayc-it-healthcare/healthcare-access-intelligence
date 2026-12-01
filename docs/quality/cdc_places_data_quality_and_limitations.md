# **CDC PLACES – Data Quality and Limitations Report**

## **1\. Dataset Overview**

The objective of this task was to clean, standardize, and validate the CDC PLACES county-level dataset to support downstream geographic matching, data integration, and healthcare accessibility analysis.

| Metric | Full County Dataset | Target County Dataset |
| :---- | :---- | :---- |
| Total records | 229,218 | 240 |
| Total columns | 26 | 26 |
| Unique counties and county equivalents | 3,144 | 3 |
| Unique health indicators | 40 | 40 |
| Missing health estimates | 66 | 0 |
| Reference years | 2022–2023 | 2022–2023 |

## **2\. Data Cleaning and Processing**

The following data cleaning and standardization procedures were completed:

| Data Issue or Requirement | Processing Method |
| :---- | :---- |
| Mixed geographic levels | Separated national-level records from county-level records |
| Geographic identifier formatting | Created standardized five-digit CountyFIPS strings to preserve leading zeros |
| Population field formatting | Converted population fields to numerical data types |
| Geographic coordinate formatting | Extracted Longitude and Latitude from the Geolocation field |
| Missing health estimates | Created the IsEstimateMissing flag and retained original missing values |
| Dataset organization | Reorganized fields while maintaining the long-format structure |
| CSV data type consistency | Verified exported dataset structures and key field formats |

The original data and relevant source information were preserved to ensure traceability and reproducibility.

## **3\. Missing Data Analysis**

The full county-level dataset contains 66 records with missing health estimates, representing approximately 0.03% of all records.

| Metric | Result |
| :---- | :---- |
| Total records | 229,218 |
| Available estimates | 229,152 |
| Missing estimates | 66 |
| Estimate completeness rate | 99.97% |

All missing estimates correspond to the following source footnote:

*Estimates suppressed for population less than 50\.*

Validation confirmed that all missing estimates had corresponding suppression footnotes and that no suppressed records contained available estimates.

These missing values represent source-level data suppression rather than processing errors.

**Processing decision:** Missing estimates and their corresponding footnotes were retained without imputation to preserve data integrity.

No missing health estimates were identified in the three target counties.

## **4\. Data Quality Validation**

The following validation checks were performed on the processed datasets:

| Validation Check | Issues Detected | Status |
| :---- | :---- | :---- |
| Exact duplicate records | 0 | Passed |
| Duplicate composite keys | 0 | Passed |
| Missing key values | 0 | Passed |
| Invalid FIPS formats | 0 | Passed |
| Missing geographic coordinates | 0 | Passed |
| Invalid geographic coordinates | 0 | Passed |
| Inconsistent geographic information | 0 | Passed |
| Inconsistent population information within county-year groups | 0 | Passed |
| Incomplete prevalence types within existing indicator groups | 0 | Passed |
| Missing estimates without suppression footnotes | 0 | Passed |
| Suppressed records with available estimates | 0 | Passed |
| CSV export structure and FIPS format issues | 0 | Passed |

The following composite key was validated for record-level uniqueness:

`CountyFIPS + Year + MeasureId + DataValueTypeID`

All internal data quality checks listed above were successfully passed.

## **5\. Known Limitations**

### **5.1 Model-Based Health Estimates**

CDC PLACES provides model-based population health estimates rather than direct individual-level observations. Estimates should be interpreted alongside their confidence intervals to account for statistical uncertainty.

### **5.2 Uneven Indicator Coverage**

Indicator availability varies across counties, with counties containing 5, 33, or 40 indicators. Nationwide comparisons should account for these coverage differences.

Unavailable indicators should not be interpreted as zero prevalence. The underlying reasons for geographic coverage differences require further confirmation against official CDC documentation.

### **5.3 Temporal Coverage**

Different indicators correspond to reference years of 2022 or 2023\. The dataset does not represent a complete two-year panel and should not be used directly for year-over-year trend analysis.

### **5.4 Data Suppression**

The 66 suppressed health estimates remain missing due to population-related restrictions. These values should not be replaced with zero or arbitrary imputed values.

### **5.5 Prevalence Types**

The dataset contains both crude and age-adjusted prevalence estimates. These estimate types serve different analytical purposes and should not be treated as interchangeable.

### **5.6 Geographic Granularity**

The dataset provides county-level estimates. These estimates should not be directly interpreted as ZIP code-level, census tract-level, or individual-level health outcomes.

### **5.7 Population Data Duplication**

Population values are repeated across health indicator records. Appropriate geographic and temporal deduplication is required before calculating population totals.

### **5.8 External Data Validation**

Internal data quality and geographic consistency checks have been completed. However, external county boundary matching and cross-dataset compatibility validation have not yet been performed.

## **6\. Conclusion**

The CDC PLACES county-level dataset has successfully undergone data cleaning, standardization, and internal quality validation.

The 66 suppressed estimates in the full dataset have been appropriately retained and documented. All three target counties contain the complete set of 40 health indicators with no missing estimates.

The processed datasets are prepared for downstream geographic matching, cross-dataset integration, and healthcare accessibility analysis, subject to external validation.

**Final Status: Data Cleaning and Internal Validation Completed — Ready for Downstream Integration.**

&nbsp;