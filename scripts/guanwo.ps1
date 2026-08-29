param(
    [Parameter(Position = 0)]
    [string]$Command = "help"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")

if (-not $env:PUB_HOSTED_URL) {
    $env:PUB_HOSTED_URL = "https://pub.flutter-io.cn"
}
if (-not $env:FLUTTER_STORAGE_BASE_URL) {
    $env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"
}

function Show-Help {
    Write-Host "Guanwo development commands:"
    Write-Host "  .\scripts\guanwo.ps1 help      Show this help"
    Write-Host "  .\scripts\guanwo.ps1 get       Install Flutter dependencies"
    Write-Host "  .\scripts\guanwo.ps1 format    Format Dart source"
    Write-Host "  .\scripts\guanwo.ps1 analyze   Run static analysis"
    Write-Host "  .\scripts\guanwo.ps1 test      Run tests"
    Write-Host "  .\scripts\guanwo.ps1 check     Check formatting, analysis, and tests"
    Write-Host "  .\scripts\guanwo.ps1 build     Build the release Web app"
    Write-Host "  .\scripts\guanwo.ps1 run       Run the app in Chrome"
    Write-Host "  .\scripts\guanwo.ps1 clean     Remove build outputs"
}

function Invoke-Flutter {
    param([string[]]$FlutterArguments)

    & flutter @FlutterArguments
    if ($LASTEXITCODE -ne 0) {
        throw "Flutter command failed with exit code $LASTEXITCODE."
    }
}

function Invoke-Dart {
    param([string[]]$DartArguments)

    & dart @DartArguments
    if ($LASTEXITCODE -ne 0) {
        throw "Dart command failed with exit code $LASTEXITCODE."
    }
}

$NormalizedCommand = $Command.ToLowerInvariant()
if ($NormalizedCommand -eq "help") {
    Show-Help
    exit 0
}

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Error "Flutter was not found in PATH. Install Flutter and reopen the terminal."
}

Push-Location $RepoRoot
try {
    switch ($NormalizedCommand) {
        "get" {
            Invoke-Flutter -FlutterArguments @("pub", "get")
        }
        "format" {
            Invoke-Dart -DartArguments @("format", "lib", "test")
        }
        "analyze" {
            Invoke-Flutter -FlutterArguments @("analyze")
        }
        "test" {
            Invoke-Flutter -FlutterArguments @("test")
        }
        "check" {
            Invoke-Flutter -FlutterArguments @("pub", "get")
            Invoke-Dart -DartArguments @(
                "format",
                "--output=none",
                "--set-exit-if-changed",
                "lib",
                "test"
            )
            Invoke-Flutter -FlutterArguments @("analyze")
            Invoke-Flutter -FlutterArguments @("test")
        }
        "build" {
            Invoke-Flutter -FlutterArguments @("pub", "get")
            Invoke-Flutter -FlutterArguments @(
                "build",
                "web",
                "--release",
                "--no-web-resources-cdn",
                "--no-wasm-dry-run"
            )
        }
        "run" {
            Invoke-Flutter -FlutterArguments @("pub", "get")
            Invoke-Flutter -FlutterArguments @(
                "run",
                "-d",
                "chrome",
                "--no-web-resources-cdn"
            )
        }
        "clean" {
            Invoke-Flutter -FlutterArguments @("clean")
        }
        default {
            Show-Help
            throw "Unknown command: $Command"
        }
    }
}
finally {
    Pop-Location
}
