param(
    [string]$ProviderName = "azurerm",
    [string]$ProviderVersion = "4.67.0",
    [string]$MirrorRoot = "C:\\TerraformMirror",
    [string[]]$Platforms = @("windows_amd64", "linux_amd64", "darwin_amd64"),
    [string]$TerraformDir = (Join-Path $PSScriptRoot ".." "terraform"),
    [switch]$RunInit
)

$ErrorActionPreference = 'Stop'
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12

$hashiCorpBaseUrl = "https://releases.hashicorp.com"
$baseUrl = "$hashiCorpBaseUrl/terraform-provider-$ProviderName/$ProviderVersion"
$mirrorPath = Join-Path $MirrorRoot "registry.terraform.io/hashicorp/$ProviderName/$ProviderVersion"

if (-not (Test-Path -Path $mirrorPath)) {
    New-Item -ItemType Directory -Path $mirrorPath -Force | Out-Null
}

# Download checksum files once per version for validation and mirror completeness.
$checksumFile = "terraform-provider-${ProviderName}_${ProviderVersion}_SHA256SUMS"
$checksumSig  = "${checksumFile}.sig"
Invoke-WebRequest -Uri "$baseUrl/$checksumFile" -OutFile (Join-Path $mirrorPath $checksumFile) -UseBasicParsing
Invoke-WebRequest -Uri "$baseUrl/$checksumSig"  -OutFile (Join-Path $mirrorPath $checksumSig)  -UseBasicParsing

foreach ($platform in $Platforms) {
    $parts = $platform.Split('_', 2)
    if ($parts.Count -ne 2) {
        throw "Platform entry '$platform' must be in format os_arch (e.g., windows_amd64)."
    }

    $os   = $parts[0]
    $arch = $parts[1]
    $fileName   = "terraform-provider-${ProviderName}_${ProviderVersion}_${os}_${arch}.zip"
    $downloadUrl = "$baseUrl/$fileName"
    $destination = Join-Path $mirrorPath $fileName

    Write-Host "Downloading $fileName ..."
    Invoke-WebRequest -Uri $downloadUrl -OutFile $destination -UseBasicParsing

    # Optional integrity check using the downloaded SHA256SUMS file.
    $expectedHash = (Select-String -Path (Join-Path $mirrorPath $checksumFile) -Pattern [regex]::Escape($fileName)).Line.Split(' ')[0]
    $actualHash = (Get-FileHash -Algorithm SHA256 -Path $destination).Hash.ToLower()
    if ($expectedHash -ne $actualHash) {
        throw "Hash mismatch for $fileName. Expected $expectedHash, got $actualHash."
    }
}

Write-Host "Provider binaries downloaded to $mirrorPath" -ForegroundColor Green

if ($RunInit) {
    Push-Location $TerraformDir
    try {
        terraform init -upgrade
    }
    finally {
        Pop-Location
    }
}
