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

# ---------- 내 작업 폴더 (키트 폴더와 따로 둘 수 있습니다) ----------
# 고르지 않았으면 지금까지처럼 키트 폴더를 씁니다. 검은 창(RUN.bat · UNINSTALL.bat)도 같은 파일을 읽습니다.
function Get-KitWorkFile { return (Join-Path $env:LOCALAPPDATA 'SoDamSupabaseKit\workdir.txt') }

# '' 이면 쓸 수 있는 폴더, 아니면 거절하는 이유.
function Test-KitWorkPath([string]$path) {
    if ($path.StartsWith('\\')) { return 'unc' }
    if ($path -notmatch '^[A-Za-z]:\\') { return 'format' }
    # % ! " 는 검은 창이 다르게 해석하고, CP949 에 없는 글자는 검은 창이 읽지 못합니다.
    $cp949 = [Text.Encoding]::GetEncoding(949)
    if ($path -match '[%!"\r\n]' -or $cp949.GetString($cp949.GetBytes($path)) -cne $path) { return 'chars' }
    try { $full = [IO.Path]::GetFullPath($path) } catch { return 'format' }
    if ($full -eq [IO.Path]::GetPathRoot($full)) { return 'root' }
    foreach ($s in $env:SystemRoot, $env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:ProgramW6432) {
        if ($s -and ($full.TrimEnd('\') + '\').StartsWith($s.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) { return 'system' }
    }
    if (-not (Test-Path -LiteralPath $full -PathType Container)) { return 'missing' }
    return ''
}

function Set-KitWorkDir([string]$path) {
    $why = Test-KitWorkPath $path
    if ($why) { return $why }
    $file = Get-KitWorkFile
    [IO.Directory]::CreateDirectory((Split-Path -Parent $file)) | Out-Null
    [IO.File]::WriteAllText($file, [IO.Path]::GetFullPath($path).TrimEnd('\') + "`r`n", [Text.Encoding]::GetEncoding(949))
    return ''
}

function Clear-KitWorkDir { Remove-Item -LiteralPath (Get-KitWorkFile) -Force -ErrorAction SilentlyContinue }

# @{ dir; chosen; missing }. 고른 폴더가 없어졌으면 다른 폴더로 바꾸지 않고 missing 으로 알립니다.
function Get-KitWorkDir([string]$kitDir) {
    $path = ''
    try { $path = ([IO.File]::ReadAllText((Get-KitWorkFile), [Text.Encoding]::GetEncoding(949)) -split "`r?`n")[0].TrimEnd() } catch {}
    if (-not $path) { return @{ dir = $kitDir; chosen = $false; missing = $false } }
    return @{ dir = $path; chosen = $true; missing = ((Test-KitWorkPath $path) -cne '') }
}

# 검은 창 안내 화면(start.ps1)이 명령을 실행하기 전에 부릅니다. $baseWorkdir: 사람이 원래 갖고 있던 값.
function Set-KitWorkLocation([string]$kitDir, [string]$baseWorkdir) {
    $work = Get-KitWorkDir $kitDir
    if ($work.chosen -and -not $work.missing) {
        Set-Location -LiteralPath $work.dir
        $env:SUPABASE_WORKDIR = $work.dir
    } else {
        Set-Location -LiteralPath $kitDir
        $env:SUPABASE_WORKDIR = $baseWorkdir
    }
    return $work
}

# supabase 설정이 있는(있어야 할) 폴더. 직접 고른 폴더는 그 안에서만 봅니다.
function Get-KitProjectDir([string]$kitDir) {
    $work = Get-KitWorkDir $kitDir
    return (Find-KitProjectRoot $work.dir $work.chosen)
}

# 창이 보낸 동작 이름을 실제 실행 명령으로 바꿉니다. 여기 없는 동작은 실행되지 않습니다.
function Get-KitRunSpec([string]$act, $body, [string]$kitDir, [string]$supabasePath) {
    $cliArgs = @{ init = 'init'; start = 'start'; stop = 'stop'; status = 'status'; stopclean = 'stop --no-backup'; link = 'link' }
    $remote = @('delfunc', 'unset', 'deploy', 'dump', 'types') -ccontains $act
    # 표(hashtable)는 대소문자를 가리지 않으므로, 아래 확인 검사와 똑같이 정확히 일치할 때만 받습니다.
    if (-not $remote -and @('install', 'uninstall') -cnotcontains $act -and @($cliArgs.Keys) -cnotcontains $act) { return @{ error = 'act' } }

    # 고른 작업 폴더가 없어졌으면 다른 폴더에서 대신 실행하지 않습니다(설치는 폴더와 무관).
    $work = Get-KitWorkDir $kitDir
    if ($work.missing -and $act -cne 'install') { return @{ error = 'workdir' } }
    $vars = @{ KIT_CLASSIC = '1'; NO_COLOR = '1' }
    if ($work.chosen -and -not $work.missing) { $vars.SUPABASE_WORKDIR = $work.dir }
    if ($remote) { return Get-KitRemoteSpec $act $body $kitDir $supabasePath $vars }

    $confirmed = ($body.confirm -is [bool]) -and $body.confirm
    if (@('install', 'uninstall', 'stopclean') -ccontains $act -and -not $confirmed) { return @{ error = 'confirm' } }

    function Flag($v) { if (($v -is [bool]) -and $v) { '1' } else { '0' } }

    if ($act -ceq 'install') {
        $vars.KIT_GUI = '1'
        $vars.KIT_GUI_ADMIN_OK = Flag $body.adminOk
        return @{ target = (Join-Path $kitDir 'INSTALL.bat'); args = ''; env = $vars }
    }
    # 지우는 일은 화면에 보여 준 폴더에서만 합니다. 그사이 다른 창에서 작업 폴더를 바꿨으면 멈춥니다.
    if ($act -ceq 'uninstall') {
        if ([string]$body.dir -cne (Get-KitProjectDir $kitDir)) { return @{ error = 'target' } }
        $vars.KIT_GUI = '1'
        $vars.KIT_UN_DATA = Flag $body.data
        $vars.KIT_UN_CONFIG = Flag $body.config
        $vars.KIT_UN_NPX = Flag $body.npx
        return @{ target = (Join-Path $kitDir 'UNINSTALL.bat'); args = ''; env = $vars }
    }

    if (-not $supabasePath) { return @{ error = 'notinstalled' } }
    if ($act -ceq 'stopclean' -and [string]$body.dir -cne (Get-KitProjectDir $kitDir)) { return @{ error = 'target' } }
    $a = $cliArgs[$act]
    if ($act -ceq 'link') {
        $ref = [string]$body.ref
        if ($ref -cnotmatch '^[a-z]{20}\z') { return @{ error = 'ref' } }
        $a = "link --project-ref $ref"
    }
    return @{ target = $supabasePath; args = $a; env = $vars; dir = $work.dir }
}

# 전체 기능 목록. 번호는 RUN.bat 의 메뉴 번호와 같아야 합니다(시험이 대조합니다).
function Get-KitMenu {
    $rows = @(
        '1|계정|로그인|이 PC에서 내 Supabase 계정에 들어가요',
        '2|계정|로그아웃|이 PC에 남은 로그인을 지워요',
        '3|버전|버전 보기|설치된 CLI 버전을 확인해요',
        '4|버전|최신으로 업데이트|CLI를 새 버전으로 바꿔요',
        '5|버전|전체 서비스 버전|DB·인증 등 각 부분의 버전을 봐요',
        '6|프로젝트 설정|이 폴더 준비하기|내 컴퓨터에서 돌릴 설정 파일을 만들어요',
        '7|프로젝트 설정|온라인 프로젝트 연결|인터넷에 있는 내 프로젝트와 이어요',
        '8|프로젝트 설정|템플릿으로 시작|예제 앱으로 새로 시작해요',
        '9|내 컴퓨터(로컬)|로컬 켜기|내 컴퓨터에 연습용 서버를 켜요 (Docker 필요)',
        '10|내 컴퓨터(로컬)|로컬 끄기|연습용 서버를 꺼요. 데이터는 남아요',
        '11|내 컴퓨터(로컬)|로컬 상태 보기|연습용 서버의 주소와 상태를 봐요',
        '12|데이터베이스|DB 구조 가져오기|인터넷의 표 구조를 파일로 가져와요',
        '13|데이터베이스|DB 변경을 온라인에 반영|내가 만든 표 변경을 인터넷에 올려요',
        '14|데이터베이스|로컬 DB 초기화|연습용 데이터를 지우고 처음부터 만들어요',
        '15|데이터베이스|바뀐 점 보기|손으로 바꾼 표 구조를 파일로 뽑아요',
        '16|데이터베이스|DB를 파일로 내보내기|인터넷 DB를 파일로 저장해요 (백업)',
        '17|데이터베이스|문제 점검|표와 함수의 실수를 찾아 줘요',
        '18|마이그레이션|새로 만들기|표 변경을 적을 빈 파일을 만들어요',
        '19|마이그레이션|목록 보기|어떤 변경이 인터넷에 올라갔는지 봐요',
        '20|마이그레이션|내 컴퓨터 DB에 새 변경 적용|연습용 DB에 아직 안 한 변경을 적용해요',
        '21|마이그레이션|합치기|변경 파일 여러 개를 하나로 합쳐요',
        '22|엣지 함수|새 함수 만들기|서버에서 도는 작은 프로그램의 틀을 만들어요',
        '23|엣지 함수|내 컴퓨터에서 실행|함수를 올리기 전에 내 컴퓨터에서 돌려 봐요',
        '24|엣지 함수|함수를 온라인에 배포|내 함수를 인터넷에 올려요',
        '25|엣지 함수|함수 목록|인터넷에 올라간 함수를 봐요',
        '26|엣지 함수|함수 삭제|인터넷의 함수를 골라서 지워요',
        '27|프로젝트/조직|프로젝트 목록|내 프로젝트를 모두 봐요',
        '28|프로젝트/조직|조직 목록|내가 속한 팀을 봐요',
        '29|프로젝트/조직|API 키 보기|앱에 넣는 접속 키를 봐요 (남에게 보이지 않게)',
        '30|비밀값|목록|저장된 비밀값의 이름을 봐요',
        '31|비밀값|비밀값 설정|함수가 쓸 비밀값을 저장해요',
        '32|비밀값|삭제|저장된 비밀값을 골라서 지워요',
        '33|코드 생성|타입 만들기(TypeScript)|표 구조에 맞는 코드 파일을 만들어요',
        '34|저장소|파일 목록|인터넷 저장공간의 파일을 봐요',
        '35|저장소|올리기|내 파일을 저장공간에 올려요',
        '36|저장소|내려받기|저장공간의 파일을 내 컴퓨터로 받아요',
        '37|DB 통계|통계 보고서|DB가 느려진 이유를 살펴봐요',
        '38|SSO/도메인|SSO 관리|회사 계정 로그인 설정을 봐요 (유료 기능)',
        '39|SSO/도메인|도메인 관리|내 주소를 연결해요 (유료 기능)',
        '40|기타|전체 도움말|CLI의 영어 도움말을 봐요',
        '41|기타|직접 명령 입력|아는 명령을 직접 쳐요'
    )
    $risk = 12, 13, 14, 21, 24, 26, 31, 32, 39   # 41은 검은 창이 명령을 본 뒤 묻습니다
    $screens = @{ 6 = 'init'; 7 = 'link'; 9 = 'start'; 10 = 'stop'; 11 = 'status'; 16 = 'dump'; 24 = 'deploy'; 26 = 'delfunc'; 32 = 'unset'; 33 = 'types' }
    foreach ($r in $rows) {
        $p = $r.Split('|')
        $n = [int]$p[0]
        New-Object psobject -Property @{ n = $n; group = $p[1]; name = $p[2]; desc = $p[3]; risk = ($risk -contains $n); screen = [string]$screens[$n] }
    }
}

# 전체 기능 번호를 검은 창 실행 인자로 바꿉니다.
function Get-KitMenuSpec([int]$n, $body, [string]$kitDir) {
    $item = Get-KitMenu | Where-Object { $_.n -eq $n }
    if (-not $item) { return @{ error = 'n' } }
    # 26 · 32 는 검은 창에서 이름을 적은 뒤에 물어보므로, 여기서 미리 확인 처리하지 않습니다.
    $asksInside = 26, 32 -contains $n
    $confirmed = ($body.confirm -is [bool]) -and $body.confirm
    if ($item.risk -and -not $asksInside -and -not $confirmed) { return @{ error = 'confirm' } }
    # --one: 그 작업만 하고 끝. --confirmed: 창에서 이미 확인함. --ref: 창에서 고른 프로젝트.
    $a = "--menu $n --one"
    if ($item.risk -and -not $asksInside) { $a += ' --confirmed' }
    if ($item.risk) {
        # 화면에 보여 준 폴더·프로젝트가 지금도 같을 때만 엽니다. 온라인 작업은 그 프로젝트를 못박아 넘깁니다.
        $root = Get-KitProjectDir $kitDir
        if ([string]$body.dir -cne $root) { return @{ error = 'target' } }
        if (@(12, 13, 24, 26, 31, 32, 39) -contains $n) {
            $ref = (Get-KitLink $root).ref
            if (-not $ref) { return @{ error = 'notlinked' } }
            if ([string]$body.ref -cne $ref) { return @{ error = 'target' } }
            $a += " --ref $ref"
        }
    }
    elseif ($n -eq 7 -and $body.ref) {
        if ([string]$body.ref -cnotmatch '^[a-z]{20}\z') { return @{ error = 'ref' } }
        $a += ' --ref ' + [string]$body.ref
    }
    return @{ args = $a }
}

# 이름은 명령줄에 그대로 들어가므로 정해진 글자만 받습니다('-' 로 시작하는 옵션 흉내도 거절).
function Get-KitNamePattern([string]$kind) {
    if ($kind -ceq 'secret') { return '^(?!(?i:SUPABASE_))[A-Za-z_][A-Za-z0-9_]{0,255}\z' }
    return '^[A-Za-z][A-Za-z0-9_-]{0,127}\z'
}

# `functions list` / `secrets list` 의 JSON 에서 이름만 꺼냅니다. 못 읽으면 $null.
function ConvertFrom-KitNames([string]$text, [string]$key, [string]$field, [string]$pattern) {
    $i = $text.IndexOf('{'); $j = $text.LastIndexOf('}')
    if ($i -lt 0 -or $j -lt $i) { return $null }
    try { $o = ConvertFrom-Json -InputObject $text.Substring($i, $j - $i + 1) } catch { return $null }
    if (-not $o.PSObject.Properties[$key]) { return $null }
    $names = @(foreach ($x in @($o.$key)) { $v = [string]$x.$field; if ($v -cmatch $pattern) { $v } })
    return , $names
}

# 이 폴더의 supabase\functions 아래 함수 이름. '_' 로 시작하는 폴더는 공용 코드입니다.
function Get-KitLocalFunctions([string]$root) {
    $dir = Join-Path $root 'supabase\functions'
    $names = @()
    if (Test-Path -LiteralPath $dir) {
        $names = @(Get-ChildItem -LiteralPath $dir -Directory | ForEach-Object { $_.Name } | Where-Object { $_ -cmatch (Get-KitNamePattern 'func') })
    }
    return , $names
}

# 연결된 온라인 프로젝트를 대상으로 창 안에서 하는 일. 사람에게 보여 준 대상($body.ref)과 지금 연결이 다르면 거절합니다.
function Get-KitRemoteSpec([string]$act, $body, [string]$kitDir, [string]$supabasePath, $vars) {
    if (-not $supabasePath) { return @{ error = 'notinstalled' } }
    $confirmed = ($body.confirm -is [bool]) -and $body.confirm
    if (@('delfunc', 'unset', 'deploy') -ccontains $act -and -not $confirmed) { return @{ error = 'confirm' } }
    $root = Get-KitProjectDir $kitDir
    $ref = (Get-KitLink $root).ref
    if (-not $ref) { return @{ error = 'notlinked' } }
    if ([string]$body.ref -cne $ref) { return @{ error = 'target' } }

    $name = [string]$body.name
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $spec = @{ target = $supabasePath; env = $vars; dir = $root; out = $null; export = $null }
    switch -CaseSensitive ($act) {
        'delfunc' {
            if ($name -cnotmatch (Get-KitNamePattern 'func')) { return @{ error = 'name' } }
            $spec.args = "functions delete $name --remote=$ref --yes"
        }
        'unset' {
            if ($name -cnotmatch (Get-KitNamePattern 'secret')) { return @{ error = 'name' } }
            $spec.args = "secrets unset $name --remote=$ref --yes"
        }
        'deploy' {
            if ($name -and ((Get-KitLocalFunctions $root) -cnotcontains $name)) { return @{ error = 'name' } }
            # CLI 는 온라인을 바꾸기 전에 되묻는데 창에는 답할 키보드가 없어, --yes 가 없으면 아무것도 안 하고 끝납니다(창에서 이미 확인함).
            $spec.args = $(if ($name) { "functions deploy $name --remote=$ref --yes" } else { "functions deploy --remote=$ref --yes" })
        }
        'dump' {
            $data = ($body.data -is [bool]) -and $body.data
            $spec.export = "supabase-exports\$(if ($data) { 'data' } else { 'schema' })-$stamp.sql"
            $spec.args = "db dump --remote=$ref -f $($spec.export)$(if ($data) { ' --data-only' })"
        }
        'types' {
            $spec.export = "supabase-exports\database-types-$stamp.ts"
            $spec.out = $spec.export
            $spec.args = "gen types typescript --remote=$ref"
        }
    }
    return $spec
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
    $text = $text -replace '\x1b\[[0-9;]*m', ''
    $i = $text.IndexOf('Would push these migrations:')
    if ($i -ge 0) {
        # CLI 는 <숫자>_이름.sql 을 모두 마이그레이션으로 칩니다. 뒤이어 나오는 seed 파일 목록은 뺍니다.
        $block = $text.Substring($i)
        $j = $block.IndexOf('Would seed these files:')
        if ($j -ge 0) { $block = $block.Substring(0, $j) }
        $files = @([regex]::Matches($block, '(?<![\w.-])\d+_[^\\/\r\n]*?\.sql(?!\w)') | ForEach-Object { $_.Value } | Select-Object -Unique)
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
    $work = Get-KitWorkDir $kitDir
    $root = Find-KitProjectRoot $work.dir ($pinned -or $work.chosen)
    $project = Test-KitProjectConfig $root
    $link = Get-KitLink $root
    $admin = $false
    try { $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) } catch {}
    return @{
        installed = [bool]$supa; version = $version; loggedIn = $logged; project = $project
        projectDir = $root; linkedRef = $link.ref; linkedName = $link.name
        scoop = [bool](Get-Command scoop -ErrorAction SilentlyContinue); admin = $admin
        workChosen = $work.chosen; workMissing = $work.missing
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
