import hashlib
import sys
from pathlib import Path


def sha256_of(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


if __name__ == "__main__":
    # Usage: python src/ingestion/check_hash.py <file path> [expected hash]
    file_path = Path(sys.argv[1])
    actual = sha256_of(file_path)
    print(actual)

    if len(sys.argv) > 2:
        expected = sys.argv[2].lower()
        print("MATCH" if actual == expected else "DIFFERENT")