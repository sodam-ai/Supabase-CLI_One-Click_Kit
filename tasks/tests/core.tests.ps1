$ErrorActionPreference = 'Stop'
$kit = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
. "$kit\lib\dash_core.ps1"
$script:fail = 0; $script:pass = 0
function Assert($cond, $name) { if ($cond) { $script:pass++ } else { $script:fail++; Write-Host "FAIL $name" } }

# 이 PC의 실제 설정(고른 작업 폴더)을 읽거나 바꾸지 않습니다.
$env:LOCALAPPDATA = Join-Path $env:TEMP ('kitcore-local-' + [guid]::NewGuid().ToString('N'))
$env:SUPABASE_WORKDIR = ''
$sb = 'C:\fake\supabase.exe'
$ref = 'abcdefghijklmnopqrst'

# --- run specs
$s = Get-KitRunSpec 'link' @{ref=$ref} $kit $sb
Assert ($s.args -eq "link --project-ref $ref" -and $s.target -eq $sb) 'link spec'
foreach ($bad in 'abc','abcdefghijklmnopqrs & calc',"abcdefghijklmnopqrst`n",'ABCDEFGHIJKLMNOPQRST','') {
  Assert ((Get-KitRunSpec 'link' @{ref=$bad} $kit $sb).error -eq 'ref') "bad ref [$bad]"
}
Assert ((Get-KitRunSpec 'rm' @{} $kit $sb).error -eq 'act') 'unknown act'
# the table lookup must not be looser than the checks that guard it
foreach ($a in 'STOPCLEAN', 'StopClean', 'STATUS', 'Link', 'UNINSTALL') { Assert ((Get-KitRunSpec $a @{} $kit $sb).error -eq 'act') "act is case-sensitive: $a" }
foreach ($a in 'install','uninstall','stopclean') {
  Assert ((Get-KitRunSpec $a @{} $kit $sb).error -eq 'confirm') "$a needs confirm"
  Assert ((Get-KitRunSpec $a @{confirm='false'} $kit $sb).error -eq 'confirm') "$a confirm must be boolean true"
}
foreach ($a in 'init','link','start','stop','status','stopclean') {
  Assert ((Get-KitRunSpec $a @{ref=$ref; confirm=$true} $kit $null).error -eq 'notinstalled') "$a without supabase"
}
foreach ($p in @(@('init','init'),@('start','start'),@('stop','stop'),@('status','status'))) {
  Assert ((Get-KitRunSpec $p[0] @{} $kit $sb).args -eq $p[1]) "$($p[0]) args"
}
Assert ((Get-KitRunSpec 'stopclean' @{confirm=$true; dir=$kit} $kit $sb).args -eq 'stop --no-backup') 'stopclean args'
$i = Get-KitRunSpec 'install' @{confirm=$true} $kit $null
Assert ($i.target -eq "$kit\INSTALL.bat" -and $i.env.KIT_GUI -eq '1' -and $i.env.KIT_GUI_ADMIN_OK -eq '0') 'install spec'
Assert ((Get-KitRunSpec 'install' @{confirm=$true; adminOk=$true} $kit $null).env.KIT_GUI_ADMIN_OK -eq '1') 'install adminOk'
$u = Get-KitRunSpec 'uninstall' @{confirm=$true; dir=$kit} $kit $null
Assert ($u.target -eq "$kit\UNINSTALL.bat" -and $u.env.KIT_UN_DATA -eq '0' -and $u.env.KIT_UN_CONFIG -eq '0' -and $u.env.KIT_UN_NPX -eq '0') 'uninstall defaults keep data'
$u = Get-KitRunSpec 'uninstall' @{confirm=$true; data=$true; config=$true; npx=$true; dir=$kit} $kit $null
Assert ($u.env.KIT_UN_DATA -eq '1' -and $u.env.KIT_UN_CONFIG -eq '1' -and $u.env.KIT_UN_NPX -eq '1') 'uninstall all ticked'
Assert ($u.env.KIT_CLASSIC -eq '1' -and $u.env.NO_COLOR -eq '1' -and (Get-KitRunSpec 'init' @{} $kit $sb).env.KIT_CLASSIC -eq '1') 'common env'
Assert ($null -eq (Get-KitRunSpec 'init' @{} $kit $sb).env.KIT_GUI) 'supabase acts are not gui bats'

# --- menu matches RUN.bat
$run = [IO.File]::ReadAllText("$kit\RUN.bat", [Text.Encoding]::GetEncoding(949))
$fromBat = [regex]::Matches($run, 'if "!CHOICE!"=="(\d+)" goto') | ForEach-Object { [int]$_.Groups[1].Value } | Where-Object { $_ -gt 0 }
$menu = @(Get-KitMenu)
Assert ($menu.Count -eq 41 -and (($menu | ForEach-Object { $_.n }) -join ',') -eq ($fromBat -join ',')) 'menu numbers equal RUN.bat dispatch'
Assert (((($menu | Where-Object { $_.risk }) | ForEach-Object { $_.n }) -join ',') -eq '12,13,14,21,24,26,31,32,39') 'risk numbers (41 is confirmed in the console only)'
Assert ((($menu | Where-Object { $_.screen } | ForEach-Object { "$($_.n)=$($_.screen)" }) -join ',') -eq '6=init,7=link,9=start,10=stop,11=status,16=dump,24=deploy,26=delfunc,32=unset,33=types') 'screen mapping'
Assert (@($menu | Where-Object { -not $_.desc }).Count -eq 0) 'every feature has a one-line description'
Assert (@($menu | Where-Object { -not $_.name -or -not $_.group }).Count -eq 0) 'every item has name and group'

# --- mixed encodings and colour codes
$esc = [string][char]27
$b = [byte[]]([Text.Encoding]::GetEncoding(949).GetBytes("설치 성공`r`n") + [Text.Encoding]::UTF8.GetBytes("$esc[32m로컬$esc[0m"))
Assert ((Convert-KitLogBytes $b) -eq "설치 성공`n로컬") 'mixed cp949 and utf8, ansi removed'
Assert ((Convert-KitLogBytes ([Text.Encoding]::UTF8.GetBytes("10%`r50%`r100%`n"))) -eq "100%`n") 'progress shows last part'
Assert ((Convert-KitLogBytes ([byte[]]@())) -eq '') 'empty log'

# --- status (fake profile and kit dir)
$tmp = Join-Path $env:TEMP ('kitcore-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force "$tmp\home\.supabase", "$tmp\kit\supabase", "$tmp\empty" | Out-Null
$oldProfile = $env:USERPROFILE; $oldPath = $env:PATH
try {
  $env:USERPROFILE = "$tmp\home"; $env:PATH = "$env:SystemRoot\System32"
  $st = Get-KitStatus "$tmp\kit"
  Assert (-not $st.installed -and -not $st.project -and -not $st.scoop) 'nothing installed, no project'
  Set-Content "$tmp\kit\supabase\config.jsonc" '{}'; Set-Content "$tmp\home\.supabase\access-token" 'x'
  Set-Content "$tmp\empty\supabase.cmd" '@echo 9.9.9'
  $env:PATH = "$tmp\empty;$env:SystemRoot\System32"
  $st = Get-KitStatus "$tmp\kit"
  Assert ($st.installed -and $st.version -eq '9.9.9' -and $st.loggedIn -and $st.project) 'installed, logged in, project'
  Assert (-not (Test-KitDocker 3000)) 'no docker on path'
} finally { $env:USERPROFILE = $oldProfile; $env:PATH = $oldPath }

$saved = @{}; foreach ($n in 'ProgramFiles','ProgramFiles(x86)','LOCALAPPDATA') { $saved[$n] = [Environment]::GetEnvironmentVariable($n); [Environment]::SetEnvironmentVariable($n, "$tmp\empty") }
try { Assert ($null -eq (Find-KitBrowser)) 'no browser found' }
finally { foreach ($n in $saved.Keys) { [Environment]::SetEnvironmentVariable($n, $saved[$n]) } }

# --- when the server may close
$t = Get-Date
Assert (-not (Test-KitIdleExit $t $t.AddHours(-1) $null $false)) 'window open: silence never closes it'
Assert (Test-KitIdleExit $t $t.AddSeconds(-20) $null $true) 'browser gone and silent -> close'
Assert (-not (Test-KitIdleExit $t $t.AddSeconds(-5) $null $true)) 'browser launcher gone but page alive'
Assert (Test-KitIdleExit $t $t $t.AddSeconds(-7) $false) 'window said bye'
Assert (-not (Test-KitIdleExit $t $t $t.AddSeconds(-3) $false)) 'bye grace for reload'
Assert ((Get-KitPingBase $t $t.AddMinutes(-10) $t.AddMinutes(-10)) -eq $t) 'PC slept: restart the clock'
Assert ((Get-KitPingBase $t $t.AddSeconds(-1) $t.AddSeconds(-30)) -eq $t.AddSeconds(-30)) 'no jump: keep last ping'

# --- where Docker Desktop is
foreach ($d in "$tmp\dd\resources\bin", "$tmp\pf\Docker\Docker", "$tmp\none") { New-Item -ItemType Directory -Force $d | Out-Null }
foreach ($f in "$tmp\dd\resources\bin\docker.exe", "$tmp\dd\Docker Desktop.exe", "$tmp\pf\Docker\Docker\Docker Desktop.exe") { Set-Content -LiteralPath $f 'x' }
Assert ((Find-KitDockerDesktop "$tmp\dd\resources\bin\docker.exe" @("$tmp\pf")) -eq "$tmp\dd\Docker Desktop.exe") 'found next to the docker command'
Assert ((Find-KitDockerDesktop $null @("$tmp\none", "$tmp\pf")) -eq "$tmp\pf\Docker\Docker\Docker Desktop.exe") 'found under Program Files'
Assert ($null -eq (Find-KitDockerDesktop $null @("$tmp\none"))) 'not installed'

# --- project list from the CLI
$json = '{"projects":[{"ref":"abcdefghijklmnopqrst","name":"a","region":"r","status":"s","linked":true,"database":{"host":"h"}},{"ref":"bad & calc","name":"b"}],"message":""}'
$p = ConvertFrom-KitProjects "$json`nA new version of Supabase CLI is available: v9"
Assert ($p.Count -eq 1 -and $p[0].ref -eq $ref -and $p[0].name -eq 'a' -and $p[0].linked) 'parses, drops bad ids'
Assert (-not $p[0].PSObject.Properties['database']) 'keeps only what the page needs'
$p = ConvertFrom-KitProjects '{"projects":[],"message":""}'
Assert ($null -ne $p -and $p.Count -eq 0) 'no projects is an empty list'
Assert ($null -eq (ConvertFrom-KitProjects 'Access token not provided.')) 'unreadable -> null'

# --- removing the download block touches the kit's own files only
$d = Join-Path $env:TEMP ('kitcore-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force "$d\lib", "$d\photos" | Out-Null
$mine = 'INSTALL.bat', 'RUN.bat', 'UNINSTALL.bat', '시작하기.bat', 'lib\start.ps1', 'lib\dashboard.html'
$others = 'setup-from-elsewhere.exe', 'photos\a.bat'
foreach ($f in $mine + $others) { Set-Content -LiteralPath "$d\$f" 'x'; Set-Content -LiteralPath "$d\$f" -Stream Zone.Identifier "[ZoneTransfer]`r`nZoneId=3" }
function Blocked($f) { [bool](Get-Item -LiteralPath "$d\$f" -Stream Zone.Identifier -ErrorAction SilentlyContinue) }
if (Get-Command Unblock-KitFiles -ErrorAction SilentlyContinue) { Unblock-KitFiles $d }
Assert (@($mine | Where-Object { Blocked $_ }).Count -eq 0) 'kit files are unblocked'
Assert (@($others | Where-Object { Blocked $_ }).Count -eq 2) 'unrelated files in the same folder stay blocked'
foreach ($f in 'start.ps1', 'dash_launch.ps1', 'dash_server.ps1') {
    Assert (-not ([IO.File]::ReadAllText((Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) "lib\$f")) -match '-Recurse[^\r\n]*Unblock-File')) "$f does not unblock the whole folder"
}
Remove-Item -LiteralPath $d -Recurse -Force

# --- which folder the CLI really works in (it looks upward when the folder has no setup)
$t = Join-Path $env:TEMP ('kitcore-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force "$t\a\supabase\.temp", "$t\a\b (1) & x\c" | Out-Null
Set-Content -LiteralPath "$t\a\supabase\config.toml" 'x'
$deep = "$t\a\b (1) & x\c"
Assert ((Find-KitProjectRoot $deep $false) -eq "$t\a") 'finds the setup folder above, like the CLI'
Assert ((Find-KitProjectRoot $deep $true) -eq $deep) 'a chosen folder is never left'
New-Item -ItemType Directory -Force "$t\none" | Out-Null
$r = Find-KitProjectRoot "$t\none" $false
Assert ($r -eq "$t\none" -or -not $r.StartsWith($t)) 'no setup anywhere near: the folder itself'

# --- which online project is linked
$temp = "$t\a\supabase\.temp"
Assert ((Get-KitLink "$t\a").ref -eq '') 'not linked'
Set-Content -LiteralPath "$temp\project-ref" $ref
Assert ((Get-KitLink "$t\a").ref -eq $ref -and (Get-KitLink "$t\a").name -eq '') 'linked, name unknown'
foreach ($shape in "{""ref"":""$ref"",""name"":""shop""}", "{""project"":{""ref"":""$ref"",""name"":""shop""}}") {
  [IO.File]::WriteAllText("$temp\linked-project.json", $shape)
  Assert ((Get-KitLink "$t\a").name -eq 'shop') "name read from $shape"
}
[IO.File]::WriteAllText("$temp\linked-project.json", '{"ref":"zzzzzzzzzzzzzzzzzzzz","name":"other"}')
Assert ((Get-KitLink "$t\a").name -eq '') 'a name for a different project is not shown'
[IO.File]::WriteAllText("$temp\linked-project.json", 'not json')
Assert ((Get-KitLink "$t\a").ref -eq $ref) 'broken cache keeps the id'
Set-Content -LiteralPath "$temp\project-ref" 'x & calc'
Assert ((Get-KitLink "$t\a").ref -eq '') 'a strange id is ignored'
Remove-Item -LiteralPath $t -Recurse -Force

# --- preview of what "push" would upload
$p = ConvertFrom-KitPushPreview "DRY RUN: migrations will *not* be pushed to the database.`nWould push these migrations:`n * 20260101000000_add_orders.sql`n * 20260102000000_add index.sql`n"
Assert (($p.files -join '|') -eq '20260101000000_add_orders.sql|20260102000000_add index.sql' -and -not $p.upToDate) 'preview lists the files'
$p = ConvertFrom-KitPushPreview "DRY RUN: migrations will *not* be pushed to the database.`nRemote database is up to date.`n"
Assert ($p.upToDate -and $p.files.Count -eq 0) 'preview: nothing to push'
Assert ($null -eq (ConvertFrom-KitPushPreview 'something unexpected')) 'preview: unreadable is not "nothing to push"'
# the CLI takes any <number>_name.sql as a migration, and lists seed files right after them
$b = [string][char]0x2022
$p = ConvertFrom-KitPushPreview "Would push these migrations:`n $b 1_drop.sql`n $b 20260102_add.sql`n $b 20260103000000_v2.sql`nWould seed these files:`n $b 01_users.sql`n"
Assert (($p.files -join '|') -eq '1_drop.sql|20260102_add.sql|20260103000000_v2.sql') "preview: short numbers are listed, seed files are not ($($p.files -join '|'))"

# --- names picked from a list instead of typed
$fj = '{"functions":[{"slug":"hello"},{"slug":"send-mail"},{"slug":"-evil"},{"slug":"a&calc"}]}'
Assert (((ConvertFrom-KitNames $fj 'functions' 'slug' (Get-KitNamePattern 'func')) -join ',') -eq 'hello,send-mail') 'function names, unsafe ones dropped'
$sj = "notice`n" + '{"secrets":[{"name":"API_KEY"},{"name":"SUPABASE_URL"},{"name":"bad name"}]}'
Assert (((ConvertFrom-KitNames $sj 'secrets' 'name' (Get-KitNamePattern 'secret')) -join ',') -eq 'API_KEY') 'secret names, built-in and unsafe ones dropped'
Assert ($null -eq (ConvertFrom-KitNames 'oops' 'secrets' 'name' (Get-KitNamePattern 'secret'))) 'unreadable list is not an empty list'
$e = ConvertFrom-KitNames '{"secrets":[]}' 'secrets' 'name' (Get-KitNamePattern 'secret')
Assert ($null -ne $e -and $e.Count -eq 0) 'empty list'

# --- in-window actions on the linked project
$t = Join-Path $env:TEMP ('kitcore-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force "$t\kit (1) & x\supabase\.temp", "$t\kit (1) & x\supabase\functions\hello", "$t\kit (1) & x\supabase\functions\_shared" | Out-Null
$k = "$t\kit (1) & x"
Assert (((Get-KitLocalFunctions $k) -join ',') -eq 'hello') 'local functions, shared folder is not one'
$yes = @{ ref = $ref; name = 'hello'; confirm = $true }
Assert ((Get-KitRunSpec 'delfunc' $yes $k $sb).error -eq 'notlinked') 'not linked'
Set-Content -LiteralPath "$k\supabase\.temp\project-ref" $ref
$r = Get-KitRunSpec 'delfunc' $yes $k $sb
Assert ($r.args -ceq "functions delete hello --remote=$ref --yes" -and $r.dir -eq $k) "delete args ($($r.args))"
Assert ((Get-KitRunSpec 'delfunc' @{ref=$ref; name='hello'} $k $sb).error -eq 'confirm') 'delete needs confirm'
Assert ((Get-KitRunSpec 'delfunc' @{ref='zzzzzzzzzzzzzzzzzzzz'; name='hello'; confirm=$true} $k $sb).error -eq 'target') 'the project shown to the person must still be the linked one'
foreach ($bad in '', '-x', '--all', 'a&calc', 'a b', 'x"y', '%PATH%') {
  Assert ((Get-KitRunSpec 'delfunc' @{ref=$ref; name=$bad; confirm=$true} $k $sb).error -eq 'name') "bad function name [$bad]"
}
$r = Get-KitRunSpec 'unset' @{ref=$ref; name='API_KEY'; confirm=$true} $k $sb
Assert ($r.args -ceq "secrets unset API_KEY --remote=$ref --yes") "unset args ($($r.args))"
foreach ($bad in '', '--all', 'SUPABASE_URL', 'supabase_db', 'a b', 'A&calc') {
  Assert ((Get-KitRunSpec 'unset' @{ref=$ref; name=$bad; confirm=$true} $k $sb).error -eq 'name') "bad secret name [$bad]"
}
Assert ((Get-KitRunSpec 'deploy' @{ref=$ref; name='hello'; confirm=$true} $k $sb).args -ceq "functions deploy hello --remote=$ref --yes") 'deploy one'
Assert ((Get-KitRunSpec 'deploy' @{ref=$ref; name=''; confirm=$true} $k $sb).args -ceq "functions deploy --remote=$ref --yes") 'deploy all'
# The CLI asks before it changes the online project. The window has no keyboard to answer with,
# so every such job must carry --yes (the person already confirmed in the window).
foreach ($hosted in @(@('delfunc','hello'), @('unset','MY_KEY'), @('deploy','hello'), @('deploy',''))) {
    Assert ((Get-KitRunSpec $hosted[0] @{ref=$ref; name=$hosted[1]; confirm=$true} $k $sb).args -cmatch ' --yes$') "hosted change is pre-confirmed: $($hosted[0]) $($hosted[1])"
}
Assert ((Get-KitRunSpec 'deploy' @{ref=$ref; name='nothere'; confirm=$true} $k $sb).error -eq 'name') 'deploy: the folder must exist'
Assert ((Get-KitRunSpec 'deploy' @{ref=$ref; name=''} $k $sb).error -eq 'confirm') 'deploy needs confirm'
$r = Get-KitRunSpec 'dump' @{ref=$ref} $k $sb
Assert ($r.args -cmatch "^db dump --remote=$ref -f supabase-exports\\schema-\d{8}-\d{6}\.sql\z" -and $r.args.EndsWith($r.export)) "dump args ($($r.args))"
$r = Get-KitRunSpec 'dump' @{ref=$ref; data=$true} $k $sb
Assert ($r.args -cmatch '-f supabase-exports\\data-\d{8}-\d{6}\.sql --data-only\z') "data dump args ($($r.args))"
$r = Get-KitRunSpec 'types' @{ref=$ref} $k $sb
Assert ($r.args -ceq "gen types typescript --remote=$ref" -and $r.out -cmatch '^supabase-exports\\database-types-\d{8}-\d{6}\.ts\z' -and $r.export -ceq $r.out) "types: output goes to a file ($($r.out))"

# --- black window: the two delete numbers ask inside, after the name is typed
Assert ((Get-KitMenuSpec 27 @{}).args -ceq '--menu 27 --one') 'menu args'
Assert ((Get-KitMenuSpec 13 @{}).error -eq 'confirm') 'risky menu needs confirm'
# A risky job starts only for the folder and online project that were on the screen.
$at = @{ dir = $k; ref = $ref; confirm = $true }
Assert ((Get-KitMenuSpec 13 $at $k).args -ceq "--menu 13 --one --confirmed --ref $ref") 'confirmed menu is pinned to the shown project'
Assert ((Get-KitMenuSpec 14 $at $k).args -ceq '--menu 14 --one --confirmed') 'local job: folder only'
foreach ($n in 26, 32) { Assert ((Get-KitMenuSpec $n $at $k).args -ceq "--menu $n --one --ref $ref") "menu $n asks after the name, on the shown project" }
foreach ($n in 12,13,24,26,31,32,39) { Assert ((Get-KitMenuSpec $n @{dir=$k; ref='zzzzzzzzzzzzzzzzzzzz'; confirm=$true} $k).error -eq 'target') "menu $n : another project is refused" }
foreach ($n in 12,13,14,21,24,26,31,32,39) { Assert ((Get-KitMenuSpec $n @{dir='C:\other'; ref=$ref; confirm=$true} $k).error -eq 'target') "menu $n : another folder is refused" }
Assert ((Get-KitMenuSpec 13 @{dir=$kit; ref=''; confirm=$true} $kit).error -eq 'notlinked') 'online job needs a linked project'
foreach ($a in 'uninstall','stopclean') {
    Assert ((Get-KitRunSpec $a @{confirm=$true; dir='C:\other'} $k $sb).error -eq 'target') "$a : the folder shown must still be the one"
    Assert ((Get-KitRunSpec $a @{confirm=$true} $k $sb).error -eq 'target') "$a : the shown folder is required"
    Assert ((Get-KitRunSpec $a @{confirm=$true; dir=$k} $k $sb).args -ne $null) "$a : same folder runs"
}
Assert ((Get-KitMenuSpec 7 @{ref=$ref}).args -ceq "--menu 7 --one --ref $ref") 'menu 7 with ref'
Assert ((Get-KitMenuSpec 7 @{ref='x & calc'}).error -eq 'ref') 'menu 7 bad ref'
Remove-Item -LiteralPath $t -Recurse -Force

# --- the person's work folder, apart from the kit folder
$t = Join-Path $env:TEMP ('kitcore-' + [guid]::NewGuid().ToString('N'))
$k = "$t\kit"; $w = "$t\내 작업 (1) & x"
New-Item -ItemType Directory -Force "$k\supabase\.temp", "$w\supabase\.temp" | Out-Null
Set-Content -LiteralPath "$k\supabase\config.toml" 'x'
$h = Get-KitWorkDir $k
Assert ($h.dir -eq $k -and -not $h.chosen -and -not $h.missing) 'nothing chosen: the kit folder, as before'
foreach ($bad in @(@('', 'format'), @('abc\def', 'format'), @('C:\', 'root'), @('\\server\share\x', 'unc'), @($env:SystemRoot, 'system'),
                   @("$env:ProgramFiles\x", 'system'), @("$t\100%", 'chars'), @("$t\hi!", 'chars'), @("$t\$([char]0xD83D)$([char]0xDE00)", 'chars'), @("$t\nothere", 'missing'))) {
  Assert ((Test-KitWorkPath $bad[0]) -ceq $bad[1]) "work folder refused [$($bad[0])] -> $($bad[1]) (got $(Test-KitWorkPath $bad[0]))"
}
Assert ((Test-KitWorkPath $w) -ceq '') 'a normal folder is accepted'
Assert ((Set-KitWorkDir "$t\nothere") -ceq 'missing' -and -not (Test-Path -LiteralPath (Get-KitWorkFile))) 'a refused folder is not saved'
Assert ((Set-KitWorkDir "$w\") -ceq '') 'saved'
$h = Get-KitWorkDir $k
Assert ($h.dir -ceq $w -and $h.chosen -and -not $h.missing) "read back, Korean name included ($($h.dir))"
Assert (([IO.File]::ReadAllText((Get-KitWorkFile), [Text.Encoding]::GetEncoding(949))).Trim() -ceq $w) 'the file is CP949 for the black window'
$st = Get-KitStatus $k
Assert ($st.projectDir -ceq $w -and -not $st.project -and $st.workChosen -and -not $st.workMissing) 'status looks in the chosen folder only, not the kit'
Set-Content -LiteralPath "$w\supabase\.temp\project-ref" $ref
Assert ((Get-KitStatus $k).linkedRef -eq $ref) 'link read from the chosen folder'
$r = Get-KitRunSpec 'types' @{ref=$ref} $k $sb
Assert ($r.dir -ceq $w) 'in-window actions run in the chosen folder'
$env:SUPABASE_WORKDIR = ''; $here = Get-Location
$s2 = Set-KitWorkLocation $k ''
Assert ($s2.chosen -and (Get-Location).Path -ceq $w -and $env:SUPABASE_WORKDIR -ceq $w) 'start screen moves into the chosen folder'
Remove-Item -LiteralPath (Get-KitWorkFile) -Force
$s2 = Set-KitWorkLocation $k 'C:\kept'
Assert (-not $s2.chosen -and (Get-Location).Path -ceq $k -and $env:SUPABASE_WORKDIR -ceq 'C:\kept') "start screen: kit folder and the person's own variable again"
$env:SUPABASE_WORKDIR = ''; Set-Location $here
[void](Set-KitWorkDir $w)
Remove-Item -LiteralPath $w -Recurse -Force
$h = Get-KitWorkDir $k
Assert ($h.chosen -and $h.missing -and $h.dir -ceq $w) 'a folder that is gone is reported, never swapped for another'
Assert ((Get-KitRunSpec 'status' @{} $k $sb).error -eq 'workdir') 'nothing runs while the chosen folder is gone'
Assert ((Get-KitRunSpec 'uninstall' @{confirm=$true} $k $null).error -eq 'workdir') 'uninstall too'
Assert ((Get-KitRunSpec 'install' @{confirm=$true} $k $null).target) 'install does not need it'
Clear-KitWorkDir
Assert (-not (Get-KitWorkDir $k).chosen) 'back to the kit folder'
# The console menu waits for a choice; the folder may be reset from the window in the meantime.
$ast = [Management.Automation.Language.Parser]::ParseFile("$kit\lib\start.ps1", [ref]$null, [ref]$null)
Invoke-Expression $ast.Find({ param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Invoke-Bat' }, $true).Extent.Text
$Root = "$t\kit"; $BaseWorkdir = ''
New-Item -ItemType Directory -Force $Root | Out-Null
[IO.File]::WriteAllText("$Root\probe.bat", "@echo [%SUPABASE_WORKDIR%]>`"%~dp0probe.txt`"`r`n")
$env:SUPABASE_WORKDIR = 'C:\folder\chosen\earlier'
Invoke-Bat 'probe.bat'
Assert ((Get-Content "$Root\probe.txt") -ceq '[]') "console menu: runs for the folder chosen now, not an earlier one ($(Get-Content "$Root\probe.txt"))"
Set-Location $here
Remove-Item -LiteralPath $t, $env:LOCALAPPDATA -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "pass=$($script:pass) fail=$($script:fail)"
if ($script:fail) { exit 1 }
