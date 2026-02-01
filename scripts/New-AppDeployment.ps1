[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$CustomerCode,
    [Parameter(Mandatory)][string]$AppName,
    [string]$AppsDirectory = (Join-Path $PSScriptRoot '..' 'apps'),
    [string[]]$Environments = @('dev','qa','prod'),
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function New-MetadataContent {
    param([string]$CustomerCode,[string]$AppName)
    return @"
customer: $CustomerCode
appName: $AppName
tags:
  business_unit: TBD
  data_classification: Confidential
  owner: TBD
models:
  dev:
    - gpt-35-turbo
    - text-embedding-ada-002
  qa:
    - gpt-35-turbo
    - text-embedding-ada-002
  prod:
    - gpt-35-turbo
"@
}

function New-TfVarsTemplate {
    param([string]$Environment)
    return @"
# tfvars template for $Environment environment
customer  = "<set customer code>"
app_name  = "<set app name>"
${Environment}_region = "eastus2"
qa_secondary_region = "westus2"
prod_secondary_region = "westus2"

allowed_models = {
  $Environment = ["gpt-35-turbo", "text-embedding-ada-002"]
}

onprem_ip_ranges = [
  "10.0.0.0/16"
]
"@
}

$appPath = Join-Path $AppsDirectory $AppName
if ((Test-Path $appPath) -and -not $Force) {
    throw "App '$AppName' already exists. Use -Force to overwrite scaffolding."
}

New-Item -ItemType Directory -Path $appPath -Force | Out-Null
$metadataPath = Join-Path $appPath 'metadata.yaml'
New-MetadataContent -CustomerCode $CustomerCode -AppName $AppName | Out-File -FilePath $metadataPath -Encoding utf8 -Force

$tfvarsRoot = Join-Path $appPath 'tfvars'
New-Item -ItemType Directory -Path $tfvarsRoot -Force | Out-Null
foreach ($envName in $Environments) {
    $tfvarsPath = Join-Path $tfvarsRoot "$envName.tfvars"
    New-TfVarsTemplate -Environment $envName | Out-File -FilePath $tfvarsPath -Encoding utf8 -Force
}

Write-Host "Scaffolded app '$AppName' under $appPath" -ForegroundColor Green
