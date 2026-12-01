param(
    [string]$Version = "0.2.4",
    [switch]$SkipNeoKeil,
    [switch]$SkipVsix,
    [switch]$SkipFluxScope
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$dist = Join-Path $root "dist"
$nk = Join-Path $root "third_party\X-HiBer-NeoKeilDebug"
$fs = Join-Path $root "third_party\FluxScope"

New-Item -ItemType Directory -Force -Path $dist | Out-Null

function Build-NeoKeil {
    Write-Host "[NeoKeil] configure + build"
    $build = Join-Path $nk "build"
    $cArgs = @("-S", $nk, "-B", $build, "-DCMAKE_BUILD_TYPE=Release")
    if (Get-Command ninja -ErrorAction SilentlyContinue) { $cArgs += @("-G", "Ninja") }
    if (Test-Path "H:\mingw64\bin\g++.exe") {
        $cArgs += @("-DCMAKE_C_COMPILER=H:/mingw64/bin/gcc.exe",
                    "-DCMAKE_CXX_COMPILER=H:/mingw64/bin/g++.exe")
    }
    cmake @cArgs
    cmake --build $build
    Copy-Item (Join-Path $build "neokeil-debug.exe") (Join-Path $dist "neokeil-debug.exe") -Force
}

function Package-Vsix {
    Write-Host "[VSIX] package"
    & (Join-Path $nk "scripts\package-vscode.ps1") -SkipBackend
    Get-ChildItem (Join-Path $nk "dist\*.vsix") | Copy-Item -Destination $dist -Force
}

function Get-FluxScopeArtifacts {
    Write-Host "[FluxScope] locate integrated app artifacts"
    $rel = Join-Path $fs "src-tauri\target\release"
    $app = Join-Path $rel "X-HiBer-DebugStudio.exe"
    if (-not (Test-Path $app)) { $app = Join-Path $rel "FluxScope.exe" }
    if (Test-Path $app) {
        Copy-Item $app (Join-Path $dist "X-HiBer-DebugStudio.exe") -Force
        Get-ChildItem (Join-Path $rel "bundle\nsis") -Filter "*.exe" -ErrorAction SilentlyContinue |
            Copy-Item -Destination $dist -Force
        return
    }
    if ((Test-Path (Join-Path $dist "X-HiBer-DebugStudio.exe")) -or (Test-Path (Join-Path $dist "FluxScope.exe"))) {
        Write-Host "  using cached integrated app"
        return
    }

    Write-Host "  downloading CI artifact..."
    $tmp = Join-Path $env:TEMP ("debugstudio-artifact-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    gh run download -R HiBer2007/FluxScope --name X-HiBer-DebugStudio-windows-x64 -D $tmp 2>$null
    if (Test-Path $tmp) {
        Get-ChildItem $tmp -Recurse -File | ForEach-Object { Copy-Item $_.FullName $dist -Force }
    }
}

if (-not $SkipNeoKeil) { Build-NeoKeil }
if (-not $SkipNeoKeil -and -not $SkipVsix) { Package-Vsix }
if (-not $SkipFluxScope) { Get-FluxScopeArtifacts }

# 旧产物清理
Get-ChildItem $dist -Filter "xh-neokeil-debug-*.vsix" -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -notmatch ("^xh-neokeil-debug-" + [regex]::Escape($Version) + "\.vsix$") -and $_.Name -notmatch "^xh-neokeil-debug-0\.1\.11\.vsix$" } |
    Remove-Item -Force
Get-ChildItem $dist -Filter "X-HiBer-DebugStudio-*-win64.zip" -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -ne ("X-HiBer-DebugStudio-{0}-win64.zip" -f $Version) } | Remove-Item -Force

Write-Host "[Stage] portable bundle"
Copy-Item (Join-Path $root "README.md") (Join-Path $dist "README.md") -Force

$portableZip = Join-Path $dist ("X-HiBer-DebugStudio-{0}-win64.zip" -f $Version)
if (Test-Path $portableZip) { Remove-Item $portableZip -Force }
$shaFile = Join-Path $dist "SHA256SUMS.txt"
if (Test-Path $shaFile) { Remove-Item $shaFile -Force }
# Portable：主程序 + sidecar + VSIX（不含安装器/其他 zip）
$portableDir = Join-Path $env:TEMP ("studio-portable-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $portableDir | Out-Null
foreach ($f in @("X-HiBer-DebugStudio.exe", "neokeil-debug.exe")) {
    if (Test-Path (Join-Path $dist $f)) { Copy-Item (Join-Path $dist $f) $portableDir -Force }
}
Get-ChildItem $dist -Filter "xh-neokeil-debug-*.vsix" | Where-Object { $_.Name -match "0\.1\.11" } |
    Select-Object -First 1 | ForEach-Object { Copy-Item $_.FullName $portableDir -Force }
Copy-Item (Join-Path $root "README.md") (Join-Path $portableDir "README.md") -Force
Compress-Archive -Path (Join-Path $portableDir "*") -DestinationPath $portableZip -Force
Remove-Item $portableDir -Recurse -Force

$assets = @()
$assets += Get-ChildItem $dist -Filter "X-HiBer-DebugStudio.exe"
$assets += Get-ChildItem $dist -Filter "neokeil-debug.exe"
$assets += Get-ChildItem $dist -Filter "X-HiBer-DebugStudio_*-setup.exe"
$assets += Get-ChildItem $dist -Filter "xh-neokeil-debug-*.vsix" | Where-Object { $_.Name -match "0\.1\.11" } | Select-Object -First 1
$assets += Get-Item $portableZip
$assets | ForEach-Object {
    $h = (Get-FileHash $_.FullName -Algorithm SHA256).Hash
    "{0}  {1}" -f $h, $_.Name
} | Out-File -FilePath $shaFile -Encoding utf8
Get-Content $shaFile

Write-Host "`nDone. Output: $dist"
