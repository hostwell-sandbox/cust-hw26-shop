// App 1 "hello" - Web Starter tier: Linux App Service plan (B1) + one web app.
// Modules come from the PRIVATE BICEP REGISTRY at a pinned version (br/kit:<module>:<version>).
// To take a new kit version: change kitVersion below in a pull request and read the what-if.
targetScope = 'resourceGroup'

@description('Customer/test code, e.g. tst')
param code string

param app string = 'hello'

@allowed([
  'prod'
])
param env string = 'prod'

param location string = resourceGroup().location

@description('Web Starter = B1. F1 works for a zero-cost smoke test (no Always On).')
@allowed([
  'F1'
  'B1'
])
param planSku string = 'B1'

@description('Principal ID of the GitHub "production" deploy identity (gets Website Contributor on the site only).')
param deployPrincipalId string

param alertEmail string

@description('Monthly budget for this customer resource group (GBP).')
param budgetAmount int = 20

var base = 'cust-${code}-${app}-${env}'
var tags = {
  customer: code
  app: app
  env: env
  tier: 'web-starter'
  managedBy: 'bicep'
  repo: 'cust-${code}-${app}'
}

module mon 'br/kit:monitoring:v0.2.0' = {
  name: 'monitoring'
  params: {
    name: base
    location: location
    dailyQuotaGb: 1
    tags: tags
  }
}

module plan 'br/kit:appservice-plan:v0.2.0' = {
  name: 'plan'
  params: {
    name: 'asp-${base}'
    location: location
    skuName: planSku
    tags: tags
  }
}

module web 'br/kit:webapp:v0.2.0' = {
  name: 'webapp'
  params: {
    name: 'app-${base}'
    location: location
    planId: plan.outputs.id
    linuxFxVersion: 'NODE|26'
    appCommandLine: 'node src/server.js'
    healthCheckPath: '/health'
    alwaysOn: planSku != 'F1'
    appInsightsConnectionString: mon.outputs.appInsightsConnectionString
    workspaceId: mon.outputs.workspaceId
    appSettings: {
      REGION_NAME: location
      FAIL_MODE: 'off'
    }
    tags: tags
  }
}

module deployRole 'br/kit:site-role:v0.2.0' = {
  name: 'deploy-role'
  params: {
    siteName: web.outputs.name
    principalId: deployPrincipalId
  }
}

module ag 'br/kit:action-group:v0.2.0' = {
  name: 'action-group'
  params: {
    name: base
    shortName: 'hello-${code}'
    emails: [
      alertEmail
    ]
    tags: tags
  }
}

module alert5xx 'br/kit:metric-alert:v0.2.0' = {
  name: 'alert-5xx'
  params: {
    name: 'alert-5xx-${base}'
    targetResourceId: web.outputs.id
    metricNamespace: 'Microsoft.Web/sites'
    metricName: 'Http5xx'
    operator: 'GreaterThan'
    threshold: 5
    aggregation: 'Total'
    severity: 2
    actionGroupId: ag.outputs.id
    tags: tags
  }
}

module alertHealth 'br/kit:metric-alert:v0.2.0' = {
  name: 'alert-health'
  params: {
    name: 'alert-health-${base}'
    targetResourceId: web.outputs.id
    metricNamespace: 'Microsoft.Web/sites'
    metricName: 'HealthCheckStatus'
    operator: 'LessThan'
    threshold: 100
    aggregation: 'Average'
    severity: 1
    actionGroupId: ag.outputs.id
    tags: tags
  }
}

module budget 'br/kit:rg-budget:v0.2.0' = {
  name: 'budget'
  params: {
    name: base
    amount: budgetAmount
    startDate: '2026-12-01'
    emails: [
      alertEmail
    ]
  }
}

output webAppName string = web.outputs.name
output url string = 'https://${web.outputs.defaultHostName}'
