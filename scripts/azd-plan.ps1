[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$AppName,
    [Parameter(Mandatory)][ValidateSet('dev','qa','prod')][string]$Environment,
    [Parameter(Mandatory)][string]$TfVarsPath,
    [string]$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,
    [string]$TerraformExecutable = 'terraform',
    [string]$PlanOutput = 'plan.tfplan',
    [string[]]$Components,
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
    $statePath = Join-Path $envBackupFolder ("$timestamp.pre-plan.tfstate")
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
        [string]$Environment,
        [string]$TfVarsPath
    )
    $validator = Join-Path $PSScriptRoot 'Validate-RegionDependencies.ps1'
    if (-not (Test-Path $validator)) {
        Write-Warning 'Validate-RegionDependencies.ps1 not found. Skipping region validation.'
        return
    }
    & $validator -AppName $AppName -Environment $Environment -TfVarsPath $TfVarsPath
}

$command = 'terraform plan'
$logPrefix = "plan-${Environment}-${AppName}".ToLowerInvariant()
$timer = Start-TelemetryTimer
$status = 'Unknown'
$message = $null
$metadata = @{ app = $AppName; tfvars = $TfVarsPath; components = $Components }
$resolvedEnabledEnvironmentKeys = Resolve-EnabledEnvironmentKeys -Environment $Environment -ExplicitKeys $EnabledEnvironmentKeys
$metadata.enabledEnvironments = $resolvedEnabledEnvironmentKeys

$terraformDirectory = Join-Path $ProjectRoot 'terraform'
$stateBackupDirectory = Join-Path $ProjectRoot 'state-backups'
$tfVarsFullPath = if ([System.IO.Path]::IsPathRooted($TfVarsPath)) {
    $TfVarsPath
}
else {
    Join-Path $ProjectRoot $TfVarsPath
}

if (-not (Test-Path $tfVarsFullPath)) {
    throw "Given variables file $tfVarsFullPath does not exist."
}

$metadata.tfvars = $tfVarsFullPath

$tfVarContext = $null

try {
    $tfVarContext = Set-TerraformEnabledEnvironmentContext -Keys $resolvedEnabledEnvironmentKeys
    if (-not $SkipRegionValidation) {
        Invoke-RegionValidation -AppName $AppName -Environment $Environment -TfVarsPath $TfVarsPath
    }

    if (-not $SkipStateBackup) {
        Invoke-StateBackup -TerraformExecutable $TerraformExecutable -TerraformDirectory $terraformDirectory -Environment $Environment -StateBackupDirectory $stateBackupDirectory | Out-Null
    }

    $planPath = Join-Path $ProjectRoot $PlanOutput
    $tfArgs = @("-chdir=$terraformDirectory", 'plan', "-var-file=$tfVarsFullPath", "-out=$planPath")
    if ($Components) {
        foreach ($component in $Components) {
            $tfArgs += @('-target', $component)
        }
    }

    & $TerraformExecutable @tfArgs
    if ($LASTEXITCODE -ne 0) {
        throw "terraform plan failed with exit code $LASTEXITCODE"
    }
    $status = 'Success'
    $message = "Plan written to $planPath"
}
catch {
    $status = 'Failed'
    $message = $_.Exception.Message
    throw
}
finally {
    Reset-TerraformEnabledEnvironmentContext -Context $tfVarContext
    $duration = Complete-TelemetryTimer -Stopwatch $timer
    $record = New-TelemetryRecord -Command $command -Environment $Environment -Component 'terraform' -Status $status -DurationMs $duration -Message $message -Metadata $metadata
    Write-TelemetryRecord -Record $record -Prefix $logPrefix | Out-Null
}
