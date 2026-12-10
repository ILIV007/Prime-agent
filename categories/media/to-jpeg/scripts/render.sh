#!/usr/bin/env bash
# Usage: render.sh <page.html> [out.jpg]
# Renders the page at 2x with headless Chrome and scales it down to a JPEG at
# the size named by <meta name="jpeg-size" content="WxH"> (default 1920x1080).
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
. "$here/chrome.sh"
command -v ffmpeg >/dev/null || { echo "ffmpeg missing: brew install ffmpeg" >&2; exit 1; }

page="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
out="${2:-${page%.html}.jpg}"
size="$(grep -o 'name="jpeg-size" content="[0-9]*x[0-9]*"' "$page" | grep -o '[0-9]*x[0-9]*' || true)"
size="${size:-1920x1080}"
w="${size%x*}"; h="${size#*x}"

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
# The virtual-time budget lets images and fonts finish loading before the shot.
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 \
  --window-size="$w,$h" --virtual-time-budget=3000 \
  --screenshot="$tmp/shot.png" "file://$page" >/dev/null 2>&1
ffmpeg -loglevel error -y -i "$tmp/shot.png" -vf "scale=$w:$h:flags=lanczos" -q:v 2 "$out"
echo "$out (${w}x${h}, $(du -h "$out" | cut -f1 | tr -d ' '))"
