#!/usr/bin/env bash
# build-local.sh - compile infra/main.bicep WITHOUT the registry, using a sibling clone of
# platform-bicep-kit (../platform-bicep-kit). Handy offline, and to test kit changes
# before you tag a new version.   Usage: bash scripts/build-local.sh
set -euo pipefail
cd "$(dirname "$0")/.."
KIT="${KIT_PATH:-../platform-bicep-kit}"
[ -d "$KIT/modules" ] || { echo "Clone platform-bicep-kit next to this repo (or set KIT_PATH)."; exit 1; }
TMP=$(mktemp -d)
cp -R infra "$TMP/"
cp -R "$KIT/modules" "$TMP/modules"
# Replace  'br/kit:<name>:<version>'  with  '../modules/<name>.bicep'
sed -E -i "s#'br/kit:([a-z0-9-]+):v[0-9.]+'#'../modules/\1.bicep'#g" "$TMP/infra/main.bicep"
if command -v bicep >/dev/null; then
  bicep build "$TMP/infra/main.bicep" --stdout > /dev/null
  bicep lint "$TMP/infra/main.bicep"
else
  az bicep build --file "$TMP/infra/main.bicep" --stdout > /dev/null
  az bicep lint --file "$TMP/infra/main.bicep"
fi
echo "main.bicep compiles against local kit ($KIT)"
rm -rf "$TMP"
