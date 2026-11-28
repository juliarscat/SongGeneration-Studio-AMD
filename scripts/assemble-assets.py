"""Link verified download files into the relative layout required by LeVo."""

import json
import os
import sys
from pathlib import Path

download, app = map(Path, sys.argv[1:])
manifest = Path(__file__).with_name("model-manifest.json")
for index, model in enumerate(json.loads(manifest.read_text())):
    for entry in model["files"]:
        source = download / str(index) / entry["path"]
        target = app / model.get("prefix", "") / entry["path"]
        target.parent.mkdir(parents=True, exist_ok=True)
        if not target.exists():
            os.link(source, target)
