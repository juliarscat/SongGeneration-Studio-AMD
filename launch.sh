#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
test -f "$root/runtime/app/.installed" || { printf >&2 "Run install.sh first.\n"; exit 1; }
cd "$root/runtime/app"
export PYTHONDONTWRITEBYTECODE=1
export MIOPEN_FIND_MODE=FAST
export PYTORCH_ALLOC_CONF=expandable_segments:True
exec .venv/bin/python main.py --host 127.0.0.1 --port 7863
