$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$packageConfig = Join-Path $projectRoot '.dart_tool/package_config.json'

if ($env:FLUTTER_ROOT) {
    $flutter = Join-Path $env:FLUTTER_ROOT 'bin/flutter.bat'
} elseif ($command = Get-Command flutter.bat -ErrorAction SilentlyContinue) {
    $flutter = $command.Source
} elseif (Test-Path -LiteralPath $packageConfig) {
    $configuredRoot = (Get-Content -Raw -LiteralPath $packageConfig | ConvertFrom-Json).flutterRoot
    if ($configuredRoot) {
        $flutter = Join-Path ([uri]$configuredRoot).LocalPath 'bin/flutter.bat'
    }
}

if (-not $flutter -or -not (Test-Path -LiteralPath $flutter -PathType Leaf)) {
    throw 'Flutter SDK not found. Set FLUTTER_ROOT to the SDK directory for this PowerShell session.'
}

$originalPath = $env:Path
Push-Location -LiteralPath $projectRoot
try {
    $env:Path = "$(Split-Path -Parent $flutter);$originalPath"
    & $flutter @args
    $flutterExitCode = $LASTEXITCODE
} finally {
    $env:Path = $originalPath
    Pop-Location
}
exit $flutterExitCode
