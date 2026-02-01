[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$AppName,
    [Parameter(Mandatory)][ValidateSet('dev','qa','prod','all')][string]$Environment,
    [string[]]$Components,
    [string]$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,
    [string]$AzdExecutable = 'azd',
    [string]$TerraformExecutable = 'terraform',
    [string]$StateBackupDirectory = (Join-Path $PSScriptRoot '..' 'state-backups'),
    [switch]$SkipRegionValidation,
    [switch]$SkipStateBackup,
    [string[]]$EnabledEnvironmentKeys
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'Modules' 'Telemetry.psm1') -Force

function Resolve-EnabledEnvironmentKeys {
    param(
        [string]$Environment,
        [string[]]$ExplicitKeys
    )

    if ($ExplicitKeys -and $ExplicitKeys.Count -gt 0) {
        return $ExplicitKeys
    }

    switch ($Environment.ToLowerInvariant()) {
        'dev'  { return @('dev') }
        'qa'   { return @('qa_primary', 'qa_secondary') }
        'prod' { return @('prod_primary', 'prod_secondary') }
        'all'  { return @('dev', 'qa_primary', 'qa_secondary', 'prod_primary', 'prod_secondary') }
        default { return @() }
    }
}

function Set-TerraformEnabledEnvironmentContext {
    param([string[]]$Keys)

    $context = [ordered]@{
        PreviousValue = $null
        HadPrevious   = $false
    }

    $existing = Get-Item Env:TF_VAR_enabled_environments -ErrorAction SilentlyContinue
    if ($existing) {
        $context.PreviousValue = $existing.Value
        $context.HadPrevious = $true
    }

    $keysArray = @($Keys)
    if ($keysArray.Count -gt 0) {
        $normalized = @($keysArray | ForEach-Object { $_.ToLowerInvariant() })
        $env:TF_VAR_enabled_environments = (ConvertTo-Json -InputObject $normalized -Compress)
    }
    else {
        Remove-Item Env:TF_VAR_enabled_environments -ErrorAction SilentlyContinue
    }

    return $context
}

function Reset-TerraformEnabledEnvironmentContext {
    param($Context)

    if ($null -eq $Context) {
        return
    }

    if ($Context.HadPrevious) {
        $env:TF_VAR_enabled_environments = $Context.PreviousValue
    }
    else {
        Remove-Item Env:TF_VAR_enabled_environments -ErrorAction SilentlyContinue
    }
}

function Invoke-StateBackup {
    param(
        [string]$TerraformExecutable,
        [string]$TerraformDirectory,
        [string]$Environment,
        [string]$StateBackupDirectory
    )

    if (-not (Test-Path $StateBackupDirectory)) {
        New-Item -ItemType Directory -Path $StateBackupDirectory -Force | Out-Null
    }

    $envBackupFolder = Join-Path $StateBackupDirectory $Environment
    if (-not (Test-Path $envBackupFolder)) {
        New-Item -ItemType Directory -Path $envBackupFolder -Force | Out-Null
    }

    $timestamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ')
    $statePath = Join-Path $envBackupFolder ("$timestamp.tfstate")
    $terraformArgs = @("-chdir=$TerraformDirectory", 'state', 'pull')
    $stateContent = & $TerraformExecutable @terraformArgs
    if ($LASTEXITCODE -ne 0) {
        throw "terraform state pull failed with exit code $LASTEXITCODE"
    }
    $stateContent | Out-File -FilePath $statePath -Encoding utf8 -Force
    return $statePath
}

function Invoke-RegionValidation {
    param(
        [string]$AppName,
        [string]$Environment
    )
    $validator = Join-Path $PSScriptRoot 'Validate-RegionDependencies.ps1'
    if (-not (Test-Path $validator)) {
        Write-Warning 'Validate-RegionDependencies.ps1 not found. Skipping region validation.'
        return
    }
    & $validator -AppName $AppName -Environment $Environment
}

$command = 'azd provision'
$logPrefix = "${Environment}-${AppName}".ToLowerInvariant()
$timer = Start-TelemetryTimer
$status = 'Unknown'
$message = $null
$metadata = @{ app = $AppName; components = $Components }
$resolvedEnabledEnvironmentKeys = Resolve-EnabledEnvironmentKeys -Environment $Environment -ExplicitKeys $EnabledEnvironmentKeys
$metadata.enabledEnvironments = $resolvedEnabledEnvironmentKeys

$tfVarContext = $null

try {
    if (-not $SkipRegionValidation) {
        Invoke-RegionValidation -AppName $AppName -Environment $Environment
    }

    if (-not $SkipStateBackup) {
        Invoke-StateBackup -TerraformExecutable $TerraformExecutable -TerraformDirectory (Join-Path $ProjectRoot 'terraform') -Environment $Environment -StateBackupDirectory $StateBackupDirectory | Out-Null
    }

    $tfVarContext = Set-TerraformEnabledEnvironmentContext -Keys $resolvedEnabledEnvironmentKeys

    Push-Location $ProjectRoot
    try {
        $cmdArgs = @('provision', '--no-prompt', '--environment', $Environment)
        if ($Components) {
            $cmdArgs += @('--components', ($Components -join ','))
        }

        & $AzdExecutable @cmdArgs
        if ($LASTEXITCODE -ne 0) {
            throw "azd provision failed with exit code $LASTEXITCODE"
        }

        $status = 'Success'
        $message = 'azd provision completed successfully.'
    }
    finally {
        Pop-Location
    }
}
catch {
    $status = 'Failed'
    $message = $_.Exception.Message
    throw
}
finally {
    Reset-TerraformEnabledEnvironmentContext -Context $tfVarContext
    $duration = Complete-TelemetryTimer -Stopwatch $timer
    $record = New-TelemetryRecord -Command $command -Environment $Environment -Component 'azd' -Status $status -DurationMs $duration -Message $message -Metadata $metadata
    Write-TelemetryRecord -Record $record -Prefix $logPrefix | Out-Null
}
