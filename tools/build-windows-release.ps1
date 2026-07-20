[CmdletBinding()]
param(
  [string]$RepositoryRoot = '',
  [string]$ConsoleExecutable = 'C:\Users\User\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe'
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

if ([string]::IsNullOrWhiteSpace($RepositoryRoot)) {
  $RepositoryRoot = Split-Path -Parent $PSScriptRoot
}
$RepositoryRoot = (Resolve-Path -LiteralPath $RepositoryRoot).Path
$ConsoleExecutable = (Resolve-Path -LiteralPath $ConsoleExecutable).Path
if (-not $ConsoleExecutable.EndsWith('_console.exe', [StringComparison]::OrdinalIgnoreCase)) {
  throw "Release export requires the pinned Godot console executable: $ConsoleExecutable"
}

$releaseDirectory = Join-Path $RepositoryRoot 'builds\brAIn-windows'
$releaseExecutable = Join-Path $releaseDirectory 'brAIn.exe'
$releaseArchive = Join-Path $RepositoryRoot 'builds\brAIn-windows-x64.zip'
New-Item -ItemType Directory -Force -Path $releaseDirectory | Out-Null

$arguments = @(
  '--headless',
  '--rendering-method', 'gl_compatibility',
  '--path', $RepositoryRoot,
  '--export-release', 'Windows Desktop',
  $releaseExecutable,
  '--log-file', (Join-Path $RepositoryRoot '.godot\automation-export.log')
)
& $ConsoleExecutable @arguments
if ($LASTEXITCODE -ne 0) {
  exit $LASTEXITCODE
}
if (-not (Test-Path -LiteralPath $releaseExecutable -PathType Leaf)) {
  throw "Godot reported success but did not create: $releaseExecutable"
}

Copy-Item -LiteralPath (Join-Path $RepositoryRoot 'LICENSE') -Destination $releaseDirectory -Force
Copy-Item -LiteralPath (Join-Path $RepositoryRoot 'THIRD_PARTY_NOTICES.md') -Destination $releaseDirectory -Force
Copy-Item -LiteralPath (Join-Path $RepositoryRoot 'docs\JUDGE_TESTING.md') -Destination $releaseDirectory -Force

$manifestPath = Join-Path $releaseDirectory 'SHA256SUMS.txt'
$manifestLines = @(Get-ChildItem -LiteralPath $releaseDirectory -File | Where-Object {
  $_.Name -ne 'SHA256SUMS.txt'
} | Sort-Object Name | ForEach-Object {
  $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $_.FullName).Hash.ToLowerInvariant()
  "$hash  $($_.Name)"
})
Set-Content -LiteralPath $manifestPath -Value $manifestLines -Encoding Ascii

if (Test-Path -LiteralPath $releaseArchive) {
  Remove-Item -LiteralPath $releaseArchive -Force
}
Compress-Archive -Path (Join-Path $releaseDirectory '*') -DestinationPath $releaseArchive -CompressionLevel Optimal
$archiveHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $releaseArchive).Hash.ToLowerInvariant()
Write-Output "WINDOWS_EXPORT=$releaseExecutable"
Write-Output "WINDOWS_ARCHIVE=$releaseArchive"
Write-Output "WINDOWS_ARCHIVE_SHA256=$archiveHash"
exit 0
