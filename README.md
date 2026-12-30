# cust-tst-hello

Customer app repo (test). Layout follows the hosting standard:
- `infra/` - Bicep for this app, using pinned kit modules (`br/kit:<module>:v0.1.0`)
- `.github/workflows/ci.yml` - PR checks (tests + read-only what-if)
- `.github/workflows/infra.yml` - deploys infra from main (environment `infra`)
- other workflows - deploy / operate the app

First time: `bash scripts/set-registry.sh <acr>.azurecr.io`, commit via PR.
Compile without the registry: `bash scripts/build-local.sh` (needs ../platform-bicep-kit).
