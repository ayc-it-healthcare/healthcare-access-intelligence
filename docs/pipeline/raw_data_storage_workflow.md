# Raw Data Storage Workflow

Project: Healthcare Access Intelligence Platform, data acquisition (`ayc-data-acquisition`)
Prepared by: Lily Ngoc Bui, Data Acquisition Engineer, Data Science Department, AYC IT Healthcare
Last updated: 2026-11-13

This file explains how original datasets are downloaded, stored, and recorded, so that any teammate can repeat a download and check that a file has not changed.

## Rules

1. Original downloads go in `data/raw/` and are never edited, renamed, or overwritten.
2. Cleaning and transformation happen in separate files under `data/processed/`.
3. Every scripted download is recorded in `data/metadata/download_log.jsonl`.
4. Raw files keep their original file names, as the department README requires. Use the `--filename` option only when the server's name says nothing about the content (for example `rows.csv`).

## Running a download

Activate the virtual environment (see `environment_setup.md`), then run from the project root:

```
python src/ingestion/ingest.py "<url>" <source_id>
```

Usage, as printed by the script:

```
ingest.py [-h] [--filename FILENAME] url source_id
```

- `url`: the direct link to the file.
- `source_id`: a short lowercase name with underscores, such as `cdph_facilities` or `cdc_places`.
- `--filename`: optional name for the saved file.

## What the script does

1. Downloads the file from the URL.
2. Saves it unchanged to `data/raw/<source_id>/<UTC date>/`.
3. Refuses to overwrite a file that already exists. [Confirm by running the same command twice on the same day.]
4. Appends one record to `data/metadata/download_log.jsonl`.

### Download log fields

| Field | Meaning |
| --- | --- |
| `source_id` | Short name of the source |
| `url` | Link that was requested |
| `final_url` | Link after any redirects |
| `retrieved_utc` | Time of download in UTC |
| `http_status` | Server response (200 means success) |
| `content_type` | File type reported by the server |
| `saved_path` | Where the file was saved |
| `size_bytes` | File size in bytes |
| `sha256` | Fingerprint of the file contents |

Example record (CDC PLACES county file, 2025 release):

```
{'source_id': 'cdc_places_scripted',
 'url': 'https://data.cdc.gov/api/views/i46a-9kgh/rows.csv?accessType=DOWNLOAD',
 'final_url': 'https://data.cdc.gov/api/views/i46a-9kgh/rows.csv?accessType=DOWNLOAD',
 'retrieved_utc': '2026-11-13T21:09:19.186157+00:00',
 'http_status': 200,
 'content_type': 'text/csv; charset=utf-8',
 'saved_path': 'data\\raw\\cdc_places_scripted\\2026-11-13\\rows.csv',
 'size_bytes': 4808551,
 'sha256': 'a47cad3a852c5b35a031d548bc6dd4e9b5f7836bb7c851b84382160beafe15ef'}
```

A second scripted download of the same CDC PLACES URL gave the same SHA-256 as the first one, so the source file had not changed between the two downloads.

## Checking a file

To confirm a file matches its log record, compute its SHA-256 hash and compare:

```python
import hashlib
from pathlib import Path

path = Path("data/raw/cdc_places_scripted/2026-11-13/rows.csv")
print(hashlib.sha256(path.read_bytes()).hexdigest())
```

Two files with the same hash have identical contents. Two files with different hashes can still hold the same data in different formatting. For example, a manual CDC PLACES download and a scripted download had different hashes, but 165 of 167 columns were identical, and the two population columns held the same numbers (the manual file wrote them with thousands separators, like `60,342`).

## Manual downloads

Files downloaded by hand from a website are not recorded by the script. For each one:

1. Save it in its own folder under `data/raw/` and do not edit it.
2. Compute its SHA-256 hash as shown above.
3. Record the download date and the hash in the source inventory.

## Zip files

Keep zip files unextracted in `data/raw/`. To read their contents, extract a copy into a working folder under `data/processed/`. Python's `zipfile` module can also list a zip's contents without extracting it.

## Loading raw files in pandas

Read identifier columns as text so leading zeros are kept (for example the California county code `06037`):

```python
import pandas as pd
df = pd.read_csv(path, dtype=str)
```

Convert numeric columns deliberately after loading.