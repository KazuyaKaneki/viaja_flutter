param(
    [string]$FlutterDir = "g:\Projects\viaja_flutter",
    [string]$LaravelPublicAppDir = "g:\Projects\viaja_laravel\public\app",
    [string]$BaseHref = "/app/"
)

$ErrorActionPreference = "Stop"

Push-Location $FlutterDir
try {
    Write-Host "Building Flutter Web (--base-href $BaseHref)..." -ForegroundColor Cyan
    flutter build web --release --base-href $BaseHref
    if ($LASTEXITCODE -ne 0) {
        throw "flutter build web failed with exit code $LASTEXITCODE"
    }

    $webBuildDir = Join-Path $FlutterDir "build\web"
    if (-not (Test-Path $webBuildDir)) {
        throw "Web build directory not found: $webBuildDir"
    }

    Write-Host "Syncing build\web to $LaravelPublicAppDir..." -ForegroundColor Cyan
    if (Test-Path $LaravelPublicAppDir) {
        Remove-Item -Recurse -Force $LaravelPublicAppDir
    }
    New-Item -ItemType Directory -Path $LaravelPublicAppDir -Force | Out-Null
    Copy-Item -Path (Join-Path $webBuildDir "*") -Destination $LaravelPublicAppDir -Recurse -Force

    Write-Host "Done! Flutter Web embedded at $LaravelPublicAppDir" -ForegroundColor Green
} finally {
    Pop-Location
}
