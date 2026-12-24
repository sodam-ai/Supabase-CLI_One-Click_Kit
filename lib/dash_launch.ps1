# =====================================================
#  대시보드 창 시작기 (.bat 가 부릅니다)
#  종료 코드 0 = 창이 떴음 / 1 = 못 띄움(.bat 가 예전 검은 창으로 이어감)
# =====================================================
param(
    [ValidateSet('home', 'install', 'all', 'uninstall')][string]$Screen = 'home',
    [int]$TimeoutSec = 30
)
$ErrorActionPreference = 'Stop'
try {
    . (Join-Path $PSScriptRoot 'dash_core.ps1')
    $kit = Split-Path -Parent $PSScriptRoot

    # 다운로드 차단(Mark of the Web) 해제 - lib\start.ps1 과 같은 동작
    try { Get-ChildItem -LiteralPath $kit -Recurse -File -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue } catch {}

    $browser = Find-KitBrowser
    if (-not $browser) { exit 1 }

    $work = Join-Path $env:TEMP ('sodam-supabase-kit-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $work | Out-Null
    Write-Host ''
    Write-Host '  창을 여는 중입니다... 잠시만 기다려 주세요.'

    $server = Join-Path $PSScriptRoot 'dash_server.ps1'
    $argStr = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$server`" -WorkDir `"$work`" -Browser `"$browser`" -Screen $Screen"
    Start-Process -FilePath 'powershell.exe' -ArgumentList $argStr -WindowStyle Hidden

    $until = (Get-Date).AddSeconds($TimeoutSec)
    while ((Get-Date) -lt $until) {
        if (Test-Path -LiteralPath (Join-Path $work 'ready')) { exit 0 }
        if (Test-Path -LiteralPath (Join-Path $work 'fail')) { exit 1 }
        Start-Sleep -Milliseconds 200
    }
    Set-Content -LiteralPath (Join-Path $work 'abort') -Value '1'
    exit 1
} catch {
    exit 1
}
