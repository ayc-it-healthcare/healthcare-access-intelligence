"""Compare the two most recent downloads of a source and record what changed.

Usage:
    python src/ingestion/compare_versions.py hrsa_health_center_sites
    python src/ingestion/compare_versions.py --all

Each comparison is appended to data/metadata/structure_changes.jsonl, including comparisons
that found no change, so the file doubles as a source structure change log.
Nothing under data/raw/ is ever modified. This script only reads.
"""
import argparse
import json
import struct
import zipfile
from datetime import UTC, datetime

import ingest  # PROJECT_ROOT, LOG_FILE
import pandas as pd

CHANGE_LOG = ingest.PROJECT_ROOT / "data" / "metadata" / "structure_changes.jsonl"


def read_log():
    with open(ingest.LOG_FILE, encoding="utf-8") as f:
        return [json.loads(line) for line in f if line.strip()]


def distinct_versions(records, source_id):
    """Log records for a source, one per distinct saved_path, oldest first."""
    seen, versions = set(), []
    for rec in records:
        if rec["source_id"] != source_id or rec["saved_path"] in seen:
            continue
        seen.add(rec["saved_path"])
        versions.append(rec)
    return versions


def exists_on_disk(rec):
    return (ingest.PROJECT_ROOT / rec["saved_path"]).exists()


def dbf_summary(zip_path, member):
    """Record count and field names from a .dbf header inside a zip."""
    with zipfile.ZipFile(zip_path) as z, z.open(member) as f:
        header = f.read(32)
        n_records = struct.unpack("<I", header[4:8])[0]
        fields = []
        while True:
            d = f.read(32)
            if not d or d[0] == 0x0D:
                break
            fields.append(d[:11].split(b"\x00")[0].decode("ascii", "replace"))
    return n_records, fields


def describe(rec):
    """Return {'rows': int or None, 'columns': list} for a saved version."""
    path = ingest.PROJECT_ROOT / rec["saved_path"]
    if "pages" in rec:  # ArcGIS service saved as JSON pages
        first = json.loads((path / rec["pages"][0]["file"]).read_text(encoding="utf-8"))
        attrs = first["features"][0]["attributes"] if first.get("features") else {}
        return {"rows": rec["features_saved"], "columns": list(attrs)}
    if path.suffix.lower() == ".csv":
        df = pd.read_csv(path, dtype=str)
        return {"rows": len(df), "columns": list(df.columns)}
    if path.suffix.lower() == ".zip":
        with zipfile.ZipFile(path) as z:
            dbfs = [n for n in z.namelist() if n.lower().endswith(".dbf")]
        if dbfs:
            rows, cols = dbf_summary(path, dbfs[0])
            return {"rows": rows, "columns": cols}
    return {"rows": None, "columns": []}


def identical(old, new):
    if "pages" in old and "pages" in new:
        return [p["sha256"] for p in old["pages"]] == [p["sha256"] for p in new["pages"]]
    return old.get("sha256") is not None and old.get("sha256") == new.get("sha256")


def compare(source_id, old, new):
    a, b = describe(old), describe(new)
    added = [c for c in b["columns"] if c not in a["columns"]]
    removed = [c for c in a["columns"] if c not in b["columns"]]
    same_set = not added and not removed
    result = {
        "source_id": source_id,
        "compared_utc": datetime.now(UTC).isoformat(),
        "old_retrieved_utc": old["retrieved_utc"],
        "new_retrieved_utc": new["retrieved_utc"],
        "old_path": old["saved_path"],
        "new_path": new["saved_path"],
        "identical_content": identical(old, new),
        "old_rows": a["rows"],
        "new_rows": b["rows"],
        "row_change": (b["rows"] - a["rows"]) if None not in (a["rows"], b["rows"]) else None,
        "columns_added": added,
        "columns_removed": removed,
        "column_order_changed": same_set and a["columns"] != b["columns"],
    }
    changed = (
        not result["identical_content"]
        or bool(added or removed)
        or result["row_change"] not in (0, None)
        or result["column_order_changed"]
    )
    result["status"] = "changed" if changed else "unchanged"
    return result


def main():
    parser = argparse.ArgumentParser(description="Compare the two latest versions of a source.")
    parser.add_argument("sources", nargs="*")
    parser.add_argument("--all", action="store_true")
    args = parser.parse_args()

    records = read_log()
    ids = sorted({r["source_id"] for r in records}) if args.all else args.sources
    if not ids:
        raise SystemExit("Name at least one source, or use --all.")

    failed = False
    for sid in ids:
        versions = distinct_versions(records, sid)
        if not versions:
            print(f"{'ERROR':<12}{sid}: no log records")
            failed = True
            continue
        if not exists_on_disk(versions[-1]):
            # the newest download must be on disk; otherwise the pipeline state is wrong
            print(f"{'ERROR':<12}{sid}: newest logged file is missing: {versions[-1]['saved_path']}")
            failed = True
            continue
        present = [v for v in versions if exists_on_disk(v)]
        missing = [v["saved_path"] for v in versions if not exists_on_disk(v)]
        note = f" (note: {len(missing)} older log record(s) point to missing files: {missing})" if missing else ""
        if len(present) < 2:
            print(f"{'baseline':<12}{sid}: only one version on disk, nothing to compare{note}")
            continue
        try:
            result = compare(sid, present[-2], present[-1])
        except (FileNotFoundError, zipfile.BadZipFile, json.JSONDecodeError, KeyError) as exc:
            print(f"{'ERROR':<12}{sid}: could not compare ({type(exc).__name__}: {exc})")
            failed = True
            continue
        result["older_log_records_missing"] = missing
        CHANGE_LOG.parent.mkdir(parents=True, exist_ok=True)
        with open(CHANGE_LOG, "a", encoding="utf-8") as log:
            log.write(json.dumps(result) + "\n")
        print(f"{result['status']:<12}{sid}: rows {result['old_rows']} -> {result['new_rows']}"
              f" | columns added {result['columns_added']} removed {result['columns_removed']}"
              f" | identical content: {result['identical_content']}{note}")

    if failed:
        raise SystemExit(1)  # a comparison that could not run is reported, never skipped


if __name__ == "__main__":
    main()