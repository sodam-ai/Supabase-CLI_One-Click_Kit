# =====================================================
#  대시보드 창 서버 - 이 PC 안(127.0.0.1)에서만 돌고, 창을 닫으면 끝납니다.
#  dash_launch.ps1 이 숨겨서 실행합니다.
# =====================================================
param(
    [Parameter(Mandatory = $true)][string]$WorkDir,
    [Parameter(Mandatory = $true)][string]$Browser,
    [string]$Screen = 'home'
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'dash_core.ps1')
$kit = Split-Path -Parent $PSScriptRoot

$script:child = $null
$script:childLog = $null
$script:childAct = ''
$script:childExport = $null
$script:runSeq = 0
$script:mutex = New-Object Threading.Mutex($false, 'Local\SoDamSupabaseKitJob')
$script:held = $false
# 다른 창이 [중지]를 눌렀을 때 작업을 가진 서버에게 알리는 신호
$script:stopEvent = New-Object Threading.EventWaitHandle($false, [Threading.EventResetMode]::AutoReset, 'Local\SoDamSupabaseKitStop')
$script:connected = $false
$script:startedAt = Get-Date
$script:lastTick = Get-Date
$script:lastPing = Get-Date
$script:byeAt = $null
$script:browserProc = $null
$script:quit = $false
$script:listener = $null

# 검은 창과 창 안 실행이 다시 대시보드를 띄우지 않도록 표시
$env:KIT_CLASSIC = '1'
$env:KIT_FROM_START = '1'
# 작업 폴더에 같은 이름의 실행 파일이 있어도 cmd 가 그것을 실행하지 않게 합니다.
$env:NoDefaultCurrentDirectoryInExePath = '1'
# PC 에 남은 SUPABASE_WORKDIR 이 있으면 명령이 화면에 보이지 않는 폴더에서 실행됩니다. 창에서는 화면의 작업 폴더만 씁니다.
$env:SUPABASE_WORKDIR = $null

# 방금 설치한 도구가 보이도록 PATH 를 다시 읽습니다. 지금 PATH 가 항상 먼저입니다.
function Get-FreshPath {
    $parts = @($env:Path -split ';') + @(Join-Path $env:USERPROFILE 'scoop\shims')
    foreach ($scope in 'User', 'Machine') {
        $parts += @([Environment]::ExpandEnvironmentVariables([string][Environment]::GetEnvironmentVariable('Path', $scope)) -split ';')
    }
    $seen = New-Object System.Collections.Generic.HashSet[string]([StringComparer]::OrdinalIgnoreCase)
    return (@($parts | Where-Object { $_ -and $seen.Add($_) }) -join ';')
}

function Get-SupabasePath {
    $c = Get-Command supabase -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($c) { return $c.Source }
    return $null
}

function Test-ChildRunning {
    if ($script:child -and -not $script:child.HasExited) { return $true }
    # 실패했거나 중지한 내보내기의 덜 만들어진 파일은 남기지 않습니다(이번 작업이 만든 새 파일만).
    if ($script:child -and $script:childExport -and $script:child.ExitCode -ne 0) {
        Remove-Item -LiteralPath $script:childExport -Force -ErrorAction SilentlyContinue
        $script:childExport = $null
    }
    if ($script:held) { try { $script:mutex.ReleaseMutex() } catch {}; $script:held = $false }
    return $false
}

function Start-Run([string]$act, $spec) {
    try { if (-not $script:mutex.WaitOne(0)) { return $false } }
    catch [Threading.AbandonedMutexException] {}
    $script:held = $true
    [void]$script:stopEvent.Reset()
    $script:runSeq++
    $script:childAct = $act
    $script:childLog = Join-Path $WorkDir ('run-' + $script:runSeq + '.log')
    $script:childExport = $null
    $dir = $kit
    if ($spec.dir) { $dir = $spec.dir }
    if ($spec.export) {
        $script:childExport = Join-Path $dir $spec.export
        $box = Split-Path -Parent $script:childExport
        [IO.Directory]::CreateDirectory($box) | Out-Null
        # 내려받은 데이터가 git 에 올라가지 않게 폴더 전체를 제외합니다.
        $ignore = Join-Path $box '.gitignore'
        if (-not (Test-Path -LiteralPath $ignore)) { [IO.File]::WriteAllText($ignore, "*`r`n") }
    }
    # 결과가 파일인 명령은 안내 글만 화면에, 결과는 파일에 씁니다.
    $redirect = ' >"' + $script:childLog + '" 2>&1'
    if ($spec.out) { $redirect = ' >"' + $spec.out + '" 2>"' + $script:childLog + '"' }
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = $env:ComSpec
    $psi.Arguments = '/d /c ""' + $spec.target + '" ' + $spec.args + $redirect + '"'
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardInput = $true
    $psi.WorkingDirectory = $dir
    foreach ($k in $spec.env.Keys) { $psi.EnvironmentVariables[$k] = [string]$spec.env[$k] }
    $script:child = [Diagnostics.Process]::Start($psi)
    $script:child.StandardInput.Close()
    return $true
}

function Stop-Tree($p) {
    if ($p -and -not $p.HasExited) {
        try { & "$env:SystemRoot\System32\taskkill.exe" /PID $p.Id /T /F 2>$null | Out-Null } catch {}
    }
}

# 다른 창까지 포함해, 지금 창 안에서 돌고 있는 작업이 없는지 확인합니다.
function Test-KitJobFree {
    if (Test-ChildRunning) { return $false }
    try { if (-not $script:mutex.WaitOne(0)) { return $false } }
    catch [Threading.AbandonedMutexException] {}
    $script:mutex.ReleaseMutex()
    return $true
}

# 작업을 가진 서버만 신호를 확인합니다.
function Watch-Stop {
    if ((Test-ChildRunning) -and $script:stopEvent.WaitOne(0)) { Stop-Tree $script:child }
}

# 명령을 실행해 출력을 받습니다. 시간이 넘으면 $null. $withErrors 면 오류 글도 함께 받습니다.
function Invoke-KitCapture([string]$exe, [string]$argLine, [int]$timeoutMs, [bool]$withErrors = $false) {
    $out = Join-Path $WorkDir 'capture.tmp'
    $err = $(if ($withErrors) { '2>&1' } else { '2>nul' })
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = $env:ComSpec
    $psi.Arguments = '/d /c ""' + $exe + '" ' + $argLine + ' >"' + $out + '" ' + $err + '"'
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardInput = $true
    $work = Get-KitWorkDir $kit
    $psi.WorkingDirectory = $work.dir
    if ($work.chosen) { $psi.EnvironmentVariables['SUPABASE_WORKDIR'] = $work.dir }
    $psi.EnvironmentVariables['NO_COLOR'] = '1'
    try {
        $p = [Diagnostics.Process]::Start($psi)
        $p.StandardInput.Close()
        if (-not $p.WaitForExit($timeoutMs)) { Stop-Tree $p; return $null }
        $text = ''
        if (Test-Path -LiteralPath $out) { $text = [IO.File]::ReadAllText($out, [Text.Encoding]::UTF8) }
        return @{ rc = $p.ExitCode; text = $text }
    } finally { Remove-Item -LiteralPath $out -Force -ErrorAction SilentlyContinue }
}

function Read-Log([long]$from) {
    $running = Test-ChildRunning
    $text = ''
    $off = $from
    if ($script:childLog -and (Test-Path -LiteralPath $script:childLog)) {
        $fs = New-Object IO.FileStream($script:childLog, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
        try {
            if ($from -ge 0 -and $from -lt $fs.Length) {
                [void]$fs.Seek($from, [IO.SeekOrigin]::Begin)
                $buf = New-Object byte[] ([int]($fs.Length - $from))
                $end = $fs.Read($buf, 0, $buf.Length)
                # 아직 쓰는 중이면 줄이 끝난 곳까지만 보냅니다(글자 중간에서 자르지 않음).
                if ($running -and $end -gt 0) { $end = [Array]::LastIndexOf($buf, [byte]10, $end - 1) + 1 }
                if ($end -gt 0) {
                    $part = New-Object byte[] $end
                    [Array]::Copy($buf, $part, $end)
                    $text = Convert-KitLogBytes $part
                    $off = $from + $end
                }
            }
        } finally { $fs.Close() }
    }
    $rc = $null
    if ($script:child -and $script:child.HasExited) { $rc = $script:child.ExitCode }
    $file = $null
    if (-not $running -and $rc -eq 0) { $file = $script:childExport }
    return @{ off = $off; text = $text; running = $running; rc = $rc; act = $script:childAct; file = $file }
}

function Send-Reply($ctx, [string]$body, [string]$type, [int]$code, [string]$csp) {
    $b = [Text.Encoding]::UTF8.GetBytes($body)
    $r = $ctx.Response
    $r.StatusCode = $code
    $r.ContentType = $type + '; charset=utf-8'
    $r.Headers.Add('Cache-Control', 'no-store')
    $r.Headers.Add('X-Content-Type-Options', 'nosniff')
    if ($csp) { $r.Headers.Add('Content-Security-Policy', $csp) }
    $r.ContentLength64 = $b.Length
    $r.OutputStream.Write($b, 0, $b.Length)
    $r.OutputStream.Close()
}

function Send-Json($ctx, $obj, [int]$code = 200) {
    Send-Reply $ctx (ConvertTo-Json -InputObject $obj -Compress -Depth 6) 'application/json' $code ''
}

# 폴더 선택 창. 브라우저 창 뒤에 숨지 않도록 '맨 위' 창을 주인으로 둡니다. 취소하면 ''.
function Show-KitFolderPicker([string]$start) {
    Add-Type -AssemblyName System.Windows.Forms
    $owner = New-Object Windows.Forms.Form -Property @{ TopMost = $true; ShowInTaskbar = $false; Opacity = 0; StartPosition = 'CenterScreen' }
    $dlg = New-Object Windows.Forms.FolderBrowserDialog
    $dlg.Description = '내 작업 폴더를 고르세요. 내 앱의 코드가 있는 폴더나 새로 만든 빈 폴더가 좋아요.'
    $dlg.ShowNewFolderButton = $true
    if (Test-Path -LiteralPath $start) { $dlg.SelectedPath = $start }
    try {
        $owner.Show(); $owner.Activate()
        try { $answer = $dlg.ShowDialog($owner) }
        catch {
            # 바탕 화면 연결이 깨진 PC에서는 기본 시작 위치를 못 엽니다. '내 PC' 부터 보여 줍니다.
            $dlg.RootFolder = [Environment+SpecialFolder]::MyComputer
            $answer = $dlg.ShowDialog($owner)
        }
        if ($answer -eq [Windows.Forms.DialogResult]::OK) { return $dlg.SelectedPath }
        return ''
    } finally { $dlg.Dispose(); $owner.Dispose() }
}

function Handle-Api($ctx, [string]$path, $req) {
    switch -CaseSensitive ($path) {
        '/api/ping' { $script:lastPing = Get-Date; $script:byeAt = $null; Send-Json $ctx @{ ok = $true }; return }
        '/api/bye' { $script:byeAt = Get-Date; Send-Json $ctx @{ ok = $true }; return }
        '/api/info' {
            $env:Path = Get-FreshPath
            $o = Get-KitStatus $kit
            $o.kitDir = $kit; $o.running = (Test-ChildRunning); $o.screen = $Screen; $o.act = $script:childAct
            Send-Json $ctx $o; return
        }
        '/api/docker' { $env:Path = Get-FreshPath; Send-Json $ctx @{ docker = (Test-KitDocker) }; return }
        '/api/menu-list' { Send-Json $ctx @(Get-KitMenu); return }
        '/api/projects' {
            $env:Path = Get-FreshPath
            $cli = Get-SupabasePath
            if (-not $cli) { Send-Json $ctx @{ err = 'notinstalled' } 409; return }
            if ((Get-KitWorkDir $kit).missing) { Send-Json $ctx @{ err = 'workdir' } 409; return }
            $res = Invoke-KitCapture $cli 'projects list --output-format json' 30000
            $list = $null
            if ($res -and $res.rc -eq 0) { $list = ConvertFrom-KitProjects $res.text }
            if ($null -eq $list) { Send-Json $ctx @{ err = 'list' } 502; return }
            Send-Json $ctx @{ projects = $list }; return
        }
        '/api/push-preview' {
            # 읽기만 합니다(--dry-run). 실제 반영은 사람이 확인한 뒤 검은 창에서 합니다.
            if (-not (Test-KitJobFree)) { Send-Json $ctx @{ err = 'busy' } 409; return }
            $env:Path = Get-FreshPath
            $cli = Get-SupabasePath
            if (-not $cli) { Send-Json $ctx @{ err = 'notinstalled' } 409; return }
            if ((Get-KitWorkDir $kit).missing) { Send-Json $ctx @{ err = 'workdir' } 409; return }
            # 화면에 보여 준 것과 같은 프로젝트를 못박습니다(환경 변수가 다른 곳을 가리켜도).
            $ref = (Get-KitLink (Get-KitProjectDir $kit)).ref
            if (-not $ref) { Send-Json $ctx @{ err = 'notlinked' } 409; return }
            $res = Invoke-KitCapture $cli "db push --remote=$ref --dry-run" 60000 $true
            $preview = $null
            if ($res -and $res.rc -eq 0) { $preview = ConvertFrom-KitPushPreview $res.text }
            if ($preview) { Send-Json $ctx $preview; return }
            $tail = ''
            if ($res) { $tail = (@($res.text -split "`r?`n" | Where-Object { $_.Trim() }) | Select-Object -Last 3) -join "`n" }
            Send-Json $ctx @{ err = 'preview'; detail = $tail } 502; return
        }
        '/api/names' {
            # 삭제·배포 화면에 보여 줄 이름 목록. 읽기만 합니다.
            $kind = [string]$req.QueryString['kind']
            if (@('func', 'secret', 'localfunc') -cnotcontains $kind) { Send-Json $ctx @{ err = 'kind' } 400; return }
            if ((Get-KitWorkDir $kit).missing) { Send-Json $ctx @{ err = 'workdir' } 409; return }
            $root = Get-KitProjectDir $kit
            $link = Get-KitLink $root
            if (-not $link.ref) { Send-Json $ctx @{ err = 'notlinked' } 409; return }
            $target = $(if ($link.name) { $link.name } else { $link.ref })
            if ($kind -ceq 'localfunc') { Send-Json $ctx @{ names = (Get-KitLocalFunctions $root); ref = $link.ref; target = $target }; return }
            $env:Path = Get-FreshPath
            $cli = Get-SupabasePath
            if (-not $cli) { Send-Json $ctx @{ err = 'notinstalled' } 409; return }
            $cmd = $(if ($kind -ceq 'func') { 'functions' } else { 'secrets' })
            $res = Invoke-KitCapture $cli "$cmd list --remote=$($link.ref) --output-format json" 30000
            $names = $null
            if ($res -and $res.rc -eq 0) {
                $names = ConvertFrom-KitNames $res.text $cmd $(if ($kind -ceq 'func') { 'slug' } else { 'name' }) (Get-KitNamePattern $kind)
            }
            if ($null -eq $names) { Send-Json $ctx @{ err = 'list' } 502; return }
            Send-Json $ctx @{ names = $names; ref = $link.ref; target = $target }; return
        }
        '/api/log' {
            $from = [long]0
            [void][long]::TryParse([string]$req.QueryString['from'], [ref]$from)
            Send-Json $ctx (Read-Log $from); return
        }
    }
    if ($req.HttpMethod -ne 'POST') { Send-Json $ctx @{ err = 'method' } 405; return }
    $body = $null
    $raw = (New-Object IO.StreamReader($req.InputStream, [Text.Encoding]::UTF8)).ReadToEnd()
    if ($raw) { try { $body = ConvertFrom-Json -InputObject $raw } catch { Send-Json $ctx @{ err = 'json' } 400; return } }

    switch -CaseSensitive ($path) {
        '/api/run' {
            if (Test-ChildRunning) { Send-Json $ctx @{ err = 'busy' } 409; return }
            $env:Path = Get-FreshPath
            $spec = Get-KitRunSpec ([string]$body.act) $body $kit (Get-SupabasePath)
            if ($spec.error) {
                Send-Json $ctx @{ err = $spec.error } $(if (@('notinstalled', 'notlinked', 'target', 'workdir') -ccontains $spec.error) { 409 } else { 400 }); return
            }
            if (Start-Run ([string]$body.act) $spec) { Send-Json $ctx @{ ok = $true } } else { Send-Json $ctx @{ err = 'busy' } 409 }
            return
        }
        '/api/stop' {
            if (Test-ChildRunning) { Stop-Tree $script:child } else { [void]$script:stopEvent.Set() }
            Send-Json $ctx @{ ok = $true }; return
        }
        '/api/docker-start' {
            $env:Path = Get-FreshPath
            $cli = Get-Command docker -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
            $app = Find-KitDockerDesktop $(if ($cli) { $cli.Source }) @($env:ProgramFiles, $env:ProgramW6432)
            if (-not $app) { Send-Json $ctx @{ err = 'nodocker' } 404; return }
            Start-Process -FilePath $app
            Send-Json $ctx @{ ok = $true }; return
        }
        '/api/menu' {
            $n = [string]$body.n
            if ($n -cnotmatch '^([1-9]|[1-3][0-9]|4[01])\z') { Send-Json $ctx @{ err = 'n' } 400; return }
            if ((Get-KitWorkDir $kit).missing) { Send-Json $ctx @{ err = 'workdir' } 409; return }
            $spec = Get-KitMenuSpec ([int]$n) $body $kit
            if ($spec.error) { Send-Json $ctx @{ err = $spec.error } $(if (@('target', 'notlinked') -ccontains $spec.error) { 409 } else { 400 }); return }
            if (-not (Test-KitJobFree)) { Send-Json $ctx @{ err = 'busy' } 409; return }
            $env:Path = Get-FreshPath
            Start-Process -FilePath $env:ComSpec -ArgumentList ('/d /k ""' + (Join-Path $kit 'RUN.bat') + '" ' + $spec.args + '"') -WorkingDirectory $env:SystemRoot
            Send-Json $ctx @{ ok = $true }; return
        }
        '/api/open' {
            $kind = [string]$body.kind
            switch -CaseSensitive ($kind) {
                'dir' {
                    $w = Get-KitWorkDir $kit
                    if ($w.missing) { Send-Json $ctx @{ err = 'none' } 404; return }
                    Start-Process -FilePath 'explorer.exe' -ArgumentList ('"' + $w.dir + '"')
                }
                'exports' {
                    $d = Join-Path (Get-KitProjectDir $kit) 'supabase-exports'
                    if ((Get-KitWorkDir $kit).missing -or -not (Test-Path -LiteralPath $d)) { Send-Json $ctx @{ err = 'none' } 404; return }
                    Start-Process -FilePath 'explorer.exe' -ArgumentList ('"' + $d + '"')
                }
                'guide' {
                    $g = Join-Path $kit '왕초보가이드.md'
                    if (-not (Test-Path -LiteralPath $g)) { Send-Json $ctx @{ err = 'none' } 404; return }
                    Start-Process -FilePath 'notepad.exe' -ArgumentList ('"' + $g + '"')
                }
                'docker' { Start-Process -FilePath 'https://www.docker.com/products/docker-desktop/' }
                'supabase' { Start-Process -FilePath 'https://supabase.com/dashboard' }
                default { Send-Json $ctx @{ err = 'kind' } 400; return }
            }
            Send-Json $ctx @{ ok = $true }; return
        }
        '/api/workdir' {
            # 작업 폴더 고르기 · 되돌리기. 작업이 도는 중에는 바꾸지 않습니다.
            if (-not (Test-KitJobFree)) { Send-Json $ctx @{ err = 'busy' } 409; return }
            if (($body.reset -is [bool]) -and $body.reset) { Clear-KitWorkDir; Send-Json $ctx @{ ok = $true }; return }
            $path = [string]$body.path
            if (($body.pick -is [bool]) -and $body.pick) {
                $path = Show-KitFolderPicker (Get-KitWorkDir $kit).dir
                if (-not $path) { Send-Json $ctx @{ ok = $true; cancelled = $true }; return }
            }
            $why = Set-KitWorkDir $path
            if ($why) { Send-Json $ctx @{ err = $why } 400; return }
            Send-Json $ctx @{ ok = $true }; return
        }
        '/api/unblock' {
            Unblock-KitFiles $kit
            Send-Json $ctx @{ ok = $true }; return
        }
        '/api/quit' { $script:quit = $true; Send-Json $ctx @{ ok = $true }; return }
    }
    Send-Json $ctx @{ err = 'route' } 404
}

# 작업 중에는 끝나지 않습니다. 창을 닫아도 작업은 마저 합니다.
function Test-Exit {
    if (Test-Path -LiteralPath (Join-Path $WorkDir 'abort')) { return $true }
    if (Test-ChildRunning) { return $false }
    if ($script:quit) { return $true }
    $now = Get-Date
    $script:lastPing = Get-KitPingBase $now $script:lastTick $script:lastPing
    $script:lastTick = $now
    if (-not $script:connected) {
        # 브라우저가 화면을 한 번도 열지 못하고 끝났으면 검은 창으로 돌아가게 알립니다.
        if ($script:browserProc.HasExited -and ($now - $script:startedAt).TotalSeconds -gt 8) {
            [IO.File]::WriteAllText((Join-Path $WorkDir 'fail'), 'no-window')
            return $true
        }
        return $false
    }
    return (Test-KitIdleExit $now $script:lastPing $script:byeAt $script:browserProc.HasExited)
}

try {
    $page = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'dashboard.html'), [Text.Encoding]::UTF8)
    $tb = New-Object byte[] 16
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($tb)
    $token = -join ($tb | ForEach-Object { $_.ToString('x2') })
    $port = 0
    for ($i = 0; $i -lt 40 -and -not $script:listener; $i++) {
        $try = Get-Random -Minimum 20000 -Maximum 60000
        $l = New-Object Net.HttpListener
        $l.Prefixes.Add("http://127.0.0.1:$try/")
        try { $l.Start(); $script:listener = $l; $port = $try } catch { $l.Close() }
    }
    if (-not $script:listener) { throw 'no-port' }
    if (Test-Path -LiteralPath (Join-Path $WorkDir 'abort')) { throw 'aborted' }
    # msImplicitSignin 끄기: 없으면 Edge가 윈도우의 Microsoft 계정으로 임시 프로필에 자동 로그인해
    # 즐겨찾기 · 암호 · 기록을 동기화하고 안내 창이 화면을 덮습니다.
    $argStr = "--app=http://127.0.0.1:$port/?k=$token --user-data-dir=`"$(Join-Path $WorkDir 'profile')`" --no-first-run --no-default-browser-check --disable-features=msImplicitSignin --window-size=1100,860"
    $script:browserProc = Start-Process -FilePath $Browser -ArgumentList $argStr -PassThru
    $script:startedAt = Get-Date

    while ($true) {
        $ar = $script:listener.BeginGetContext($null, $null)
        $got = $false
        while (-not $got) {
            $got = $ar.AsyncWaitHandle.WaitOne(500)
            Watch-Stop
            if (-not $got -and (Test-Exit)) { break }
        }
        if (-not $got) { break }
        $ctx = $script:listener.EndGetContext($ar)
        try {
            $req = $ctx.Request
            $path = $req.Url.AbsolutePath
            $k = $req.QueryString['k']
            if (-not $k) { $k = $req.Headers['X-Kit-Token'] }
            if ($req.Headers['Host'] -ne "127.0.0.1:$port" -or $k -cne $token) {
                Send-Json $ctx @{ err = 'auth' } 403
                $k = $null
            }
            if ($k) {
                if (-not $script:connected) {
                    $script:connected = $true
                    [IO.File]::WriteAllText((Join-Path $WorkDir 'ready'), "$port $token")
                }
                # 새로고침처럼 bye 뒤에 다시 요청이 오면 창이 살아 있는 것입니다.
                if ($path -ne '/api/bye') { $script:lastPing = Get-Date; $script:byeAt = $null }
            }
            if (-not $k) {
            } elseif ($path -eq '/') {
                $nonce = [Guid]::NewGuid().ToString('N')
                $csp = "default-src 'none'; script-src 'nonce-$nonce'; style-src 'unsafe-inline'; img-src data:; connect-src 'self'; base-uri 'none'; form-action 'none'"
                Send-Reply $ctx ($page.Replace('__KIT_TOKEN__', $token).Replace('__KIT_NONCE__', $nonce)) 'text/html' 200 $csp
            } elseif ($path.StartsWith('/api/')) {
                Handle-Api $ctx $path $req
            } else {
                Send-Reply $ctx '' 'text/plain' 404 ''
            }
        } catch {
            try { Send-Json $ctx @{ err = 'server' } 500 } catch {}
        }
        if ($script:quit -and -not (Test-ChildRunning)) { break }
    }
} catch {
    try { [IO.File]::WriteAllText((Join-Path $WorkDir 'fail'), [string]$_.Exception.Message) } catch {}
} finally {
    try { if ($script:listener) { $script:listener.Stop(); $script:listener.Close() } } catch {}
    try { Stop-Tree $script:child; [void](Test-ChildRunning) } catch {}
    try { Stop-Tree $script:browserProc } catch {}
    # 로그에는 명령 결과가 남으므로 작업 폴더는 지웁니다. 실패 표시는 시작기가 읽도록 남깁니다.
    if (-not (Test-Path -LiteralPath (Join-Path $WorkDir 'fail'))) {
        try { Start-Sleep -Milliseconds 800; Remove-Item -LiteralPath $WorkDir -Recurse -Force -ErrorAction SilentlyContinue } catch {}
    }
}
