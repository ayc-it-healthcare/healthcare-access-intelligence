import argparse
import hashlib
import json
import shutil
import tomllib
from datetime import UTC, datetime
from pathlib import Path
from urllib.parse import urlparse

import requests

PROJECT_ROOT = Path(__file__).resolve().parents[2]
RAW_DIR = PROJECT_ROOT / "data" / "raw"
LOG_FILE = PROJECT_ROOT / "data" / "metadata" / "download_log.jsonl"
SOURCES_FILE = Path(__file__).resolve().parent / "sources.toml"


def load_sources():
    with open(SOURCES_FILE, "rb") as f:   # tomllib needs binary mode
        return tomllib.load(f)
    
def download_file(url, source_id, filename=None):
    now = datetime.now(UTC)
    if filename is None:
        filename = Path(urlparse(url).path).name or "download"

    dest_dir = RAW_DIR / source_id / now.strftime("%Y-%m-%d")
    dest_dir.mkdir(parents=True, exist_ok=True)
    dest = dest_dir / filename
    if dest.exists():
        raise FileExistsError(f"{dest} already exists; raw files are never overwritten.")

    temp = dest.with_name(dest.name + ".part")
    sha256 = hashlib.sha256()
    size = 0
    try:
        with requests.get(url, stream=True, timeout=60) as response:
            response.raise_for_status()
            with open(temp, "wb") as f:
                for chunk in response.iter_content(chunk_size=1024 * 1024):
                    f.write(chunk)
                    sha256.update(chunk)
                    size += len(chunk)
            record = {
                "source_id": source_id,
                "url": url,
                "final_url": response.url,
                "retrieved_utc": now.isoformat(),
                "http_status": response.status_code,
                "content_type": response.headers.get("Content-Type"),
                "last_modified": response.headers.get("Last-Modified"),
                "etag": response.headers.get("ETag"),
                "saved_path": str(dest.relative_to(PROJECT_ROOT)),
                "size_bytes": size,
                "sha256": sha256.hexdigest(),
            }
        temp.rename(dest)            # the file gets its real name only when complete
    except Exception:
        temp.unlink(missing_ok=True)  # remove any partial file
        try:
            dest_dir.rmdir()           # remove the dated folder only if it is empty
        except OSError:
            pass
        raise

    LOG_FILE.parent.mkdir(parents=True, exist_ok=True)
    with open(LOG_FILE, "a", encoding="utf-8") as log:
        log.write(json.dumps(record) + "\n")
    return record

def _get_json(url, params):
    response = requests.get(url, params=params, timeout=120)
    response.raise_for_status()
    data = response.json()
    if "error" in data:          # ArcGIS reports errors inside a 200 response
        raise RuntimeError(f"ArcGIS error from {url}: {data['error']}")
    return data, response


def download_arcgis_layer(query_url, source_id):
    """Save every page of an ArcGIS layer query, unchanged, in a dated folder."""
    now = datetime.now(UTC)
    layer_url = query_url.rsplit("/query", 1)[0]
    dest_dir = RAW_DIR / source_id / now.strftime("%Y-%m-%d")
    if dest_dir.exists():
        print(f"Skipped {source_id}: {dest_dir} already exists (raw files are never overwritten).")
        return None

    tmp_dir = dest_dir.with_name(dest_dir.name + ".part")
    shutil.rmtree(tmp_dir, ignore_errors=True)   # clear leftovers from a failed run
    tmp_dir.mkdir(parents=True)
    try:
        meta, _ = _get_json(layer_url, {"f": "json"})
        oid_field = next((f["name"] for f in meta.get("fields", [])
                          if f.get("type") == "esriFieldTypeOID"), None)
        page_size = meta.get("maxRecordCount", 1000)
        count_data, _ = _get_json(query_url, {"where": "1=1", "returnCountOnly": "true", "f": "json"})
        total = count_data["count"]

        pages, saved, offset = [], 0, 0
        while offset < total:
            params = {"where": "1=1", "outFields": "*", "returnGeometry": "true",
                      "f": "json", "resultOffset": offset, "resultRecordCount": page_size}
            if oid_field:
                params["orderByFields"] = oid_field   # keeps paging order stable
            payload, response = _get_json(query_url, params)
            n = len(payload.get("features", []))
            if n == 0:
                break
            name = f"page_{len(pages) + 1:04d}.json"
            (tmp_dir / name).write_bytes(response.content)
            pages.append({"file": name, "features": n,
                          "size_bytes": len(response.content),
                          "sha256": hashlib.sha256(response.content).hexdigest()})
            saved += n
            offset += n

        record = {
            "source_id": source_id,
            "url": query_url,
            "retrieved_utc": now.isoformat(),
            "layer_name": meta.get("name"),
            "reported_count": total,
            "features_saved": saved,
            "count_matches": saved == total,
            "page_size": page_size,
            "order_by": oid_field,
            "saved_path": str(dest_dir.relative_to(PROJECT_ROOT)),
            "pages": pages,
            "http_status": response.status_code,  
            "content_type": response.headers.get("Content-Type"),
            "service_last_edit": meta.get("editingInfo", {}).get("lastEditDate"),
        }
        tmp_dir.rename(dest_dir)
    except Exception:
        shutil.rmtree(tmp_dir, ignore_errors=True)
        raise

    LOG_FILE.parent.mkdir(parents=True, exist_ok=True)
    with open(LOG_FILE, "a", encoding="utf-8") as log:
        log.write(json.dumps(record) + "\n")
    return record

if __name__ == "__main__":
    sources = load_sources()
    parser = argparse.ArgumentParser(description="Download a raw source file.")
    parser.add_argument("source_id", help="a name from sources.toml")
    parser.add_argument("--url", help="override the URL from sources.toml")
    parser.add_argument("--filename", help="override the saved file name")
    args = parser.parse_args()

    if args.source_id not in sources:
        parser.error(f"Unknown source_id '{args.source_id}'. Known: {', '.join(sources)}")

    entry = sources[args.source_id]
    url = args.url or entry["url"]
    filename = args.filename or entry.get("filename")
    if entry.get("type") == "arcgis":
        result = download_arcgis_layer(url, args.source_id)
    else:
        result = download_file(url, args.source_id, filename)
    if result:
        print(result)
    