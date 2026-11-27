param(
    [Parameter(Mandatory = $true)]
    [string]$Version,

    [switch]$SkipBuild
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Workspace = Split-Path -Parent $Root
$Output = Join-Path $Root "dist"
$Stamp = Get-Date -Format "yyyyMMddHHmmss"
$StageRoot = Join-Path $Output "staging-$Stamp"

New-Item -ItemType Directory -Force -Path $Output | Out-Null
New-Item -ItemType Directory -Force -Path $StageRoot | Out-Null

if (-not $SkipBuild) {
    Write-Host "Building voidbackend..."
    cargo build --release --manifest-path (Join-Path $Workspace "voidbackend/Cargo.toml")
    if ($LASTEXITCODE -ne 0) { throw "voidbackend build failed: $LASTEXITCODE" }

    Write-Host "Building stub..."
    cargo build --release --manifest-path (Join-Path $Workspace "stub/Cargo.toml")
    if ($LASTEXITCODE -ne 0) { throw "stub build failed: $LASTEXITCODE" }

    Write-Host "Building voidclient..."
    & (Join-Path $Workspace "voidclient/build.ps1")
    if ($LASTEXITCODE -ne 0) { throw "voidclient build failed: $LASTEXITCODE" }
}

$BackendStage = Join-Path $StageRoot "backend"
$ClientStage = Join-Path $StageRoot "client"
$StubStage = Join-Path $StageRoot "stub"
New-Item -ItemType Directory -Force -Path $BackendStage, $ClientStage, $StubStage | Out-Null

Copy-Item -LiteralPath (Join-Path $Workspace "voidbackend/target/release/backend.exe") -Destination $BackendStage
Copy-Item -LiteralPath (Join-Path $Workspace "stub/target/release/stub.exe") -Destination $StubStage
Copy-Item -LiteralPath (Join-Path $Workspace "voidclient/dist/client/client.exe") -Destination $ClientStage
Copy-Item -LiteralPath (Join-Path $Workspace "voidclient/dist/client/assets") -Destination $ClientStage -Recurse

$BackendZip = Join-Path $Output "voidbackend-windows-x64.zip"
$ClientZip = Join-Path $Output "voidclient-windows-x64.zip"
$StubZip = Join-Path $Output "stub-windows-x64.zip"

Compress-Archive -Path (Join-Path $BackendStage "*") -DestinationPath $BackendZip -CompressionLevel Optimal -Force
Compress-Archive -Path (Join-Path $ClientStage "*") -DestinationPath $ClientZip -CompressionLevel Optimal -Force
Compress-Archive -Path (Join-Path $StubStage "*") -DestinationPath $StubZip -CompressionLevel Optimal -Force

$Files = @($BackendZip, $ClientZip, $StubZip)
$Lines = foreach ($file in $Files) {
    $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
    "{0}  {1}" -f $hash, (Split-Path -Leaf $file)
}
$Lines | Set-Content -LiteralPath (Join-Path $Output "SHA256SUMS.txt") -Encoding ascii

Write-Host ""
Write-Host "Version $Version packaged in $Output"
$Lines
