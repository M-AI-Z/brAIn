[CmdletBinding()]
param([string]$RepositoryRoot = '')

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
if ([string]::IsNullOrWhiteSpace($RepositoryRoot)) {
  $RepositoryRoot = Split-Path -Parent $PSScriptRoot
}
$RepositoryRoot = (Resolve-Path -LiteralPath $RepositoryRoot).Path

& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $RepositoryRoot 'tools\validate.ps1') -RepositoryRoot $RepositoryRoot
if ($LASTEXITCODE -ne 0) {
  exit $LASTEXITCODE
}

$releaseDirectory = Join-Path $RepositoryRoot 'builds\brAIn-windows'
$releaseExecutable = Join-Path $releaseDirectory 'brAIn.exe'
$releaseArchive = Join-Path $RepositoryRoot 'builds\brAIn-windows-x64.zip'
$manifestPath = Join-Path $releaseDirectory 'SHA256SUMS.txt'
foreach ($requiredArtifact in @($releaseExecutable, $releaseArchive, $manifestPath)) {
  if (-not (Test-Path -LiteralPath $requiredArtifact -PathType Leaf)) {
    throw "Missing submission artifact: $requiredArtifact"
  }
}

$manifestEntries = @{}
foreach ($line in Get-Content -LiteralPath $manifestPath) {
  if ($line -notmatch '^([0-9a-f]{64})  (.+)$') {
    throw "Malformed SHA256SUMS line: $line"
  }
  $manifestEntries[$Matches[2]] = $Matches[1]
}
foreach ($requiredReleaseFile in @('brAIn.exe', 'JUDGE_TESTING.md', 'LICENSE', 'THIRD_PARTY_NOTICES.md')) {
  if (-not $manifestEntries.ContainsKey($requiredReleaseFile)) {
    throw "Release manifest omits: $requiredReleaseFile"
  }
  $actualHash = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $releaseDirectory $requiredReleaseFile)).Hash.ToLowerInvariant()
  if ($actualHash -ne $manifestEntries[$requiredReleaseFile]) {
    throw "Release hash mismatch: $requiredReleaseFile"
  }
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::OpenRead($releaseArchive)
try {
  $entryNames = @($archive.Entries | ForEach-Object { $_.FullName })
  foreach ($requiredArchiveEntry in @('brAIn.exe', 'JUDGE_TESTING.md', 'LICENSE', 'THIRD_PARTY_NOTICES.md', 'SHA256SUMS.txt')) {
    if ($requiredArchiveEntry -notin $entryNames) {
      throw "Release ZIP omits: $requiredArchiveEntry"
    }
  }
} finally {
  $archive.Dispose()
}

$submissionFiles = @(
  'README.md',
  'docs\DEVPOST_SUBMISSION.md',
  'docs\VIDEO_SCRIPT.md',
  'docs\JUDGE_TESTING.md',
  'docs\SUBMISSION_HANDOFF.md',
  'docs\AI_USAGE_DISCLOSURE.md',
  'THIRD_PARTY_NOTICES.md'
)
$placeholderHits = @($submissionFiles | ForEach-Object {
  Select-String -LiteralPath (Join-Path $RepositoryRoot $_) -Pattern '\b(TODO|TBD|FIXME)\b'
})
if ($placeholderHits.Count -gt 0) {
  $placeholderHits | ForEach-Object { Write-Error $_.ToString() }
  throw 'Submission-facing file contains an unresolved TODO/TBD/FIXME.'
}

$externalPlaceholders = @(Select-String -LiteralPath (Join-Path $RepositoryRoot 'docs\DEVPOST_SUBMISSION.md') -Pattern '\[HUMAN REQUIRED\]')
if ($externalPlaceholders.Count -ne 5) {
  throw "Devpost package must isolate exactly five external URL/identity placeholders; found $($externalPlaceholders.Count)."
}

$videoScriptPath = Join-Path $RepositoryRoot 'docs\VIDEO_SCRIPT.md'
$videoRows = @(Get-Content -LiteralPath $videoScriptPath | Where-Object { $_ -match '^\| \d:\d{2}' })
if ($videoRows.Count -ne 10) {
  throw "Video script must contain the ten timed narration rows; found $($videoRows.Count)."
}
$voiceoverText = ($videoRows | ForEach-Object {
  if ($_ -notmatch '\| "([^"]+)" \|$') {
    throw "Malformed video narration row: $_"
  }
  $Matches[1]
}) -join ' '
$voiceoverWords = @([regex]::Matches($voiceoverText, "[A-Za-z0-9]+(?:[-'][A-Za-z0-9]+)*")).Count
if ($voiceoverWords -gt 350) {
  throw "Video narration is too long for its bounded 2:55 route: $voiceoverWords words."
}
if ($videoRows[-1] -notmatch '^\| \d:\d{2}.*2:55 \|') {
  throw 'Video script does not end at the documented 2:55 maximum.'
}

$archiveHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $releaseArchive).Hash.ToLowerInvariant()
Write-Output 'SUBMISSION_VALIDATION=PASS'
Write-Output "RELEASE_ARCHIVE_SHA256=$archiveHash"
Write-Output "EXTERNAL_PLACEHOLDERS=$($externalPlaceholders.Count)"
Write-Output "VIDEO_NARRATION_WORDS=$voiceoverWords"
exit 0
