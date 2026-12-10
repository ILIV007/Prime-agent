#!/usr/bin/env bash
# Usage: brand.sh <url> <outDir>
# Saves what a design needs from a brand's website: the HTML, a screenshot, the
# most frequent colours, the font families and the logo.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
. "$here/chrome.sh"
url="$1"; out="$2"; mkdir -p "$out"
ua="Mozilla/5.0 (Macintosh; Intel Mac OS X 14_0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36"
origin="$(echo "$url" | grep -oE '^https?://[^/]+')"

curl -sL -A "$ua" "$url" -o "$out/page.html"
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --window-size=1440,900 \
  --virtual-time-budget=5000 --screenshot="$out/screenshot.png" "$url" >/dev/null 2>&1 || true

# Stylesheets on the same site often hold the brand's colour variables.
grep -oE 'href="[^"]+\.css[^"]*"' "$out/page.html" | sed 's/^href="//;s/"$//' | sed 's/&amp;/\&/g' \
  | while read -r css; do case "$css" in http*) ;; //*) css="https:$css" ;; /*) css="$origin$css" ;; *) css="$origin/$css" ;; esac
      curl -sL -A "$ua" "$css"; echo; done > "$out/styles.css" 2>/dev/null || true

echo "== colours (count hex) =="
cat "$out/page.html" "$out/styles.css" | grep -oiE '#[0-9a-f]{6}\b' | tr 'a-f' 'A-F' | sort | uniq -c | sort -rn | head -15
echo "== colour variables =="
cat "$out/page.html" "$out/styles.css" | grep -oE -- '--[a-zA-Z0-9-]*(color|primary|accent|brand)[a-zA-Z0-9-]*: ?#[0-9a-fA-F]{3,6}' \
  | grep -v -- '--wp--preset' | sort -u | head -15  # WordPress's stock palette says nothing about the brand
echo "== fonts =="
cat "$out/page.html" "$out/styles.css" | grep -oE "font-family: ?[^;}\"]+" | sed 's/font-family: *//' | sort | uniq -c | sort -rn | head -8
grep -oE 'https://(use\.typekit\.net|fonts\.googleapis\.com)[^"]+' "$out/page.html" | sort -u | while read -r f; do
  echo "web font kit: $f"; curl -sL "$f" | grep -oE 'font-family: ?"?[^;"]+' | sed -E 's/font-family: ?"?//' | sort -u | sed 's/^/  /'; done
echo "== logo =="
logo="$(grep -oE '<img[^>]+>' "$out/page.html" | grep -iE 'logo' | grep -oE '(src|data-src)="[^"]+"' | head -1 | sed -E 's/^(src|data-src)="//;s/"$//')"
if [ -n "$logo" ]; then
  case "$logo" in http*) ;; //*) logo="https:$logo" ;; /*) logo="$origin$logo" ;; *) logo="$origin/$logo" ;; esac
  ext="${logo##*.}"; ext="${ext%%\?*}"
  curl -sL -A "$ua" "$logo" -o "$out/logo.$ext" && echo "$out/logo.$ext  ($logo)"
else
  echo "no <img> with 'logo' in it; look at the screenshot and the page for an inline <svg>"
fi
echo "== saved =="; ls "$out"
