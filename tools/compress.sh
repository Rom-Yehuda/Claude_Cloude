#!/usr/bin/env bash
# דחיסת סרטון לשיתוף (H.264, עד 1080p)
# שימוש:  tools/compress.sh "07_edited/my video.mp4" [crf=28]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VIDEO="${1:?usage: compress.sh <video> [crf]}"
CRF="${2:-28}"
NAME="$(basename "${VIDEO%.*}")"
OUT="$ROOT/08_exports/$NAME - דחוס.mp4"
ffmpeg -hide_banner -y -i "$VIDEO" -vf "scale='min(1920,iw)':-2" -c:v libx264 -crf "$CRF" -preset slow \
  -c:a aac -b:a 128k -movflags +faststart "$OUT"
echo "Done: $OUT"
