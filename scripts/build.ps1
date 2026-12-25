# ============================================================
# build.ps1 - Generate STL files for 3D printing from .scad sources
# Usage: powershell -ExecutionPolicy Bypass -File .\build.ps1
# ============================================================

$ErrorActionPreference = "Stop"
$root    = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$frame   = Join-Path $root "frame"
$build   = Join-Path $root "build"

# --- Find OpenSCAD ---
function Find-OpenSCAD {
    $candidates = @(
        (Get-Command openscad.exe -ErrorAction SilentlyContinue).Source,
        "C:\Program Files\OpenSCAD\openscad.exe",
        "C:\Program Files (x86)\OpenSCAD\openscad.exe"
    ) | Where-Object { $_ }

    foreach ($c in $candidates) {
        if (Test-Path $c) { return $c }
    }
    throw "OpenSCAD not found. Install from https://openscad.org/ or add to PATH."
}

$openscad = Find-OpenSCAD
Write-Host "OpenSCAD: $openscad" -ForegroundColor Cyan

# --- Prepare output dir ---
if (Test-Path $build) { Remove-Item "$build\*" -Force -Recurse }
New-Item -ItemType Directory -Force -Path $build | Out-Null

# --- Plates to render ---
$plates = @(
    @{ src = "plate0.scad"; out = "plate0.stl" },
    @{ src = "plate1.scad"; out = "plate1.stl" },
    @{ src = "plate2.scad"; out = "plate2.stl" }
)

# --- Render ---
$failed = 0
foreach ($p in $plates) {
    $srcPath = Join-Path $frame $p.src
    $outPath = Join-Path $build $p.out

    if (-not (Test-Path $srcPath)) {
        Write-Host "  [SKIP] $($p.src): file not found" -ForegroundColor Yellow
        continue
    }

    Write-Host "  Rendering $($p.src) -> $($p.out) ..." -NoNewline
    $sw = [System.Diagnostics.Stopwatch]::StartNew()

    $tmpOut = [System.IO.Path]::GetTempFileName()
    $tmpErr = [System.IO.Path]::GetTempFileName()
    $proc = Start-Process -FilePath $openscad `
        -ArgumentList "-o `"$outPath`" `"$srcPath`"" `
        -NoNewWindow -Wait -PassThru `
        -RedirectStandardOutput $tmpOut `
        -RedirectStandardError $tmpErr
    $code = $proc.ExitCode
    $sw.Stop()

    if ($code -ne 0) {
        Write-Host " FAILED (exit $code)" -ForegroundColor Red
        $logText = ((Get-Content $tmpOut -ErrorAction SilentlyContinue) + `
                   (Get-Content $tmpErr -ErrorAction SilentlyContinue)) | Where-Object { $_.Trim() }
        if ($logText) { $logText | ForEach-Object { Write-Host "    $_" -ForegroundColor DarkGray } }
        Remove-Item $tmpOut, $tmpErr -Force -ErrorAction SilentlyContinue
        $failed++
    } else {
        $size = [math]::Round((Get-Item $outPath).Length / 1KB)
        Write-Host " OK (${sw.Elapsed.TotalSeconds:F0}s, ${size} KB)" -ForegroundColor Green
        Remove-Item $tmpOut, $tmpErr -Force -ErrorAction SilentlyContinue
    }
}

# --- Summary ---
Write-Host ""
if ($failed -gt 0) {
    Write-Host "Build FAILED: $failed of $($plates.Count) plates" -ForegroundColor Red
    exit 1
} else {
    Write-Host "Build OK: $($plates.Count)/$($plates.Count) plates -> build/" -ForegroundColor Green
    Get-ChildItem $build | ForEach-Object {
        Write-Host ("  {0,-25s} {1,8:N0} KB" -f $_.Name, ($_.Length / 1KB))
    }
}

