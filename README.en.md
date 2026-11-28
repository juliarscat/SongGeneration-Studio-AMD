# SongGeneration Studio AMD

[Català](README.ca.md)

Independent experimental ROCm adaptation of SongGeneration Studio. Write lyrics in sections, describe a style, then generate and save a song locally. The default model is LeVo Base New.

## Installation

Use Linux with a working **Python 3.12 and PyTorch 2.10.0 ROCm environment** that can access your Radeon. Install `uv`, `git`, `patch`, `ffmpeg` and `ffprobe`, and allow at least 35 GB of disk space.

```bash
./install.sh /path/to/rocm-environment/bin/python
./launch.sh
```

If your compatible ComfyUI environment is at `~/ai/ComfyUI/.venv`, the installer accepts no arguments. It copies the ROCm stack to a separate environment, fetches pinned upstream revisions, and verifies all downloaded model assets. Repeat the command to resume interrupted downloads.

Open [SongGeneration Studio](http://127.0.0.1:7863/). The web UI and model worker bind to loopback on ports 7863 and 42103. Songs and history live under `runtime/app/output/`. The upstream UI loads some browser assets from the internet.

To start the server and open the browser from an Ubuntu desktop session in one step, run `systemd-run --user --collect --quiet "$(pwd)/scripts/open-studio.sh"` from the repository folder.

## Validation

A development installation generated a **23.8-second stereo FLAC at 48 kHz** in **88 seconds** on Ubuntu 26.04.1, Radeon 8060S (gfx1151) and ROCm 7.13. The test used original English lyrics and LeVo Base New. Reference audio, stems, and other GPUs or models remain unverified.

## Credits and licenses

Adaptation prepared for Júlia Rosell Saldaña. Studio UI by BazedFrog and Morpheus, LeVo engine by Tencent AI Lab. See [NOTICE](NOTICE) for upstream sources and terms. Tencent limits use of the engine and weights to academic, research and educational purposes.
