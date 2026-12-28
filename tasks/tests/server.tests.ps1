. "$PSScriptRoot\helpers.ps1"

$sb = New-KitSandbox '새 폴더 (1) & x'
Assert-Isolated $sb
Copy-Item (Get-FakeExe) "$($sb.fakes)\msedge.exe"
$stubPage = '<!doctype html><meta charset="utf-8"><script nonce="__KIT_NONCE__">var t="__KIT_TOKEN__"</script>'
if (-not (Test-Path "$($sb.kit)\lib\dashboard.html")) { Set-Content -LiteralPath "$($sb.kit)\lib\dashboard.html" $stubPage -Encoding UTF8 }

function Start-Server($work, [hashtable]$more = @{}) {
    [IO.Directory]::CreateDirectory($work) | Out-Null
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
    $psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$($sb.kit)\lib\dash_server.ps1`" -WorkDir `"$work`" -Browser `"$($sb.fakes)\msedge.exe`" -Screen all"
    $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true; $psi.WorkingDirectory = $sb.base
    $vars = @{ FAKE_SLEEP = '1'; FAKE_READ = '1' }; foreach ($k in $more.Keys) { $vars[$k] = $more[$k] }
    Set-SandboxEnv $psi $sb $vars
    $p = [Diagnostics.Process]::Start($psi)
    for ($i = 0; $i -lt 100; $i++) {
        if (Test-Path "$work\ready") { break }
        if (Test-Path "$work\fail") { throw "server failed: $(Get-Content "$work\fail")" }
        if ($p.HasExited) { throw 'server exited' }
        Start-Sleep -Milliseconds 100
    }
    $parts = (Get-Content "$work\ready").Split(' ')
    return @{ p = $p; port = [int]$parts[0]; token = $parts[1]; work = $work }
}

function Api($srv, [string]$method, [string]$path, $body = $null, $token = $null, $hostName = $null) {   # untyped: [string] would turn $null into ''
    if ($null -eq $token) { $token = $srv.token }
    $req = [Net.HttpWebRequest]::Create("http://127.0.0.1:$($srv.port)$path")
    $req.Method = $method; $req.Proxy = $null; $req.Timeout = 20000
    if ($token) { $req.Headers.Add('X-Kit-Token', $token) }
    if ($hostName) { $req.Host = $hostName }
    if ($method -eq 'POST') {
        $bytes = [Text.Encoding]::UTF8.GetBytes($(if ($null -ne $body) { $body | ConvertTo-Json -Compress } else { '{}' }))
        $req.ContentType = 'application/json'; $req.ContentLength = $bytes.Length
        $s = $req.GetRequestStream(); $s.Write($bytes, 0, $bytes.Length); $s.Close()
    }
    try { $res = $req.GetResponse() } catch [Net.WebException] { $res = $_.Exception.Response; if (-not $res) { throw } }
    $text = (New-Object IO.StreamReader($res.GetResponseStream(), [Text.Encoding]::UTF8)).ReadToEnd()
    $json = $null; try { $json = $text | ConvertFrom-Json } catch {}
    return @{ code = [int]$res.StatusCode; text = $text; json = $json; csp = $res.Headers['Content-Security-Policy'] }
}

function Wait-Run($srv, [int]$sec = 20) {
    $all = ''; $off = 0
    for ($i = 0; $i -lt $sec * 5; $i++) {
        $r = (Api $srv GET "/api/log?from=$off").json; $all += $r.text; $off = $r.off
        if (-not $r.running -and $null -ne $r.rc) { return @{ rc = $r.rc; text = $all } }
        Start-Sleep -Milliseconds 200
    }
    return @{ rc = $null; text = $all }
}
function Calls { if (Test-Path $sb.log) { @(Get-Content $sb.log) } else { @() } }
$ref = 'abcdefghijklmnopqrst'
$srv = $null; $srv2 = $null
try {
    $srv = Start-Server "$($sb.base)\work"

    # --- the window must not sign the person's Microsoft account into the throwaway profile
    $b = Get-CimInstance Win32_Process -Filter "Name='msedge.exe'" | Where-Object { ([string]$_.CommandLine).Contains($script:RunRoot) } | Select-Object -First 1
    Assert ($b -and $b.CommandLine -match '--disable-features=msImplicitSignin( |$)') 'browser starts with implicit sign-in off'

    # --- who may talk to the server
    Assert ((Api $srv GET '/api/info' $null '').code -eq 403) 'no token -> 403'
    Assert ((Api $srv GET '/api/info' $null 'wrong').code -eq 403) 'wrong token -> 403'
    Assert ((Api $srv GET '/api/info' $null $null "localhost:$($srv.port)").code -eq 403) 'wrong host -> 403'
    $page = Api $srv GET '/'
    Assert ($page.code -eq 200 -and $page.text.Contains($srv.token) -and -not $page.text.Contains('__KIT_')) 'page has token filled in'
    Assert ($page.csp -match "default-src 'none'" -and $page.csp -match "script-src 'nonce-") 'page has CSP'
    $info = (Api $srv GET '/api/info').json
    Assert ($info.installed -and $info.version -eq '3.4.0' -and $info.screen -eq 'all' -and $info.kitDir -eq $sb.kit) 'info'
    Assert (@((Api $srv GET '/api/menu-list').json).Count -eq 41) 'menu list'

    # --- run in the window
    Assert ((Api $srv POST '/api/run' @{act = 'init' }).code -eq 200) 'init accepted'
    $r = Wait-Run $srv
    Assert ($r.rc -eq 0 -and $r.text -match 'fake supabase init' -and (Calls) -contains 'supabase init') "init ran (rc=$($r.rc))"
    Assert ((Api $srv POST '/api/run' @{act = 'install'; confirm = $true }).code -eq 200) 'install accepted'
    $r = Wait-Run $srv 40
    Assert ($r.rc -eq 0 -and (Calls) -contains 'scoop install supabase') "install ran in a folder with space, Korean, () and & (rc=$($r.rc))"
    Assert ($r.text -notmatch 'is not recognized|내부 또는 외부 명령') "no broken command from the folder name: $($r.text)"

    # --- refused requests run nothing
    $before = @(Calls).Count
    Assert ((Api $srv POST '/api/run' @{act = 'uninstall' }).code -eq 400) 'uninstall without confirm'
    $x = Api $srv POST '/api/run' @{act = 'link'; ref = 'x & calc' }
    Assert ($x.code -eq 400 -and $x.json.err -eq 'ref') 'bad ref'
    Assert ((Api $srv POST '/api/run' @{act = 'whoami' }).code -eq 400) 'unknown act'
    Assert ((Api $srv POST '/api/menu' @{n = '7 & calc' }).code -eq 400) 'menu injection'
    Assert ((Api $srv POST '/api/menu' @{n = 99 }).code -eq 400) 'menu out of range'
    Assert ((Api $srv POST '/api/menu' @{n = 13 }).json.err -eq 'confirm') 'risky menu needs confirm'
    Assert ((Api $srv POST '/api/open' @{kind = 'x' }).code -eq 400) 'unknown open kind'
    Assert ((Api $srv GET '/api/run').code -eq 405) 'GET cannot run'
    Assert (@(Calls).Count -eq $before) 'nothing ran'

    # --- a command that waits for input ends instead of hanging
    Assert ((Api $srv POST '/api/run' @{act = 'link'; ref = $ref }).code -eq 200) 'link accepted'
    $r = Wait-Run $srv 10
    Assert ($r.rc -eq 1) "input-waiting command ends (rc=$($r.rc))"

    # --- one job at a time, and stop
    Assert ((Api $srv POST '/api/run' @{act = 'start' }).code -eq 200) 'start accepted'
    Start-Sleep -Milliseconds 500
    Assert ((Api $srv GET '/api/log?from=0').json.running) 'start is running'
    Assert ((Api $srv POST '/api/run' @{act = 'status' }).json.err -eq 'busy') 'second job refused'
    Assert ((Api $srv POST '/api/menu' @{n = 27 }).json.err -eq 'busy') 'no black window while a job runs'
    $srv2 = Start-Server "$($sb.base)\work2"
    $x = Api $srv2 POST '/api/run' @{act = 'status' }
    Assert ($x.code -eq 409 -and $x.json.err -eq 'busy') 'second window cannot start a job'
    Assert ((Api $srv2 POST '/api/menu' @{n = 27 }).json.err -eq 'busy') 'second window cannot open a black window either'
    Api $srv POST '/api/stop' | Out-Null
    $r = Wait-Run $srv 6
    Assert ($null -ne $r.rc) 'stop ends the job'
    Assert ((Api $srv2 POST '/api/run' @{act = 'status' }).code -eq 200) 'free again after stop'
    Wait-Run $srv2 | Out-Null
    Api $srv2 POST '/api/quit' | Out-Null

    # --- black window at a menu number (folder name with &)
    Assert ((Api $srv POST '/api/menu' @{n = 27 }).code -eq 200) 'menu 27 accepted'
    for ($i = 0; $i -lt 75 -and (Calls) -notcontains 'supabase projects list'; $i++) { Start-Sleep -Milliseconds 200 }
    Assert ((Calls) -contains 'supabase projects list') 'black window jumped to 27'

    # --- project list instead of typing an id
    $pl = Api $srv GET '/api/projects'
    Assert ($pl.code -eq 200 -and @($pl.json.projects).Count -eq 1 -and $pl.json.projects[0].name -eq 'first') "project list ($($pl.code))"
    Assert ($pl.code -eq 200 -and $pl.text -notmatch 'db\.secret') 'project list sends no database details'

    # --- confirmed in the window -> the black window does not ask again
    [IO.Directory]::CreateDirectory("$($sb.kit)\supabase\.temp") | Out-Null
    [IO.File]::WriteAllText("$($sb.kit)\supabase\.temp\project-ref", $ref)
    $no = Api $srv POST '/api/menu' @{n = 13; confirm = $true; ref = 'zyxwvutsrqponmlkjihg'; dir = $sb.kit }
    Assert ($no.code -eq 409 -and $no.json.err -eq 'target') "menu 13 for another project is refused ($($no.code) $($no.text))"
    foreach ($act in 'stopclean', 'uninstall') {
        $no = Api $srv POST '/api/run' @{act = $act; confirm = $true; dir = 'C:\somewhere\else' }
        Assert ($no.code -eq 409 -and $no.json.err -eq 'target') "$act for another folder is refused ($($no.code) $($no.text))"
    }
    Assert ((Api $srv POST '/api/menu' @{n = 13; confirm = $true; ref = $ref; dir = $sb.kit }).code -eq 200) 'menu 13 confirmed'
    for ($i = 0; $i -lt 75 -and (Calls) -notcontains "supabase db push --remote=$ref"; $i++) { Start-Sleep -Milliseconds 200 }
    Assert ((Calls) -contains "supabase db push --remote=$ref") 'push ran without typing YES, on the shown project'
    Assert ((Api $srv POST '/api/menu' @{n = 7; ref = 'x & calc' }).json.err -eq 'ref') 'menu 7 bad ref'
    Assert ((Api $srv POST '/api/menu' @{n = 7; ref = $ref }).code -eq 200) 'menu 7 with ref'
    for ($i = 0; $i -lt 75 -and @(Calls) -notmatch "link --project-ref $ref"; $i++) { Start-Sleep -Milliseconds 200 }

    # --- what the home screen knows about the online project
    $temp = "$($sb.kit)\supabase\.temp"
    [IO.Directory]::CreateDirectory($temp) | Out-Null
    [IO.File]::WriteAllText("$temp\project-ref", $ref)
    [IO.File]::WriteAllText("$temp\linked-project.json", "{""ref"":""$ref"",""name"":""shop""}")
    $i = (Api $srv GET '/api/info').json
    Assert ($i.linkedRef -eq $ref -and $i.linkedName -eq 'shop' -and $i.projectDir -eq $sb.kit) 'info says which project is linked'

    # --- preview before pushing: dry run only
    $before = @(Calls | Where-Object { $_ -like 'supabase db push*' }).Count
    $pv = Api $srv GET '/api/push-preview'
    Assert ($pv.code -eq 200 -and @($pv.json.files).Count -eq 1 -and $pv.json.files[0] -eq '20260101000000_add_orders.sql') "preview lists files ($($pv.code) $($pv.text))"
    $new = @(Calls | Where-Object { $_ -like 'supabase db push*' } | Select-Object -Skip $before)
    Assert ($new.Count -eq 1 -and $new[0] -eq "supabase db push --remote=$ref --dry-run") "preview never really pushes: $($new -join ',')"
    Set-Content -LiteralPath "$($sb.fakes)\push-mode.txt" 'uptodate'
    Assert ((Api $srv GET '/api/push-preview').json.upToDate -eq $true) 'preview: up to date'
    Set-Content -LiteralPath "$($sb.fakes)\push-mode.txt" 'fail'
    $pv = Api $srv GET '/api/push-preview'
    Assert ($pv.code -eq 502 -and $pv.json.err -eq 'preview' -and $pv.json.detail -match 'could not connect') 'preview failure is reported with the message'
    # --- pick from a list instead of typing a name, then act on the project that was shown
    Assert ((Api $srv GET '/api/names?kind=func').code -eq 200) 'names: function list'
    Assert (((Api $srv GET '/api/names?kind=func').json.names -join ',') -eq 'hello,send-mail') 'names: functions'
    $nm = Api $srv GET '/api/names?kind=secret'
    Assert (($nm.json.names -join ',') -eq 'API_KEY' -and $nm.json.ref -eq $ref -and $nm.json.target -eq 'shop') "names: secrets and target ($($nm.text))"
    Assert (@((Api $srv GET '/api/names?kind=localfunc').json.names).Count -eq 0) 'names: no local functions yet'
    [IO.Directory]::CreateDirectory("$($sb.kit)\supabase\functions\hello") | Out-Null
    Assert (((Api $srv GET '/api/names?kind=localfunc').json.names -join ',') -eq 'hello') 'names: local functions'
    Assert ((Api $srv GET '/api/names?kind=x').code -eq 400) 'names: unknown kind'
    Set-Content -LiteralPath "$($sb.fakes)\fail.txt" 'secrets list'
    Assert ((Api $srv GET '/api/names?kind=secret').json.err -eq 'list') 'names: a failed list is not an empty list'
    Remove-Item -LiteralPath "$($sb.fakes)\fail.txt"

    Assert ((Api $srv POST '/api/run' @{act = 'delfunc'; ref = $ref; name = 'hello' }).json.err -eq 'confirm') 'delete needs confirm'
    Assert ((Api $srv POST '/api/run' @{act = 'delfunc'; ref = 'zzzzzzzzzzzzzzzzzzzz'; name = 'hello'; confirm = $true }).json.err -eq 'target') 'delete refuses another project'
    Assert ((Api $srv POST '/api/run' @{act = 'unset'; ref = $ref; name = '--all'; confirm = $true }).json.err -eq 'name') 'unset refuses a flag as a name'
    Assert (@(Calls | Where-Object { $_ -like 'supabase functions delete*' -or $_ -like 'supabase secrets unset*' }).Count -eq 0) 'nothing was deleted so far'
    Assert ((Api $srv POST '/api/run' @{act = 'delfunc'; ref = $ref; name = 'hello'; confirm = $true }).code -eq 200) 'delete accepted'
    Assert ((Wait-Run $srv).rc -eq 0 -and (Calls) -contains "supabase functions delete hello --remote=$ref --yes") 'delete ran on the shown project'

    $x = Api $srv POST '/api/run' @{act = 'types'; ref = $ref }
    Assert ($x.code -eq 200) "types accepted ($($x.text))"
    $w = Wait-Run $srv
    $log = (Api $srv GET '/api/log?from=0').json
    $made = @(Get-ChildItem -LiteralPath "$($sb.kit)\supabase-exports" -Filter 'database-types-*.ts' -ErrorAction SilentlyContinue)
    Assert ($w.rc -eq 0 -and $made.Count -eq 1 -and (Get-Content -LiteralPath $made[0].FullName -Raw) -match '^export type Database') 'types saved to a file'
    Assert ((Get-Content -LiteralPath $made[0].FullName -Raw) -notmatch 'progress note' -and $w.text -match 'progress note') 'messages go to the screen, not into the file'
    Assert ($log.file -eq "$($sb.kit)\supabase-exports\$($made[0].Name)") "the screen is told where it was saved ($($log.file))"
    Assert ((Get-Content -LiteralPath "$($sb.kit)\supabase-exports\.gitignore" -Raw).Trim() -eq '*') 'exports are kept out of git'

    Set-Content -LiteralPath "$($sb.fakes)\fail.txt" 'db dump'
    Assert ((Api $srv POST '/api/run' @{act = 'dump'; ref = $ref }).code -eq 200) 'dump accepted'
    $w = Wait-Run $srv
    Assert ($w.rc -ne 0 -and @(Get-ChildItem -LiteralPath "$($sb.kit)\supabase-exports" -Filter 'schema-*.sql').Count -eq 0) 'a half-written export is removed'
    Assert (-not (Api $srv GET '/api/log?from=0').json.file) 'no saved-file message after a failure'
    Remove-Item -LiteralPath "$($sb.fakes)\fail.txt"
    Start-Sleep -Milliseconds 1100
    Assert ((Api $srv POST '/api/run' @{act = 'dump'; ref = $ref }).code -eq 200) 'dump again'
    Assert ((Wait-Run $srv).rc -eq 0 -and @(Get-ChildItem -LiteralPath "$($sb.kit)\supabase-exports" -Filter 'schema-*.sql').Count -eq 1) 'dump saved'

    Remove-Item -LiteralPath "$($sb.kit)\supabase", "$($sb.kit)\supabase-exports" -Recurse -Force
    Assert ((Api $srv GET '/api/names?kind=func').json.err -eq 'notlinked') 'names: not linked'
    Assert ((Api $srv POST '/api/open' @{kind = 'exports' }).code -eq 404) 'open exports: nothing saved yet'
    Remove-Item -LiteralPath "$($sb.fakes)\push-mode.txt" -Force -ErrorAction SilentlyContinue

    # --- a folder setting left on the PC must not send the window somewhere the screen does not show
    $srv7 = Start-Server "$($sb.base)\work7" @{ FAKE_WHERE = '1'; FAKE_SLEEP = ''; FAKE_READ = ''; SUPABASE_WORKDIR = "$($sb.base)\elsewhere" }
    Assert ((Api $srv7 POST '/api/run' @{act = 'status' }).code -eq 200) 'stray folder setting: status accepted'
    $w = Wait-Run $srv7
    Assert ($w.text.Contains("where=$($sb.kit)||status")) "stray folder setting: runs where the screen says ($($w.text))"
    Api $srv7 POST '/api/quit' | Out-Null

    # --- the person's work folder
    $mine = "$($sb.base)\내 작업 (1) & x"
    [IO.Directory]::CreateDirectory($mine) | Out-Null
    Assert ((Api $srv POST '/api/workdir' @{path = "$($sb.base)\nothere" }).json.err -eq 'missing') 'workdir: missing folder refused'
    Assert ((Api $srv POST '/api/workdir' @{path = 'C:\' }).json.err -eq 'root') 'workdir: a whole drive refused'
    Assert ((Api $srv POST '/api/workdir' @{path = $mine }).code -eq 200) 'workdir: saved'
    $i = (Api $srv GET '/api/info').json
    Assert ($i.projectDir -eq $mine -and $i.workChosen -and -not $i.workMissing) "workdir: info shows it ($($i.projectDir))"
    $env:FAKE_WHERE = ''
    $srv6 = Start-Server "$($sb.base)\work6" @{ FAKE_WHERE = '1'; FAKE_SLEEP = ''; FAKE_READ = '' }
    Assert ((Api $srv6 POST '/api/run' @{act = 'status' }).code -eq 200) 'workdir: status accepted'
    $w = Wait-Run $srv6
    Assert ($w.text.Contains("where=$mine|$mine|status")) "workdir: the command ran there ($($w.text))"
    Assert ((Api $srv6 POST '/api/menu' @{n = 3 }).code -eq 200) 'workdir: black window opens'
    Remove-Item -LiteralPath $mine -Recurse -Force
    Assert ((Api $srv6 POST '/api/run' @{act = 'status' }).json.err -eq 'workdir') 'workdir gone: run refused'
    Assert ((Api $srv6 POST '/api/menu' @{n = 27 }).json.err -eq 'workdir') 'workdir gone: black window refused'
    Assert ((Api $srv6 GET '/api/names?kind=func').json.err -eq 'workdir') 'workdir gone: list refused'
    Assert ((Api $srv6 GET '/api/push-preview').json.err -eq 'workdir') 'workdir gone: preview refused'
    Assert ((Api $srv6 POST '/api/open' @{kind = 'dir' }).code -eq 404) 'workdir gone: nothing to open'
    Assert ((Api $srv6 GET '/api/info').json.workMissing -eq $true) 'workdir gone: the screen is told'
    Assert ((Api $srv6 POST '/api/workdir' @{reset = $true }).code -eq 200) 'workdir: back to the kit folder'
    Assert ((Api $srv6 GET '/api/info').json.projectDir -eq $sb.kit) 'workdir: kit folder again'
    Api $srv6 POST '/api/quit' | Out-Null

    # --- another window can stop a job whose window was closed
    Assert ((Api $srv POST '/api/run' @{act = 'start' }).code -eq 200) 'start again'
    $srv4 = Start-Server "$($sb.base)\work4"
    Api $srv4 POST '/api/stop' | Out-Null
    $r = Wait-Run $srv 6
    Assert ($null -ne $r.rc) 'second window stops the job'
    Api $srv4 POST '/api/quit' | Out-Null

    # --- a reload right after bye keeps the window
    Api $srv POST '/api/bye' | Out-Null
    Api $srv GET '/api/info' | Out-Null
    Start-Sleep -Seconds 8
    Assert (-not $srv.p.HasExited) 'reload does not close the server'

    # --- quit
    Api $srv POST '/api/quit' | Out-Null
    Assert ($srv.p.WaitForExit(10000)) 'server exits on quit'
    Assert (-not (Test-Path $srv.work)) 'work folder removed'

    # --- launcher: finds no browser -> 1, finds one -> 0
    function Invoke-Launch($programFiles, [hashtable]$vars = @{}, [int]$timeout = 20) {
        $psi = New-Object Diagnostics.ProcessStartInfo
        $psi.FileName = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
        # Windows resets ProgramFiles for a new process, so set it inside the process.
        # Guard: never launch if a browser outside the sandbox would be used (exit 99).
        $code = @"
`$env:ProgramFiles = '$programFiles'; `${env:ProgramFiles(x86)} = '$programFiles'
. '$($sb.kit)\lib\dash_core.ps1'
`$b = Find-KitBrowser
if (`$b -and -not `$b.StartsWith('$($sb.base)')) { exit 99 }
& '$($sb.kit)\lib\dash_launch.ps1' -Screen home -TimeoutSec $timeout
exit `$LASTEXITCODE
"@
        $psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -EncodedCommand " + [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($code))
        $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true; $psi.WorkingDirectory = $sb.base
        Set-SandboxEnv $psi $sb $vars
        $p = [Diagnostics.Process]::Start($psi)
        if (-not $p.WaitForExit(40000)) { $p.Kill(); return 'timeout' }
        return $p.ExitCode
    }
    Assert ((Invoke-Launch "$($sb.base)\none") -eq 1) 'no browser -> fall back'
    [IO.Directory]::CreateDirectory("$($sb.base)\pf\Microsoft\Edge\Application") | Out-Null
    Copy-Item (Get-FakeExe) "$($sb.base)\pf\Microsoft\Edge\Application\msedge.exe"
    Assert ((Invoke-Launch "$($sb.base)\pf" @{ FAKE_BROWSER_EXIT = '1' }) -eq 1) 'browser closes at once -> fall back'
    Assert ((Invoke-Launch "$($sb.base)\pf" @{ FAKE_NOPAGE = '1' } 6) -eq 1) 'window never loads -> fall back'
    Start-Sleep -Seconds 3
    Get-ChildItem $sb.temp -Directory -Filter 'sodam-supabase-kit-*' | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    Assert ((Invoke-Launch "$($sb.base)\pf") -eq 0) 'browser found -> window'
    $w = Get-ChildItem $sb.temp -Directory -Filter 'sodam-supabase-kit-*' | Select-Object -First 1
    Assert ($w -and (Test-Path "$($w.FullName)\ready")) 'server is ready'
    if ($w) {
        $parts = (Get-Content "$($w.FullName)\ready").Split(' ')
        $s3 = @{ port = [int]$parts[0]; token = $parts[1] }
        Assert ((Api $s3 GET '/api/info').json.screen -eq 'home') 'launched screen'
        Api $s3 POST '/api/quit' | Out-Null
        for ($i = 0; $i -lt 50 -and (Test-Path $w.FullName); $i++) { Start-Sleep -Milliseconds 200 }
        Assert (-not (Test-Path $w.FullName)) 'launched server cleans up'
    }

    # --- Docker is switched on for the person (fake Docker only)
    $bin = "$($sb.base)\Docker\resources\bin"
    [IO.Directory]::CreateDirectory($bin) | Out-Null
    Copy-Item (Get-FakeExe) "$bin\docker.exe"
    Copy-Item (Get-FakeExe) "$($sb.base)\Docker\Docker Desktop.exe"
    . "$($sb.kit)\lib\dash_core.ps1"
    # guard: never ask the server to start anything unless it would pick the fake
    if ((Get-Command Find-KitDockerDesktop -ErrorAction SilentlyContinue) -and (Find-KitDockerDesktop "$bin\docker.exe" @()) -eq "$($sb.base)\Docker\Docker Desktop.exe") {
        $srv5 = Start-Server "$($sb.base)\work5" @{ FAKE_DOCKER = 'off'; FAKE_DOCKER_UP = "$($sb.base)\docker.up"; PATH = "$bin;$($sb.fakes);$env:SystemRoot\System32;$env:SystemRoot\System32\WindowsPowerShell\v1.0" }
        Assert ((Api $srv5 GET '/api/docker').json.docker -eq $false -and (Calls) -contains 'docker info') 'fake docker is off'
        if ((Calls) -contains 'docker info') {
            Assert ((Api $srv5 POST '/api/docker-start').code -eq 200) 'docker start accepted'
            for ($i = 0; $i -lt 50 -and -not (Test-Path "$($sb.base)\docker.up"); $i++) { Start-Sleep -Milliseconds 100 }
            Assert ((Api $srv5 GET '/api/docker').json.docker -eq $true) 'docker is on afterwards'
        }
        Api $srv5 POST '/api/quit' | Out-Null
        Assert ($srv5.p.WaitForExit(10000)) 'docker test server exits'
    } else { Assert $false 'docker start test (finder missing)' }
} finally {
    # black windows stay open on purpose (cmd /k): close the ones this test opened, with their children
    Get-CimInstance Win32_Process -Filter "Name='cmd.exe'" | Where-Object { ([string]$_.CommandLine).Contains($script:RunRoot) } | ForEach-Object { try { & "$env:SystemRoot\System32\taskkill.exe" /PID $_.ProcessId /T /F 2>$null | Out-Null } catch {} }
    Start-Sleep -Seconds 2
    # only processes this test started: their command line names the test folder
    $mine = @(Get-CimInstance Win32_Process | Where-Object { $_.ProcessId -ne $PID -and (([string]$_.CommandLine).Contains($script:RunRoot) -or ([string]$_.ExecutablePath).StartsWith($script:RunRoot)) })
    $left = @($mine | Where-Object { $_.Name -ne 'cmd.exe' -and $_.Name -ne 'conhost.exe' })
    Assert ($left.Count -eq 0) "no server or browser left: $(($left | ForEach-Object { "$($_.Name)[$(([string]$_.CommandLine).Replace($script:RunRoot,'<t>'))]" }) -join ' ')"
    foreach ($m in $mine) { Stop-Process -Id $m.ProcessId -Force -ErrorAction SilentlyContinue }
}
Complete-Tests
