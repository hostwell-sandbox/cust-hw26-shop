// Values come from environment variables that the workflow fills from GitHub variables.
// Locally: export CODE=tst DEPLOY_PRINCIPAL_ID=... ALERT_EMAIL=... before running what-if.
using 'main.bicep'

param code = readEnvironmentVariable('CODE', 'tst')
param deployPrincipalId = readEnvironmentVariable('DEPLOY_PRINCIPAL_ID', '00000000-0000-0000-0000-000000000000')
param alertEmail = readEnvironmentVariable('ALERT_EMAIL', 'nobody@example.com')
param planSku = readEnvironmentVariable('PLAN_SKU', 'B1')
