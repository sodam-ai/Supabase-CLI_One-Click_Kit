# 대시보드 창 구현 계획

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development 또는 superpowers:executing-plans. 단계는 체크박스로 추적.

**Goal:** `.bat` 더블클릭 → 대시보드 창. 핵심 작업은 창 안, 나머지는 검은 창 연결.

**Architecture:** `lib/dash_launch.ps1` 이 `lib/dash_server.ps1`(127.0.0.1 HttpListener)을 숨겨 띄우고, 서버가 Edge 앱 창으로 `lib/dashboard.html` 을 연다. 판단 로직은 `lib/dash_core.ps1` 에 모아 HTTP 없이 시험한다.

**Tech Stack:** Windows PowerShell 5.1, cmd batch, HTML/CSS/JS(외부 자원 없음). 새 설치 없음.

**Spec:** `docs/superpowers/specs/2026-12-25-dashboard-design.md`

## Global Constraints

- 작업 폴더는 이 worktree 만. 커밋 · 푸시 · 릴리스 · 설치 하지 않음.
- `.bat`: CP949 + CRLF, BOM 없음(`시작하기.bat` 은 UTF-8 BOM 없음). Edit/Write 도구로 직접 고치지 말고 바이트 보존 패치(cp949 decode → replace → encode).
- `.ps1`: UTF-8 BOM + CRLF.
- 새 `.bat` 분기 안의 `set /p` · `pause` 는 괄호 블록에 넣지 않고 `if [not] defined KIT_GUI` 한 줄 형태.
- 검은 창(`--classic`) 동작은 v1.1.0 과 같아야 한다.
- 시험은 `tasks/tests/`(미추적)에 두고, **키트 복사본**에서 가짜 `supabase·scoop·git·npm` + 가짜 `USERPROFILE·LOCALAPPDATA·TEMP` + 제한 PATH 로만 실행. 시작 전에 `where supabase` 가 가짜를 가리키지 않으면 중단.
- 화면 글자는 쉬운 한국어. 색 `#0E1A38` · `#2B59FF`, 글꼴 `"Segoe UI","Malgun Gothic"`. 브라우저 기본 `alert/confirm` 금지(화면 안 확인 상자).

## Review Focus

1. 폴더 경로에 공백 · 한글 · `(1)` · `&` (ZIP 을 받으면 흔함) → 설치 · 실행 · 검은 창 열기가 모두 동작. (Task 3)
2. Supabase 설치 전에 다른 버튼을 누름 → "먼저 설치" 안내, 명령 실행 안 함. (Task 1)
3. 명령이 입력을 기다림(예: link 의 DB 비밀번호) → 멈춰 있지 않고 끝나거나 [중지]로 끝남. (Task 3)
4. 작업 중 창을 닫고 다시 더블클릭 → 두 번째 작업은 "진행 중"으로 거절. (Task 3)
5. ZIP 을 안 풀고 bat 만 실행(`lib` 없음) → "압축을 먼저 풀어 주세요" 안내. (Task 2)

## Files

| 파일 | 역할 |
|---|---|
| 새 `lib/dash_core.ps1` | 입력 검사, 실행 명령 결정, 메뉴 목록, 상태 점검, 글자 해독 |
| 새 `lib/dash_server.ps1` | HTTP, 프로세스 실행 · 중지, 종료 판단 |
| 새 `lib/dash_launch.ps1` | 브라우저 확인, 서버 시작, 준비 대기 |
| 새 `lib/dashboard.html` | 화면 |
| 수정 `시작하기.bat` `INSTALL.bat` `RUN.bat` `UNINSTALL.bat` `lib/start.ps1` | 창 띄우기, 질문 없는 실행, 번호 바로 가기 |
| 수정 `README.md` `README.en.md` | 짧은 안내 |

---

### Task 1: 판단 로직 (`lib/dash_core.ps1`)

**Files:** Create `lib/dash_core.ps1`; Test `tasks/tests/core.tests.ps1`

**Interfaces — Produces:**
- `Find-KitBrowser` → 경로 문자열 | `$null` (Edge 3곳 → Chrome 3곳)
- `Get-KitRunSpec([string]$act, $body, [string]$kitDir, [string]$supabasePath)` → `@{target; args; env}` | `@{error='act'|'ref'|'confirm'|'notinstalled'}`
- `Get-KitMenu` → `@{n; group; name; risk; screen}` 41개
- `Convert-KitLogBytes([byte[]]$bytes)` → 문자열
- `Get-KitStatus([string]$kitDir)` → `@{installed; version; loggedIn; project; scoop; admin}` (판정 방식은 `lib/start.ps1` 23~55행과 같게)
- `Test-KitDocker([int]$timeoutMs = 8000)` → bool

실행 명세:

| act | target / args | 추가 env | 조건 |
|---|---|---|---|
| `install` | `INSTALL.bat` | `KIT_GUI=1`, `KIT_GUI_ADMIN_OK=0\|1` | `body.confirm` |
| `uninstall` | `UNINSTALL.bat` | `KIT_GUI=1`, `KIT_UN_DATA·CONFIG·NPX=0\|1` | `body.confirm` |
| `init` `start` `stop` `status` | supabase 같은 이름 | | |
| `link` | `link --project-ref <ref>` | | ref `^[a-z]{20}\z` |
| `stopclean` | `stop --no-backup` | | `body.confirm` |

모든 명세에 `KIT_CLASSIC=1`, `NO_COLOR=1`. `risk` 인 번호: 12,13,14,21,24,26,31,32,39,41. `screen`: 6=init, 7=link, 9=start, 10=stop, 11=status, 나머지 `''`.

- [ ] **Step 1: 실패하는 시험 작성** (일반 PowerShell 단언, 실패 시 `exit 1`)

```powershell
# run specs
(Get-KitRunSpec 'link' @{ref='abcdefghijklmnopqrst'} $kit $sb).args -eq 'link --project-ref abcdefghijklmnopqrst'
foreach ($bad in 'abc','abcdefghijklmnopqrs & calc',"abcdefghijklmnopqrst`n",'ABCDEFGHIJKLMNOPQRST') { (Get-KitRunSpec 'link' @{ref=$bad} $kit $sb).error -eq 'ref' }
(Get-KitRunSpec 'rm' @{} $kit $sb).error -eq 'act'
foreach ($a in 'install','uninstall','stopclean') { (Get-KitRunSpec $a @{} $kit $sb).error -eq 'confirm' }
foreach ($a in 'init','link','start','stop','status','stopclean') { (Get-KitRunSpec $a @{ref='abcdefghijklmnopqrst';confirm=$true} $kit $null).error -eq 'notinstalled' }
(Get-KitRunSpec 'uninstall' @{confirm=$true} $kit $null).env.KIT_UN_DATA -eq '0'
# menu matches RUN.bat
$run = [IO.File]::ReadAllText("$kit\RUN.bat",[Text.Encoding]::GetEncoding(949))
$fromBat = [regex]::Matches($run,'if "!CHOICE!"=="(\d+)" goto') | % { [int]$_.Groups[1].Value } | ? { $_ -gt 0 }
((Get-KitMenu).n -join ',') -eq ($fromBat -join ',')
(((Get-KitMenu) | ? risk).n -join ',') -eq '12,13,14,21,24,26,31,32,39,41'
# mixed encodings and colour codes
$b = [Text.Encoding]::GetEncoding(949).GetBytes("설치 성공`r`n") + [Text.Encoding]::UTF8.GetBytes("`e로컬".Replace("`e",[string][char]27 + '[32m'))
(Convert-KitLogBytes $b) -eq "설치 성공`n로컬"
```
- [ ] **Step 2:** `powershell -NoProfile -ExecutionPolicy Bypass -File tasks\tests\core.tests.ps1` → 함수 없음으로 FAIL
- [ ] **Step 3:** 위 시그니처로 구현. 글자 해독은 줄 단위: UTF-8(엄격) 실패 시 CP949, ANSI 코드 제거, `\r` 진행 표시는 마지막 조각만.
- [ ] **Step 4:** 같은 명령 → 전부 PASS

### Task 2: `.bat` 변경

**Files:** Modify `시작하기.bat` `INSTALL.bat` `RUN.bat` `UNINSTALL.bat` `lib/start.ps1`; Test `tasks/tests/bat.tests.ps1`

**Interfaces:**
- Consumes: Task 1 의 env 이름.
- Produces: 각 bat 머리의 갈림길(아래), `RUN.bat --menu <n>`, `lib/dash_launch.ps1 -Screen <home|install|all|uninstall>` 호출(exit 0 = 창 뜸).

갈림길(Screen: 시작하기=home, INSTALL=install, RUN=all, UNINSTALL=uninstall. RUN 만 `--menu` 줄 추가):

```bat
if /i "%~1"=="--classic" goto :KIT_CLASSIC_RUN
if defined KIT_CLASSIC goto :KIT_CLASSIC_RUN
if defined KIT_FROM_START goto :KIT_CLASSIC_RUN
if not exist "%~dp0lib\dash_launch.ps1" goto :KIT_CLASSIC_RUN
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0lib\dash_launch.ps1" -Screen home
if not errorlevel 1 exit /b 0
:KIT_CLASSIC_RUN
set "KIT_CLASSIC=1"
```

- `INSTALL.bat`: `KIT_GUI` 면 `pause` 없음, Scoop 질문은 `Y`, 관리자일 때는 `KIT_GUI_ADMIN_OK=1` 만 계속하고 아니면 `exit /b 1`. 성공 0 / 실패 1.
- `UNINSTALL.bat`: `KIT_GUI` 면 첫 질문 `Y`, `DELCONF`=`KIT_UN_CONFIG`, `DELNPX`=`KIT_UN_NPX`, `KIT_UN_DATA=1` 일 때만 `stop --no-backup`(아니면 `stop`). `KIT_UN_CONFIG=1` 이면 scoop 제거 전에 `supabase logout --yes`, 실패 시 `[KIT:LOGOUT_FAILED]` 출력. 끝에 `supabase` 가 남아 있으면 `exit /b 2`.
- `RUN.bat`: `--menu n` → `KIT_JUMP=n`. `:MAIN_MENU` 에서 `KIT_JUMP` 가 있으면 한 번만 `CHOICE` 로 옮겨 분기(`:DISPATCH` 라벨 추가).
- `시작하기.bat`: `lib\start.ps1` 이 없으면 "압축을 먼저 풀어 주세요" 출력 후 `pause`. `lib/start.ps1`: `$env:KIT_CLASSIC='1'`.

- [ ] **Step 1: 실패하는 시험 작성** (복사본 + 가짜 도구, 가짜 도구는 받은 인자를 `calls.log` 에 기록)

```powershell
# GUI install: no input needed, exit 0, no prompt left
Run-Bat INSTALL @{KIT_GUI=1;KIT_CLASSIC=1} -> exit 0; calls has 'scoop install supabase'
# GUI uninstall data flag
Run-Bat UNINSTALL @{KIT_GUI=1;KIT_CLASSIC=1;KIT_UN_DATA=0;KIT_UN_CONFIG=0;KIT_UN_NPX=0} -> calls has 'supabase stop' and no '--no-backup', no 'logout'
Run-Bat UNINSTALL @{... KIT_UN_DATA=1;KIT_UN_CONFIG=1} -> calls has 'supabase stop --no-backup', 'supabase logout --yes' before 'scoop uninstall supabase'
# jump
Run-Bat RUN -args '--menu','27' -stdin "`n0`n" -> calls has 'supabase projects list'
# classic unchanged: same stdin, same calls as v1.1.0 copy
Compare-Calls RUN('--classic', "7`nabcdefghijklmnopqrst`n`n0`n")  v1.1.0 vs new -> identical
Compare-Calls UNINSTALL('--classic', "Y`nN`nN`n`n")              v1.1.0 vs new -> identical
# no lib folder
Run-Bat 시작하기 (lib removed) -> output contains '압축을 먼저'
```
`chcp` 줄은 입력 파일을 삼키므로 시험 복사본에서만 지우고 바깥에서 `chcp 949` 를 먼저 실행한다.
- [ ] **Step 2:** `...\bat.tests.ps1` → FAIL
- [ ] **Step 3:** 바이트 보존 패치로 구현
- [ ] **Step 4:** PASS + 모든 bat 이 CP949 · CRLF · BOM 없음

### Task 3: 서버와 시작기

**Files:** Create `lib/dash_server.ps1` `lib/dash_launch.ps1`; Test `tasks/tests/server.tests.ps1`

**Interfaces:**
- Consumes: Task 1 함수 전부.
- Produces:
  - `dash_launch.ps1 [-Screen home] [-TimeoutSec 30]` → exit 0/1. 키트 폴더 `Unblock-File`(지금 `start.ps1` 과 같은 동작), `%TEMP%\sodam-supabase-kit-<임의>` 작업 폴더, 시간 초과 시 `abort` 파일.
  - `dash_server.ps1 -WorkDir <dir> -Browser <exe> -Screen <s>` → `WorkDir\ready` = `"<port> <token>"` 또는 `WorkDir\fail`.
  - API(모두 `?k=` 또는 `X-Kit-Token` + Host `127.0.0.1:<port>`, 아니면 403):
    `GET /` · `/api/ping` · `/api/info`(Get-KitStatus + `kitDir, running, screen`) · `/api/docker` · `/api/menu-list` · `/api/log?from=N` → `{off,text,running,rc,act}`
    `POST /api/run {act,...}` → 200 | 400 `{err}` | 409 `{err:'busy'|'notinstalled'}` · `/api/stop` · `/api/menu {n,confirm}` · `/api/open {kind:'dir'|'guide'|'docker'|'supabase'}` · `/api/unblock` · `/api/bye` · `/api/quit`
- 실행: `cmd.exe /d /c ""<target>" <args> >"<log>" 2>&1"`, 창 없음, 입력 닫음, 시작 전 PATH 를 레지스트리에서 다시 읽고 scoop shims 추가. 검은 창: `cmd.exe /k ""<kit>\RUN.bat" --menu <n>"` + env `KIT_CLASSIC=1`, `KIT_FROM_START=1`.
- 동시 실행 방지: 이름 있는 mutex `Local\SoDamSupabaseKitJob`.
- 종료: 작업 중에는 안 끝남. `bye` 후 6초 / 브라우저 종료 후 15초 무응답 / 300초 무응답. 끝날 때 작업 폴더 삭제.
- 화면 응답에 CSP `default-src 'none'; script-src 'nonce-…'; style-src 'unsafe-inline'; img-src data:; connect-src 'self'; base-uri 'none'; form-action 'none'`, `__KIT_TOKEN__` `__KIT_NONCE__` 치환.

- [ ] **Step 1: 실패하는 시험 작성** (가짜 브라우저 exe 를 `-Browser` 로 넘기고, 키트는 `새 폴더 (1) & x` 아래 복사본)

```powershell
GET /api/info without token -> 403 ; wrong Host header -> 403
POST /api/run {act:'init'} -> 200 ; poll /api/log -> rc 0 ; calls has 'supabase init'
POST /api/run {act:'install',confirm:true} -> rc 0 ; calls has 'scoop install supabase'
POST /api/run {act:'link',ref:'x & calc'} -> 400 'ref' ; calls unchanged
POST /api/menu {n:'7 & calc'} -> 400 ; {n:99} -> 400 ; {n:13} (no confirm) -> 400
POST /api/menu {n:27} -> 200 ; calls has 'supabase projects list'
# fake supabase 'start' sleeps 30s
second /api/run while running -> 409 'busy' ; second server /api/run -> 409 'busy'
POST /api/stop -> running false within 5s
# fake supabase 'link' reads a line: gets EOF, exits 1 -> rc 1 within 10s
POST /api/quit -> process exits, WorkDir gone
dash_launch with all six browser paths absent -> exit 1
```
- [ ] **Step 2:** `...\server.tests.ps1` → FAIL
- [ ] **Step 3:** 구현 (참고: `Dev_One-Click_Setting_Kit/tools/dashboard/dash_server.ps1`)
- [ ] **Step 4:** PASS, 시험 뒤 남은 서버 · 가짜 브라우저 프로세스 0

### Task 4: 화면 (`lib/dashboard.html`)

**Files:** Create `lib/dashboard.html`; Test: 실행 중인 서버에 Playwright

**Interfaces — Consumes:** Task 3 API. 화면 이름 `home·install·all·uninstall` + 진행/결과 · 문제 해결. 첫 화면 = `/api/info.screen`.

- 배치는 설계 2절 그림. 큰 버튼의 "다음 할 일": 미설치→설치, 미로그인→로그인, 프로젝트 없음→새 프로젝트, 그 외→로컬 켜기.
- 5초마다 `/api/ping`, 닫힐 때 `/api/bye`.
- 확인 상자: 설치(설치 목록 + PowerShell 실행 정책 변경 동의), 제거(동의 + 체크 3개 기본 꺼짐), 데이터까지 삭제, `risk` 번호.
- `rc` 0 = 성공, 그 외 = 실패. 제거 `rc` 2 = "아직 남아 있음", 기록에 `[KIT:LOGOUT_FAILED]` 가 있으면 로그아웃 실패 안내. 관리자면 설치 화면에 경고 + "그래도 계속" 체크.

- [ ] **Step 1:** 구현
- [ ] **Step 2:** 가짜 도구 환경에서 확인: 폭 1200 · 400 에서 가로 넘침 0, 콘솔 오류 0, 위험 버튼은 확인 전 `/api/menu` 요청 없음, 설치 → 진행 → 성공 표시
- [ ] **Step 3:** 처음 · 확인 · 진행 · 결과 · 전체 기능 화면 캡처 저장

### Task 5: 안내와 전체 확인

**Files:** Modify `README.md` `README.en.md`

- [ ] **Step 1:** 앞부분에 "더블클릭하면 창이 뜬다 / 예전 방식은 `--classic`" 안내(한 · 영 같은 내용)
- [ ] **Step 2:** `core` · `bat` · `server` 시험 전부 다시 → PASS
- [ ] **Step 3:** 실제 Edge 로 1회 열기(버튼은 누르지 않고 상태 표시 확인 후 닫기) → 서버 프로세스 · 임시 폴더 0
- [ ] **Step 4:** `git status` 에 예정 파일만, 원래 폴더 `git status` 는 처음과 동일
- [ ] **Step 5:** 새 검토자 1명이 가지 전체를 검토 → 심각한 지적 수정
