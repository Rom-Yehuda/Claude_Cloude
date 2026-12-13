#!/usr/bin/env bash
# Runs at the start of every Claude session (see .claude/settings.json).
# In the cloud it installs the Remotion/HyperFrames packages and sets up
# OneDrive access. On the laptop it does nothing.
[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0
cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/..}" || exit 0

if [ ! -d projects/remotion-template/node_modules ]; then
  (cd projects/remotion-template && npm ci --silent --no-audit --no-fund) >/dev/null 2>&1 \
    && echo "Remotion packages installed" || echo "WARNING: npm ci failed in remotion-template"
fi

# OneDrive through rclone. The token lives in the environment variable
# RCLONE_ONEDRIVE_TOKEN_B64 (base64 of the token JSON) or RCLONE_ONEDRIVE_TOKEN
# (raw JSON), set in the cloud environment settings, never in git.
if [ -n "${RCLONE_ONEDRIVE_TOKEN_B64:-}" ]; then
  RCLONE_ONEDRIVE_TOKEN="$(printf '%s' "$RCLONE_ONEDRIVE_TOKEN_B64" | base64 -d)"
fi
if [ -n "${RCLONE_ONEDRIVE_TOKEN:-}" ] && command -v rclone >/dev/null; then
  mkdir -p "$HOME/.config/rclone"
  cat > "$HOME/.config/rclone/rclone.conf" <<EOF
[onedrive]
type = onedrive
token = ${RCLONE_ONEDRIVE_TOKEN}
drive_id = ${RCLONE_ONEDRIVE_DRIVE_ID:-}
drive_type = ${RCLONE_ONEDRIVE_DRIVE_TYPE:-personal}
EOF
  echo "OneDrive configured (remote name: onedrive)"
else
  echo "OneDrive not configured: RCLONE_ONEDRIVE_TOKEN is not set"
fi
exit 0
