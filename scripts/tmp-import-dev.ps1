$ErrorActionPreference = 'Stop'

$subscriptionId = $env:ARM_SUBSCRIPTION_ID
if (-not $subscriptionId) {
    Write-Error "ARM_SUBSCRIPTION_ID is not set. Export it before running imports (e.g., `$env:ARM_SUBSCRIPTION_ID='<subscription-guid>')." -ErrorAction Stop
}

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$tfVarFile = Join-Path $repoRoot (Join-Path 'terraform' (Join-Path 'envs' 'dev.tfvars'))
if (-not (Test-Path -LiteralPath $tfVarFile)) {
    throw "Expected tfvars file not found: $tfVarFile"
}

$env:TF_INPUT = 'false'
$env:TF_VAR_enabled_environments = (ConvertTo-Json @('dev') -Compress)
$env:TF_VAR_enable_demo_mode = 'false'
$env:TF_VAR_use_managed_identity = 'false'

# This file is intentionally a template.
# For real imports, create a local copy (ignored by git) and fill in the terraform address + resource IDs.
# Example:
#   $imports = @(
#     @{ addr = 'azurerm_resource_group.dev[0]'; id = "/subscriptions/$subscriptionId/resourceGroups/<rg-name>" }
#   )

$imports = @(
    # @{ addr = '<terraform-address>'; id = "/subscriptions/$subscriptionId/resourceGroups/<rg>/providers/<RP>/<type>/<name>" }
)

try {
    foreach ($item in $imports) {
        Write-Host "Importing $($item.addr)" -ForegroundColor Cyan
        terraform -chdir=terraform import -var-file=$tfVarFile $item.addr "$($item.id)"
    }
}
finally {
    Remove-Item Env:TF_VAR_enabled_environments, Env:TF_VAR_enable_demo_mode, Env:TF_VAR_use_managed_identity, Env:TF_INPUT -ErrorAction SilentlyContinue
}
