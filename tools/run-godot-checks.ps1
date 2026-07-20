[CmdletBinding()]
param(
  [ValidateSet('Version', 'G001', 'G002', 'G003A', 'G003AInteraction', 'G003BDemo', 'G004', 'G004Interaction', 'G005', 'G005Demo', 'G005Interaction', 'G006', 'G006Journey', 'G006Interaction', 'EditorImport', 'MainLaunch')]
  [string]$Check = 'G002',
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
  throw "Automated Godot checks require the 4.6.3 console executable; refusing: $ConsoleExecutable"
}

$arguments = switch ($Check) {
  'Version' { @('--version') }
  'G001' { @('--headless', '--path', $RepositoryRoot, '--script', 'res://tests/run_g001_tests.gd') }
  # G-002 instantiates the presentation Node for structural integration checks.
  # Keep it headless and force the verified renderer in case Windows creates a
  # native child process for presentation resources.
  'G002' { @('--headless', '--rendering-method', 'gl_compatibility', '--path', $RepositoryRoot, '--script', 'res://tests/run_g002_tests.gd') }
  'G003A' { @('--headless', '--rendering-method', 'gl_compatibility', '--path', $RepositoryRoot, '--script', 'res://tests/run_g003a_tests.gd') }
  # Sole bounded rendered automation: captures evidence and quits itself.
  'G003AInteraction' { @('--rendering-method', 'gl_compatibility', '--path', $RepositoryRoot, '--script', 'res://tests/run_g003a_interaction_checks.gd') }
  'G003BDemo' { @('--headless', '--rendering-method', 'gl_compatibility', '--path', $RepositoryRoot, '--script', 'res://tests/run_g003b_demo_driver.gd') }
  'G004' { @('--headless', '--rendering-method', 'gl_compatibility', '--path', $RepositoryRoot, '--script', 'res://tests/run_g004_tests.gd') }
  'G004Interaction' { @('--rendering-method', 'gl_compatibility', '--path', $RepositoryRoot, '--script', 'res://tests/run_g004_interaction_checks.gd') }
  'G005' { @('--headless', '--rendering-method', 'gl_compatibility', '--path', $RepositoryRoot, '--script', 'res://tests/run_g005_tests.gd') }
  'G005Demo' { @('--headless', '--rendering-method', 'gl_compatibility', '--path', $RepositoryRoot, '--script', 'res://tests/run_g005_demo_driver.gd') }
  'G005Interaction' { @('--rendering-method', 'gl_compatibility', '--path', $RepositoryRoot, '--script', 'res://tests/run_g005_interaction_checks.gd') }
  'G006' { @('--headless', '--rendering-method', 'gl_compatibility', '--path', $RepositoryRoot, '--script', 'res://tests/run_g006_tests.gd') }
  'G006Journey' { @('--headless', '--rendering-method', 'gl_compatibility', '--path', $RepositoryRoot, '--script', 'res://tests/run_g006_journey_driver.gd') }
  'G006Interaction' { @('--rendering-method', 'gl_compatibility', '--path', $RepositoryRoot, '--script', 'res://tests/run_g006_interaction_checks.gd') }
  'EditorImport' { @('--headless', '--editor', '--path', $RepositoryRoot, '--quit') }
  'MainLaunch' { @('--headless', '--path', $RepositoryRoot, '--quit-after', '2') }
}

if ($Check -ne 'Version') {
  $arguments += @('--log-file', (Join-Path $RepositoryRoot ".godot\automation-$($Check.ToLowerInvariant()).log"))
}

# The Windows console build is a launcher paired with the native executable.
# Running it through cmd gives automation a stable parent process and exit code.
$commandLine = '""' + $ConsoleExecutable + '" ' + ($arguments -join ' ') + '"'
& cmd.exe /d /c $commandLine
exit $LASTEXITCODE
