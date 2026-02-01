[CmdletBinding()]
param(
    [Parameter()][ValidateSet('dev','qa','prod','all')][string]$Environment = 'dev',
    [Parameter()][string]$LogDirectory = (Join-Path $PSScriptRoot 'logs'),
    [switch]$AsJson
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-LatestLogFile {
    param([string]$Environment,[string]$LogDirectory)
    if (-not (Test-Path $LogDirectory)) {
        throw "Log directory '$LogDirectory' does not exist."
    }
    $filter = "${Environment}-*.log.jsonl"
    $files = Get-ChildItem -Path $LogDirectory -Filter $filter -File | Sort-Object LastWriteTime -Descending
    if (-not $files) {
        throw "No telemetry files found for environment '$Environment'."
    }
    return $files[0].FullName
}

$logFile = Get-LatestLogFile -Environment $Environment -LogDirectory $LogDirectory
$entries = Get-Content -Path $logFile | ForEach-Object { $_ | ConvertFrom-Json }

if ($AsJson) {
    $entries | ConvertTo-Json -Depth 6
    return
}

$rows = $entries | Select-Object timestamp, command, component, status, durationMs, message
$rows | Format-Table | Out-String | Write-Output
