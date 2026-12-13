#!/usr/bin/env bash
# העברת קבצים מול OneDrive (דרך rclone)
# שימוש:
#   tools/onedrive.sh ls                     # מה יש בתיקייה בענן
#   tools/onedrive.sh pull "my video.mp4"    # OneDrive -> 01_raw
#   tools/onedrive.sh pull-all               # כל 01_raw מ-OneDrive
#   tools/onedrive.sh push                   # 08_exports + 03_subtitles -> OneDrive
# התיקייה ב-OneDrive: ONEDRIVE_FOLDER (ברירת מחדל: "Tutorial videos")
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BASE="onedrive:${ONEDRIVE_FOLDER:-Tutorial videos}"
case "${1:-ls}" in
  ls)       rclone lsl "$BASE" --max-depth 2 ;;
  pull)     rclone copy "$BASE/01_raw/${2:?file name}" "$ROOT/01_raw" --progress ;;
  pull-all) rclone copy "$BASE/01_raw" "$ROOT/01_raw" --progress ;;
  push)     rclone copy "$ROOT/08_exports" "$BASE/08_exports" --progress
            rclone copy "$ROOT/03_subtitles" "$BASE/03_subtitles" --exclude .gitkeep --progress ;;
  *) echo "unknown command: $1"; exit 1 ;;
esac
