#!/usr/bin/env bash
# תמלול עברית עם מודל ivrit.ai
# שימוש:  tools/transcribe.sh "01_raw/my video.mp4" [srt,vtt,json]
# תוצאה:  02_audio/<name>.wav + 03_subtitles/<name>.srt (+ .vtt, .json עם זמנים למילים)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VIDEO="${1:?usage: transcribe.sh <video> [formats]}"
FORMATS="${2:-srt,vtt,json}"
MODEL="${IVRIT_MODEL_DIR:-$HOME/models/ivrit-whisper-large-v3-turbo-ct2}"
NAME="$(basename "${VIDEO%.*}")"
WAV="$ROOT/02_audio/$NAME.wav"
OUT="$ROOT/03_subtitles"

ffmpeg -hide_banner -loglevel error -y -i "$VIDEO" -vn -ac 1 -ar 16000 -af loudnorm "$WAV"

IFS=',' read -ra FMTS <<< "$FORMATS"
for f in "${FMTS[@]}"; do
  whisper-ctranslate2 "$WAV" --model_directory "$MODEL" --language he \
    --device cpu --compute_type int8 --threads "$(nproc)" \
    --word_timestamps True --output_format "$f" --output_dir "$OUT"
done
echo "Done: $OUT/$NAME.*"
