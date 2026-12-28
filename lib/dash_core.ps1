# =====================================================
#  대시보드 창의 판단 로직 (화면/네트워크 없음)
#  dash_server.ps1 과 dash_launch.ps1 이 불러 씁니다.
# =====================================================

function Find-KitBrowser {
    $tail = @('\Microsoft\Edge\Application\msedge.exe', '\Google\Chrome\Application\chrome.exe')
    foreach ($t in $tail) {
        foreach ($base in $env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA) {
            if ($base -and (Test-Path -LiteralPath ($base + $t))) { return ($base + $t) }
        }
    }
    return $null
}

# 창이 보낸 동작 이름을 실제 실행 명령으로 바꿉니다. 여기 없는 동작은 실행되지 않습니다.
function Get-KitRunSpec([string]$act, $body, [string]$kitDir, [string]$supabasePath) {
    $cliArgs = @{ init = 'init'; start = 'start'; stop = 'stop'; status = 'status'; stopclean = 'stop --no-backup'; link = 'link' }
    if (@('install', 'uninstall') -cnotcontains $act -and -not $cliArgs.ContainsKey($act)) { return @{ error = 'act' } }

    $confirmed = ($body.confirm -is [bool]) -and $body.confirm
    if (@('install', 'uninstall', 'stopclean') -ccontains $act -and -not $confirmed) { return @{ error = 'confirm' } }

    $vars = @{ KIT_CLASSIC = '1'; NO_COLOR = '1' }
    function Flag($v) { if (($v -is [bool]) -and $v) { '1' } else { '0' } }

    if ($act -ceq 'install') {
        $vars.KIT_GUI = '1'
        $vars.KIT_GUI_ADMIN_OK = Flag $body.adminOk
        return @{ target = (Join-Path $kitDir 'INSTALL.bat'); args = ''; env = $vars }
    }
    if ($act -ceq 'uninstall') {
        $vars.KIT_GUI = '1'
        $vars.KIT_UN_DATA = Flag $body.data
        $vars.KIT_UN_CONFIG = Flag $body.config
        $vars.KIT_UN_NPX = Flag $body.npx
        return @{ target = (Join-Path $kitDir 'UNINSTALL.bat'); args = ''; env = $vars }
    }

    if (-not $supabasePath) { return @{ error = 'notinstalled' } }
    $a = $cliArgs[$act]
    if ($act -ceq 'link') {
        $ref = [string]$body.ref
        if ($ref -cnotmatch '^[a-z]{20}\z') { return @{ error = 'ref' } }
        $a = "link --project-ref $ref"
    }
    return @{ target = $supabasePath; args = $a; env = $vars }
}

# 전체 기능 목록. 번호는 RUN.bat 의 메뉴 번호와 같아야 합니다(시험이 대조합니다).
function Get-KitMenu {
    $rows = @(
        '1|계정|로그인', '2|계정|로그아웃',
        '3|버전|버전 보기', '4|버전|최신으로 업데이트', '5|버전|전체 서비스 버전',
        '6|프로젝트 설정|이 폴더 준비하기', '7|프로젝트 설정|온라인 프로젝트 연결', '8|프로젝트 설정|템플릿으로 시작',
        '9|내 컴퓨터(로컬)|로컬 켜기', '10|내 컴퓨터(로컬)|로컬 끄기', '11|내 컴퓨터(로컬)|로컬 상태 보기',
        '12|데이터베이스|온라인에서 가져오기', '13|데이터베이스|온라인에 반영', '14|데이터베이스|로컬 DB 초기화',
        '15|데이터베이스|바뀐 점 보기', '16|데이터베이스|구조 내보내기', '17|데이터베이스|문제 점검',
        '18|마이그레이션|새로 만들기', '19|마이그레이션|목록 보기', '20|마이그레이션|내 컴퓨터 DB에 새 변경 적용', '21|마이그레이션|합치기',
        '22|엣지 함수|새 함수 만들기', '23|엣지 함수|내 컴퓨터에서 실행', '24|엣지 함수|온라인에 배포', '25|엣지 함수|함수 목록', '26|엣지 함수|함수 삭제',
        '27|프로젝트/조직|프로젝트 목록', '28|프로젝트/조직|조직 목록', '29|프로젝트/조직|API 키 보기',
        '30|비밀값|목록', '31|비밀값|설정', '32|비밀값|삭제',
        '33|코드 생성|타입 만들기(TypeScript)',
        '34|저장소|파일 목록', '35|저장소|올리기', '36|저장소|내려받기',
        '37|DB 통계|통계 보고서',
        '38|SSO/도메인|SSO 관리', '39|SSO/도메인|도메인 관리',
        '40|기타|전체 도움말', '41|기타|직접 명령 입력'
    )
    $risk = 12, 13, 14, 21, 24, 26, 31, 32, 39   # 41은 검은 창이 명령을 본 뒤 묻습니다
    $screens = @{ 6 = 'init'; 7 = 'link'; 9 = 'start'; 10 = 'stop'; 11 = 'status' }
    foreach ($r in $rows) {
        $p = $r.Split('|')
        $n = [int]$p[0]
        New-Object psobject -Property @{ n = $n; group = $p[1]; name = $p[2]; risk = ($risk -contains $n); screen = [string]$screens[$n] }
    }
}

# PC가 잠자기에서 깨면 그동안의 침묵은 세지 않습니다.
function Get-KitPingBase([datetime]$now, [datetime]$lastTick, [datetime]$lastPing) {
    if (($now - $lastTick).TotalSeconds -gt 20) { return $now }
    return $lastPing
}

# 창이 닫혔는지 판단합니다. 브라우저가 살아 있으면 조용하다는 이유만으로는 끝내지 않습니다.
function Test-KitIdleExit([datetime]$now, [datetime]$lastPing, $byeAt, [bool]$browserGone) {
    if ($byeAt -and ($now - $byeAt).TotalSeconds -gt 6) { return $true }
    return ($browserGone -and ($now - $lastPing).TotalSeconds -gt 15)
}

# Docker Desktop 실행 파일. docker 명령 옆을 먼저 보고, 없으면 설치 폴더를 봅니다.
function Find-KitDockerDesktop([string]$dockerCli, [string[]]$roots) {
    $found = @()
    if ($dockerCli) {
        $top = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $dockerCli))   # ...\resources\bin\docker.exe
        if ($top) { $found += Join-Path $top 'Docker Desktop.exe' }
    }
    foreach ($r in $roots) { if ($r) { $found += "$r\Docker\Docker\Docker Desktop.exe" } }
    foreach ($f in $found) { if (Test-Path -LiteralPath $f) { return $f } }
    return $null
}

# `supabase projects list --output-format json` 에서 창에 보여 줄 값만 꺼냅니다. 못 읽으면 $null.
function ConvertFrom-KitProjects([string]$text) {
    $i = $text.IndexOf('{'); $j = $text.LastIndexOf('}')
    if ($i -lt 0 -or $j -lt $i) { return $null }
    try { $o = ConvertFrom-Json -InputObject $text.Substring($i, $j - $i + 1) } catch { return $null }
    if (-not $o.PSObject.Properties['projects']) { return $null }
    $list = @(foreach ($p in @($o.projects)) {
        $ref = [string]$p.ref
        if (-not $ref) { $ref = [string]$p.id }
        if ($ref -cmatch '^[a-z]{20}\z') {
            New-Object psobject -Property @{ ref = $ref; name = [string]$p.name; region = [string]$p.region; status = [string]$p.status; linked = [bool]$p.linked }
        }
    })
    return , $list
}

# 진행 글자에는 CP949(bat 안내문)와 UTF-8(CLI 출력)이 섞여 있어 줄마다 판별합니다.
function Convert-KitLogBytes([byte[]]$bytes) {
    if (-not $bytes -or $bytes.Length -eq 0) { return '' }
    $utf8 = New-Object Text.UTF8Encoding($false, $true)
    $cp949 = [Text.Encoding]::GetEncoding(949)
    $lines = New-Object System.Collections.Generic.List[string]
    $start = 0
    while ($true) {
        $end = [Array]::IndexOf($bytes, [byte]10, $start)
        $len = $(if ($end -lt 0) { $bytes.Length - $start } else { $end - $start })
        try { $line = $utf8.GetString($bytes, $start, $len) } catch { $line = $cp949.GetString($bytes, $start, $len) }
        $line = ($line -replace '\x1b\[[0-9;?]*[ -/]*[@-~]', '').TrimEnd("`r")
        $cr = $line.LastIndexOf("`r")
        if ($cr -ge 0) { $line = $line.Substring($cr + 1) }
        $lines.Add($line)
        if ($end -lt 0) { break }
        $start = $end + 1
    }
    return ($lines -join "`n")
}

# CLI 는 현재 폴더에 supabase 설정이 없으면 상위 폴더에서 찾습니다. 같은 규칙으로 대상 폴더를 정합니다.
# $pinned: 사람이 폴더를 직접 골랐으면 그 폴더를 벗어나지 않습니다.
function Find-KitProjectRoot([string]$dir, [bool]$pinned) {
    if (-not $pinned) {
        for ($d = $dir; $d; $d = [IO.Path]::GetDirectoryName($d)) {
            if (Test-KitProjectConfig $d) { return $d }
        }
    }
    return $dir
}

function Test-KitProjectConfig([string]$dir) {
    foreach ($f in 'config.jsonc', 'config.json', 'config.toml') {
        if (Test-Path -LiteralPath (Join-Path $dir "supabase\$f")) { return $true }
    }
    return $false
}

# 연결된 온라인 프로젝트. CLI 가 supabase\.temp 에 적어 둔 값을 읽습니다(인터넷 안 씀).
function Get-KitLink([string]$root) {
    $none = @{ ref = ''; name = '' }
    $temp = Join-Path $root 'supabase\.temp'
    try { $ref = ([IO.File]::ReadAllText((Join-Path $temp 'project-ref'))).Trim() } catch { return $none }
    if ($ref -cnotmatch '^[a-z]{20}\z') { return $none }
    $name = ''
    try {
        $o = ConvertFrom-Json -InputObject ([IO.File]::ReadAllText((Join-Path $temp 'linked-project.json'), [Text.Encoding]::UTF8))
        foreach ($p in $o, $o.project, $o.active_branch) {
            if ($p -and ([string]$p.ref -ceq $ref) -and $p.name) { $name = [string]$p.name; break }
        }
    } catch {}
    return @{ ref = $ref; name = $name }
}

# `db push --remote --dry-run` 출력에서 올릴 파일 이름을 꺼냅니다. 못 읽으면 $null("없음"으로 여기지 않음).
function ConvertFrom-KitPushPreview([string]$text) {
    $i = $text.IndexOf('Would push these migrations:')
    if ($i -ge 0) {
        $files = @([regex]::Matches($text.Substring($i), '\d{14}_[^\\/\r\n]*?\.sql') | ForEach-Object { $_.Value } | Select-Object -Unique)
        if ($files.Count) { return @{ upToDate = $false; files = $files } }
        return $null
    }
    if ($text -match '(?i)database is up to date') { return @{ upToDate = $true; files = @() } }
    return $null
}

# 판정 방식은 lib\start.ps1 과 같습니다.
function Get-KitStatus([string]$kitDir, [bool]$pinned = $false) {
    $ErrorActionPreference = 'Continue'
    $supa = Get-Command supabase -ErrorAction SilentlyContinue
    $version = ''
    if ($supa) { try { $version = [string](& supabase --version 2>$null | Select-Object -First 1) } catch {} }
    $logged = $false
    if ($supa) {
        if (Test-Path -LiteralPath (Join-Path $env:USERPROFILE '.supabase\access-token')) { $logged = $true }
        else { try { if ((cmdkey /list 2>$null | Out-String) -match '(?i)supabase') { $logged = $true } } catch {} }
    }
    $root = Find-KitProjectRoot $kitDir $pinned
    $project = Test-KitProjectConfig $root
    $link = Get-KitLink $root
    $admin = $false
    try { $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) } catch {}
    return @{
        installed = [bool]$supa; version = $version; loggedIn = $logged; project = $project
        projectDir = $root; linkedRef = $link.ref; linkedName = $link.name
        scoop = [bool](Get-Command scoop -ErrorAction SilentlyContinue); admin = $admin
    }
}

function Test-KitDocker([int]$timeoutMs = 8000) {
    $cmd = Get-Command docker -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $cmd) { return $false }
    try {
        $psi = New-Object Diagnostics.ProcessStartInfo
        $psi.FileName = $cmd.Source
        $psi.Arguments = 'info'
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $p = [Diagnostics.Process]::Start($psi)
        if (-not $p.WaitForExit($timeoutMs)) { $p.Kill(); return $false }
        return ($p.ExitCode -eq 0)
    } catch { return $false }
}

# Removes the "downloaded from the internet" mark from the kit's own files only.
# The kit may sit directly in Downloads or on the Desktop, so never recurse over its folder.
function Unblock-KitFiles($kit) {
    $files = @('INSTALL.bat', 'RUN.bat', 'UNINSTALL.bat', '시작하기.bat' | ForEach-Object { Join-Path $kit $_ })
    $files += @(Get-ChildItem -LiteralPath (Join-Path $kit 'lib') -File -ErrorAction SilentlyContinue | ForEach-Object FullName)
    foreach ($f in $files) { try { Unblock-File -LiteralPath $f -ErrorAction Stop } catch {} }
}
