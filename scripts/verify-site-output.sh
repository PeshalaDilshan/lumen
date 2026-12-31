#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out="$repo_root/apps/docs/out"

required=(
  "index.html"
  "components/index.html"
  "components/button/index.html"
  "components/card/index.html"
  "components/switch/index.html"
  "docs/index.html"
  "docs/getting-started/index.html"
  "docs/theming/index.html"
  "search-index.json"
  "flutter/flutter_bootstrap.js"
  "flutter/flutter.js"
  "flutter/main.dart.js"
  "flutter/assets/AssetManifest.bin"
  "flutter/assets/FontManifest.json"
)

for path in "${required[@]}"; do
  if [[ ! -s "$out/$path" ]]; then
    echo "Missing or empty static site output: $path" >&2
    exit 1
  fi
done

if ! rg -q 'multiViewEnabled: true|multiViewEnabled:!0' "$out/flutter/flutter_bootstrap.js"; then
  echo "Flutter bootstrap is missing multi-view initialization." >&2
  exit 1
fi

if ! rg -q '/lumen/_next/' "$out/index.html"; then
  echo "Next.js assets are not prefixed with /lumen/." >&2
  exit 1
fi

if ! rg -q '/lumen/flutter/' "$out/flutter/index.html"; then
  echo "Flutter assets are not prefixed with /lumen/flutter/." >&2
  exit 1
fi

echo "Static site output verified at $out"
