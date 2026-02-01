param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[a-z0-9]{3,6}$')]
    [string]$Customer,

    [Parameter(Mandatory)]
    [ValidatePattern('^[a-z0-9]{3,12}$')]
    [string]$AppName,

    [ValidateSet('dev', 'qa', 'prod')]
    [string]$EnvironmentName = 'dev',

    [switch]$Apply
)

$ErrorActionPreference = 'Stop'

$subscriptionId = $env:ARM_SUBSCRIPTION_ID
if (-not $subscriptionId) {
    throw 'ARM_SUBSCRIPTION_ID is not set. Set it (and ensure az login/az account set is correct) before running Terraform.'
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

try {
    terraform -chdir=terraform plan -var-file=$tfVarFile -out=("plan.{0}" -f $EnvironmentName)

    if ($Apply) {
        terraform -chdir=terraform apply -auto-approve ("plan.{0}" -f $EnvironmentName)
    }
}
finally {
    Remove-Item Env:TF_VAR_enabled_environments, Env:TF_VAR_enable_demo_mode, Env:TF_VAR_use_managed_identity, Env:TF_VAR_app_name, Env:TF_VAR_customer, Env:TF_INPUT -ErrorAction SilentlyContinue
}
