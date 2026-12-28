. "$PSScriptRoot\helpers.ps1"

$gui = @{ KIT_GUI = '1'; KIT_CLASSIC = '1' }
function With($h, $more) { $r = @{}; foreach ($k in $h.Keys) { $r[$k] = $h[$k] }; foreach ($k in $more.Keys) { $r[$k] = $more[$k] }; $r }
function Has($r, $line) { @($r.calls) -contains $line }

$sb = New-KitSandbox
Assert-Isolated $sb

# --- install without questions
$r = Invoke-Bat2 $sb 'INSTALL.bat' '' $gui
Assert (-not $r.timedOut -and $r.rc -eq 0) "gui install exit 0 (rc=$($r.rc))"
Assert (Has $r 'scoop install supabase') 'gui install installs the CLI'
$r = Invoke-Bat2 $sb 'INSTALL.bat' '' (With $gui @{ FAKE_ADMIN = '1' })
Assert ($r.rc -eq 1 -and -not (Has $r 'scoop install supabase')) 'gui install as admin without consent stops'
$r = Invoke-Bat2 $sb 'INSTALL.bat' '' (With $gui @{ FAKE_ADMIN = '1'; KIT_GUI_ADMIN_OK = '1' })
Assert ($r.rc -eq 0 -and (Has $r 'scoop install supabase')) 'gui install as admin with consent continues'

# --- uninstall without questions
$r = Invoke-Bat2 $sb 'UNINSTALL.bat' '' (With $gui @{ KIT_UN_DATA = '0'; KIT_UN_CONFIG = '0'; KIT_UN_NPX = '0' })
Assert (Has $r 'supabase stop') 'keep data: plain stop'
Assert (-not ($r.calls -match 'no-backup')) 'keep data: never --no-backup'
Assert (-not ($r.calls -match 'logout')) 'keep login'
Assert (Test-Path "$($sb.home)\.supabase") 'keep config folder'
Assert ($r.rc -eq 2) "still found -> exit 2 (rc=$($r.rc))"
$r = Invoke-Bat2 $sb 'UNINSTALL.bat' '' (With $gui @{ KIT_UN_DATA = '1'; KIT_UN_CONFIG = '1'; KIT_UN_NPX = '0'; FAKE_REMOVE = '1' })
Assert (Has $r 'supabase stop --no-backup') 'delete data: --no-backup'
$lo = [array]::IndexOf(@($r.calls), 'supabase logout --yes'); $un = [array]::IndexOf(@($r.calls), 'scoop uninstall supabase')
Assert ($lo -ge 0 -and $un -gt $lo) 'logout happens before the CLI is removed'
Assert (-not (Test-Path "$($sb.home)\.supabase")) 'config folder removed'
Assert ($r.rc -eq 0) "removed -> exit 0 (rc=$($r.rc))"

# --- jump to a menu number
$sb = New-KitSandbox
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 27' @{ KIT_CLASSIC = '1'; KIT_FROM_START = '1' } "`r`n0`r`n0`r`n0`r`n"
Assert (-not $r.timedOut -and (Has $r 'supabase projects list')) '--menu 27 runs projects list'
Assert (@($r.calls | Where-Object { $_ -eq 'supabase projects list' }).Count -eq 1) 'jump happens once'

# --- double-click opens the window, classic callers do not
$stub = 'param([string]$Screen=''home'') Add-Content -LiteralPath $env:KIT_FAKE_LOG ("launch " + $Screen); exit [int]$env:FAKE_LAUNCH_RC'
foreach ($p in @(@('INSTALL.bat', 'install'), @('RUN.bat', 'all'), @('UNINSTALL.bat', 'uninstall'), @('시작하기.bat', 'home'))) {
    $sb = New-KitSandbox
    Set-Content -LiteralPath "$($sb.kit)\lib\dash_launch.ps1" $stub -Encoding UTF8
    $r = Invoke-Bat2 $sb $p[0] '' @{ FAKE_LAUNCH_RC = '0' }
    Assert ((@($r.calls) -join '|') -eq "launch $($p[1])") "$($p[0]) opens screen $($p[1]) and does nothing else: $($r.calls -join '|')"
}
$sb = New-KitSandbox
Set-Content -LiteralPath "$($sb.kit)\lib\dash_launch.ps1" $stub -Encoding UTF8
$r = Invoke-Bat2 $sb 'INSTALL.bat' '' @{ FAKE_LAUNCH_RC = '1' } "`r`n`r`n"
Assert ((Has $r 'launch install') -and (Has $r 'scoop install supabase')) 'window fails -> classic install'
$r = Invoke-Bat2 $sb 'INSTALL.bat' '--classic' @{ FAKE_LAUNCH_RC = '0' } "`r`n`r`n"
Assert (-not ($r.calls -match '^launch') -and (Has $r 'scoop install supabase')) '--classic skips the window'

# --- classic behaves like v1.1.0
function Compare-Classic($bat, $stdin, $name) {
    $old = New-KitSandbox 'kit' 'v1.1.0'; $new = New-KitSandbox
    $a = Invoke-Bat2 $old $bat '' @{} $stdin
    $b = Invoke-Bat2 $new $bat '--classic' @{} $stdin
    Assert (-not $a.timedOut -and -not $b.timedOut) "$name finishes"
    Assert ((@($a.calls) -join '|') -eq (@($b.calls) -join '|')) "$name same commands: [$($a.calls -join '|')] vs [$($b.calls -join '|')]"
    # one intentional addition since v1.1.0: the uninstall list now names the local DB data
    $now = [regex]::Replace($b.out, '(?m)^.*- Local DB data of the project in this folder.*\r?\n', '')
    $was = [regex]::Replace($a.out, '(?m)^  To also remove Docker images[^\r\n]*\r?\n    docker system prune -a\r?\n', "<docker-advice>`r`n")
    $now = [regex]::Replace($now, '(?m)^  Docker images are kept\.[^\r\n]*\r?\n(    [^\r\n]*\r?\n){2}', "<docker-advice>`r`n")
    $was = $was.Replace('6. 새 프로젝트 만들기 (Init New Project)', '6. 이 폴더 준비하기 (Init - local setup)')
    $was = $was.Replace('20. 대기분 적용 (Apply Pending Migrations)', '20. 내 컴퓨터 DB에 새 변경 적용 (Apply to local DB)')
    Assert ($was.Replace($old.base, '<b>') -eq $now.Replace($new.base, '<b>')) "$name same screen"
}
Compare-Classic 'RUN.bat' "7`r`nabcdefghijklmnopqrst`r`n`r`n0`r`n0`r`n0`r`n" 'menu 7 link'
Compare-Classic 'UNINSTALL.bat' "Y`r`nN`r`nN`r`n`r`n" 'uninstall'
Compare-Classic 'INSTALL.bat' "`r`n`r`n" 'install'

# --- not unzipped: lib folder missing
$sb = New-KitSandbox
Remove-Item -LiteralPath "$($sb.kit)\lib" -Recurse -Force
Copy-Item -LiteralPath "$script:KitRoot\시작하기.bat" "$($sb.kit)\시작하기.bat" -Force   # keep its chcp 65001: the file is UTF-8
$r = Invoke-Bat2 $sb '시작하기.bat' '' @{} "`r`n"
Assert ($r.out -match '압축을 먼저') 'missing lib explains unzip'

# --- folder name with space, Korean, () and & : shown whole, never run as a command
$sb = New-KitSandbox '새 폴더 (1) & x'
foreach ($c in @(@('INSTALL.bat', '--classic', "`r`n`r`n"), @('RUN.bat', '--menu 6', "N`r`n0`r`n0`r`n0`r`n"))) {
    $r = Invoke-Bat2 $sb $c[0] $c[1] @{} $c[2]
    Assert ($r.out -notmatch '내부 또는 외부 명령|is not recognized') "$($c[0]) folder name is not run as a command"
    Assert (@([regex]::Matches($r.out, '(?m)^  (Folder|Current folder)[^\r\n]*\(1\) & x\r?$')).Count -ge 1) "$($c[0]) shows the whole folder name"
}
Assert (@([regex]::Matches($r.out, '(?m)^  (Folder|Current folder)[^\r\n]*\(1\) & x\r?$')).Count -ge 2) 'RUN.bat menu 6 and main menu both show it'

# --- black window opened from the dashboard: one job, no menu, no key press
$sb = New-KitSandbox -KeepPause
Assert-Isolated $sb
$win = @{ KIT_CLASSIC = '1'; KIT_FROM_START = '1' }
$anyKey = '아무 키|Press any key'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 27' $win "`r`n0`r`n0`r`n0`r`n"
Assert ($r.out -match $anyKey) 'control: the old console still waits for a key'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 27 --one' $win "`r`n0`r`n0`r`n0`r`n"
Assert (-not $r.timedOut -and $r.rc -eq 0 -and (Has $r 'supabase projects list')) "--one runs the job (rc=$($r.rc))"
Assert ($r.out -notmatch $anyKey -and $r.out -notmatch 'Pick a number') '--one: no key press, no menu'
Assert ($r.out -match '이 창은 닫아도') '--one says it is finished'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 13 --one --confirmed' $win
Assert (Has $r 'supabase db push --remote') 'confirmed in the window: push without typing'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 13 --one' $win "N`r`n"
Assert (-not ($r.calls -match 'db push')) 'not confirmed: push still asks'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 14 --one --confirmed' $win
Assert (Has $r 'supabase db reset') 'confirmed reset'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 26 --one --confirmed' $win "myfunc`r`n"
Assert (Has $r 'supabase functions delete myfunc') 'confirmed delete: only the name is typed'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 26 --one' $win "myfunc`r`nN`r`n"
Assert (-not ($r.calls -match 'functions delete')) 'not confirmed: delete still asks'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 2 --one' $win
Assert (Has $r 'supabase logout --yes') 'logout from the dashboard: no Y/N'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 7 --one --ref abcdefghijklmnopqrst' $win
Assert ($r.calls -match 'link --project-ref abcdefghijklmnopqrst') "link keeps the chosen project: $($r.calls -join '|')"

# --- a risky job from the window acts on the project it showed, whatever is linked by now
$p = 'abcdefghijklmnopqrst'
foreach ($case in @(
    @('12 --one --confirmed', '', "supabase db pull --remote=$p"),
    @('13 --one --confirmed', '', "supabase db push --remote=$p"),
    @('24 --one --confirmed', "1`r`n", "supabase functions deploy --remote=$p"),
    @('24 --one --confirmed', "2`r`nhello`r`n", "supabase functions deploy hello --remote=$p"),
    @('26 --one', "myfunc`r`nY`r`n", "supabase functions delete myfunc --remote=$p"),
    @('31 --one --confirmed', "KEY=value`r`n", "supabase secrets set KEY=value --remote=$p"),
    @('32 --one', "API_KEY`r`n", "supabase secrets unset API_KEY --remote=$p"),
    @('39 --one --confirmed', "1`r`n", "supabase domains get --remote=$p"))) {
    $r = Invoke-Bat2 $sb 'RUN.bat' "--menu $($case[0]) --ref $p" $win $case[1]
    Assert (Has $r $case[2]) "pinned: $($case[2]) (got $(@($r.calls) -join '|'))"
}

# --- old console still the same for the functions that changed
Compare-Classic 'RUN.bat' "13`r`nY`r`nYES`r`n`r`n0`r`n0`r`n0`r`n" 'menu 13 push'
Compare-Classic 'RUN.bat' "14`r`nY`r`n`r`n0`r`n0`r`n0`r`n" 'menu 14 reset'
Compare-Classic 'RUN.bat' "26`r`nmyfunc`r`nY`r`n`r`n0`r`n0`r`n0`r`n" 'menu 26 delete'
Compare-Classic 'RUN.bat' "2`r`nY`r`n`r`n0`r`n0`r`n0`r`n" 'menu 2 logout'

# --- window install: no console-only instructions
$sb = New-KitSandbox
$r = Invoke-Bat2 $sb 'INSTALL.bat' '' $gui
Assert ($r.out -match 'INSTALL COMPLETE' -and $r.out -notmatch '더블클릭') 'window install does not send the person back to a bat file'

# --- uninstall: data was chosen but could not be deleted
$r = Invoke-Bat2 $sb 'UNINSTALL.bat' '' (With $gui @{ KIT_UN_DATA = '1'; KIT_UN_CONFIG = '1'; KIT_UN_NPX = '0'; FAKE_REMOVE = '1'; FAKE_STOPFAIL = '1' })
Assert ($r.rc -eq 3 -and $r.out -match '\[KIT:DATA_FAILED\]') "data delete failed is reported (rc=$($r.rc))"
Assert (-not (Has $r 'scoop uninstall supabase') -and -not ($r.calls -match 'logout') -and (Test-Path "$($sb.home)\.supabase")) 'nothing removed, so it can be retried'
$r = Invoke-Bat2 $sb 'UNINSTALL.bat' '' (With $gui @{ KIT_UN_DATA = '0'; KIT_UN_CONFIG = '0'; KIT_UN_NPX = '0'; FAKE_REMOVE = '1'; FAKE_STOPFAIL = '1' })
Assert ((Has $r 'scoop uninstall supabase') -and $r.rc -eq 0) 'keeping data: a failed stop does not block uninstall'

# --- the black-window uninstall says that local DB data goes too
$sb = New-KitSandbox
$r = Invoke-Bat2 $sb 'UNINSTALL.bat' '--classic' @{} "N`r`n`r`n"
Assert ($r.out -match 'Local DB data') 'classic uninstall lists local DB data under what is removed'
$r = Invoke-Bat2 $sb 'UNINSTALL.bat' '' (With $gui @{ KIT_UN_DATA = '0' }) 
Assert ($r.out -notmatch 'Local DB data') 'window uninstall with data kept does not claim it is removed'

# --- window uninstall: data was chosen but there is no CLI to delete it with
$sb = New-KitSandbox
Remove-Item "$($sb.fakes)\supabase.exe"
$r = Invoke-Bat2 $sb 'UNINSTALL.bat' '' (With $gui @{ KIT_UN_DATA = '1'; KIT_UN_CONFIG = '0'; KIT_UN_NPX = '0' })
Assert ($r.out -match '\[KIT:DATA_SKIPPED\]') 'skipped data delete is reported, not silently counted as done'

# --- logout that fails is not reported as success
$sb = New-KitSandbox
Assert-Isolated $sb
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 2 --one' @{ FAKE_LOGOUTFAIL = '1' }
Assert ($r.out -notmatch 'You are now logged out' -and $r.out -match 'LOGOUT NOT CONFIRMED') 'failed logout is reported'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 2 --one'
Assert ($r.out -match 'You are now logged out') 'successful logout message unchanged'

# --- config folder that cannot be removed is not reported as removed
$sb = New-KitSandbox
Assert-Isolated $sb
$lock = [IO.File]::Open("$($sb.home)\.supabase\access-token", 'Create', 'ReadWrite', 'None')
try { $r = Invoke-Bat2 $sb 'UNINSTALL.bat' '' (With $gui @{ KIT_UN_DATA = '0'; KIT_UN_CONFIG = '1'; KIT_UN_NPX = '0'; FAKE_REMOVE = '1' }) }
finally { $lock.Close() }
Assert ($r.out -notmatch 'Config folder deleted' -and $r.out -match '\[KIT:CONFIG_LEFT\]') 'a config folder that stays is reported, not counted as deleted'

# --- file format
foreach ($f in 'INSTALL.bat', 'RUN.bat', 'UNINSTALL.bat', '시작하기.bat') {
    $b = [IO.File]::ReadAllBytes("$script:KitRoot\$f"); $s = [Text.Encoding]::GetEncoding(28591).GetString($b)
    Assert (-not ($b[0] -eq 0xEF -and $b[1] -eq 0xBB)) "$f has no BOM"
    Assert (-not [regex]::IsMatch($s, "(?<!`r)`n")) "$f is CRLF only"
    $enc = $(if ($f -eq '시작하기.bat') { New-Object Text.UTF8Encoding($false, $true) } else { [Text.Encoding]::GetEncoding(949) })
    Assert ([Convert]::ToBase64String($enc.GetBytes($enc.GetString($b))) -eq [Convert]::ToBase64String($b)) "$f keeps its encoding"
}
# ---- typed values reach the CLI exactly as typed (no second parsing by 'call')
$sb = New-KitSandbox
Assert-Isolated $sb
function Sent($menu, [string[]]$typed) {
    $argv = "$($sb.base)\argv.txt"; Remove-Item $argv -ErrorAction SilentlyContinue
    $r = Invoke-Bat2 $sb 'RUN.bat' "--menu $menu --one" @{ KIT_FAKE_ARGV = $argv } (($typed -join "`r`n") + "`r`n")
    return @{ sent = $(if (Test-Path $argv) { [IO.File]::ReadAllText($argv).Trim() } else { '' }); out = $r.out }
}
foreach ($v in 'PASS=abc&def', 'PASS=a|b', 'PASS=a<b>c', 'PASS=a%b%c', 'PASS=a^b!c', 'PASS=a"b', 'PASS=two words', 'PASS=end\', 'X=1&echo INJECTED', '비밀=값') {
    $s = Sent 31 @($v)
    Assert ($s.sent -eq "[secrets][set][$v]") "secret value arrives unchanged: $v (got $($s.sent))"
}
$s = Sent 31 @('K=' + ('a' * 1500))
Assert ($s.sent -eq '' -and $s.out -match 'TOO LONG') 'a value longer than the input box is refused, not cut'
$s = Sent 35 @('"C:\my files\a (1).txt"', 'ss:///b/a (1).txt')
Assert ($s.sent -eq '[storage][cp][C:\my files\a (1).txt][ss:///b/a (1).txt][--remote][--experimental]') "a dragged-in quoted path stays one value (got $($s.sent))"
$s = Sent 35 @('C:\R&D\100%done^.txt', 'ss:///b/a.txt')
Assert ($s.sent -eq '[storage][cp][C:\R&D\100%done^.txt][ss:///b/a.txt][--remote][--experimental]') "a path with & % ^ is unchanged (got $($s.sent))"
$s = Sent 34 @('ss:///my bucket')
Assert ($s.sent -eq '[storage][ls][ss:///my bucket][--remote][--experimental]') "storage list path with a space (got $($s.sent))"
$s = Sent 18 @('a&b')
Assert ($s.sent -eq '[migration][new][a&b]') "a bad name reaches the CLI so it can report it (got $($s.sent))"
$s = Sent 29 @('abcdefghijklmnopqrst')
Assert ($s.sent -eq '[projects][api-keys][--remote=abcdefghijklmnopqrst]') "normal project id unchanged (got $($s.sent))"
$s = Sent 31 @('J={\"a\":1}')
Assert ($s.sent -eq '[secrets][set][J={\"a\":1}]') "backslash-quote in a secret is unchanged (got $($s.sent))"
$s = Sent 41 @('secrets set "A=two words" B=%x%', 'Y')
Assert ($s.sent -eq '[secrets][set][A=two words][B=%x%]') "custom command keeps the typed quoting (got $($s.sent))"
$s = Sent 26 @('my-func', 'Y')
Assert ($s.sent -eq '[functions][delete][my-func]') "normal function name unchanged (got $($s.sent))"


# ---- stage 0: advice that can hurt other work is gone
$sb = New-KitSandbox
$r = Invoke-Bat2 $sb 'UNINSTALL.bat' '' (With $gui @{ KIT_UN_DATA = '0' })
Assert ($r.out -notmatch 'system prune') 'uninstall never suggests docker system prune'
Assert ($r.out -match 'Docker Desktop') 'uninstall says where to remove only the supabase images'
Assert (-not ([IO.File]::ReadAllText("$script:KitRoot\lib\start.ps1") -match '백신 잠깐 끄')) 'never tells people to switch antivirus off'

# ---- stage 0: typed command (41) is checked without being run by the check itself
$sb = New-KitSandbox
Assert-Isolated $sb
$s = Sent 41 @('projects list & supabase db reset', 'N')
Assert ($s.sent -eq '') "nothing typed runs before the person says yes (ran: $($s.sent))"
foreach ($c in 'storage rm ss:///a/b', 'stop --no-backup', 'migration repair 1', 'sso remove x', 'db query "drop table t"', 'DB RESET', 'secrets set A=1', 'migration squash', 'migration down') {
    $s = Sent 41 @($c, 'N')
    Assert ($s.sent -eq '' -and $s.out -match 'DANGER') "asks before: $c (got $($s.sent))"
}
foreach ($c in 'projects list', 'storage ls ss:///forms', 'inspect db bloat') {
    $s = Sent 41 @($c)
    Assert ($s.sent -ne '' -and $s.out -notmatch 'DANGER') "no question for: $c"
}

# ---- stage 0: the one-job black window says what really happened
$sb = New-KitSandbox
Assert-Isolated $sb
$win = @{ KIT_CLASSIC = '1'; KIT_FROM_START = '1' }
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 27 --one' $win
Assert ($r.out -match '끝났어요' -and $r.out -notmatch '실패했어요|실행하지 않') 'success says done'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 27 --one' (With $win @{ FAKE_FAIL = 'projects' })
Assert ($r.out -match '실패했어요' -and $r.out -notmatch '끝났어요') 'failure says failed'
Assert ($r.out -match '취소했다면 바뀐 것은 없어요') 'a No answered to the tool is not only "failed"'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 2 --one' (With $win @{ FAKE_LOGOUTFAIL = '1' })
Assert ($r.out -match '실패했어요') 'failed logout says failed'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 13 --one' $win "N`r`n"
Assert ($r.out -match '실행하지 않' -and $r.out -notmatch '끝났어요') 'cancel says nothing ran'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 18 --one' $win "`r`n"
Assert ($r.out -match '실행하지 않') 'empty input says nothing ran'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 10 --one' (With $win @{ FAKE_STOPFAIL = '1' }) "1`r`n"
Assert ($r.out -match '실패했어요') 'a failed stop says failed'
# merging migrations deletes the older files: the black menu asks first (the window already did)
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 21 --one' $win "`r`n"
Assert (-not (Has $r 'supabase migration squash') -and $r.out -match '실행하지 않') 'merge migrations: Enter alone does nothing'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 21 --one' $win "Y`r`n"
Assert (Has $r 'supabase migration squash') 'merge migrations: runs after Y'
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 21 --one --confirmed' $win
Assert (Has $r 'supabase migration squash') 'merge migrations: no second question after the window asked'

# ---- a file that happens to sit next to the kit (it may live right in Downloads) never runs
foreach ($case in @(@('RUN.bat', ''), @('INSTALL.bat', ''), @('UNINSTALL.bat', ''), @('시작하기.bat', ''), @('RUN.bat', '--menu 3 --one'))) {
    $sb = New-KitSandbox
    Assert-Isolated $sb
    [IO.File]::WriteAllText("$($sb.kit)\lib\dash_launch.ps1", 'exit 0')
    $mark = "$($sb.base)\planted.txt"
    foreach ($x in 'powershell', 'supabase', 'net', 'where', 'findstr', 'scoop') { [IO.File]::WriteAllText("$($sb.kit)\$x.cmd", "@echo $x>>`"$mark`"`r`n@exit /b 0`r`n") }
    $there = $sb.Clone(); $there.base = $sb.kit    # double-click: the current folder is the kit folder
    $r = Invoke-Bat2 $there $case[0] $case[1]
    $ran = $(if (Test-Path -LiteralPath $mark) { (Get-Content -LiteralPath $mark) -join ',' } else { '' })
    Assert ($ran -eq '') "$($case[0]) $($case[1]): a file beside the kit ran ($ran)"
    if ($case[1]) { Assert (Has $r 'supabase --version') 'and the real tool was used' }
}

# ---- a kit folder with "!" in its name (people use it to keep a folder on top)
$sb = New-KitSandbox '!work'
Assert-Isolated $sb
$bang = @{ KIT_CLASSIC = '1'; KIT_FROM_START = '1'; FAKE_WHERE = '1' }
# the window opens its black window from C:\Windows: here the current folder is also not the kit folder
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 11 --one' $bang
Assert ($r.out -match [regex]::Escape("where=$($sb.kit)|")) "'!' folder: runs in the kit folder ($($r.out -split "`n" | Where-Object { $_ -match 'where=' }))"
foreach ($f in 'RUN.bat', 'INSTALL.bat', 'UNINSTALL.bat') {
    $r = Invoke-Bat2 $sb $f $(if ($f -eq 'RUN.bat') { '--menu 3 --one' } else { '--classic' }) $bang "N`r`n`r`n"
    Assert ($r.out -notmatch '경로를 찾을 수 없') "'!' folder: $f finds its own folder"
}
# the menu's "not installed yet" way out calls the installer next to it
Remove-Item -LiteralPath "$($sb.fakes)\supabase.exe"
$r = Invoke-Bat2 $sb 'RUN.bat' '--classic' $bang "1`r`nN`r`n`r`n0`r`n"
Assert ($r.out -match 'One-Click Installer' -and $r.out -notmatch '경로를 찾을 수 없') "'!' folder: the menu can still start the installer"
# when that install works, the menu itself opens (the menu needs its !variables! back)
Copy-Item -LiteralPath (Get-FakeExe) "$($sb.base)\supabase.keep"
[IO.File]::WriteAllText("$($sb.kit)\INSTALL.bat", "@echo off`r`ncopy /y `"$($sb.base)\supabase.keep`" `"$($sb.fakes)\supabase.exe`" >nul`r`nexit /b 0`r`n", [Text.Encoding]::GetEncoding(949))
$r = Invoke-Bat2 $sb 'RUN.bat' '--classic' $bang "1`r`n0`r`n"
Assert ($r.out -match [regex]::Escape("(폴더): $($sb.kit)")) "'!' folder: the menu opens after installing from it"

# ---- a kit on a network folder: cmd cannot cd there, "install now" must still find the installer
$sb = New-KitSandbox
Assert-Isolated $sb
Remove-Item -LiteralPath "$($sb.fakes)\supabase.exe"
$share = $sb.Clone()
$share.kit = '\\localhost\' + $sb.kit.Substring(0, 1) + '$' + $sb.kit.Substring(2)
if (Test-Path -LiteralPath $share.kit) {
    $r = Invoke-Bat2 $share 'RUN.bat' '--classic' @{ KIT_CLASSIC = '1'; KIT_FROM_START = '1' } "1`r`nN`r`n`r`n0`r`n"
    Assert ($r.out -match 'One-Click Installer') 'network folder: the menu can still start the installer'
} else { 'SKIP network folder: this PC has no reachable local share' }

# ---- stage 3: a chosen work folder
$sb = New-KitSandbox
Assert-Isolated $sb
$win = @{ KIT_CLASSIC = '1'; KIT_FROM_START = '1'; FAKE_WHERE = '1' }
$mine = "$($sb.base)\내 작업 (1) & x"
$cfg = "$($sb.local)\SoDamSupabaseKit"
[IO.Directory]::CreateDirectory($mine) | Out-Null
[IO.Directory]::CreateDirectory($cfg) | Out-Null
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 11 --one' $win
Assert ($r.out -match [regex]::Escape("where=$($sb.kit)|")) 'nothing chosen: runs in the kit folder'
[IO.File]::WriteAllText("$cfg\workdir.txt", "$mine`r`n", [Text.Encoding]::GetEncoding(949))
# a file in the work folder must never run in place of the real tool
foreach ($x in 'supabase.bat', 'supabase.cmd', 'scoop.bat', 'npm.bat', 'findstr.bat', 'where.bat') { [IO.File]::WriteAllText("$mine\$x", "@echo PLANTED-$x`r`n") }
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 11 --one' $win
Assert ($r.out -match [regex]::Escape("where=$mine|$mine|status")) "black window runs in the chosen folder ($($r.out -split "`n" | Where-Object { $_ -match 'where=' }))"
$r = Invoke-Bat2 $sb 'UNINSTALL.bat' '' $win "Y`r`nY`r`nN`r`nN`r`n"
Assert ($r.out -match [regex]::Escape("where=$mine|$mine|stop --no-backup")) "uninstall stops the chosen folder's local DB"
Assert ($r.out -match [regex]::Escape($mine)) 'uninstall says which folder'
Assert ($r.out -notmatch 'PLANTED') "uninstall ignores files in the work folder ($($r.out -split "`n" | Where-Object { $_ -match 'PLANTED' }))"
$r = Invoke-Bat2 $sb 'RUN.bat' '--menu 11 --one' $win
Assert ($r.out -notmatch 'PLANTED') 'black window ignores files in the work folder'
$start = @{ FAKE_WHERE = '1' }
# the arrow menu reads the keyboard itself: in the sandbox copy only, let it read the typed number
$sp1 = "$($sb.kit)\lib\start.ps1"
$code = [IO.File]::ReadAllText($sp1) -replace '\$choice = Show-Menu [^\r\n]*', '$$choice = (Read-Host); if (-not $$choice) { $$choice = ''0'' }'
# chcp swallows redirected input (the sandbox removes it from the .bat copies for the same reason)
$code = $code -replace 'chcp 65001 > \$null 2>&1', '$$null = 0'
[IO.File]::WriteAllText($sp1, $code, (New-Object Text.UTF8Encoding($true)))
$r = Invoke-Bat2 $sb '시작하기.bat' '--classic' $start "3`r`nY`r`n`r`n0`r`n"
Assert ($r.out -match [regex]::Escape("where=$mine|$mine|init") -and $r.out -notmatch 'PLANTED') "start screen: prepares the chosen folder ($($r.out -split "`n" | Where-Object { $_ -match 'where=|PLANTED' }))"
Remove-Item -LiteralPath $mine -Recurse -Force
$r = Invoke-Bat2 $sb '시작하기.bat' '--classic' $start "3`r`nN`r`n`r`n0`r`n"
Assert ($r.out -match '작업 폴더를 찾을 수 없' -and @($r.calls | Where-Object { $_ -eq 'supabase init' }).Count -eq 0 -and (Test-Path -LiteralPath "$cfg\workdir.txt")) 'start screen: stops and keeps the setting when not confirmed'
$r = Invoke-Bat2 $sb '시작하기.bat' '--classic' $start "3`r`nY`r`n`r`n0`r`n"
Assert (-not (Test-Path -LiteralPath "$cfg\workdir.txt") -and @($r.calls | Where-Object { $_ -eq 'supabase init' }).Count -eq 0) 'start screen: back to the kit folder only when the person says so'
[IO.File]::WriteAllText("$cfg\workdir.txt", "$mine`r`n", [Text.Encoding]::GetEncoding(949))
foreach ($case in @(@('RUN.bat', '--menu 11 --one'), @('RUN.bat', '--menu 14 --one --confirmed'), @('UNINSTALL.bat', ''))) {
    $r = Invoke-Bat2 $sb $case[0] $case[1] $win "Y`r`nY`r`nY`r`nY`r`n"
    Assert ($r.out -match '작업 폴더를 찾을 수 없' -and @($r.calls | Where-Object { $_ -like 'supabase *' -and $_ -notlike 'supabase --version' }).Count -eq 0) "$($case[0]) $($case[1]): stops when the chosen folder is gone (calls: $($r.calls -join ','))"
}

Complete-Tests
