#!/usr/bin/env bash
# Öffnet die lokale Morph-Demo im Browser. Keine Downloads, keine externen Dateien.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HTML="$ROOT/morph-demo.html"

if [[ ! -f "$HTML" ]]; then
  echo "morph-demo.html nicht gefunden: $HTML" >&2
  exit 1
fi

# Software-WebGL in dieser grafischen Sitzung (kein GPU-Passthrough).
export LIBGL_ALWAYS_SOFTWARE="${LIBGL_ALWAYS_SOFTWARE:-1}"
export GALLIUM_DRIVER="${GALLIUM_DRIVER:-llvmpipe}"

CHROME=""
for candidate in google-chrome google-chrome-stable chromium chromium-browser; do
  if command -v "$candidate" >/dev/null 2>&1; then
    CHROME="$candidate"
    break
  fi
done

if [[ -n "$CHROME" ]]; then
  PROFILE="${XDG_CACHE_HOME:-$HOME/.cache}/morph-demo-chrome"
  mkdir -p "$PROFILE"
  exec "$CHROME" \
    --user-data-dir="$PROFILE" \
    --no-first-run \
    --no-default-browser-check \
    --password-store=basic \
    --no-sandbox \
    --disable-dev-shm-usage \
    --use-gl=angle \
    --use-angle=swiftshader-webgl \
    --ignore-gpu-blocklist \
    --enable-webgl \
    --disable-features=Translate,TranslateUI \
    --class=morph-demo \
    --window-size=1180,760 \
    "$HTML"
fi

if command -v xdg-open >/dev/null 2>&1; then
  exec xdg-open "$HTML"
fi

if command -v exo-open >/dev/null 2>&1; then
  exec exo-open "$HTML"
fi

if command -v sensible-browser >/dev/null 2>&1; then
  exec sensible-browser "$HTML"
fi

echo "Kein Browser zum Öffnen von $HTML gefunden." >&2
exit 1
