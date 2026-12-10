#!/usr/bin/env bash
# Usage:
#   build.sh <page.html> <outDir>              → <outDir>/<name>.gif + .mp4
#   build.sh <page.html> <outDir> --at 4,END   → stills only, for a layout check
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
page="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
out="$2"; shift 2
fps=12
name="$(basename "$page" .html)"

command -v ffmpeg >/dev/null || { echo "ffmpeg missing: brew install ffmpeg" >&2; exit 1; }
if [ ! -d "$here/node_modules/playwright-core" ]; then
  (cd "$here" && npm install --silent --no-audit --no-fund >/dev/null)
fi
mkdir -p "$out"

if [ "${1:-}" = "--at" ]; then
  node "$here/capture.mjs" "$page" "$out/stills" --at "${2:-END}"
  exit 0
fi

frames="$out/frames"
rm -rf "$frames"
node "$here/capture.mjs" "$page" "$frames" --fps "$fps"

# 2x frames scaled down keep text sharp; a palette from this animation's own
# colours, no dither (flat UI colours), and only changed rectangles redrawn.
ffmpeg -loglevel error -y -framerate "$fps" -i "$frames/f%04d.png" \
  -vf "scale=1080:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128:stats_mode=diff[p];[b][p]paletteuse=dither=none:diff_mode=rectangle" \
  -loop 0 "$out/$name.gif"
ffmpeg -loglevel error -y -framerate "$fps" -i "$frames/f%04d.png" \
  -vf "scale=1080:-1:flags=lanczos,fps=30,format=yuv420p" \
  -c:v libx264 -crf 18 -movflags +faststart "$out/$name.mp4"

last="$(ls "$frames" | tail -1)"
cp "$frames/$last" "$out/$name-final.png"
rm -rf "$frames"
ls -lh "$out/$name.gif" "$out/$name.mp4" "$out/$name-final.png"
