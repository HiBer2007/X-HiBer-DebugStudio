param(
    [string]$Version = "0.1.1",
    [switch]$SkipNeoKeil,
    [switch]$SkipFluxScope,
    [switch]$SkipVsix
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

function Build-FluxScope {
    Write-Host "[FluxScope] locate / download artifact"
    $built = Join-Path $fs "src-tauri\target\release\FluxScope.exe"
    if (Test-Path $built) {
        Copy-Item $built (Join-Path $dist "FluxScope.exe") -Force
        return
    }

    $cached = Join-Path $dist "FluxScope.exe"
    if (Test-Path $cached) {
        Write-Host "  using cached dist/FluxScope.exe"
        return
    }

    Write-Host "  no local build; downloading from fork CI..."
    $tmp = Join-Path $env:TEMP ("fluxscope-artifact-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    try {
        gh run download -R HiBer2007/FluxScope --name FluxScope-windows-x64 -D $tmp 2>$null
        $exe = Get-ChildItem $tmp -Recurse -Filter "*.exe" | Select-Object -First 1
        if ($exe) {
            Copy-Item $exe.FullName $cached -Force
            return
        }
    } catch {
        Write-Host "  download failed: $($_.Exception.Message)"
    }
    Write-Warning "FluxScope.exe 未找到：请先在本仓库构建 FluxScope，或运行 CI 后再打包。"
}

if (-not $SkipNeoKeil) { Build-NeoKeil }
if (-not $SkipNeoKeil -and -not $SkipVsix) { Package-Vsix }
if (-not $SkipFluxScope) { Build-FluxScope }

Write-Host "[Stage] launcher + docs"
Copy-Item (Join-Path $root "launcher\Start-DebugStudio.ps1") $dist -Force
Copy-Item (Join-Path $root "README.md") $dist -Force

$launcher = @'
@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Start-DebugStudio.ps1" %*
'@
Set-Content -Path (Join-Path $dist "Start-DebugStudio.cmd") -Value $launcher -Encoding ascii

$zip = Join-Path $dist ("X-HiBer-DebugStudio-{0}-win64.zip" -f $Version)
if (Test-Path $zip) { Remove-Item $zip -Force }
# 防止旧发布 zip 被再次打进新 zip
Get-ChildItem $dist -Filter "X-HiBer-DebugStudio-*.zip" -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -ne $zip } | Remove-Item -Force
$shaFile = Join-Path $dist "SHA256SUMS.txt"
if (Test-Path $shaFile) { Remove-Item $shaFile -Force }
# 清理旧版本 vsix，避免打进发布包
Get-ChildItem $dist -Filter "xh-neokeil-debug-*.vsix" -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -ne ("xh-neokeil-debug-{0}.vsix" -f $Version) } | Remove-Item -Force
Compress-Archive -Path (Join-Path $dist "*") -DestinationPath $zip -Force

Get-ChildItem (Join-Path $dist "*.exe"), (Join-Path $dist "*.vsix"), $zip | ForEach-Object {
    $hash = (Get-FileHash $_.FullName -Algorithm SHA256).Hash
    "{0}  {1}" -f $hash, $_.Name
} | Tee-Object -FilePath (Join-Path $dist "SHA256SUMS.txt")

Write-Host "`nDone. Output: $dist"
