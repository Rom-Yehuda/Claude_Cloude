#!/usr/bin/env bash
# צריבת כתוביות עברית לתוך הסרטון
# שימוש:  tools/burn-subs.sh "07_edited/my video.mp4" "03_subtitles/my video.srt" [font] [size]
# תוצאה:  08_exports/<name> - subs.mp4
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VIDEO="${1:?usage: burn-subs.sh <video> <srt> [font] [size]}"
SRT="${2:?usage: burn-subs.sh <video> <srt> [font] [size]}"
FONT="${3:-Noto Sans Hebrew}"
SIZE="${4:-24}"
NAME="$(basename "${VIDEO%.*}")"
OUT="$ROOT/08_exports/$NAME - subs.mp4"

TMP="$(mktemp --suffix=.srt)"
cp "$SRT" "$TMP"
STYLE="FontName=$FONT,FontSize=$SIZE,PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,BorderStyle=1,Outline=2,Alignment=2"

ffmpeg -hide_banner -y -i "$VIDEO" -vf "subtitles='$TMP':force_style='$STYLE'" \
  -c:v libx264 -crf 20 -preset medium -c:a copy "$OUT"
rm -f "$TMP"
echo "Done: $OUT"
