param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[a-z0-9]{3,6}$')]
    [string]$Customer,

    [Parameter(Mandatory)]
    [ValidatePattern('^[a-z0-9]{3,12}$')]
    [string]$AppName,

    [ValidateSet('dev', 'qa', 'prod')]
    [string]$EnvironmentName = 'dev',

    [string]$SubscriptionId
)

$ErrorActionPreference = 'Stop'

if (-not $SubscriptionId) {
    $SubscriptionId = $env:ARM_SUBSCRIPTION_ID
}
if (-not $SubscriptionId) {
    throw 'ARM_SUBSCRIPTION_ID is not set (and -SubscriptionId was not provided).'
}

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$tfVarFile = Join-Path $repoRoot (Join-Path 'terraform' (Join-Path 'envs' ("{0}.tfvars" -f $EnvironmentName)))
if (-not (Test-Path -LiteralPath $tfVarFile)) {
    throw "Expected tfvars file not found: $tfVarFile"
}

$env:TF_INPUT = 'false'
$env:TF_VAR_enabled_environments = (ConvertTo-Json @($EnvironmentName) -Compress)
$env:TF_VAR_enable_demo_mode = 'false'
$env:TF_VAR_use_managed_identity = 'false'
$env:TF_VAR_app_name = $AppName
$env:TF_VAR_customer = $Customer

# This file is intentionally a template.
# For real imports, create a local copy (ignored by git) and fill in the terraform address + resource IDs.
# Example:
#   $imports = @(
#     @{ addr = 'azurerm_resource_group.dev[0]'; id = "/subscriptions/$SubscriptionId/resourceGroups/<rg-name>" }
#   )

$imports = @(
    # @{ addr = '<terraform-address>'; id = "/subscriptions/$SubscriptionId/resourceGroups/<rg>/providers/<RP>/<type>/<name>" }
)

try {
    foreach ($item in $imports) {
        Write-Host "Importing $($item.addr)" -ForegroundColor Cyan
        terraform -chdir=terraform import -var-file=$tfVarFile $item.addr "$($item.id)"
    }
}
finally {
    Remove-Item Env:TF_VAR_enabled_environments, Env:TF_VAR_enable_demo_mode, Env:TF_VAR_use_managed_identity, Env:TF_VAR_app_name, Env:TF_VAR_customer, Env:TF_INPUT -ErrorAction SilentlyContinue
}
