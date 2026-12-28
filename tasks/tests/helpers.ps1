# Shared test helpers. Every run uses a COPY of the kit, fake tools and a fake profile.
$ErrorActionPreference = 'Stop'
$script:KitRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$script:RunRoot = Join-Path $env:TEMP ('kit-dash-test-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force $script:RunRoot | Out-Null
$script:fail = 0; $script:pass = 0
function Assert($cond, $name) { if ($cond) { $script:pass++ } else { $script:fail++; Write-Host "FAIL $name" } }

function Get-FakeExe {
    $exe = Join-Path $script:RunRoot 'fake.exe'
    if (Test-Path $exe) { return $exe }
    $src = @'
using System; using System.IO; using System.Threading;
public class Fake {
  static string Env(string n) { return Environment.GetEnvironmentVariable(n) ?? ""; }
  public static int Main(string[] a) {
    string me = System.Diagnostics.Process.GetCurrentProcess().MainModule.FileName;
    string name = Path.GetFileNameWithoutExtension(me).ToLowerInvariant();
    string all = string.Join(" ", a);
    if (name == "net") return Env("FAKE_ADMIN") == "1" ? 0 : 2;
    if (name == "msedge") {
      if (Env("FAKE_BROWSER_EXIT") == "1") return 0;
      if (Env("FAKE_NOPAGE") != "1") {
        foreach (var x in a) if (x.StartsWith("--app=")) {
          try { var wc = new System.Net.WebClient(); wc.Proxy = null; wc.DownloadString(x.Substring(6)); } catch {}
        }
      }
      Thread.Sleep(600000); return 0;
    }
    var argv = Env("KIT_FAKE_ARGV");
    if (argv != "" && name == "supabase" && all != "--version") {
      var parts = new System.Text.StringBuilder();
      foreach (var x in a) parts.Append('[').Append(x).Append(']');
      File.AppendAllText(argv, parts + "\r\n", new System.Text.UTF8Encoding(false));
    }
    var log = Env("KIT_FAKE_LOG");
    for (int i = 0; log != "" && i < 50; i++) {
      try { File.AppendAllText(log, name + " " + all + "\r\n"); break; } catch (IOException) { Thread.Sleep(20); }
    }
    if (name == "docker") return (Env("FAKE_DOCKER") == "off" && !File.Exists(Env("FAKE_DOCKER_UP"))) ? 1 : 0;
    if (name == "docker desktop") { File.WriteAllText(Env("FAKE_DOCKER_UP"), "1"); return 0; }
    if (name == "supabase") {
      if (Env("FAKE_FAIL") != "" && all.StartsWith(Env("FAKE_FAIL"))) return 1;
      if (all.StartsWith("stop") && Env("FAKE_STOPFAIL") == "1") return 1;
      if (all.StartsWith("logout") && Env("FAKE_LOGOUTFAIL") == "1") { Console.Error.WriteLine("fake: could not delete the token"); return 1; }
      if (all == "projects list --output-format json") {
        if (Env("FAKE_PROJECTS") == "fail") return 1;
        if (Env("FAKE_PROJECTS") == "empty") { Console.WriteLine("{\"projects\":[],\"message\":\"\"}"); return 0; }
        Console.WriteLine("{\"projects\":[{\"ref\":\"abcdefghijklmnopqrst\",\"name\":\"first\",\"region\":\"ap-northeast-2\",\"status\":\"ACTIVE_HEALTHY\",\"linked\":false,\"database\":{\"host\":\"db.secret\"}}],\"message\":\"\"}");
        return 0;
      }
      if (all == "--version") { Console.WriteLine("3.4.0"); return 0; }
      string here = Path.GetDirectoryName(me);
      string modeFile = Path.Combine(here, "push-mode.txt");
      if (Env("FAKE_WHERE") == "1") Console.WriteLine("where=" + Environment.CurrentDirectory + "|" + Env("SUPABASE_WORKDIR") + "|" + all);
      string failFile = Path.Combine(here, "fail.txt");
      bool fail = File.Exists(failFile) && all.StartsWith(File.ReadAllText(failFile).Trim());
      if (all == "functions list --remote=abcdefghijklmnopqrst --output-format json") {
        Console.WriteLine("{\"functions\":[{\"slug\":\"hello\"},{\"slug\":\"send-mail\"},{\"slug\":\"-evil\"}]}"); return fail ? 1 : 0;
      }
      if (all == "secrets list --remote=abcdefghijklmnopqrst --output-format json") {
        Console.WriteLine("{\"secrets\":[{\"name\":\"API_KEY\"},{\"name\":\"SUPABASE_URL\"}]}"); return fail ? 1 : 0;
      }
      if (all.StartsWith("gen types typescript --remote=")) {
        Console.WriteLine("export type Database = {}");
        Console.Error.WriteLine("fake: progress note");
        return fail ? 1 : 0;
      }
      if (all.StartsWith("db dump ")) {
        int f = Array.IndexOf(a, "-f");
        File.WriteAllText(a[f + 1], "-- fake dump");
        if (fail) { Console.Error.WriteLine("fake: dump stopped"); return 1; }
      }
      if (all.StartsWith("db push --remote") && all.EndsWith(" --dry-run")) {
        string mode = File.Exists(modeFile) ? File.ReadAllText(modeFile).Trim() : "list";
        Console.Error.WriteLine("DRY RUN: migrations will *not* be pushed to the database.");
        if (mode == "fail") { Console.Error.WriteLine("fake: could not connect"); return 1; }
        if (mode == "uptodate") { Console.Error.WriteLine("Remote database is up to date."); return 0; }
        Console.Error.WriteLine("Would push these migrations:");
        Console.Error.WriteLine(" * 20260101000000_add_orders.sql");
        return 0;
      }
      if (all.StartsWith("link") && Env("FAKE_READ") == "1") return Console.ReadLine() == null ? 1 : 0;
      if (all == "start" && Env("FAKE_SLEEP") == "1") { Console.WriteLine("starting"); Thread.Sleep(30000); }
      Console.WriteLine("fake supabase " + all);
    }
    if (name == "scoop" && all == "uninstall supabase" && Env("FAKE_REMOVE") == "1")
      File.Delete(Path.Combine(Path.GetDirectoryName(me), "supabase.exe"));
    return 0;
  }
}
'@
    Add-Type -TypeDefinition $src -OutputType ConsoleApplication -OutputAssembly $exe
    return $exe
}

# Builds <RunRoot>\<id>\{<leaf>\kit files, fakes, home, local, temp}
function New-KitSandbox([string]$leaf = 'kit', [string]$ref = '', [switch]$KeepPause) {
    $base = Join-Path $script:RunRoot ([guid]::NewGuid().ToString('N').Substring(0, 6))
    $sb = @{ base = $base; kit = "$base\$leaf"; fakes = "$base\fakes"; home = "$base\home"; local = "$base\local"; temp = "$base\temp"; log = "$base\calls.log" }
    foreach ($d in "$($sb.kit)\lib", $sb.fakes, "$($sb.home)\.supabase", "$($sb.local)\npm-cache\_npx", $sb.temp) { [IO.Directory]::CreateDirectory($d) | Out-Null }
    foreach ($f in 'INSTALL.bat', 'RUN.bat', 'UNINSTALL.bat', '시작하기.bat') {
        $dst = Join-Path $sb.kit $f
        if ($ref) {
            cmd /d /c "git -C `"$script:KitRoot`" cat-file blob $ref`:$f > `"$dst`""
            if ($LASTEXITCODE) { throw "git cat-file failed for $f" }
        } else { Copy-Item -LiteralPath (Join-Path $script:KitRoot $f) -Destination $dst }
        # chcp swallows redirected input: remove it in the copy only
        $b = [IO.File]::ReadAllText($dst, [Text.Encoding]::GetEncoding(28591))
        $b = $b -replace '(?m)^chcp \d+ >nul', 'rem chcp'
        if (-not $KeepPause) { $b = $b -replace '(?m)(^\s*(?:if not defined KIT_(?:GUI|ONE) )?)pause(?=\r?$)', '${1}rem pause' }
        [IO.File]::WriteAllText($dst, $b, [Text.Encoding]::GetEncoding(28591))
    }
    Copy-Item (Join-Path $script:KitRoot 'lib\*') "$($sb.kit)\lib" -Force
    $fake = Get-FakeExe
    foreach ($n in 'supabase', 'scoop', 'git', 'npm', 'net') { Copy-Item $fake (Join-Path $sb.fakes "$n.exe") }
    return $sb
}

function Set-SandboxEnv($psi, $sb, [hashtable]$extra) {
    foreach ($k in @($psi.EnvironmentVariables.Keys)) { if ($k -like 'KIT_*' -or $k -like 'FAKE_*') { $psi.EnvironmentVariables.Remove($k) } }
    # some shells (CI, AI tools) set this; a person's PC does not, and it would hide planted-file problems
    $psi.EnvironmentVariables.Remove('NoDefaultCurrentDirectoryInExePath')
    $psi.EnvironmentVariables['PATH'] = "$($sb.fakes);$env:SystemRoot\System32;$env:SystemRoot\System32\WindowsPowerShell\v1.0"
    $psi.EnvironmentVariables['USERPROFILE'] = $sb.home
    $psi.EnvironmentVariables['LOCALAPPDATA'] = $sb.local
    $psi.EnvironmentVariables['TEMP'] = $sb.temp
    $psi.EnvironmentVariables['TMP'] = $sb.temp
    $psi.EnvironmentVariables['KIT_FAKE_LOG'] = $sb.log
    if ($extra) { foreach ($k in $extra.Keys) { $psi.EnvironmentVariables[$k] = [string]$extra[$k] } }
}

# Runs a bat of the sandbox copy. Returns @{ rc; out; calls; timedOut }
function Invoke-Bat2($sb, [string]$bat, [string]$argLine = '', [hashtable]$vars = @{}, [string]$stdin = '', [int]$timeoutSec = 40) {
    $in = "$($sb.base)\in.txt"; $out = "$($sb.base)\out.txt"
    [IO.File]::WriteAllText($in, $stdin, [Text.Encoding]::GetEncoding(949))
    if (Test-Path $sb.log) { Remove-Item $sb.log }
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = $env:ComSpec
    $psi.Arguments = "/d /c `"chcp 949 >nul & call `"$($sb.kit)\$bat`" $argLine < `"$in`" > `"$out`" 2>&1`""
    $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true; $psi.WorkingDirectory = $sb.base
    Set-SandboxEnv $psi $sb $vars
    $p = [Diagnostics.Process]::Start($psi)
    $timedOut = -not $p.WaitForExit($timeoutSec * 1000)
    if ($timedOut) { taskkill /PID $p.Id /T /F | Out-Null; $p.WaitForExit(5000) | Out-Null }
    Start-Sleep -Milliseconds 100
    $enc = $(if ($bat -eq '시작하기.bat') { [Text.Encoding]::UTF8 } else { [Text.Encoding]::GetEncoding(949) })
    return @{
        rc = $p.ExitCode; timedOut = $timedOut
        out = $(if (Test-Path $out) { [IO.File]::ReadAllText($out, $enc) } else { '' })
        calls = $(if (Test-Path $sb.log) { @([IO.File]::ReadAllLines($sb.log)) } else { @() })
    }
}

# Refuse to run anything if the sandbox could reach the real CLI.
function Assert-Isolated($sb) {
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = $env:ComSpec; $psi.Arguments = '/d /c where supabase scoop net'
    $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true; $psi.RedirectStandardOutput = $true; $psi.WorkingDirectory = $sb.base
    Set-SandboxEnv $psi $sb @{}
    $p = [Diagnostics.Process]::Start($psi); $o = $p.StandardOutput.ReadToEnd(); $p.WaitForExit()
    $first = @($o -split "`r?`n" | Where-Object { $_ })
    foreach ($n in 'supabase', 'scoop', 'net') {
        $hit = $first | Where-Object { $_ -like "*\$n.exe" } | Select-Object -First 1
        if ($hit -ne "$($sb.fakes)\$n.exe") { throw "not isolated: $n resolves to $hit" }
    }
}

function Complete-Tests {
    Write-Host "pass=$($script:pass) fail=$($script:fail)  (work: $script:RunRoot)"
    if ($script:fail) { exit 1 }
}
