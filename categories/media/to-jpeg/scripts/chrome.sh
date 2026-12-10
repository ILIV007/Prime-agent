# Sourced by the other scripts: sets $CHROME to a Chrome/Chromium binary.
for c in "${CHROME_PATH:-}" \
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  "/Applications/Chromium.app/Contents/MacOS/Chromium" \
  /usr/bin/google-chrome /usr/bin/chromium /usr/bin/chromium-browser; do
  if [ -n "$c" ] && [ -x "$c" ]; then CHROME="$c"; break; fi
done
[ -n "${CHROME:-}" ] || { echo "No Chrome found. Set CHROME_PATH to a Chrome/Chromium binary." >&2; exit 1; }
