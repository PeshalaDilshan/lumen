#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
preview_dir="$repo_root/apps/previews"
docs_public="$repo_root/apps/docs/public"

cd "$preview_dir"
flutter pub get
flutter build web --release --base-href /lumen/flutter/

rm -rf "$docs_public/flutter"
mkdir -p "$docs_public/flutter"
cp -a "$preview_dir/build/web/." "$docs_public/flutter/"

cd "$repo_root"
pnpm --filter @lumen/docs build
