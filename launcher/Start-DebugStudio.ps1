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
    if (-not (Test-Path $nk)) { throw "missing neokeil-debug.exe (unpack the full release zip)" }
    $nkArgs = @("--port", "$Port")
    if ($Elf) {
        $nkArgs += @("--elf", $Elf, "--gdb", $Gdb, "--mode", $Mode)
    } else {
        $nkArgs += "--no-start"
    }
    Write-Host "[start] neokeil-debug $($nkArgs -join ' ')"
    Start-Process -FilePath $nk -ArgumentList $nkArgs -WorkingDirectory $here | Out-Null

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
        Write-Warning "FluxScope.exe not found, skipping oscilloscope."
    }
}

Write-Host ""
Write-Host "NeoKeil: http://127.0.0.1:$Port/  (FluxScope status pill shows NeoKeil state)"
