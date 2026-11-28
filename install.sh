#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
runtime="$root/runtime"
rocm_python="${1:-$HOME/ai/ComfyUI/.venv/bin/python}"

for command in git uv patch ffmpeg ffprobe flock tar; do command -v "$command" >/dev/null; done
if [[ ! -x "$rocm_python" ]]; then
    printf >&2 'Pass the Python executable of an existing Python 3.12 ROCm environment.\n'
    exit 1
fi
rocm_site=$("$rocm_python" - <<'PY'
from pathlib import Path
import sys
import torch
import torchaudio
import torchvision

if sys.version_info[:2] != (3, 12):
    sys.exit("Python 3.12 is required for the tested dependency lock.")
if torch.__version__.split("+")[0] != "2.10.0" or not torch.version.hip:
    sys.exit("Use a ROCm build of PyTorch 2.10.0.")
if not torch.cuda.is_available():
    sys.exit("The source PyTorch environment cannot access the Radeon.")
print(Path(torch.__file__).resolve().parent.parent)
PY
)
mkdir -p "$runtime"
exec 9>"$runtime/install.lock"
flock -n 9 || { printf >&2 'Installation already running.\n'; exit 1; }
if [[ -f "$runtime/app/.installed" ]]; then
    printf 'Already installed. Run %s/launch.sh\n' "$root"
    exit 0
fi

checkout() {
    local url=$1 revision=$2 destination=$3
    if [[ ! -d "$destination/.git" ]]; then
        git clone --quiet --no-checkout "$url" "$destination"
    fi
    git -C "$destination" checkout --quiet --detach "$revision"
    test "$(git -C "$destination" rev-parse HEAD)" = "$revision"
}
checkout https://github.com/6Morpheus6/SongGeneration-Studio.git 4f200f52c9d9f0df0cc9b94abefeaa9b7d13d45a "$runtime/studio"
checkout https://github.com/6Morpheus6/songgeneration-tencent.git b1b03ec93a38ae4a566ad8a22010f51dd49cb803 "$runtime/engine"
app="$runtime/app"
mkdir -p "$app"
git -C "$runtime/engine" archive HEAD | tar -x -C "$app"
studio="$runtime/studio"
for file in main.py generation.py model_server.py models.py gpu.py config.py schemas.py sse.py timing.py; do
    cp "$studio/$file" "$app/$file"
done
mkdir -p "$app/web/static"
cp -r "$studio/web/static/." "$app/web/static/"
cp "$studio/patches/builders.py" "$app/codeclm/models/builders.py"
cp "$studio/patches/gradio/levo_inference_lowmem.py" "$app/tools/gradio/"
patch --batch -d "$app" -p1 < "$root/patches/studio-rocm.patch"

uv venv --allow-existing --python "$rocm_python" "$app/.venv"
site="$app/.venv/lib/python3.12/site-packages"
shopt -s nullglob
packages=("$rocm_site"/{torch,torchgen,functorch,torchaudio,torchvision,triton,rocm_sdk,rocm_sdk_core,rocm_sdk_libraries_*,_rocm_sdk_*,torch-*.dist-info,torchaudio-*.dist-info,torchvision-*.dist-info,triton-*.dist-info,rocm*.dist-info})
cp -a --reflink=auto "${packages[@]}" "$site/"
uv pip install --python "$app/.venv/bin/python" --no-deps -r "$root/requirements.lock"
uv pip check --python "$app/.venv/bin/python"
"$app/.venv/bin/python" -c 'import torch, torchaudio, torchvision; assert torch.version.hip and torch.cuda.is_available()'

uv run --no-project --python "$rocm_python" --with 'huggingface-hub==2.4.0' python "$root/scripts/fetch-models.py" "$runtime/downloads"
"$app/.venv/bin/python" "$root/scripts/assemble-assets.py" "$runtime/downloads" "$app"
# Replace the hard link before installing the Studio's Demucs patch.
rm -f "$app/third_party/demucs/models/apply.py"
cp "$studio/patches/demucs/apply.py" "$app/third_party/demucs/models/apply.py"
ln -sfn ckpt/songgeneration_base_new "$app/songgeneration_base_new"
touch "$app/.installed"
printf 'Ready. Run %s/launch.sh\n' "$root"
