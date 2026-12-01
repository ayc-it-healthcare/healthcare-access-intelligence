"""Run sources from sources.toml with retries, format checks, and a status record for every attempt."""
import argparse
import json
import sys
import time
import zipfile
from datetime import UTC, datetime

import ingest  # download_file, download_arcgis_layer, load_sources, PROJECT_ROOT
import pandas as pd
import requests

STATUS_LOG = ingest.PROJECT_ROOT / "data" / "metadata" / "acquisition_status.jsonl"


def is_retryable(exc):
    """Network trouble and server errors (5xx) are worth retrying. 404s and bad data are not."""
    if isinstance(exc, (requests.ConnectionError, requests.Timeout)):
        return True
    if isinstance(exc, requests.HTTPError) and exc.response is not None:
        return exc.response.status_code >= 500
    return False


def validate_saved(entry, rec):
    """Check that what was saved is the expected kind of file. Raises ValueError if not."""
    path = ingest.PROJECT_ROOT / rec["saved_path"]
    if entry.get("type") == "arcgis":
        if not rec["count_matches"]:
            raise ValueError(f"saved {rec['features_saved']} records, service reported {rec['reported_count']}")
        json.loads((path / rec["pages"][0]["file"]).read_text(encoding="utf-8"))   # first page must parse
        return f"{rec['features_saved']} features in {len(rec['pages'])} pages"

    suffix = path.suffix.lower()
    if suffix == ".zip":
        with zipfile.ZipFile(path) as z:
            bad = z.testzip()
            if bad:
                raise ValueError(f"corrupt zip member: {bad}")
            return f"zip ok, {len(z.namelist())} files"
    if suffix == ".csv":
        with open(path, "rb") as f:
            head = f.read(200).lstrip().lower()
        if head.startswith((b"<!doctype", b"<html")):
            raise ValueError("file is an HTML page, not a CSV")
        df = pd.read_csv(path, dtype=str, nrows=5)
        if df.shape[1] < 2:
            raise ValueError("CSV has fewer than 2 columns")
        return f"csv readable, {df.shape[1]} columns"
    return f"no format check for {suffix}"


def run_one(source_id, entry, max_attempts=3):
    started = datetime.now(UTC).isoformat()
    status, detail, rec, attempts = "failed", "", None, 0

    for attempts in range(1, max_attempts + 1):
        try:
            if entry.get("type") == "arcgis":
                rec = ingest.download_arcgis_layer(entry["url"], source_id)
            else:
                rec = ingest.download_file(entry["url"], source_id, entry.get("filename"))
            if rec is None:
                status, detail = "skipped_exists", "today's folder already exists; raw data left unchanged"
            else:
                status, detail = "success", validate_saved(entry, rec)
            break
        except FileExistsError as exc:
            status, detail = "skipped_exists", str(exc)
            break
        # Deliberately broad: any failure must be recorded in the status log, not hidden.
        except Exception as exc:  # noqa: BLE001
            status, detail = "failed", f"{type(exc).__name__}: {exc}"
            if not is_retryable(exc) or attempts == max_attempts:
                break
            time.sleep(2 ** attempts)       # wait 2 s, then 4 s, before the next attempt

    result = {
        "source_id": source_id,
        "started_utc": started,
        "finished_utc": datetime.now(UTC).isoformat(),
        "status": status,
        "attempts": attempts,
        "detail": detail,
        "saved_path": rec["saved_path"] if rec else None,
    }
    STATUS_LOG.parent.mkdir(parents=True, exist_ok=True)
    with open(STATUS_LOG, "a", encoding="utf-8") as log:
        log.write(json.dumps(result) + "\n")
    return result


def main():
    parser = argparse.ArgumentParser(description="Run sources from sources.toml.")
    parser.add_argument("sources", nargs="*", help="source IDs to run")
    parser.add_argument("--all", action="store_true", help="run every source in sources.toml")
    args = parser.parse_args()

    sources = ingest.load_sources()
    ids = list(sources) if args.all else args.sources
    if not ids:
        sys.exit("Name at least one source, or use --all.")
    unknown = [s for s in ids if s not in sources]
    if unknown:
        sys.exit(f"Unknown source_id: {unknown}. Known: {list(sources)}")

    results = [run_one(s, sources[s]) for s in ids]
    print()
    for r in results:
        print(f"{r['status']:<16}{r['source_id']:<34}{r['detail']}")
    if any(r["status"] == "failed" for r in results):
        sys.exit(1)        # a non-zero exit code means "something failed"


if __name__ == "__main__":
    main()