#!/usr/bin/env bash
# Usage: compare.sh <dir> [out.png]
# Lays every rendered JPEG in <dir> (one with a matching .html beside it) out
# two per row, 1000 px wide each, into one sheet.
set -euo pipefail
command -v ffmpeg >/dev/null || { echo "ffmpeg missing: brew install ffmpeg" >&2; exit 1; }
dir="$1"; out="${2:-$dir/compare-all.png}"
files=()
for page in "$dir"/*.html; do
  [ -f "${page%.html}.jpg" ] && files+=("${page%.html}.jpg")
done
n=${#files[@]}
[ "$n" -gt 0 ] || { echo "no rendered .jpg (with a matching .html) in $dir" >&2; exit 1; }
if [ "$n" -eq 1 ]; then cp "${files[0]}" "$out"; echo "$out"; exit 0; fi

# Every tile gets the first image's aspect, letterboxed if one differs.
h="$(ffprobe -v error -select_streams v -show_entries stream=width,height -of csv=p=0 "${files[0]}" | awk -F, '{printf "%d", 1000*$2/$1}')"
inputs=(); filter=""; stack=""; layout=""
for i in "${!files[@]}"; do
  inputs+=(-i "${files[$i]}")
  filter+="[$i]scale=1000:$h:force_original_aspect_ratio=decrease,pad=1000:$h:(ow-iw)/2:(oh-ih)/2:white[s$i];"
  stack+="[s$i]"
  layout+="${layout:+|}$(( i % 2 * 1000 ))_$(( i / 2 * h ))"
done
ffmpeg -loglevel error -y "${inputs[@]}" -filter_complex "${filter}${stack}xstack=inputs=$n:layout=$layout:fill=white" -frames:v 1 "$out"
echo "$out ($n images)"
