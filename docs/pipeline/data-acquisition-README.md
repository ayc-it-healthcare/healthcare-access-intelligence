# **AYC Data Acquisition (Week 2\)**

Reusable Python workflow for downloading the platform's public datasets (CDPH, CDC PLACES, HRSA, and U.S. Census TIGER/Line), keeping the original files unchanged, and recording where each file came from.

This workflow only acquires and records data. It does not interpret or redefine any research variable.

## **Folder layout**

```
ayc-data-acquisition/
  src/ingestion/
    ingest.py          download script
    sources.toml       list of sources (URL, file name, type)
  data/
    raw/<source_id>/<UTC date>/   original files, never edited
    metadata/download_log.jsonl   one line per download
  notebooks/           validation work
  requirements.txt     pinned package versions
```

Dates in folder names and in the log are **UTC**. Late evening in Pacific time can fall on the next UTC date.

## **Setup**

1. Python 3.11 or newer (the script reads `sources.toml` with the built-in `tomllib`).  
2. From the project root, create and activate a virtual environment:

```
python -m venv .venv
.venv\Scripts\activate
```

3. Install the packages listed in `requirements.txt` (includes `requests` for downloads, `pandas` and Jupyter for validation notebooks, and `pytest`):

```
pip install -r requirements.txt
```

Run every command below from the project root with the environment active.

## **How to rerun each source**

```
python src/ingestion/ingest.py cdph_facilities
python src/ingestion/ingest.py cdc_places_scripted
python src/ingestion/ingest.py census_tiger_county_2026
python src/ingestion/ingest.py census_tiger_tract_2026_ca
python src/ingestion/ingest.py hrsa_health_center_sites
python src/ingestion/ingest.py hrsa_hpsa_primary_care
python src/ingestion/ingest.py hrsa_hpsa_dental
python src/ingestion/ingest.py hrsa_hpsa_mental_health
python src/ingestion/ingest.py hrsa_muap
python src/ingestion/ingest.py cdc_places_tract
python src/ingestion/ingest.py hrsa_hpsa_primary_care_details
python src/ingestion/ingest.py hrsa_hpsa_dental_details
python src/ingestion/ingest.py hrsa_muap_details
```

| Source ID | What it downloads | Type | Notes |
| ----- | ----- | ----- | ----- |
| `cdph_facilities` | CDPH health facility locations (CSV) | Direct file | The stable data.chhs.ca.gov URL redirects to a temporary signed link that expires after 24 hours. The script requests the stable URL, so reruns do not depend on the signed link. The signed link is logged as `final_url`. |
| `cdc_places_scripted` | CDC PLACES county-level file (CSV) | Direct file | The link always points to the current version, so a new CDC release replaces the data behind it. Compare hashes between runs to detect a change. |
| `census_tiger_county_2026` | TIGER/Line 2026 U.S. counties (zip) | Direct file | Retrieved 2026-11-23 twice (83,378,454 bytes) with identical hashes. |
| `census_tiger_tract_2026_ca` | TIGER/Line 2026 California census tracts (zip) | Direct file | Downloaded 2026-11-13, 2026-11-19, and 2026-11-20 with identical hashes. Kept alongside the county file (county-level is the baseline, tract-level where feasible). |
| `hrsa_health_center_sites` | HRSA health center service delivery and look-alike sites (CSV) | Direct file | The last column has an empty header and no values. This is recorded, not fixed. |
| `hrsa_hpsa_primary_care` | HRSA primary care shortage area polygons (shapefile zip, includes Data Dictionary.xlsx) | Direct file | About 155 MB. |
| `hrsa_hpsa_dental` | HRSA dental shortage area polygons (shapefile zip, includes Data Dictionary.xlsx) | Direct file | About 130 MB. |
| `hrsa_hpsa_mental_health` | HRSA mental health shortage areas (ArcGIS service) | ArcGIS query, paged JSON | Live service. Saved as `page_0001.json`, `page_0002.json`, and so on, exactly as returned. |
| `hrsa_muap` | HRSA medically underserved areas/populations (ArcGIS service) | ArcGIS query, paged JSON | Live service. About 306 MB across 5 pages. |
| `cdc_places_tract` | CDC PLACES tract-level GIS-friendly file, national (CSV) | Direct file | Dataset ID yjkw-uj5s. California tract IDs were compared with the TIGER tract list (issue I-04). |
| `hrsa_hpsa_primary_care_details` | HRSA primary care HPSA details table (CSV) | Direct file | Downloaded for issue N-17 (duplicate rows). Not in the five-dataset registry list. |
| `hrsa_hpsa_dental_details` | HRSA dental HPSA details table (CSV) | Direct file | Downloaded for issue N-17. Not in the five-dataset registry list. |
| `hrsa_muap_details` | HRSA MUA/P details table (CSV) | Direct file | Downloaded for issue N-17. Not in the five-dataset registry list. |

## **What a run does**

**Direct files:** saves the file unchanged to `data/raw/<source_id>/<UTC date>/` and appends one line to `data/metadata/download_log.jsonl` with: source ID, URL, final URL after redirects, retrieval time (UTC), HTTP status, content type, saved path, file size in bytes, and SHA-256 hash.

**ArcGIS services:** reads the layer description, asks for the record count, then downloads one page at a time (using the service's own page size, ordered by object ID) into a temporary `.part` folder. The folder is renamed only after every page is saved, so a failed run leaves nothing half-finished in `data/raw/`. The log line records the reported count, the number of records saved, whether they match (`count_matches`), the page size, and a SHA-256 hash for each page.

## **Rerun safety**

* Raw files are never overwritten. If a file or folder for today's UTC date already exists, the script does not download again.  
  * Direct file sources stop with `FileExistsError: ... already exists; raw files are never overwritten.` and leave the existing file unchanged (tested 2026-11-20 UTC with `census_tiger_tract_2026_ca`).  
  * ArcGIS sources print `Skipped ... already exists` and exit normally.  
* A rerun on a new UTC date saves to a new dated folder, so older versions stay in place.  
* To compare versions, compare the `sha256` values for the same `source_id` in `download_log.jsonl`. The same hash means the file did not change. It does not show that the content is correct.  
* The two ArcGIS sources are live services with no fixed version. A later download may return different records. Retrieval time, reported record count, and page hashes are the traceability record.

  ## **Check a download**

Zip files (TIGER and the HRSA shapefiles):

```
python -m zipfile -t data\raw\hrsa_hpsa_dental\<UTC date>\HPSA_PLYDH_SHP.zip
```

It finishes with "Done testing" if the zip is intact.

ArcGIS sources: check that `count_matches` is `True` in the printed record and in the last log line for that source.

## **Sources that cannot be automated**

None of the sources above needs a manual download. All download with the commands above and no login. One file is outside this workflow for now: the CDC PLACES county long-format file was downloaded by hand on 2026-11-23 and is not yet part of the scripted workflow. \[Update this section when that is resolved.\]

## **Add a new source**

Add an entry to `src/ingestion/sources.toml`. A direct file needs a `url` and an optional `filename`. An ArcGIS layer needs `type = "arcgis"` and the layer's `/query` URL.

```
[my_new_source]
url = "https://example.org/data/file.csv"
filename = "file.csv"
```

Then run `python src/ingestion/ingest.py my_new_source`.

## **Troubleshooting**

| What you see | What to check |
| ----- | ----- |
| `Unknown source_id` | The name is misspelled or missing from `sources.toml`. The error lists the valid names. |
| `HTTPError 404` | The source moved. Find the current link on the source's download page and update `sources.toml`. |
| `HTTPError 403` | The server refused the request. Record the date and the exact error in the report. |
| Files appear under `src\data\` | `PROJECT_ROOT` in `ingest.py` must be `Path(__file__).resolve().parents[2]`. |
| An ArcGIS run prints an `error` message | ArcGIS can report errors inside a normal response. Record the exact text. |

## **Known limits**

* HRSA publication dates and official dataset titles are not yet confirmed. See the metadata registry.  
* The shapefile geometry and attribute tables have not been read in this workflow. \[Update after the attribute check.\]  
* Field definitions come from each source's own documentation. This project does not rewrite them.

  ## **Related files**

* Metadata registry: `AYC_Week2_Metadata_Registry_Lily.xlsx`  
* Import and validation report: Week 2 Import and Validation Report (shared Drive)  
* Download log: `data/metadata/download_log.jsonl`  
- 