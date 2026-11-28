#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
url=http://127.0.0.1:7863/
health() { curl -fsS --max-time 1 "${url}api/health" >/dev/null 2>&1; }
open_browser() {
    if [[ -x /snap/bin/firefox ]]; then
        /snap/bin/firefox --new-window "$url"
    else
        xdg-open "$url"
    fi
}
if health; then
    open_browser
    exit
fi
"$root/launch.sh" &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for attempt in {1..45}; do
    if health; then
        open_browser
        wait "$pid"
        exit
    fi
    kill -0 "$pid" 2>/dev/null || { wait "$pid"; exit; }
    sleep 1
done
printf >&2 'SongGeneration Studio did not become ready at %s\n' "$url"
exit 1
