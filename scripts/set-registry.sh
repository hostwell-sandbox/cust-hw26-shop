#!/usr/bin/env bash
# set-registry.sh <acr-login-server>  - points bicepconfig.json at your private Bicep registry.
set -euo pipefail
cd "$(dirname "$0")/.."
[ $# -eq 1 ] || { echo "Usage: bash scripts/set-registry.sh acrplattstxxxx.azurecr.io"; exit 1; }
sed -i "s#__ACR_LOGIN_SERVER__#$1#; s#\"registry\": \"[^\"]*\"#\"registry\": \"$1\"#" bicepconfig.json
grep '"registry"' bicepconfig.json
