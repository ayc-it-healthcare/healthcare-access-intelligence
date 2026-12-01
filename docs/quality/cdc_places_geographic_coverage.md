# **CDC PLACES – Geographic Identifier and Coverage Summary**

## **1\. Overview**

The processed CDC PLACES dataset contains county-level health indicator estimates across the United States, with reference years of 2022 and 2023\. The processed dataset retains standardized geographic identifiers, geographic coordinates, population information, and health indicators to support downstream geographic matching, spatial analysis, and healthcare accessibility assessment.

Two processed datasets have been prepared (can be found under data/processed):

* `places_county_cleaned.csv`: Full county-level dataset.  
* `places_target_counties.csv`: Subset containing the three target counties in California.

## **2\. Geographic Identifiers**

The following geographic fields are retained in the processed datasets.

| Field | Description | Intended Use |
| :---- | :---- | :---- |
| CountyFIPS | Standardized five-digit county FIPS code | Primary geographic join key |
| StateAbbr | Two-letter state abbreviation | State-level filtering and grouping |
| StateDesc | Full state or district name | Geographic labeling |
| LocationName | County or county-equivalent name | Geographic identification and display |
| LocationID | Original geographic identifier provided by CDC | Source data reference |
| Longitude | Longitude of the county representative point | Spatial visualization and validation |
| Latitude | Latitude of the county representative point | Spatial visualization and validation |
| Geolocation | Original geographic point in WKT format | Geographic reference |

### **Geographic Standardization**

* CountyFIPS was standardized as a five-digit string to preserve leading zeros.  
* Longitude and Latitude were extracted from the original Geolocation field.  
* Original geographic identifiers and location names were retained for traceability.  
* CountyFIPS is recommended as the primary identifier for matching with external county-level datasets.

County names are not nationally unique and should not be used independently as geographic join keys.

## **3\. National Geographic Coverage**

The full processed dataset contains the following geographic and indicator coverage:

| Metric | Value |
| :---- | :---- |
| Total records | 229,218 |
| Total columns | 26 |
| Unique counties and county equivalents | 3,144 |
| States and federal districts | 51 |
| Unique health indicators | 40 |
| Indicator reference years | 2022 and 2023 |
| Missing geographic key values | 0 |
| Invalid FIPS codes detected | 0 |

### **Indicator Coverage by County**

Indicator availability varies across counties and states.

| Available Indicators per County | Number of Counties | Percentage |
| :---- | :---- | :---- |
| 40 indicators | 2,299 | 73.12% |
| 33 indicators | 658 | 20.93% |
| 5 indicators | 187 | 5.95% |
| **Total** | **3,144** | **100%** |

Counties with 33 indicators lack the following seven indicators:

* EMOTIONSPT  
* FOODINSECU  
* FOODSTAMP  
* HOUSINSECU  
* LACKTRPT  
* LONELINESS  
* SHUTUTILITY

Counties with only five indicators are located in Kentucky and Pennsylvania. Their available indicators are COLON\_SCREEN, DENTAL, MAMMOUSE, SLEEP, and TEETHLOST, with a reference year of 2022\.

These differences represent variations in indicator availability within the source dataset rather than missing values introduced during data processing.

## **4\. Target County Coverage**

A separate dataset was created for the three target counties in California.

| County | State | CountyFIPS | Records | Unique Indicators | Missing Estimates |
| :---- | :---- | :---- | :---- | :---- | :---- |
| Los Angeles | CA | 06037 | 80 | 40 | 0 |
| Orange | CA | 06059 | 80 | 40 | 0 |
| Riverside | CA | 06065 | 80 | 40 | 0 |
| **Total** |  |  | **240** | **40** | **0** |

All three target counties have complete coverage of the 40 indicators and contain both crude prevalence and age-adjusted prevalence estimates.

The target county dataset contains 240 records and 26 columns, with no missing estimates, invalid FIPS codes, missing key values, or duplicate composite keys.

## **5\. Geographic Matching Readiness**

The processed datasets are prepared for downstream county-level geographic matching.

The following geographic validation checks have been completed:

* Standardization of county FIPS codes.  
* Validation of geographic identifier formats.  
* Verification of missing geographic key values.  
* Extraction of longitude and latitude.  
* Verification of target county coverage.  
* Verification of exported dataset structure and preservation of leading zeros in FIPS codes.

CountyFIPS should be used to match the processed CDC PLACES datasets with external county boundary files and other county-level datasets.

The recommended geographic relationship is a many-to-one join between the health indicator records and a county geographic reference table containing one record per CountyFIPS.

## **6\. Geographic Considerations and Limitations**

* Geographic coverage is not uniform across all health indicators.  
* Indicator reference years vary between 2022 and 2023\. These years should not be interpreted as two complete annual observations for every indicator.  
* Geographic coordinates represent county-level reference points rather than county boundary polygons or healthcare facility locations.  
* County boundary definitions and geographic reference vintages should be checked before integrating external geographic datasets.  
* County-level population values are repeated across indicator records and should not be directly summed without appropriate deduplication.  
* County-level health estimates should not be interpreted as ZIP code-level or census tract-level estimates without an appropriate geographic methodology.

## **7\. Conclusion**

The CDC PLACES county-level datasets have been geographically standardized and validated for downstream county-level integration.

The three target counties have complete indicator coverage and no missing estimates. The processed datasets are ready for county-level geographic matching using the standardized CountyFIPS field.

Actual boundary matching and external geographic compatibility validation will be completed during the downstream geographic integration stage.

&nbsp;