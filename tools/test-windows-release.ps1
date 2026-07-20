[CmdletBinding()]
param([string]$RepositoryRoot = '')

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
if ([string]::IsNullOrWhiteSpace($RepositoryRoot)) {
  $RepositoryRoot = Split-Path -Parent $PSScriptRoot
}
$RepositoryRoot = (Resolve-Path -LiteralPath $RepositoryRoot).Path
$releaseExecutable = Join-Path $RepositoryRoot 'builds\brAIn-windows\brAIn.exe'
if (-not (Test-Path -LiteralPath $releaseExecutable -PathType Leaf)) {
  throw "Missing exported build: $releaseExecutable"
}

$logPath = Join-Path $RepositoryRoot '.godot\automation-exported-build.log'
$arguments = @('--headless', '--rendering-method', 'gl_compatibility', '--quit-after', '2', '--log-file', $logPath)
$quotedArguments = $arguments | ForEach-Object { '"' + ($_ -replace '"', '\"') + '"' }
$commandLine = 'start "" /wait "' + $releaseExecutable + '" ' + ($quotedArguments -join ' ')
& cmd.exe /d /c $commandLine
$exitCode = $LASTEXITCODE
if ($exitCode -ne 0) {
  exit $exitCode
}
$logText = Get-Content -Raw -LiteralPath $logPath
if ($logText -notmatch "brAIn G-006 Scientist's Journey launched") {
  throw 'Exported build did not print the expected main-scene launch marker.'
}
if ($logText -match 'SCRIPT ERROR|WARNING:|ERROR:') {
  throw 'Exported build log contains a warning or error.'
}
Write-Output 'EXPORTED_BUILD_LAUNCH=PASS'
Write-Output "EXPORTED_BUILD_LOG=$logPath"
exit 0
