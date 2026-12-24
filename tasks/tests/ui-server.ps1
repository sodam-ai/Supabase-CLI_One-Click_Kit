# Starts the window server on a sandbox kit with fake tools, for screen checks.
param([string]$UrlFile, [string]$Screen = 'home')
. "$PSScriptRoot\helpers.ps1"
$sb = New-KitSandbox 'kit'
Assert-Isolated $sb
Copy-Item (Get-FakeExe) "$($sb.fakes)\msedge.exe"
# fake Docker first in PATH, so a screen check can never start the real Docker Desktop
$bin = "$($sb.base)\Docker\resources\bin"
[IO.Directory]::CreateDirectory($bin) | Out-Null
Copy-Item (Get-FakeExe) "$bin\docker.exe"
Copy-Item (Get-FakeExe) "$($sb.base)\Docker\Docker Desktop.exe"
$work = "$($sb.base)\work"
New-Item -ItemType Directory $work | Out-Null
$psi = New-Object Diagnostics.ProcessStartInfo
$psi.FileName = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$($sb.kit)\lib\dash_server.ps1`" -WorkDir `"$work`" -Browser `"$($sb.fakes)\msedge.exe`" -Screen $Screen"
$psi.UseShellExecute = $false; $psi.CreateNoWindow = $true; $psi.WorkingDirectory = $sb.base
Set-SandboxEnv $psi $sb @{ FAKE_DOCKER = 'off'; FAKE_DOCKER_UP = "$($sb.base)\docker.up"; PATH = "$bin;$($sb.fakes);$env:SystemRoot\System32;$env:SystemRoot\System32\WindowsPowerShell\v1.0" }
$p = [Diagnostics.Process]::Start($psi)
for ($i = 0; $i -lt 100 -and -not (Test-Path "$work\ready"); $i++) { Start-Sleep -Milliseconds 100 }
$parts = (Get-Content "$work\ready").Split(' ')
Set-Content -LiteralPath $UrlFile -Value @("http://127.0.0.1:$($parts[0])/?k=$($parts[1])", $sb.base) -Encoding UTF8
$p.WaitForExit()
"server exited; calls:"
if (Test-Path $sb.log) { Get-Content $sb.log }
