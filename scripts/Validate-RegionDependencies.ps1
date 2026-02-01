[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$AppName,
    [Parameter(Mandatory)][ValidateSet('dev','qa','prod','all')][string]$Environment,
    [string]$RegionConfigPath = (Join-Path $PSScriptRoot '..' 'config' 'allowed-regions.json'),
    [string[]]$RequestedRegions,
    [string]$TfVarsPath,
    [string]$AzExecutable = 'az'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-RequestedRegionsFromTfVars {
    param([string]$TfVarsPath)
    if (-not $TfVarsPath) { return @() }
    if (-not (Test-Path $TfVarsPath)) {
        throw "tfvars file '$TfVarsPath' not found."
    }
    $content = Get-Content -Path $TfVarsPath -Raw
    $pattern = '(?<key>\w+_region)\s*=\s*"(?<value>[a-z0-9-]+)"'
    $matches = [regex]::Matches($content, $pattern)
    return $matches | ForEach-Object { $_.Groups['value'].Value }
}

function Read-AllowedRegions {
    param([string]$RegionConfigPath)
    if (-not (Test-Path $RegionConfigPath)) {
        throw "Region config '$RegionConfigPath' not found."
    }
    $json = Get-Content -Path $RegionConfigPath -Raw | ConvertFrom-Json
    return $json.allowedRegions
}

$allowedRegions = Read-AllowedRegions -RegionConfigPath $RegionConfigPath
$regionsToCheck = @()
if ($RequestedRegions) {
    $regionsToCheck = $RequestedRegions
}
elseif ($TfVarsPath) {
    $regionsToCheck = Get-RequestedRegionsFromTfVars -TfVarsPath $TfVarsPath
}

if (-not $regionsToCheck) {
    Write-Verbose 'No regions supplied; skipping enforcement.'
    return
}

$invalidRegions = @()
foreach ($region in $regionsToCheck) {
    if ($allowedRegions -notcontains $region) {
        $invalidRegions += $region
    }
}

if ($invalidRegions.Count -gt 0) {
    throw "App '$AppName' environment '$Environment' requested unsupported regions: $($invalidRegions -join ', ')"
}

# TODO: Use az account list-locations + az cognitiveservices usage to verify SKU availability
Write-Verbose "Region validation passed for $AppName/$Environment with regions: $($regionsToCheck -join ', ')"
