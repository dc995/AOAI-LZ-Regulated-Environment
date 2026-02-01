[CmdletBinding(DefaultParameterSetName = 'Args')]
param(
    # Argument mode
    [Parameter(Mandatory, ParameterSetName = 'Args')]
    [ValidateNotNullOrEmpty()]
    [string]$ClientId,

    [Parameter(Mandatory, ParameterSetName = 'Args')]
    [ValidateNotNullOrEmpty()]
    [string]$ClientSecret,

    [Parameter(Mandatory, ParameterSetName = 'Args')]
    [ValidateNotNullOrEmpty()]
    [string]$TenantId,

    [Parameter(Mandatory, ParameterSetName = 'Args')]
    [ValidateNotNullOrEmpty()]
    [string]$SubscriptionId,

    # JSON mode
    [Parameter(Mandatory, ParameterSetName = 'Json')]
    [ValidateNotNullOrEmpty()]
    [string]$Json,

    [Parameter(ParameterSetName = 'Json')]
    [ValidateNotNullOrEmpty()]
    [string]$SubscriptionIdFromJson,

    # Clear mode
    [Parameter(Mandatory, ParameterSetName = 'Clear')]
    [switch]$Clear,

    # Common
    [ValidateSet('User', 'Machine')]
    [string]$Scope = 'User',

    [switch]$NoPersist,

    [switch]$Quiet
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Write-Info {
    param([string]$Message)
    if (-not $Quiet) {
        Write-Host $Message
    }
}

function Read-JsonInput {
    param([Parameter(Mandatory)][string]$Json)

    if (Test-Path -LiteralPath $Json) {
        $raw = Get-Content -LiteralPath $Json -Raw
    }
    else {
        $raw = $Json
    }

    try {
        return ($raw | ConvertFrom-Json)
    }
    catch {
        throw "Invalid JSON input. Provide a JSON string or a path to a JSON file. Error: $($_.Exception.Message)"
    }
}

function Get-CurrentAzureCliSubscriptionId {
    try {
        $id = & az account show --query id -o tsv
        if ($LASTEXITCODE -ne 0) {
            return $null
        }
        if ([string]::IsNullOrWhiteSpace($id)) {
            return $null
        }
        return $id.Trim()
    }
    catch {
        return $null
    }
}

function Assert-Guid {
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][string]$Value
    )

    $parsed = [Guid]::Empty
    if (-not [Guid]::TryParse($Value, [ref]$parsed)) {
        throw "$Name must be a GUID. Value: '$Value'"
    }
}

function Set-PersistentEnvVar {
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][string]$Value,
        [Parameter(Mandatory)][ValidateSet('User', 'Machine')][string]$TargetScope
    )

    if ($NoPersist) {
        return
    }

    [System.Environment]::SetEnvironmentVariable($Name, $Value, $TargetScope)
}

$targetClientId = $ClientId
$targetClientSecret = $ClientSecret
$targetTenantId = $TenantId
$targetSubscriptionId = $SubscriptionId

if ($PSCmdlet.ParameterSetName -eq 'Clear') {
    # Always clear current session.
    foreach ($name in @('ARM_CLIENT_ID', 'ARM_CLIENT_SECRET', 'ARM_TENANT_ID', 'ARM_SUBSCRIPTION_ID', 'ARM_USE_AZUREAD')) {
        Remove-Item -Path "Env:$name" -ErrorAction SilentlyContinue
    }

    if (-not $NoPersist) {
        if ($Scope -eq 'Machine') {
            $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
            if (-not $isAdmin) {
                throw "Scope 'Machine' requires an elevated PowerShell session (Run as Administrator). Use -Scope User or re-run elevated."
            }
        }

        foreach ($name in @('ARM_CLIENT_ID', 'ARM_CLIENT_SECRET', 'ARM_TENANT_ID', 'ARM_SUBSCRIPTION_ID', 'ARM_USE_AZUREAD')) {
            [System.Environment]::SetEnvironmentVariable($name, $null, $Scope)
        }
    }

    Write-Info "Cleared Terraform ARM_* credentials from current session$(if ($NoPersist) { '' } else { " and persisted $Scope scope" })."
    return
}

if ($PSCmdlet.ParameterSetName -eq 'Json') {
    $obj = Read-JsonInput -Json $Json

    # Matches `az ad sp create-for-rbac --sdk-auth` and other common outputs.
    # User requested format:
    # {
    #   "appId": "...",
    #   "displayName": "...",
    #   "password": "...",
    #   "tenant": "..."
    # }
    $targetClientId = [string]$obj.appId
    $targetClientSecret = [string]$obj.password
    $targetTenantId = [string]$obj.tenant

    if (-not [string]::IsNullOrWhiteSpace($SubscriptionIdFromJson)) {
        $targetSubscriptionId = $SubscriptionIdFromJson
    }
    elseif ($obj.subscriptionId) {
        $targetSubscriptionId = [string]$obj.subscriptionId
    }
}

if ([string]::IsNullOrWhiteSpace($targetSubscriptionId)) {
    $fromAz = Get-CurrentAzureCliSubscriptionId
    if (-not [string]::IsNullOrWhiteSpace($fromAz)) {
        $targetSubscriptionId = $fromAz
    }
}

foreach ($name in @('targetClientId','targetClientSecret','targetTenantId','targetSubscriptionId')) {
    if ([string]::IsNullOrWhiteSpace((Get-Variable -Name $name -ValueOnly))) {
        throw "Missing required value: $name. Provide it via arguments or JSON (and -SubscriptionIdFromJson if needed)."
    }
}

Assert-Guid -Name 'ClientId' -Value $targetClientId
Assert-Guid -Name 'TenantId' -Value $targetTenantId
Assert-Guid -Name 'SubscriptionId' -Value $targetSubscriptionId

if ($Scope -eq 'Machine' -and -not $NoPersist) {
    $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        throw "Scope 'Machine' requires an elevated PowerShell session (Run as Administrator). Use -Scope User or re-run elevated."
    }
}

# Persist (optional) then load into current session.
Set-PersistentEnvVar -Name 'ARM_CLIENT_ID' -Value $targetClientId -TargetScope $Scope
Set-PersistentEnvVar -Name 'ARM_CLIENT_SECRET' -Value $targetClientSecret -TargetScope $Scope
Set-PersistentEnvVar -Name 'ARM_TENANT_ID' -Value $targetTenantId -TargetScope $Scope
Set-PersistentEnvVar -Name 'ARM_SUBSCRIPTION_ID' -Value $targetSubscriptionId -TargetScope $Scope
Set-PersistentEnvVar -Name 'ARM_USE_AZUREAD' -Value 'true' -TargetScope $Scope

$env:ARM_CLIENT_ID = $targetClientId
$env:ARM_CLIENT_SECRET = $targetClientSecret
$env:ARM_TENANT_ID = $targetTenantId
$env:ARM_SUBSCRIPTION_ID = $targetSubscriptionId
$env:ARM_USE_AZUREAD = 'true'

Write-Info "Set Terraform ARM_* credentials in current session."
Write-Info "  Scope: $Scope$(if ($NoPersist) { ' (not persisted)' } else { '' })"
Write-Info "  ARM_CLIENT_ID: $($targetClientId)"
Write-Info "  ARM_TENANT_ID: $($targetTenantId)"
Write-Info "  ARM_SUBSCRIPTION_ID: $($targetSubscriptionId)"
Write-Info "  ARM_USE_AZUREAD: true"
Write-Info "NOTE: ARM_CLIENT_SECRET is set but not echoed."

if ($NoPersist -and -not $Quiet) {
    Write-Host "Tip: To affect your *current* terminal session, run the script in that same terminal (do not prefix with 'pwsh -File ...')." -ForegroundColor DarkGray
}
