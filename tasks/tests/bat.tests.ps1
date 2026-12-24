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
    $old = New-KitSandbox 'kit' 'origin/main'; $new = New-KitSandbox
    $a = Invoke-Bat2 $old $bat '' @{} $stdin
    $b = Invoke-Bat2 $new $bat '--classic' @{} $stdin
    Assert (-not $a.timedOut -and -not $b.timedOut) "$name finishes"
    Assert ((@($a.calls) -join '|') -eq (@($b.calls) -join '|')) "$name same commands: [$($a.calls -join '|')] vs [$($b.calls -join '|')]"
    Assert ($a.out.Replace($old.base, '<b>') -eq $b.out.Replace($new.base, '<b>')) "$name same screen"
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

# --- file format
foreach ($f in 'INSTALL.bat', 'RUN.bat', 'UNINSTALL.bat', '시작하기.bat') {
    $b = [IO.File]::ReadAllBytes("$script:KitRoot\$f"); $s = [Text.Encoding]::GetEncoding(28591).GetString($b)
    Assert (-not ($b[0] -eq 0xEF -and $b[1] -eq 0xBB)) "$f has no BOM"
    Assert (-not [regex]::IsMatch($s, "(?<!`r)`n")) "$f is CRLF only"
    $enc = $(if ($f -eq '시작하기.bat') { New-Object Text.UTF8Encoding($false, $true) } else { [Text.Encoding]::GetEncoding(949) })
    Assert ([Convert]::ToBase64String($enc.GetBytes($enc.GetString($b))) -eq [Convert]::ToBase64String($b)) "$f keeps its encoding"
}
Complete-Tests
