"""Fetch pinned LeVo assets and verify their published or recorded hashes."""

import hashlib
import json
import sys
from pathlib import Path

from huggingface_hub import snapshot_download

manifest = Path(__file__).with_name("model-manifest.json")


def verify(path, entry):
    size = path.stat().st_size
    if size != entry["size"]:
        raise ValueError(f"Unexpected size: {path}")
    if "sha256" in entry:
        with path.open("rb") as file:
            actual = hashlib.file_digest(file, "sha256").hexdigest()
        expected = entry["sha256"]
    else:
        content = path.read_bytes()
        actual = hashlib.sha1(f"blob {size}\0".encode() + content).hexdigest()
        expected = entry["git_blob"]
    if actual != expected:
        raise ValueError(f"Checksum mismatch: {path}. Remove it and retry.")


def main():
    root = Path(sys.argv[1])
    for index, model in enumerate(json.loads(manifest.read_text())):
        files = model["files"]
        folder = root / str(index)
        snapshot_download(
            model["repo"],
            revision=model["revision"],
            local_dir=folder,
            allow_patterns=[entry["path"] for entry in files],
            max_workers=5,
        )
        for entry in files:
            verify(folder / entry["path"], entry)
        print(f"Verified {model['repo']}: {len(files)} files", flush=True)


if __name__ == "__main__":
    main()
