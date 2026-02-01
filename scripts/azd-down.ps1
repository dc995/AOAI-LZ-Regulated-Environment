[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)][string]$AppName,
    [Parameter(Mandatory)][ValidateSet('dev','qa','prod','all')][string]$Environment,
    [string]$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,
    [string]$AzdExecutable = 'azd',
    [string]$TerraformExecutable = 'terraform',
    [string]$StateBackupDirectory = (Join-Path $PSScriptRoot '..' 'state-backups'),
    [string]$ResourceGroupName,
    [switch]$SkipAzdTerraformArgsRepair,
    [switch]$UnlockResourceGroupLocks,
    [switch]$UnlockForce,
    [switch]$SkipRegionValidation,
    [switch]$SkipStateBackup
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'Modules' 'Telemetry.psm1') -Force

function Get-AzdEnvironmentValues {
    param(
        [string]$AzdExecutable,
        [string]$Environment
    )

    $azdArgs = @('env', 'get-values', '--environment', $Environment)
    $raw = & $AzdExecutable @azdArgs
    if ($LASTEXITCODE -ne 0) {
        throw "azd env get-values failed with exit code $LASTEXITCODE"
    }

    $values = @{}
    foreach ($line in ($raw -split "`r?`n")) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        if ($line.TrimStart().StartsWith('#')) { continue }
        $idx = $line.IndexOf('=')
        if ($idx -lt 1) { continue }
        $key = $line.Substring(0, $idx).Trim()
        $val = $line.Substring($idx + 1).Trim()
        if ($val.StartsWith('"') -and $val.EndsWith('"') -and $val.Length -ge 2) {
            $val = $val.Substring(1, $val.Length - 2)
        }
        $values[$key] = $val
    }
    return $values
}

function ConvertTo-NormalizedWindowsPath {
    param(
        [Parameter(Mandatory)][string]$Path
    )

    $normalized = $Path -replace '/', '\\'
    $normalized = $normalized -replace '\\\\', '\\'
    return $normalized
}

function Resolve-AbsolutePathFromRepoRoot {
    param(
        [Parameter(Mandatory)][string]$ProjectRoot,
        [Parameter(Mandatory)][string]$Path
    )

    if ([System.IO.Path]::IsPathRooted($Path)) {
        return (ConvertTo-NormalizedWindowsPath -Path $Path)
    }
    $candidate = Join-Path $ProjectRoot $Path
    if (Test-Path -LiteralPath $candidate) {
        return (ConvertTo-NormalizedWindowsPath -Path (Resolve-Path -LiteralPath $candidate).Path)
    }
    return $null
}

function Repair-AzdTerraformArgsIfNeeded {
    param(
        [Parameter(Mandatory)][string]$ProjectRoot,
        [Parameter(Mandatory)][string]$AzdExecutable,
        [Parameter(Mandatory)][string]$Environment
    )

    if ($SkipAzdTerraformArgsRepair) {
        return
    }

    $values = Get-AzdEnvironmentValues -AzdExecutable $AzdExecutable -Environment $Environment
    $updates = @{}

    if ($values.ContainsKey('LOCAL_STATE_PATH') -and -not [string]::IsNullOrWhiteSpace($values['LOCAL_STATE_PATH'])) {
        $localStatePath = ConvertTo-NormalizedWindowsPath -Path $values['LOCAL_STATE_PATH']
        $expectedInit = "-input=false -reconfigure -backend-config=path=$localStatePath"

        $currentInit = $null
        if ($values.ContainsKey('TF_CLI_ARGS_init')) {
            $currentInit = $values['TF_CLI_ARGS_init']
        }

        if ([string]::IsNullOrWhiteSpace($currentInit) -or $currentInit -match "`r|`n" -or $currentInit -notmatch 'backend-config=path=') {
            $updates['TF_CLI_ARGS_init'] = $expectedInit
        }
    }

    foreach ($key in @('TF_CLI_ARGS_plan', 'TF_CLI_ARGS_apply', 'TF_CLI_ARGS_destroy')) {
        if (-not $values.ContainsKey($key)) { continue }
        $val = $values[$key]
        if ([string]::IsNullOrWhiteSpace($val)) { continue }
        if ($val -match '(?:^|\s)-var-file=([^\s]+)') {
            $rawPath = $matches[1].Trim('"')
            $abs = Resolve-AbsolutePathFromRepoRoot -ProjectRoot $ProjectRoot -Path $rawPath
            if (-not $abs) {
                continue
            }
            $normalizedVal = $val -replace [regex]::Escape($rawPath), [regex]::Escape($abs)
            $normalizedVal = $normalizedVal -replace '\\"', '"'
            if ($normalizedVal -ne $val) {
                $updates[$key] = $normalizedVal
            }
        }
    }

    if ($updates.Count -eq 0) {
        return
    }

    $updateSummary = ($updates.GetEnumerator() | ForEach-Object { "- $($_.Key)" }) -join ", "
    Write-Warning "Repairing azd environment '$Environment' terraform args ($updateSummary)."

    foreach ($entry in $updates.GetEnumerator()) {
        if (-not $PSCmdlet.ShouldProcess("azd env '$Environment'", "Set $($entry.Key)")) {
            continue
        }
        $azdSetArgs = @('env', 'set', '--environment', $Environment, "$($entry.Key)=$($entry.Value)")
        & $AzdExecutable @azdSetArgs
        if ($LASTEXITCODE -ne 0) {
            throw "azd env set failed for '$($entry.Key)' with exit code $LASTEXITCODE"
        }
    }
}

function Ensure-AzureSubscriptionContext {
    param(
        [Parameter(Mandatory)][string]$SubscriptionId,
        [string]$TenantId
    )

    $hasSub = & az account list --query "[?id=='$SubscriptionId'] | length(@)" -o tsv
    if ($LASTEXITCODE -ne 0) {
        throw "az account list failed with exit code $LASTEXITCODE"
    }
    if ($hasSub -eq '0') {
        $tenantHint = if (-not [string]::IsNullOrWhiteSpace($TenantId)) { " (expected tenant: $TenantId)" } else { '' }
        throw "Azure CLI is not logged into subscription '$SubscriptionId'$tenantHint. Run: az login --tenant <tenantId> ; az account set --subscription $SubscriptionId"
    }

    $current = & az account show --query id -o tsv
    if ($LASTEXITCODE -ne 0) {
        throw "az account show failed with exit code $LASTEXITCODE"
    }

    if ($current -eq $SubscriptionId) {
        return
    }

    Write-Warning "Azure CLI subscription context is '$current'; switching to '$SubscriptionId'."
    & az account set --subscription $SubscriptionId
    if ($LASTEXITCODE -ne 0) {
        throw "az account set failed with exit code $LASTEXITCODE"
    }
}

function Resolve-TargetResourceGroupName {
    param(
        [string]$ProvidedResourceGroupName,
        [string]$AzdExecutable,
        [string]$Environment
    )

    if (-not [string]::IsNullOrWhiteSpace($ProvidedResourceGroupName)) {
        return $ProvidedResourceGroupName
    }

    $values = Get-AzdEnvironmentValues -AzdExecutable $AzdExecutable -Environment $Environment
    if ($values.ContainsKey('AZURE_RESOURCE_GROUP') -and -not [string]::IsNullOrWhiteSpace($values['AZURE_RESOURCE_GROUP'])) {
        return $values['AZURE_RESOURCE_GROUP']
    }
    if ($values.ContainsKey('AZURE_RESOURCE_GROUP_NAME') -and -not [string]::IsNullOrWhiteSpace($values['AZURE_RESOURCE_GROUP_NAME'])) {
        return $values['AZURE_RESOURCE_GROUP_NAME']
    }

    $tfvarsPath = $null
    if ($values.ContainsKey('TF_CLI_ARGS_destroy') -and -not [string]::IsNullOrWhiteSpace($values['TF_CLI_ARGS_destroy'])) {
        if ($values['TF_CLI_ARGS_destroy'] -match '(?:^|\s)-var-file=([^\s]+)') {
            $tfvarsPath = $matches[1]
        }
    }
    if (-not $tfvarsPath -and $values.ContainsKey('TF_CLI_ARGS_plan') -and -not [string]::IsNullOrWhiteSpace($values['TF_CLI_ARGS_plan'])) {
        if ($values['TF_CLI_ARGS_plan'] -match '(?:^|\s)-var-file=([^\s]+)') {
            $tfvarsPath = $matches[1]
        }
    }

    if (-not $tfvarsPath) {
        throw 'Unable to determine resource group name. Provide -ResourceGroupName or set AZURE_RESOURCE_GROUP in the azd environment.'
    }
    if (-not (Test-Path $tfvarsPath)) {
        $candidate = Join-Path (Get-Location) $tfvarsPath
        if (Test-Path $candidate) {
            $tfvarsPath = $candidate
        }
    }
    if (-not (Test-Path $tfvarsPath)) {
        throw "Unable to infer resource group name because tfvars file was not found at '$tfvarsPath'. Provide -ResourceGroupName."
    }

    $tfvars = Get-Content -Path $tfvarsPath -Raw
    $parsed = @{}
    foreach ($line in ($tfvars -split "`r?`n")) {
        if ($line -match '^\s*#') { continue }
        if ($line -match '^\s*$') { continue }
        if ($line -match '^\s*([A-Za-z0-9_]+)\s*=\s*"([^"]*)"\s*$') {
            $parsed[$matches[1]] = $matches[2]
        }
    }

    $customer = $parsed['customer']
    $app = $parsed['app_name']
    if ([string]::IsNullOrWhiteSpace($customer) -or [string]::IsNullOrWhiteSpace($app)) {
        throw "Unable to infer resource group name from '$tfvarsPath' (missing customer/app_name). Provide -ResourceGroupName."
    }

    $candidateNames = @()
    switch ($Environment) {
        'dev' {
            $region = $parsed['dev_region']
            if (-not [string]::IsNullOrWhiteSpace($region)) {
                $candidateNames += "${customer}-${app}-rg-dev-${region}"
            }
        }
        'qa' {
            $qaPrimary = $parsed['qa_primary_region']
            $qaSecondary = $parsed['qa_secondary_region']
            if (-not [string]::IsNullOrWhiteSpace($qaPrimary)) {
                $candidateNames += "${customer}-${app}-rg-qa-primary-${qaPrimary}"
            }
            if (-not [string]::IsNullOrWhiteSpace($qaSecondary)) {
                $candidateNames += "${customer}-${app}-rg-qa-secondary-${qaSecondary}"
            }
        }
        'prod' {
            $prodPrimary = $parsed['prod_primary_region']
            $prodSecondary = $parsed['prod_secondary_region']
            if (-not [string]::IsNullOrWhiteSpace($prodPrimary)) {
                $candidateNames += "${customer}-${app}-rg-prod-primary-${prodPrimary}"
            }
            if (-not [string]::IsNullOrWhiteSpace($prodSecondary)) {
                $candidateNames += "${customer}-${app}-rg-prod-secondary-${prodSecondary}"
            }
        }
        default {
            throw 'Unable to determine resource group name. Provide -ResourceGroupName or set AZURE_RESOURCE_GROUP in the azd environment.'
        }
    }

    $existing = @()
    foreach ($name in $candidateNames) {
        $exists = & az group exists --name $name -o tsv
        if ($LASTEXITCODE -ne 0) {
            throw "az group exists failed with exit code $LASTEXITCODE"
        }
        if ($exists -eq 'true') {
            $existing += $name
        }
    }
    if ($existing.Count -eq 1) {
        return $existing[0]
    }
    if ($existing.Count -gt 1) {
        throw "Multiple candidate resource groups exist for Environment='$Environment': $($existing -join ', '). Provide -ResourceGroupName to select one."
    }
    throw "No inferred resource groups exist for Environment='$Environment'. Provide -ResourceGroupName or set AZURE_RESOURCE_GROUP in the azd environment."
}

function Remove-CanNotDeleteLocks {
    param(
        [string]$ResourceGroupName,
        [switch]$Force
    )

    $listJson = & az lock list -g $ResourceGroupName -o json
    if ($LASTEXITCODE -ne 0) {
        throw "az lock list failed with exit code $LASTEXITCODE"
    }

    $locks = @()
    if (-not [string]::IsNullOrWhiteSpace($listJson)) {
        $locks = $listJson | ConvertFrom-Json
    }
    $deleteLocks = @($locks | Where-Object { $_.level -eq 'CanNotDelete' })
    if ($deleteLocks.Count -eq 0) {
        Write-Host "No CanNotDelete locks found in resource group '$ResourceGroupName'."
        return
    }

    Write-Warning "Found $($deleteLocks.Count) CanNotDelete lock(s) in resource group '$ResourceGroupName' that can block undeploy." 
    $deleteLocks | Select-Object name, level, notes, id | Format-Table | Out-Host

    if (-not $Force) {
        throw "Refusing to remove locks without -UnlockForce. Re-run with -UnlockResourceGroupLocks -UnlockForce (or use -WhatIf/-Confirm)."
    }

    if (-not $PSCmdlet.ShouldProcess("Resource group '$ResourceGroupName'", "Remove $($deleteLocks.Count) CanNotDelete lock(s)")) {
        return
    }

    foreach ($lock in $deleteLocks) {
        & az lock delete --ids $lock.id
        if ($LASTEXITCODE -ne 0) {
            throw "az lock delete failed for '$($lock.name)' with exit code $LASTEXITCODE"
        }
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
    $statePath = Join-Path $envBackupFolder ("$timestamp.pre-down.tfstate")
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

$command = 'azd down'
$logPrefix = "${Environment}-${AppName}".ToLowerInvariant()
$timer = Start-TelemetryTimer
$status = 'Unknown'
$message = $null
$metadata = @{ app = $AppName }

try {
    if (-not $SkipRegionValidation) {
        Invoke-RegionValidation -AppName $AppName -Environment $Environment
    }

    if (-not $SkipStateBackup) {
        Invoke-StateBackup -TerraformExecutable $TerraformExecutable -TerraformDirectory (Join-Path $ProjectRoot 'terraform') -Environment $Environment -StateBackupDirectory $StateBackupDirectory | Out-Null
    }

    Push-Location $ProjectRoot
    try {
        if ($Environment -ne 'all') {
            Repair-AzdTerraformArgsIfNeeded -ProjectRoot $ProjectRoot -AzdExecutable $AzdExecutable -Environment $Environment

            $values = Get-AzdEnvironmentValues -AzdExecutable $AzdExecutable -Environment $Environment
            if ($values.ContainsKey('AZURE_SUBSCRIPTION_ID') -and -not [string]::IsNullOrWhiteSpace($values['AZURE_SUBSCRIPTION_ID'])) {
                $tenantId = $null
                if ($values.ContainsKey('AZURE_TENANT_ID') -and -not [string]::IsNullOrWhiteSpace($values['AZURE_TENANT_ID'])) {
                    $tenantId = $values['AZURE_TENANT_ID']
                }
                Ensure-AzureSubscriptionContext -SubscriptionId $values['AZURE_SUBSCRIPTION_ID'] -TenantId $tenantId
            }
        }

        if ($UnlockResourceGroupLocks) {
            if ($Environment -eq 'all') {
                throw "-UnlockResourceGroupLocks does not support Environment='all'. Specify a single azd environment (dev/qa/prod)."
            }
            $rg = Resolve-TargetResourceGroupName -ProvidedResourceGroupName $ResourceGroupName -AzdExecutable $AzdExecutable -Environment $Environment
            Remove-CanNotDeleteLocks -ResourceGroupName $rg -Force:$UnlockForce
        }

        # azd uses --environment (or -e) rather than --env
        if (-not $PSCmdlet.ShouldProcess("azd environment '$Environment'", 'Run azd down --force')) {
            return
        }
        $azdDownArgs = @('down', '--no-prompt', '--force', '--environment', $Environment)
        & $AzdExecutable @azdDownArgs
        if ($LASTEXITCODE -ne 0) {
            throw "azd down failed with exit code $LASTEXITCODE"
        }
        $status = 'Success'
        $message = 'azd down completed successfully.'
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
    $duration = Complete-TelemetryTimer -Stopwatch $timer
    $record = New-TelemetryRecord -Command $command -Environment $Environment -Component 'azd' -Status $status -DurationMs $duration -Message $message -Metadata $metadata
    Write-TelemetryRecord -Record $record -Prefix $logPrefix | Out-Null
}
