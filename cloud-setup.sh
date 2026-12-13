#!/usr/bin/env bash
# Cloud environment setup script for the tutorial-video toolkit.
# Paste the whole file into the "Setup script" box of the cloud environment
# (claude.ai/code -> environment settings). It is self-contained: it does not
# need the repo, so it works whether it runs before or after the clone.
set -euo pipefail

echo ">> System packages: ffmpeg, Hebrew-capable fonts, rclone"
export DEBIAN_FRONTEND=noninteractive
SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
$SUDO apt-get update -qq
$SUDO apt-get install -y -qq ffmpeg fonts-noto-core fonts-dejavu-core rclone \
  libnss3 libatk-bridge2.0-0 libgbm1 libxkbcommon0 libasound2t64 >/dev/null 2>&1 \
  || $SUDO apt-get install -y -qq ffmpeg fonts-noto-core fonts-dejavu-core rclone \
       libnss3 libatk-bridge2.0-0 libgbm1 libxkbcommon0 libasound2 >/dev/null

echo ">> Python tools: yt-dlp, whisper-ctranslate2, huggingface_hub"
python3 -m pip install -q --upgrade --break-system-packages \
  yt-dlp whisper-ctranslate2 huggingface_hub 2>/dev/null \
  || python3 -m pip install -q --upgrade yt-dlp whisper-ctranslate2 huggingface_hub

echo ">> ivrit.ai Hebrew Whisper model (~1.6 GB, cached in ~/models)"
MODEL_DIR="$HOME/models/ivrit-whisper-large-v3-turbo-ct2"
if [ ! -f "$MODEL_DIR/model.bin" ]; then
  python3 -c "from huggingface_hub import snapshot_download; snapshot_download('ivrit-ai/whisper-large-v3-turbo-ct2', local_dir='$MODEL_DIR')"
fi

echo ">> Versions"
ffmpeg -version | head -1
yt-dlp --version
whisper-ctranslate2 --help >/dev/null && echo "whisper-ctranslate2 OK"
node --version
rclone version | head -1
echo ">> Cloud setup done"
