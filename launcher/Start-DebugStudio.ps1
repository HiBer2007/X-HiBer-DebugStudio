param(
    [string]$Elf = "",
    [string]$Gdb = "arm-none-eabi-gdb",
    [string]$Mode = "openocd",
    [int]$Port = 7890,
    [switch]$NoNeoKeil,
    [switch]$NoFluxScope,
    [switch]$OpenBrowser
)

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

if (-not $NoNeoKeil) {
    $nk = Join-Path $here "neokeil-debug.exe"
    if (-not (Test-Path $nk)) { throw "缺少 neokeil-debug.exe（请解压完整发布包）" }
    $args = @("--port", "$Port")
    if ($Elf) {
        $args += @("--elf", $Elf, "--gdb", $Gdb, "--mode", $Mode)
    } else {
        $args += "--no-start"
    }
    Write-Host "[start] neokeil-debug $($args -join ' ')"
    Start-Process -FilePath $nk -ArgumentList $args -WorkingDirectory $here | Out-Null

    if ($OpenBrowser) {
        for ($i = 0; $i -lt 40; $i++) {
            Start-Sleep -Milliseconds 150
            try {
                $r = Invoke-WebRequest -Uri "http://127.0.0.1:$Port/api/rpc" -Method Post `
                        -ContentType "application/json" -Body '{"method":"status","params":{}}' `
                        -UseBasicParsing -TimeoutSec 1
                if ($r.StatusCode -eq 200) { break }
            } catch { }
        }
        Start-Process "http://127.0.0.1:$Port/"
    }
}

if (-not $NoFluxScope) {
    $fx = Join-Path $here "FluxScope.exe"
    if (Test-Path $fx) {
        Write-Host "[start] FluxScope"
        Start-Process -FilePath $fx -WorkingDirectory $here | Out-Null
    } else {
        Write-Warning "未找到 FluxScope.exe，跳过示波器。"
    }
}

Write-Host "`nNeoKeil: http://127.0.0.1:$Port/   (FluxScope 右下角胶囊会显示状态)"
