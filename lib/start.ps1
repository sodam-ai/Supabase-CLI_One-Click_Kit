# =====================================================
#  Supabase CLI 원클릭 키트 - 한국어 안내 화면
#  (시작하기.bat 가 이 파일을 자동으로 실행합니다)
# =====================================================

$ErrorActionPreference = 'Continue'
try { chcp 65001 > $null 2>&1 } catch {}
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

# 이 파일은 lib 폴더 안에 있으므로, 그 부모가 키트 루트입니다.
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root
. (Join-Path $PSScriptRoot 'dash_core.ps1')   # 함수만 정의합니다(연결 상태 읽기에 씀)
# 작업 폴더에 같은 이름의 파일이 있어도 여기서 부르는 검은 창이 그것을 실행하지 않게 합니다.
$env:NoDefaultCurrentDirectoryInExePath = '1'
$BaseWorkdir = $env:SUPABASE_WORKDIR

# 방금 Scoop 으로 설치한 경우에도 supabase 가 인식되도록 PATH 보강
$env:KIT_FROM_START = '1'   # 시작하기.bat 에서 실행됨을 자식 .bat 에 표시 (직접 실행 안내 숨김)
$env:KIT_CLASSIC = '1'      # 검은 창 안에서 부르는 .bat 은 대시보드를 다시 띄우지 않음
$ScoopShims = Join-Path $env:USERPROFILE 'scoop\shims'
if (Test-Path $ScoopShims) { $env:PATH = "$ScoopShims;$env:PATH" }

# 다운로드 차단(Mark of the Web) 자동 해제 — Windows SmartScreen 반복 경고를 줄입니다.
function Unblock-KitOnly {
    $files = @('INSTALL.bat', 'RUN.bat', 'UNINSTALL.bat', '시작하기.bat' | ForEach-Object { Join-Path $Root $_ })
    $files += @(Get-ChildItem -LiteralPath (Join-Path $Root 'lib') -File -ErrorAction SilentlyContinue | ForEach-Object FullName)
    foreach ($f in $files) { try { Unblock-File -LiteralPath $f -ErrorAction Stop } catch {} }
}
Unblock-KitOnly

# ---------- 상태 확인 함수 ----------
function Test-Supabase {
    return [bool](Get-Command supabase -ErrorAction SilentlyContinue)
}
function Get-SupaVersion {
    if (Test-Supabase) {
        try { return (supabase --version 2>$null | Select-Object -First 1) } catch { return '알 수 없음' }
    }
    return $null
}
function Test-LoggedIn {
    # supabase login 토큰은 두 곳 중 하나에 저장됩니다.
    #  1) Windows 자격 증명 관리자(기본) — supabase 가 우선 사용
    #  2) 파일 폴백: %USERPROFILE%\.supabase\access-token
    # 둘 중 하나라도 있으면 로그인된 것으로 봅니다(인터넷 연결 없이 빠르게 판단).
    $t = Join-Path $env:USERPROFILE '.supabase\access-token'
    if (Test-Path $t) { return $true }
    try {
        $cm = cmdkey /list 2>$null | Out-String
        if ($cm -match '(?i)supabase') { return $true }
    } catch {}
    return $false
}
function Test-Docker {
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { return $false }
    try { docker info *> $null; return ($LASTEXITCODE -eq 0) } catch { return $false }
}
# 고른 작업 폴더가 없어졌으면 다른 폴더에서 대신 실행하지 않고, 되돌릴지 물어봅니다.
function Show-NeedFolder($dir) {
    Write-Host ''
    Write-Host "  [멈춤] 고른 작업 폴더를 찾을 수 없습니다: $dir" -ForegroundColor Yellow
    Write-Host '         다른 폴더에서 대신 실행하지 않았습니다. 폴더를 제자리에 두거나 되돌려 주세요.'
    Write-Host ''
    $yn = Read-Host '  키트 폴더로 되돌릴까요? (Y=예 / N=아니오)'
    if ($yn -match '^[Yy]') { Clear-KitWorkDir; Write-Host '  키트 폴더로 되돌렸습니다.' }
    Wait-Enter
}

function Wait-Enter {
    Write-Host ''
    Write-Host '  계속하려면 Enter 키를 누르세요...' -ForegroundColor DarkGray
    [void](Read-Host)
}

# 기존 영어 .bat 를 같은 창에서 실행 (원본은 그대로 보존)
function Invoke-Bat($name) {
    $bat = Join-Path $Root $name
    if (-not (Test-Path $bat)) {
        Write-Host "  [오류] $name 파일을 찾을 수 없습니다." -ForegroundColor Red
        Wait-Enter; return
    }
    # 메뉴를 띄워 둔 사이 창에서 작업 폴더를 바꿨을 수 있으니, 실행 직전에 다시 맞춥니다.
    $null = Set-KitWorkLocation $Root $BaseWorkdir
    cmd /c "`"$bat`""
    # 위 .bat 가 chcp 949 로 콘솔 코드페이지를 바꿨을 수 있으므로,
    # 한국어 화면이 안 깨지도록 UTF-8 로 되돌린다.
    try { chcp 65001 > $null 2>&1 } catch {}
    try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
}

function Show-NeedInstall {
    Write-Host ''
    Write-Host '  [안내] 먼저 Supabase 를 설치해야 합니다.' -ForegroundColor Yellow
    Write-Host '         메뉴에서 [1] 처음 설정을 먼저 눌러주세요.' -ForegroundColor Yellow
    Wait-Enter
}

function Test-Scoop {
    return [bool](Get-Command scoop -ErrorAction SilentlyContinue)
}

# ---------- 문제 해결 / 내 상태 점검 화면 ----------
function Show-Diagnosis {
    while ($true) {
        Clear-Host
        # PATH 보강 후 상태 재확인 (방금 설치한 경우 인식되도록)
        if (Test-Path $ScoopShims) { $env:PATH = "$ScoopShims;$env:PATH" }
        $dScoop = Test-Scoop
        $dSupa  = Test-Supabase
        $dVer   = if ($dSupa) { Get-SupaVersion } else { $null }
        $dLogin = $dSupa -and (Test-LoggedIn)
        $dDock  = Test-Docker

        Write-Host ''
        Write-Host '  ============================================' -ForegroundColor Cyan
        Write-Host '     문제 해결 / 내 컴퓨터 상태 점검' -ForegroundColor Cyan
        Write-Host '  ============================================' -ForegroundColor Cyan
        Write-Host ''
        Write-Host '   [지금 내 컴퓨터 상태]'
        if ($dScoop) { Write-Host '    - Scoop(설치 도우미) : 있음        [OK]'  -ForegroundColor Green }
        else         { Write-Host '    - Scoop(설치 도우미) : 없음        [1]설치에서 자동 설치됨' -ForegroundColor Yellow }
        if ($dSupa)  { Write-Host "    - Supabase CLI       : 있음 ($dVer)  [OK]" -ForegroundColor Green }
        else         { Write-Host '    - Supabase CLI       : 없음        [설치 필요]' -ForegroundColor Yellow }
        if ($dSupa) {
            if ($dLogin) { Write-Host '    - 로그인             : 되어 있음  [OK]' -ForegroundColor Green }
            else         { Write-Host '    - 로그인             : 확인 안 됨  [로그인 필요]' -ForegroundColor Yellow }
        }
        if ($dDock)  { Write-Host '    - Docker(로컬개발용) : 켜져 있음    [OK]' -ForegroundColor Green }
        else         { Write-Host '    - Docker(로컬개발용) : 꺼짐/없음    (로컬개발 안 하면 없어도 됨)' -ForegroundColor DarkGray }
        Write-Host ''
        Write-Host '   [자주 나오는 문제 -> 해결법]' -ForegroundColor Cyan
        Write-Host '    · 파란 경고(SmartScreen)      -> "추가 정보" -> "실행" 클릭' -ForegroundColor Gray
        Write-Host '    · supabase 를 못 찾는다고 함  -> 이 창 닫고 시작하기.bat 다시 실행 (아래 [3])' -ForegroundColor Gray
        Write-Host '    · 설치가 자꾸 실패            -> 인터넷(와이파이) 확인 후 [1] 다시. 백신 알림이 뜨면 끄지 말고 내용을 확인' -ForegroundColor Gray
        Write-Host '    · Cannot connect to Docker..  -> Docker Desktop 켜고 초록불 뜬 뒤 다시 (로컬개발만)' -ForegroundColor Gray
        Write-Host '    · 로그인 안 됨/만료           -> 메인 메뉴 [2] 로그인 다시' -ForegroundColor Gray
        Write-Host '    · not linked / 프로젝트 미연결 -> 메인 메뉴 [4] 프로젝트 연결 먼저' -ForegroundColor Gray
        Write-Host ''
        Write-Host '  --------------------------------------------'
        Write-Host '    1. 다운로드 차단 풀기 (SmartScreen 경고 줄이기)'
        Write-Host '    2. 상태 다시 점검 (PATH 새로고침)'
        Write-Host '    3. 이 창 닫는 법 안내 (supabase 못 찾을 때)'
        Write-Host '    4. 사용 설명서 열기'
        Write-Host '    0. 뒤로 가기'
        Write-Host ''
        $d = (Read-Host '  번호를 입력하고 Enter').Trim()
        switch ($d) {
            '1' {
                Write-Host ''
                Write-Host '  다운로드 차단(Mark of the Web)을 푸는 중...' -ForegroundColor Yellow
                Unblock-KitOnly
                Write-Host '  완료했습니다. 파란 경고가 줄어듭니다.' -ForegroundColor Green
                Wait-Enter
            }
            '2' {
                # 루프가 다시 돌면서 자동으로 재점검됨
            }
            '3' {
                Write-Host ''
                Write-Host '  방금 설치했는데 "supabase 를 찾을 수 없다"고 나오면:' -ForegroundColor Cyan
                Write-Host '   1) 이 검은 창을 그냥 닫으세요 (X 버튼).'
                Write-Host '   2) 키트 폴더에서 시작하기.bat 를 다시 더블클릭하세요.'
                Write-Host '   3) 새 창에서는 supabase 가 정상 인식됩니다.'
                Wait-Enter
            }
            '4' {
                $guide = Join-Path $Root '왕초보가이드.md'
                if (Test-Path $guide) { Start-Process notepad.exe $guide }
                else { Write-Host '  설명서 파일을 찾을 수 없습니다. README.md 를 확인하세요.' -ForegroundColor Yellow; Wait-Enter }
            }
            '0' { return }
            default {
                Write-Host '  [안내] 0 부터 4 사이의 번호를 입력해 주세요.' -ForegroundColor Yellow
                Wait-Enter
            }
        }
    }
}

# ---------- 화살표/번호 선택 메뉴 (공용) ----------
# 위/아래 화살표로 고르고 Enter, 또는 번호키를 바로 눌러 선택합니다.
# 추천 항목은 초록색으로 미리 강조되고 커서가 그 위에 놓입니다(빠르고 안전한 선택).
# 화살표를 못 쓰는 환경(리디렉션 등)에서는 자동으로 '번호 입력' 방식으로 내려갑니다(안전 폴백).
function Show-Menu {
    param(
        [string]$Title,
        [array]$StatusLines = @(),
        [string]$Hint = '',
        [array]$Items,
        [string]$RecKey = ''
    )
    $idx = 0
    for ($i = 0; $i -lt $Items.Count; $i++) {
        if ($Items[$i].Key -eq $RecKey) { $idx = $i; break }
    }
    $emptyReads = 0
    while ($true) {
        Clear-Host
        Write-Host ''
        Write-Host '  ============================================' -ForegroundColor Cyan
        Write-Host ("     {0}" -f $Title) -ForegroundColor Cyan
        Write-Host '  ============================================' -ForegroundColor Cyan
        foreach ($s in $StatusLines) {
            if     ($s.Back)  { Write-Host $s.Text -ForegroundColor $s.Color -BackgroundColor $s.Back }
            elseif ($s.Color) { Write-Host $s.Text -ForegroundColor $s.Color }
            else              { Write-Host $s.Text }
        }
        Write-Host '  ============================================' -ForegroundColor Cyan
        if ($Hint) { Write-Host ("   " + $Hint) -ForegroundColor Cyan }
        Write-Host '   (위/아래 화살표로 고르고 Enter, 또는 번호키를 누르세요)' -ForegroundColor DarkCyan
        Write-Host ''
        for ($i = 0; $i -lt $Items.Count; $i++) {
            $it  = $Items[$i]
            $sel = ($i -eq $idx)
            $rec = ($it.Key -eq $RecKey)
            $mark = if ($rec) { '   <- 추천' } else { '' }
            $col = if ($rec) { 'Green' } elseif ($it.Color) { $it.Color } else { 'Gray' }
            $label = ("{0}. {1}{2}" -f $it.Key, $it.Text, $mark)
            if ($sel) { Write-Host ("  > " + $label) -ForegroundColor Black -BackgroundColor $col }
            else      { Write-Host ("    " + $label) -ForegroundColor $col }
        }
        Write-Host ''

        $key = $null
        try {
            $key = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
        } catch {
            # 화살표 입력 불가 환경 -> 번호 입력으로 대체
            $typed = Read-Host ("  번호를 입력하고 Enter (추천: {0})" -f $RecKey)
            if ($null -eq $typed -or $typed -eq '') {
                $emptyReads++
                if ($emptyReads -ge 50) { return '0' }   # 폭주 방지(입력 불가 환경에서 안전 종료)
                continue
            }
            $emptyReads = 0
            $t = $typed.Trim()
            if ($Items | Where-Object { $_.Key -eq $t }) { return $t }
            continue
        }

        $vk = $key.VirtualKeyCode
        if     ($vk -eq 38) { $idx--; if ($idx -lt 0) { $idx = $Items.Count - 1 } }   # 위 화살표
        elseif ($vk -eq 40) { $idx++; if ($idx -ge $Items.Count) { $idx = 0 } }       # 아래 화살표
        elseif ($vk -eq 13) { return $Items[$idx].Key }                               # Enter
        else {
            $ch = ("{0}" -f $key.Character).Trim()
            if ($ch -ne '') {
                if ($Items | Where-Object { $_.Key -eq $ch }) { return $ch }
            }
        }
    }
}

# ---------- 메인 반복 메뉴 ----------
while ($true) {
    Clear-Host
    $installed = Test-Supabase
    $ver       = Get-SupaVersion
    $loggedIn  = $installed -and (Test-LoggedIn)
    $work      = Set-KitWorkLocation $Root $BaseWorkdir
    $link      = Get-KitLink (Get-KitProjectDir $Root)
    $linkedTo  = $(if ($link.name) { $link.name } else { $link.ref })

    if (-not $installed) {
        $next = '1'; $nextMsg = '먼저 [1] 처음 설정(설치)을 누르세요.'
    }
    elseif (-not $loggedIn) {
        $next = '2'; $nextMsg = '이제 [2] 로그인을 누르세요.'
    }
    elseif (-not $linkedTo) {
        $next = '4'; $nextMsg = '[4] 프로젝트 연결을 누르세요. (내 컴퓨터에서만 돌려 보려면 [3] 다음 [5], Docker 필요)'
    }
    else {
        $next = '6'; $nextMsg = '준비 완료! [6] 전체 기능을 쓸 수 있어요.'
    }

    $statusLines = @()
    if ($installed) { $statusLines += @{ Text = "     설치 상태 : 설치됨 ($ver)"; Color = 'Green' } }
    else            { $statusLines += @{ Text =  '     설치 상태 : 아직 설치 안 됨'; Color = 'Yellow' } }
    if ($loggedIn)  { $statusLines += @{ Text =  '     로그인    : 됨';   Color = 'Green' } }
    else            { $statusLines += @{ Text =  '     로그인    : 안 됨'; Color = 'Yellow' } }
    if ($work.missing)    { $statusLines += @{ Text = "     작업 폴더 : 찾을 수 없음 - $($work.dir)"; Color = 'Red' } }
    elseif ($work.chosen) { $statusLines += @{ Text = "     작업 폴더 : $($work.dir)"; Color = 'Green' } }
    if ($linkedTo)  { $statusLines += @{ Text = "     연결      : $linkedTo"; Color = 'Green' } }
    else            { $statusLines += @{ Text =  '     연결      : 아직 안 됨'; Color = 'Yellow' } }
    $statusLines += @{ Text = '' }
    $statusLines += @{ Text = "   >>> $nextMsg"; Color = 'White'; Back = 'DarkBlue' }

    $items = @(
        @{ Key = '1'; Text = '처음 설정      (Supabase 설치하기)' }
        @{ Key = '2'; Text = '로그인         (내 Supabase 계정 연결)' }
        @{ Key = '3'; Text = '이 폴더 준비    (내 컴퓨터에서 돌릴 때만)' }
        @{ Key = '4'; Text = '프로젝트 연결   (이미 만든 온라인 프로젝트에 연결)' }
        @{ Key = '5'; Text = '로컬 개발 시작  (내 컴퓨터에서 미리 보기, Docker 필요)' }
        @{ Key = '6'; Text = '전체 기능 메뉴  (고급: 41가지 기능 전부)'; Color = 'Yellow' }
        @{ Key = '7'; Text = '사용 설명서 보기' }
        @{ Key = '8'; Text = '제거           (깨끗하게 지우기)'; Color = 'Yellow' }
        @{ Key = '9'; Text = '문제 해결       (안 될 때 여기! 상태 점검 + 자가 해결)'; Color = 'Cyan' }
        @{ Key = '0'; Text = '끝내기'; Color = 'DarkGray' }
    )
    $hint = '처음이면 이 순서로 -> 1 설치 . 2 로그인 . 4 프로젝트 연결 . 6 전체 기능'

    $choice = Show-Menu -Title 'Supabase 시작하기  (처음 쓰는 분용)' -StatusLines $statusLines -Hint $hint -Items $items -RecKey $next

    switch ($choice) {

        '1' {
            Clear-Host
            Write-Host '  [1] 처음 설정 - Supabase 를 설치합니다.' -ForegroundColor Cyan
            Write-Host ''
            Write-Host '  - 관리자 권한 없이 설치됩니다 (안전).'
            Write-Host '  - Scoop(스쿱: 프로그램 설치 도우미) -> Git -> Supabase 순서로 깔립니다.'
            Write-Host '  - 처음이면 몇 분 걸릴 수 있어요. 창을 닫지 말고 기다려 주세요.'
            Write-Host ''
            Invoke-Bat 'INSTALL.bat'
            # 설치 직후 PATH 다시 보강
            if (Test-Path $ScoopShims) { $env:PATH = "$ScoopShims;$env:PATH" }
        }

        '2' {
            Clear-Host
            if (-not $installed) { Show-NeedInstall; break }
            Write-Host '  [2] 로그인 - 내 Supabase 계정에 연결합니다.' -ForegroundColor Cyan
            Write-Host ''
            Write-Host '  - Enter 를 누르면 인터넷 브라우저가 열립니다.'
            Write-Host '  - 브라우저에 나온 확인 코드를 복사해 이 창에 붙여 넣고 Enter 를 누르세요.'
            Write-Host '  - 확인 코드는 화면을 공유 중일 때 남에게 보이지 않게 주의하세요.' -ForegroundColor Yellow
            Write-Host ''
            Write-Host '  * 브라우저가 안 열리면: 화면에 나온 주소(https://...)를 복사해'
            Write-Host '    브라우저 주소창에 직접 붙여넣으세요. (자세한 건 왕초보가이드.md 2번)' -ForegroundColor DarkGray
            Write-Host ''
            supabase login
            Wait-Enter
        }

        '3' {
            Clear-Host
            if (-not $installed) { Show-NeedInstall; break }
            if ($work.missing) { Show-NeedFolder $work.dir; break }
            Write-Host '  [3] 이 폴더 준비 - 이 폴더에 Supabase 설정 파일을 만듭니다.' -ForegroundColor Cyan
            Write-Host ''
            Write-Host "  - 위치: $((Get-Location).Path)"
            Write-Host '  - supabase 라는 폴더와 설정 파일이 생깁니다 (기존 파일은 지우지 않음).'
            Write-Host ''
            $yn = Read-Host '  계속할까요? (Y=예 / N=아니오)'
            if ($yn -match '^[Yy]') {
                supabase init
            } else {
                Write-Host '  취소했습니다.'
            }
            Wait-Enter
        }

        '4' {
            Clear-Host
            if (-not $installed) { Show-NeedInstall; break }
            if ($work.missing) { Show-NeedFolder $work.dir; break }
            Write-Host '  [4] 프로젝트 연결 - 이미 만든 온라인 프로젝트에 연결합니다.' -ForegroundColor Cyan
            Write-Host ''
            Write-Host '  - 먼저 supabase.com 에서 무료 가입 + 프로젝트를 만들어야 합니다.'
            Write-Host '    (가입/프로젝트 만들기 절차: 왕초보가이드.md 0-1번)' -ForegroundColor DarkGray
            Write-Host ''
            Write-Host '  - 프로젝트 ID(Reference ID) 가 필요합니다.'
            Write-Host '    찾는 곳: Supabase 웹사이트 > 내 프로젝트 > Settings > General > Reference ID'
            Write-Host ''
            $pid2 = Read-Host '  프로젝트 ID 입력 (그냥 Enter 치면 취소)'
            $pid2 = $pid2.Trim()
            if ($pid2 -ne '') {
                supabase link --project-ref $pid2
            } else {
                Write-Host '  취소했습니다.'
            }
            Wait-Enter
        }

        '5' {
            Clear-Host
            if (-not $installed) { Show-NeedInstall; break }
            if ($work.missing) { Show-NeedFolder $work.dir; break }
            Write-Host '  [5] 로컬 개발 시작 - 내 컴퓨터에서 Supabase 를 띄웁니다.' -ForegroundColor Cyan
            Write-Host ''
            if (Test-Docker) {
                Write-Host '  - Docker 가 켜져 있는 것을 확인했습니다. [OK]' -ForegroundColor Green
                Write-Host '  - 처음에는 큰 파일을 받느라 몇 분 걸립니다. 기다려 주세요.'
                Write-Host '  - 멈추려면 나중에 [6] 전체 기능 메뉴에서 Stop 을 고르세요.'
                Write-Host ''
                supabase start
            } else {
                Write-Host '  - 로컬 개발은 Docker(도커)라는 프로그램이 필요합니다.' -ForegroundColor Yellow
                Write-Host '    지금은 Docker 가 없거나 켜져 있지 않습니다.' -ForegroundColor Yellow
                Write-Host ''
                Write-Host '  방법 A) Docker 없이 바로 쓰기 (추천, 더 쉬움):'
                Write-Host '          [2] 로그인 -> [4] 프로젝트 연결 을 하면'
                Write-Host '          인터넷의 내 Supabase 를 그대로 쓸 수 있습니다.'
                Write-Host ''
                Write-Host '  방법 B) 내 컴퓨터에서 로컬로 쓰기:'
                Write-Host '          Docker Desktop 을 설치하고 실행한 뒤 다시 [5] 를 누르세요.'
                Write-Host '          내려받기: https://www.docker.com/products/docker-desktop/'
            }
            Wait-Enter
        }

        '6' {
            Clear-Host
            if (-not $installed) { Show-NeedInstall; break }
            Write-Host '  [6] 전체 기능 메뉴 - 41가지 기능이 들어있는 고급 화면을 엽니다.' -ForegroundColor Cyan
            Write-Host '      (데이터베이스 반영, 함수 배포 등은 되돌릴 수 없으니 주의하세요.)' -ForegroundColor Yellow
            Write-Host ''
            Invoke-Bat 'RUN.bat'
        }

        '7' {
            Clear-Host
            Write-Host '  [7] 사용 설명서' -ForegroundColor Cyan
            Write-Host ''
            $guide = Join-Path $Root '왕초보가이드.md'
            if (Test-Path $guide) {
                Write-Host '  쉬운 설명서(왕초보가이드.md)를 메모장으로 엽니다...'
                Start-Process notepad.exe $guide
            } else {
                Write-Host '  설명서 파일을 찾을 수 없습니다. README.md 를 확인하세요.'
            }
            Write-Host ''
            Write-Host '  요약:'
            Write-Host '   - 처음이면 [1] 설치 -> [2] 로그인 순서로 누르세요.'
            Write-Host '   - 인터넷의 내 프로젝트를 쓰려면 [4] 연결.'
            Write-Host '   - 내 컴퓨터에서 미리보려면 [5] (Docker 필요).'
            Wait-Enter
        }

        '8' {
            Clear-Host
            Write-Host '  [8] 제거 - Supabase 만 깨끗하게 지웁니다.' -ForegroundColor Cyan
            Write-Host '      (Git, Docker, 내 프로젝트 파일은 지우지 않습니다.)'
            Write-Host ''
            Invoke-Bat 'UNINSTALL.bat'
        }

        '9' {
            Show-Diagnosis
        }

        '0' {
            Clear-Host
            Write-Host ''
            Write-Host '  잘 하셨어요! 창을 닫아도 됩니다. 안녕히 가세요.' -ForegroundColor Green
            Write-Host ''
            Start-Sleep -Seconds 1
            return
        }

        default {
            Write-Host ''
            Write-Host '  [안내] 0 부터 9 사이의 번호를 입력해 주세요.' -ForegroundColor Yellow
            Wait-Enter
        }
    }
}
