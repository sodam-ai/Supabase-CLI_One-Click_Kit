@echo off
rem A same-named file lying next to the kit must never run in place of a real tool.
set "NoDefaultCurrentDirectoryInExePath=1"
chcp 949 >nul
if /i "%~1"=="--menu" goto :KIT_CLASSIC_RUN
if /i "%~1"=="--classic" goto :KIT_CLASSIC_RUN
if defined KIT_CLASSIC goto :KIT_CLASSIC_RUN
if defined KIT_FROM_START goto :KIT_CLASSIC_RUN
if not exist "%~dp0lib\dash_launch.ps1" goto :KIT_CLASSIC_RUN
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0lib\dash_launch.ps1" -Screen all
if not errorlevel 1 exit /b 0
:KIT_CLASSIC_RUN
set "KIT_CLASSIC=1"
set "KIT_JUMP="
if /i "%~1"=="--menu" set "KIT_JUMP=%~2"
REM 폴더 이름에 ! 가 있어도 깨지지 않게, 지연 확장을 켜기 전에 키트 폴더를 잡습니다.
setlocal DisableDelayedExpansion
set "SCRIPT_DIR=%~dp0"
set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
cd /d "%SCRIPT_DIR%"
setlocal EnableDelayedExpansion
REM 대시보드 창에서 연 검은 창: --one 이면 그 작업만 하고 끝납니다.
set "KIT_ONE="
set "KIT_CONFIRMED="
set "KIT_REF="
if /i "%~3"=="--one" set "KIT_ONE=1"
if /i "%~4"=="--confirmed" set "KIT_CONFIRMED=1"
if /i "%~4"=="--ref" set "KIT_REF=%~5"
if /i "%~5"=="--ref" set "KIT_REF=%~6"
REM 창에서 열면 화면에 보여 준 그 프로젝트를 못박습니다. 직접 쓸 때는 지금까지와 같습니다.
set "KIT_AT=--remote"
set "KIT_ON="
if defined KIT_REF set "KIT_AT=--remote=!KIT_REF!"
if defined KIT_REF set "KIT_ON=--remote=!KIT_REF!"
REM Typed values are passed to the .exe directly: 'call' would parse them a second time (& | < > % ^ break).
set "SUPA_EXE="
for %%p in (supabase.exe) do set "SUPA_EXE=%%~$PATH:p"
title Supabase CLI - Command Center (기능 메뉴)

REM ============================================
REM   Supabase CLI - Command Center v2
REM   All features in one easy menu
REM ============================================

REM === Scoop shims PATH boost: find supabase even without reopening the window ===
if exist "%USERPROFILE%\scoop\shims" set "PATH=%USERPROFILE%\scoop\shims;%PATH%"

if not defined KIT_FROM_START (
    echo.
    echo   [TIP] 잘 모르겠으면 '시작하기.bat' 가 가장 쉽습니다.
    echo         이 RUN.bat 은 41가지 기능이 들어있는 고급 메뉴입니다.
)

REM === CHECK: Supabase CLI installed? ===
call :CHECK_SUPA
if "!SUPA_OK!"=="1" goto :HAVE_SUPA

REM ---- Recovery (안전 복구: 막다른 길 방지) ----
:NOT_INSTALLED
cls
echo.
echo ============================================
echo   Supabase not ready yet (아직 준비 안 됨)
echo ============================================
echo.
echo   'supabase' 명령을 찾지 못했습니다. 둘 중 하나입니다:
echo     1) 아직 설치가 안 됨
echo     2) 방금 설치해서 이 창이 경로를 아직 모름 - 새 창이면 해결됩니다
echo.
echo   무엇을 할까요? 번호만 입력하세요.
echo     1. 지금 설치하기  (INSTALL.bat 실행)
echo     2. 처음 사용자용 안내 화면 열기  (시작하기.bat)  [추천]
echo     0. 닫기
echo.
set "FIXCHOICE="
set /p FIXCHOICE=번호 입력 / Pick (0-2):
if "!FIXCHOICE!"=="1" goto :DO_INSTALL
if "!FIXCHOICE!"=="2" goto :OPEN_START
if "!FIXCHOICE!"=="0" exit /b 1
goto :NOT_INSTALLED

:DO_INSTALL
echo.
echo   설치를 시작합니다... (INSTALL.bat)
REM 절대 경로를 씁니다(네트워크 폴더에서는 cd 가 안 됨). 폴더 이름의 ! 는 지연 확장을 꺼야 남습니다.
setlocal DisableDelayedExpansion
call "%SCRIPT_DIR%\INSTALL.bat"
endlocal
if exist "%USERPROFILE%\scoop\shims" set "PATH=%USERPROFILE%\scoop\shims;%PATH%"
call :CHECK_SUPA
if "!SUPA_OK!"=="1" goto :HAVE_SUPA
echo.
echo   아직 'supabase' 를 찾지 못했습니다.
echo   이 창을 닫고 '시작하기.bat' 를 다시 더블클릭해 주세요.
echo   설치 직후에는 새 창에서 인식되는 경우가 많습니다.
echo.
if not defined KIT_ONE pause
exit /b 1

:OPEN_START
setlocal DisableDelayedExpansion
start "" "%SCRIPT_DIR%\시작하기.bat"
exit /b 0

:CHECK_SUPA
set "SUPA_OK=0"
where supabase >nul 2>&1
if !ERRORLEVEL! EQU 0 set "SUPA_OK=1"
goto :eof

:HAVE_SUPA
REM === 내 작업 폴더: 대시보드에서 따로 골랐으면 그 폴더에서 실행합니다(고르지 않았으면 키트 폴더) ===
set "KIT_WORK=!SCRIPT_DIR!"
set "KIT_PICKED="
set "KIT_WORK_FILE=%LOCALAPPDATA%\SoDamSupabaseKit\workdir.txt"
if exist "!KIT_WORK_FILE!" set /p KIT_PICKED=<"!KIT_WORK_FILE!"
if not defined KIT_PICKED goto :KIT_WORK_READY
if exist "!KIT_PICKED!\" goto :KIT_WORK_ENTER
echo.
echo   [멈춤] 고른 작업 폴더를 찾을 수 없습니다: !KIT_PICKED!
echo   다른 폴더에서 대신 실행하지 않았습니다. 폴더를 제자리에 두거나
echo   '시작하기.bat' 창에서 작업 폴더를 다시 골라 주세요.
pause
exit /b 1

:KIT_WORK_ENTER
REM 작업 폴더에 같은 이름의 파일(supabase.bat 등)이 있어도 그것을 실행하지 않습니다.
set "NoDefaultCurrentDirectoryInExePath=1"
cd /d "!KIT_PICKED!"
set "SUPABASE_WORKDIR=!KIT_PICKED!"
set "KIT_WORK=!KIT_PICKED!"

:KIT_WORK_READY
REM === Get version for display ===
set "SUPA_VER=unknown"
for /f "tokens=*" %%v in ('supabase --version 2^>nul') do set "SUPA_VER=%%v"

:MAIN_MENU
if defined KIT_ONE if not defined KIT_JUMP goto :KIT_ONE_DONE
if not defined KIT_JUMP goto :KIT_SHOW_MENU
set "CHOICE=!KIT_JUMP!"
set "KIT_JUMP="
goto :DISPATCH
:KIT_SHOW_MENU
cls
echo.
echo ============================================
echo   Supabase CLI - Command Center (기능 메뉴)
echo ============================================
echo   Version (버전): !SUPA_VER!
echo   Folder  (폴더): !KIT_WORK!
echo ============================================
if "!SUPA_VER:~0,2!"=="2." echo   [안내] 이 메뉴는 3.x 기준입니다. 2.x 에서는 온라인 DB 메뉴가 안 될 수 있으니 4번으로 업데이트하세요.
echo.
echo   --- 계정 (Account) ---
echo    1. 로그인 (Login)
echo    2. 로그아웃 (Logout)
echo.
echo   --- 버전 (Version) ---
echo    3. 버전 보기 (Show Version)
echo    4. 최신으로 업데이트 (Update CLI to latest)
echo    5. 전체 서비스 버전 (Show All Service Versions)
echo.
echo   --- 프로젝트 설정 (Project Setup) ---
echo    6. 이 폴더 준비하기 (Init - local setup)
echo    7. 온라인 프로젝트 연결 (Link to Remote Project)
echo    8. 템플릿으로 시작 (Bootstrap from Template)
echo.
echo   --- 로컬 개발 (Local Development) ---
echo    9. 로컬 시작, Docker 필요 (Start Local Supabase / Docker)
echo   10. 로컬 중지 (Stop Local Supabase)
echo   11. 로컬 상태 보기 (Show Local Status)
echo.
echo   --- 데이터베이스 (Database) ---
echo   12. 원격에서 가져오기 (DB Pull - remote to local)
echo   13. 원격에 반영 (DB Push - local to remote) [주의: 되돌릴 수 없음]
echo   14. 로컬 초기화 (DB Reset - reset local) [주의: 데이터 삭제]
echo   15. 변경점 보기 (DB Diff - show changes)
echo   16. 스키마 내보내기 (DB Dump - export schema)
echo   17. 문제 점검 (DB Lint - check issues)
echo.
echo   --- 마이그레이션 (Migrations) ---
echo   18. 새로 만들기 (Create New Migration)
echo   19. 목록 보기 (List All Migrations)
echo   20. 내 컴퓨터 DB에 새 변경 적용 (Apply to local DB)
echo   21. 합치기 (Squash Migrations)
echo.
echo   --- 엣지 함수 (Edge Functions) ---
echo   22. 새 함수 만들기 (Create New Function)
echo   23. 로컬 실행 (Serve Functions Locally)
echo   24. 함수 배포 (Deploy Function) [주의]
echo   25. 함수 목록 (List All Functions)
echo   26. 함수 삭제 (Delete a Function) [주의]
echo.
echo   --- 프로젝트/조직 (Projects and Orgs) ---
echo   27. 프로젝트 목록 (List All Projects)
echo   28. 조직 목록 (List All Organizations)
echo   29. API 키 보기 (Show Project API Keys)
echo.
echo   --- 비밀값 (Secrets) ---
echo   30. 목록 (List Secrets)
echo   31. 설정 (Set a Secret)
echo   32. 삭제 (Remove a Secret)
echo.
echo   --- 코드 생성 (Code Generation) ---
echo   33. 타입 생성 (Generate TypeScript Types)
echo.
echo   --- 저장소 (Storage) ---
echo   34. 목록 보기 (List Storage Objects)
echo   35. 업로드 (Upload to Storage)
echo   36. 다운로드 (Download from Storage)
echo.
echo   --- DB 통계 (Inspect / DB Stats) ---
echo   37. DB 통계 보고서 (Inspect DB Statistics Report)
echo.
echo   --- SSO/도메인 (SSO / Domains) ---
echo   38. SSO 관리 (Manage SSO Providers)
echo   39. 도메인 관리 (Manage Custom Domains)
echo.
echo   --- 기타 (Other) ---
echo   40. 전체 도움말 (Show Full Help)
echo   41. 직접 명령 입력 (Run Custom Command)
echo.
echo    0. 끝내기 (Exit)
echo.
echo ============================================
echo   ( [주의] 표시 = 되돌릴 수 없는 위험 작업 / irreversible )
set "CHOICE="
set /p CHOICE=Pick a number / 번호 입력 (0-41):

:DISPATCH
REM KIT_RC stays empty unless a command really ran (used by the one-job black window).
set "KIT_RC="
if "!CHOICE!"=="0" goto :EXIT_APP
if "!CHOICE!"=="1" goto :F_LOGIN
if "!CHOICE!"=="2" goto :F_LOGOUT
if "!CHOICE!"=="3" goto :F_VERSION
if "!CHOICE!"=="4" goto :F_UPDATE
if "!CHOICE!"=="5" goto :F_SERVICES
if "!CHOICE!"=="6" goto :F_INIT
if "!CHOICE!"=="7" goto :F_LINK
if "!CHOICE!"=="8" goto :F_BOOTSTRAP
if "!CHOICE!"=="9" goto :F_START
if "!CHOICE!"=="10" goto :F_STOP
if "!CHOICE!"=="11" goto :F_STATUS
if "!CHOICE!"=="12" goto :F_DB_PULL
if "!CHOICE!"=="13" goto :F_DB_PUSH
if "!CHOICE!"=="14" goto :F_DB_RESET
if "!CHOICE!"=="15" goto :F_DB_DIFF
if "!CHOICE!"=="16" goto :F_DB_DUMP
if "!CHOICE!"=="17" goto :F_DB_LINT
if "!CHOICE!"=="18" goto :F_MIG_NEW
if "!CHOICE!"=="19" goto :F_MIG_LIST
if "!CHOICE!"=="20" goto :F_MIG_UP
if "!CHOICE!"=="21" goto :F_MIG_SQUASH
if "!CHOICE!"=="22" goto :F_FUNC_NEW
if "!CHOICE!"=="23" goto :F_FUNC_SERVE
if "!CHOICE!"=="24" goto :F_FUNC_DEPLOY
if "!CHOICE!"=="25" goto :F_FUNC_LIST
if "!CHOICE!"=="26" goto :F_FUNC_DELETE
if "!CHOICE!"=="27" goto :F_PROJ_LIST
if "!CHOICE!"=="28" goto :F_ORG_LIST
if "!CHOICE!"=="29" goto :F_PROJ_KEYS
if "!CHOICE!"=="30" goto :F_SEC_LIST
if "!CHOICE!"=="31" goto :F_SEC_SET
if "!CHOICE!"=="32" goto :F_SEC_UNSET
if "!CHOICE!"=="33" goto :F_GEN_TYPES
if "!CHOICE!"=="34" goto :F_STORAGE_LS
if "!CHOICE!"=="35" goto :F_STORAGE_UP
if "!CHOICE!"=="36" goto :F_STORAGE_DOWN
if "!CHOICE!"=="37" goto :F_INSPECT
if "!CHOICE!"=="38" goto :F_SSO
if "!CHOICE!"=="39" goto :F_DOMAINS
if "!CHOICE!"=="40" goto :F_HELP
if "!CHOICE!"=="41" goto :F_CUSTOM

echo.
echo   [ERROR] Invalid choice. Please pick 0-41.
echo   [오류] 잘못된 입력입니다. 0-41 사이 번호를 입력하세요.
if not defined KIT_ONE pause
goto :MAIN_MENU

REM ============================================
REM   ACCOUNT
REM ============================================

:F_LOGIN
cls
echo.
echo ============================================
echo   Login to Supabase (로그인)
echo ============================================
echo.
echo   Press Enter and your browser opens. Then paste the verification code here.
echo   Enter 를 누르면 브라우저가 열립니다.
echo   브라우저에 나온 확인 코드를 복사해 이 창에 붙여 넣고 Enter 를 누르세요.
echo.
call supabase login
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_LOGOUT
cls
echo.
echo ============================================
echo   Logout from Supabase (로그아웃)
echo ============================================
echo.
set "CONFIRM="
if defined KIT_ONE set "CONFIRM=Y"
if not defined KIT_ONE set /p CONFIRM=Are you sure you want to logout? 로그아웃 할까요? (Y=예 / N=아니오):
if /i "!CONFIRM!" NEQ "Y" goto :MAIN_MENU
echo.
call supabase logout --yes
set "LOGOUT_RC=!ERRORLEVEL!"
set "KIT_RC=!LOGOUT_RC!"
set "TOKEN_FILE=%USERPROFILE%\.supabase\access-token"
if exist "!TOKEN_FILE!" del "!TOKEN_FILE!"
if not "!LOGOUT_RC!"=="0" goto :LOGOUT_UNSURE
echo   Access token removed. 토큰 삭제됨. [OK]
goto :LOGOUT_DONE

:LOGOUT_UNSURE
echo.
echo   [WARNING] LOGOUT NOT CONFIRMED. 로그아웃이 확인되지 않았습니다. 위 메시지를 확인해 주세요.
echo   이미 로그아웃 상태였을 수 있습니다. 로그인 정보가 남았다면
echo   윈도우 자격 증명 관리자에서 supabase 항목을 지워 주세요.
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:LOGOUT_NO_TOKEN
echo   No stored token found. Already logged out. (저장된 토큰 없음, 이미 로그아웃됨)

:LOGOUT_DONE
echo.
echo   You are now logged out. 로그아웃되었습니다.
echo   Pick 'Login' to sign back in. (다시 들어오려면 로그인을 누르세요)
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

REM ============================================
REM   VERSION
REM ============================================

:F_VERSION
cls
echo.
echo ============================================
echo   Supabase CLI Version (버전 보기)
echo ============================================
echo.
call supabase --version
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_UPDATE
cls
echo.
echo ============================================
echo   Update Supabase CLI (업데이트)
echo ============================================
echo.
echo   Current version (현재 버전):
set "OLD_VER=unknown"
for /f "tokens=*" %%v in ('supabase --version 2^>nul') do set "OLD_VER=%%v"
echo   !OLD_VER!
echo.
REM === Scoop returns exit code 0 even on errors, so check the real file and version ===
set "SCOOP_OK=0"
for /f "delims=" %%p in ('scoop prefix supabase 2^>nul') do if exist "%%p\supabase.exe" set "SCOOP_OK=1"
if "!SCOOP_OK!"=="0" goto :F_UPDATE_NOSCOOP
echo   Updating via Scoop... (스쿱으로 업데이트 중)
call scoop update supabase
set "KIT_RC=!ERRORLEVEL!"
echo.
set "NEW_VER=unknown"
for /f "tokens=*" %%v in ('supabase --version 2^>nul') do set "NEW_VER=%%v"
echo   New version (새 버전):
echo   !NEW_VER!
echo.
if "!NEW_VER!"=="unknown" goto :F_UPDATE_SAME
if "!NEW_VER!"=="!OLD_VER!" goto :F_UPDATE_SAME
REM === Refresh cached version ===
set "SUPA_VER=!NEW_VER!"
echo   Update done. 업데이트 완료. [OK]
goto :F_UPDATE_END

:F_UPDATE_SAME
echo   [확인 필요] 버전이 바뀌지 않았습니다. (Version did not change)
echo   이미 최신 버전이거나, 업데이트에 실패한 것입니다.
echo   위에 표시된 Scoop 메시지를 확인하세요.
echo   Supabase 를 실행 중인 다른 창이 있으면 닫고 다시 시도하세요.
goto :F_UPDATE_END

:F_UPDATE_NOSCOOP
set "KIT_RC=1"
echo   [오류] Scoop 이 Supabase 설치를 찾지 못해 업데이트할 수 없습니다.
echo   [ERROR] Scoop cannot find a Supabase install, so it cannot update.
echo.
echo   확인할 것 (Check):
echo     1. 명령 창에서 scoop list 를 입력해 supabase 가 보이는지 확인
echo     2. 안 보이면 아래 파일의 root_path 값이 실제 Scoop 폴더인지 확인
echo        %USERPROFILE%\.config\scoop\config.json
echo     3. Scoop 으로 설치한 적이 없다면 INSTALL.bat 으로 설치

:F_UPDATE_END
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_SERVICES
cls
echo.
echo ============================================
echo   All Supabase Service Versions (전체 서비스 버전)
echo ============================================
echo.
call supabase services
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

REM ============================================
REM   PROJECT SETUP
REM ============================================

:F_INIT
cls
echo.
echo ============================================
echo   Init (이 폴더 준비하기)
echo ============================================
echo.
echo   Creates a 'supabase' folder here with config files.
echo   이 폴더에 supabase 폴더와 설정 파일을 만듭니다.
echo   Current folder (현재 폴더): !KIT_WORK!
echo.
set "CONFIRM="
set /p CONFIRM=Continue? 계속할까요? (Y=예 / N=아니오):
if /i "!CONFIRM!" NEQ "Y" goto :MAIN_MENU
echo.
call supabase init
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_LINK
cls
echo.
echo ============================================
echo   Link to Remote Project (온라인 프로젝트 연결)
echo ============================================
echo.
echo   You need your Project ID (Reference ID).
echo   프로젝트 ID(Reference ID)가 필요합니다.
echo   Find it (찾는 곳): Dashboard ^> Settings ^> General
echo.
set "PROJECT_ID="
if defined KIT_REF set "PROJECT_ID=!KIT_REF!"
if not defined KIT_REF set /p PROJECT_ID=Enter Project ID (프로젝트 ID 입력):
if "!PROJECT_ID!"=="" (
    echo   [ERROR] Project ID cannot be empty. ^(ID 가 비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
echo.
set "PROJECT_ID=!PROJECT_ID:"=!"
if defined SUPA_EXE ("!SUPA_EXE!" link --project-ref "!PROJECT_ID!") else (call supabase link --project-ref "!PROJECT_ID!")
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_BOOTSTRAP
cls
echo.
echo ============================================
echo   Bootstrap from Template (템플릿으로 시작)
echo ============================================
echo.
echo   Creates a new project from a starter template.
echo   준비된 템플릿으로 새 프로젝트를 만듭니다.
echo.
call supabase bootstrap
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

REM ============================================
REM   LOCAL DEVELOPMENT
REM ============================================

:F_START
cls
echo.
echo ============================================
echo   Start Local Supabase / Docker (로컬 시작)
echo ============================================
echo.
echo   Docker Desktop must be running! (Docker 가 켜져 있어야 합니다)
echo   Download (내려받기): https://docker.com/products/docker-desktop/
echo.
echo   First run takes a few minutes (downloading images).
echo   처음에는 큰 파일을 받느라 몇 분 걸립니다.
echo.
call supabase start
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_STOP
cls
echo.
echo ============================================
echo   Stop Local Supabase (로컬 중지)
echo ============================================
echo.
echo   1. Stop and keep data (중지하고 데이터 보관)
echo   2. Stop and delete all data (중지하고 데이터 모두 삭제) [주의]
echo   0. Go back (뒤로)
echo.
set "STOPCHOICE="
set /p STOPCHOICE=Pick / 선택 (0-2):
if "!STOPCHOICE!"=="0" goto :MAIN_MENU
if "!STOPCHOICE!"=="2" goto :F_STOP_CLEAN
call supabase stop
set "KIT_RC=!ERRORLEVEL!"
goto :F_STOP_DONE

:F_STOP_CLEAN
echo.
echo   WARNING: This deletes ALL local database data!
echo   경고: 로컬 데이터베이스의 모든 데이터를 삭제합니다! (되돌릴 수 없음)
set "CONFIRM="
set /p CONFIRM=Are you sure? 정말 삭제할까요? (Y=예 / N=아니오):
if /i "!CONFIRM!" NEQ "Y" goto :MAIN_MENU
echo.
call supabase stop --no-backup
set "KIT_RC=!ERRORLEVEL!"

:F_STOP_DONE
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_STATUS
cls
echo.
echo ============================================
echo   Local Supabase Status (로컬 상태 보기)
echo ============================================
echo.
call supabase status
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

REM ============================================
REM   DATABASE
REM ============================================

:F_DB_PULL
cls
echo.
echo ============================================
echo   DB Pull - Remote to Local (원격에서 가져오기)
echo ============================================
echo.
echo   Downloads schema changes from remote database
echo   and saves them as a new migration file.
echo   원격 DB 의 변경점을 받아 새 마이그레이션 파일로 저장합니다.
echo.
call supabase db pull !KIT_AT!
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_DB_PUSH
cls
echo.
echo ============================================
echo   DB Push - Local to Remote (원격에 반영)
echo ============================================
echo.
echo   Applies local migration files to remote database.
echo   로컬 변경을 실제 원격(운영) DB 에 반영합니다.
echo   [주의] 되돌릴 수 없습니다. 운영 데이터에 영향을 줍니다.
echo.
set "CONFIRM="
if defined KIT_CONFIRMED set "CONFIRM=Y"
if not defined KIT_CONFIRMED set /p CONFIRM=Continue? 계속할까요? (Y=예 / N=아니오):
if /i "!CONFIRM!" NEQ "Y" goto :MAIN_MENU
echo.
echo   [주의] This applies to your REAL ONLINE (remote) database and CANNOT be undone.
set "CONFIRM_PUSH="
if defined KIT_CONFIRMED set "CONFIRM_PUSH=YES"
if not defined KIT_CONFIRMED set /p CONFIRM_PUSH=Type YES in CAPITAL letters to proceed (or anything else to cancel): 
if not "!CONFIRM_PUSH!"=="YES" goto :MAIN_MENU
echo.
call supabase db push !KIT_AT!
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_DB_RESET
cls
echo.
echo ============================================
echo   DB Reset - Reset Local Database (로컬 초기화)
echo ============================================
echo.
echo   WARNING: Resets your LOCAL database!
echo   경고: 로컬 데이터베이스를 초기화합니다!
echo   All local data will be lost. (로컬 데이터가 모두 사라집니다)
echo   Remote database is NOT touched. (원격 DB 는 건드리지 않습니다)
echo.
set "CONFIRM="
if defined KIT_CONFIRMED set "CONFIRM=Y"
if not defined KIT_CONFIRMED set /p CONFIRM=Are you sure? 정말 초기화할까요? (Y=예 / N=아니오):
if /i "!CONFIRM!" NEQ "Y" goto :MAIN_MENU
echo.
call supabase db reset
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_DB_DIFF
cls
echo.
echo ============================================
echo   DB Diff - Show Changes (변경점 보기)
echo ============================================
echo.
echo   Shows what changed in local database.
echo   로컬 DB 에서 무엇이 바뀌었는지 보여줍니다.
echo   Enter a name to save as migration file.
echo   이름을 넣으면 마이그레이션 파일로 저장합니다.
echo.
set "DIFFNAME="
set /p DIFFNAME=Migration name (이름, 그냥 Enter 면 보기만):
if "!DIFFNAME!"=="" goto :F_DB_DIFF_VIEW
set "DIFFNAME=!DIFFNAME:"=!"
if defined SUPA_EXE ("!SUPA_EXE!" db diff -f "!DIFFNAME!") else (call supabase db diff -f "!DIFFNAME!")
set "KIT_RC=!ERRORLEVEL!"
goto :F_DB_DIFF_DONE

:F_DB_DIFF_VIEW
call supabase db diff
set "KIT_RC=!ERRORLEVEL!"

:F_DB_DIFF_DONE
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_DB_DUMP
cls
echo.
echo ============================================
echo   DB Dump - Export Remote Schema (스키마 내보내기)
echo ============================================
echo.
echo   1. Schema only (스키마만, default)
echo   2. Data only (데이터만)
echo   0. Go back (뒤로)
echo.
set "DUMPCHOICE="
set /p DUMPCHOICE=Pick / 선택 (0-2):
if "!DUMPCHOICE!"=="0" goto :MAIN_MENU
if "!DUMPCHOICE!"=="2" goto :F_DB_DUMP_DATA
call supabase db dump --remote
set "KIT_RC=!ERRORLEVEL!"
goto :F_DB_DUMP_DONE

:F_DB_DUMP_DATA
call supabase db dump --data-only --remote
set "KIT_RC=!ERRORLEVEL!"

:F_DB_DUMP_DONE
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_DB_LINT
cls
echo.
echo ============================================
echo   DB Lint - Check for Issues (문제 점검)
echo ============================================
echo.
call supabase db lint
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

REM ============================================
REM   MIGRATIONS
REM ============================================

:F_MIG_NEW
cls
echo.
echo ============================================
echo   Create New Migration (새 마이그레이션 만들기)
echo ============================================
echo.
set "MIGNAME="
set /p MIGNAME=Enter migration name / 이름 입력 (e.g. add_users_table):
if "!MIGNAME!"=="" (
    echo   [ERROR] Name cannot be empty. ^(이름이 비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
echo.
set "MIGNAME=!MIGNAME:"=!"
if defined SUPA_EXE ("!SUPA_EXE!" migration new "!MIGNAME!") else (call supabase migration new "!MIGNAME!")
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_MIG_LIST
cls
echo.
echo ============================================
echo   List All Migrations (마이그레이션 목록)
echo ============================================
echo.
call supabase migration list --remote
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_MIG_UP
cls
echo.
echo ============================================
echo   Apply to local DB (내 컴퓨터 DB에 새 변경 적용)
echo ============================================
echo.
call supabase migration up
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_MIG_SQUASH
cls
echo.
echo ============================================
echo   Squash Migrations (마이그레이션 합치기)
echo ============================================
echo.
echo   Combines multiple migration files into one.
echo   여러 마이그레이션 파일을 하나로 합칩니다.
echo.
echo   [주의] 합치면 이전 마이그레이션 파일은 지워지고 하나만 남습니다.
set "CONFIRM="
if defined KIT_CONFIRMED set "CONFIRM=Y"
if not defined KIT_CONFIRMED set /p CONFIRM=합칠까요? Squash now? (Y=예 / N=아니오): 
if /i "!CONFIRM!" NEQ "Y" goto :MAIN_MENU
echo.
call supabase migration squash
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

REM ============================================
REM   EDGE FUNCTIONS
REM ============================================

:F_FUNC_NEW
cls
echo.
echo ============================================
echo   Create New Edge Function (새 함수 만들기)
echo ============================================
echo.
set "FUNCNAME="
set /p FUNCNAME=Enter function name / 함수 이름 입력:
if "!FUNCNAME!"=="" (
    echo   [ERROR] Name cannot be empty. ^(이름이 비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
echo.
set "FUNCNAME=!FUNCNAME:"=!"
if defined SUPA_EXE ("!SUPA_EXE!" functions new "!FUNCNAME!") else (call supabase functions new "!FUNCNAME!")
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_FUNC_SERVE
cls
echo.
echo ============================================
echo   Serve Functions Locally (로컬에서 함수 실행)
echo ============================================
echo.
echo   Starts a local server for edge functions.
echo   엣지 함수를 위한 로컬 서버를 띄웁니다.
echo   Press Ctrl+C to stop. (멈추려면 Ctrl+C)
echo.
call supabase functions serve
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_FUNC_DEPLOY
cls
echo.
echo ============================================
echo   Deploy Edge Function (함수 배포)
echo ============================================
echo.
echo   1. Deploy ALL functions (전체 배포)
echo   2. Deploy ONE function (하나만 배포)
echo   0. Go back (뒤로)
echo.
set "DEPCHOICE="
set /p DEPCHOICE=Pick / 선택 (0-2):
if "!DEPCHOICE!"=="0" goto :MAIN_MENU
if "!DEPCHOICE!"=="2" goto :F_FUNC_DEPLOY_ONE
call supabase functions deploy !KIT_ON!
set "KIT_RC=!ERRORLEVEL!"
goto :F_FUNC_DEPLOY_DONE

:F_FUNC_DEPLOY_ONE
set "DEPNAME="
set /p DEPNAME=Enter function name / 함수 이름 입력:
if "!DEPNAME!"=="" (
    echo   [ERROR] Name cannot be empty. ^(이름이 비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
set "DEPNAME=!DEPNAME:"=!"
if defined SUPA_EXE ("!SUPA_EXE!" functions deploy "!DEPNAME!" !KIT_ON!) else (call supabase functions deploy "!DEPNAME!" !KIT_ON!)
set "KIT_RC=!ERRORLEVEL!"

:F_FUNC_DEPLOY_DONE
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_FUNC_LIST
cls
echo.
echo ============================================
echo   List All Edge Functions (함수 목록)
echo ============================================
echo.
call supabase functions list
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_FUNC_DELETE
cls
echo.
echo ============================================
echo   Delete Edge Function (함수 삭제)
echo ============================================
echo.
set "DELFUNC="
set /p DELFUNC=Enter function name to delete / 삭제할 함수 이름:
if "!DELFUNC!"=="" (
    echo   [ERROR] Name cannot be empty. ^(이름이 비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
echo.
echo   WARNING: This deletes the function from remote!
echo   경고: 원격(운영)에서 함수를 삭제합니다! (되돌릴 수 없음)
set "CONFIRM="
if defined KIT_CONFIRMED set "CONFIRM=Y"
if not defined KIT_CONFIRMED set /p CONFIRM=Are you sure? 정말 삭제할까요? (Y=예 / N=아니오):
if /i "!CONFIRM!" NEQ "Y" goto :MAIN_MENU
echo.
set "DELFUNC=!DELFUNC:"=!"
if defined SUPA_EXE ("!SUPA_EXE!" functions delete "!DELFUNC!" !KIT_ON!) else (call supabase functions delete "!DELFUNC!" !KIT_ON!)
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

REM ============================================
REM   PROJECTS AND ORGS
REM ============================================

:F_PROJ_LIST
cls
echo.
echo ============================================
echo   List All Projects (프로젝트 목록)
echo ============================================
echo.
call supabase projects list
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_ORG_LIST
cls
echo.
echo ============================================
echo   List All Organizations (조직 목록)
echo ============================================
echo.
call supabase orgs list
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_PROJ_KEYS
cls
echo.
echo ============================================
echo   Show Project API Keys (API 키 보기)
echo ============================================
echo.
echo   [주의] API 키는 비밀값입니다. 화면 공유 시 가리세요.
echo.
set "PROJID="
set /p PROJID=Enter Project ID (프로젝트 ID 입력):
if "!PROJID!"=="" (
    echo   [ERROR] Project ID cannot be empty. ^(ID 가 비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
echo.
set "PROJID=!PROJID:"=!"
if defined SUPA_EXE ("!SUPA_EXE!" projects api-keys "--remote=!PROJID!") else (call supabase projects api-keys "--remote=!PROJID!")
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

REM ============================================
REM   SECRETS
REM ============================================

:F_SEC_LIST
cls
echo.
echo ============================================
echo   List All Secrets (비밀값 목록)
echo ============================================
echo.
call supabase secrets list
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_SEC_SET
cls
echo.
echo ============================================
echo   Set a Secret (비밀값 설정)
echo ============================================
echo.
echo   Format (형식): SECRET_NAME=secret_value
echo.
set "SECPAIR="
set /p SECPAIR=Enter NAME=VALUE (이름=값 입력):
if "!SECPAIR!"=="" (
    echo   [ERROR] Cannot be empty. ^(비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
echo.
if not "!SECPAIR:~1020,1!"=="" (
    echo   [ERROR] TOO LONG. 입력이 너무 길어 잘릴 수 있어 저장하지 않았습니다.
    echo   Supabase 사이트의 Edge Functions ^> Secrets 에서 설정해 주세요.
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
set "SECARG=!SECPAIR:\"=\\"!"
set "SECARG=!SECARG:"=\"!"
set "SECTAIL=!SECPAIR!"
:SEC_TAIL
if not "!SECTAIL:~-1!"=="\" goto :SEC_SEND
set "SECARG=!SECARG!\"
set "SECTAIL=!SECTAIL:~0,-1!"
goto :SEC_TAIL
:SEC_SEND
if defined SUPA_EXE ("!SUPA_EXE!" secrets set "!SECARG!" !KIT_ON!) else (call supabase secrets set "!SECARG!" !KIT_ON!)
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_SEC_UNSET
cls
echo.
echo ============================================
echo   Remove a Secret (비밀값 삭제)
echo ============================================
echo.
set "SECNAME="
set /p SECNAME=Enter secret name to remove / 삭제할 이름:
if "!SECNAME!"=="" (
    echo   [ERROR] Cannot be empty. ^(비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
echo.
set "SECNAME=!SECNAME:"=!"
if defined SUPA_EXE ("!SUPA_EXE!" secrets unset "!SECNAME!" !KIT_ON!) else (call supabase secrets unset "!SECNAME!" !KIT_ON!)
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

REM ============================================
REM   CODE GENERATION
REM ============================================

:F_GEN_TYPES
cls
echo.
echo ============================================
echo   Generate TypeScript Types (타입 생성)
echo ============================================
echo.
echo   1. From local database (로컬 DB 에서)
echo   2. From remote database (원격 DB 에서, needs Project ID)
echo   0. Go back (뒤로)
echo.
set "GENCHOICE="
set /p GENCHOICE=Pick / 선택 (0-2):
if "!GENCHOICE!"=="0" goto :MAIN_MENU
if "!GENCHOICE!"=="2" goto :F_GEN_TYPES_REMOTE
call supabase gen types typescript
set "KIT_RC=!ERRORLEVEL!"
goto :F_GEN_TYPES_DONE

:F_GEN_TYPES_REMOTE
set "GENID="
set /p GENID=Enter Project ID (프로젝트 ID 입력):
if "!GENID!"=="" (
    echo   [ERROR] Project ID cannot be empty. ^(ID 가 비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
set "GENID=!GENID:"=!"
if defined SUPA_EXE ("!SUPA_EXE!" gen types typescript "--remote=!GENID!") else (call supabase gen types typescript "--remote=!GENID!")
set "KIT_RC=!ERRORLEVEL!"

:F_GEN_TYPES_DONE
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

REM ============================================
REM   STORAGE
REM ============================================

:F_STORAGE_LS
cls
echo.
echo ============================================
echo   List Storage Objects (저장소 목록)
echo ============================================
echo.
echo   Format (형식): ss:///bucket-name/path
echo.
set "LSPATH="
set /p LSPATH=Enter path / 경로 입력 (e.g. ss:///my-bucket):
if "!LSPATH!"=="" (
    echo   [ERROR] Path cannot be empty. ^(경로가 비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
echo.
set "LSPATH=!LSPATH:"=!"
if defined SUPA_EXE ("!SUPA_EXE!" storage ls "!LSPATH!" --remote --experimental) else (call supabase storage ls "!LSPATH!" --remote --experimental)
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_STORAGE_UP
cls
echo.
echo ============================================
echo   Upload to Storage (저장소 업로드)
echo ============================================
echo.
set "SRCFILE="
set /p SRCFILE=Enter local file path / 올릴 파일 경로:
if "!SRCFILE!"=="" (
    echo   [ERROR] Cannot be empty. ^(비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
set "DESTPATH="
set /p DESTPATH=Enter storage path (저장 위치, e.g. ss:///bucket/file.txt):
if "!DESTPATH!"=="" (
    echo   [ERROR] Cannot be empty. ^(비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
echo.
set "SRCFILE=!SRCFILE:"=!"
set "DESTPATH=!DESTPATH:"=!"
if defined SUPA_EXE ("!SUPA_EXE!" storage cp "!SRCFILE!" "!DESTPATH!" --remote --experimental) else (call supabase storage cp "!SRCFILE!" "!DESTPATH!" --remote --experimental)
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_STORAGE_DOWN
cls
echo.
echo ============================================
echo   Download from Storage (저장소 다운로드)
echo ============================================
echo.
set "REMOTEFILE="
set /p REMOTEFILE=Enter storage path (받을 위치, e.g. ss:///bucket/file.txt):
if "!REMOTEFILE!"=="" (
    echo   [ERROR] Cannot be empty. ^(비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
set "LOCALFILE="
set /p LOCALFILE=Enter local save path / 저장할 로컬 경로:
if "!LOCALFILE!"=="" (
    echo   [ERROR] Cannot be empty. ^(비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
echo.
set "REMOTEFILE=!REMOTEFILE:"=!"
set "LOCALFILE=!LOCALFILE:"=!"
if defined SUPA_EXE ("!SUPA_EXE!" storage cp "!REMOTEFILE!" "!LOCALFILE!" --remote --experimental) else (call supabase storage cp "!REMOTEFILE!" "!LOCALFILE!" --remote --experimental)
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

REM ============================================
REM   INSPECT
REM ============================================

:F_INSPECT
cls
echo.
echo ============================================
echo   Inspect DB Statistics Report (DB 통계 보고서)
echo ============================================
echo.
echo   Generates a report of all database statistics.
echo   데이터베이스 통계 보고서를 만듭니다.
echo   Includes: cache hit rate, index usage, table sizes,
echo   bloat, vacuum stats, and more.
echo   (캐시 적중률, 인덱스 사용, 테이블 크기 등 포함)
echo.
call supabase inspect report --remote
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

REM ============================================
REM   SSO / DOMAINS
REM ============================================

:F_SSO
cls
echo.
echo ============================================
echo   Manage SSO Providers (SSO 관리)
echo ============================================
echo.
echo   1. List SSO providers (목록 보기)
echo   2. Show SSO info for project (정보 보기)
echo   0. Go back (뒤로)
echo.
set "SSOCHOICE="
set /p SSOCHOICE=Pick / 선택 (0-2):
if "!SSOCHOICE!"=="0" goto :MAIN_MENU
if "!SSOCHOICE!"=="2" goto :F_SSO_INFO
call supabase sso list
set "KIT_RC=!ERRORLEVEL!"
goto :F_SSO_DONE

:F_SSO_INFO
call supabase sso info
set "KIT_RC=!ERRORLEVEL!"

:F_SSO_DONE
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_DOMAINS
cls
echo.
echo ============================================
echo   Manage Custom Domains (사용자 도메인 관리)
echo ============================================
echo.
echo   1. Get current custom domain config (현재 설정 보기)
echo   2. Create custom domain (도메인 만들기)
echo   3. Activate custom domain (도메인 활성화)
echo   0. Go back (뒤로)
echo.
set "DOMCHOICE="
set /p DOMCHOICE=Pick / 선택 (0-3):
if "!DOMCHOICE!"=="0" goto :MAIN_MENU
if "!DOMCHOICE!"=="2" goto :F_DOM_CREATE
if "!DOMCHOICE!"=="3" goto :F_DOM_ACTIVATE
call supabase domains get !KIT_ON!
set "KIT_RC=!ERRORLEVEL!"
goto :F_DOM_DONE

:F_DOM_CREATE
set "DOMNAME="
set /p DOMNAME=Enter custom domain / 도메인 입력:
if "!DOMNAME!"=="" (
    echo   [ERROR] Cannot be empty. ^(비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
set "DOMNAME=!DOMNAME:"=!"
    if defined SUPA_EXE ("!SUPA_EXE!" domains create --custom-hostname "!DOMNAME!" !KIT_ON!) else (call supabase domains create --custom-hostname "!DOMNAME!" !KIT_ON!)
set "KIT_RC=!ERRORLEVEL!"
goto :F_DOM_DONE

:F_DOM_ACTIVATE
call supabase domains activate !KIT_ON!
set "KIT_RC=!ERRORLEVEL!"

:F_DOM_DONE
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

REM ============================================
REM   OTHER
REM ============================================

:F_HELP
cls
echo.
echo ============================================
echo   Supabase CLI - Full Help (전체 도움말)
echo ============================================
echo.
call supabase --help
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU

:F_CUSTOM
cls
echo.
echo ============================================
echo   직접 명령 입력 (Run Custom Supabase Command)
echo ============================================
echo.
echo   Type any supabase command arguments.
echo   supabase 뒤에 올 명령을 직접 입력합니다.
echo   [3.x] db, storage 명령은 기본이 로컬입니다. 온라인에 실행하려면 --remote 를 붙이세요.
echo   Example (예): db diff -f my_change
echo   Example (예): functions serve --no-verify-jwt
echo   Example (예): inspect db bloat
echo.
set "CUSTOMCMD="
set /p CUSTOMCMD=supabase
if "!CUSTOMCMD!"=="" (
    echo   [ERROR] Command cannot be empty. ^(명령이 비어 있습니다^)
    if not defined KIT_ONE pause
    goto :MAIN_MENU
)
echo.
REM No pipe here: piping the typed text would run whatever follows '&' before asking.
set "KIT_RISKY="
for %%w in (delete reset unlink destroy push deploy unset remove squash repair no-backup truncate activate) do if not "!CUSTOMCMD:%%w=!"=="!CUSTOMCMD!" set "KIT_RISKY=1"
set "KIT_PAD= !CUSTOMCMD! "
for %%w in (rm down drop query) do if not "!KIT_PAD: %%w =!"=="!KIT_PAD!" set "KIT_RISKY=1"
if not "!KIT_PAD:secrets set =!"=="!KIT_PAD!" set "KIT_RISKY=1"
if not defined KIT_RISKY goto :CUSTOM_RUN
echo   [주의] 되돌릴 수 없는 명령일 수 있습니다 (delete / reset / push / deploy 등).
echo   [DANGER] This command may be irreversible.
set "OKGO="
set /p OKGO=정말 실행할까요? Really run? (Y / N):
if /i not "!OKGO!"=="Y" goto :MAIN_MENU
:CUSTOM_RUN
if defined SUPA_EXE ("!SUPA_EXE!" !CUSTOMCMD!) else (call supabase !CUSTOMCMD!)
set "KIT_RC=!ERRORLEVEL!"
echo.
if not defined KIT_ONE pause
goto :MAIN_MENU
:KIT_ONE_DONE
echo.
if not defined KIT_RC goto :KIT_ONE_NOTHING
if not "!KIT_RC!"=="0" goto :KIT_ONE_FAILED
echo   끝났어요. 결과를 확인한 뒤 이 창은 닫아도 됩니다.
exit /b 0
:KIT_ONE_FAILED
echo   실패했어요. 위에 나온 메시지를 확인해 주세요. 확인한 뒤 이 창은 닫아도 됩니다.
echo   (영어 질문에 No 로 답해 취소했다면 바뀐 것은 없어요.)
exit /b 0
:KIT_ONE_NOTHING
echo   실행하지 않고 끝냈어요. 바뀐 것은 없어요. 이 창은 닫아도 됩니다.
exit /b 0

:EXIT_APP
echo.
echo   Goodbye! Happy coding with Supabase!
echo   안녕히 가세요! 좋은 하루 되세요.
echo.
if not defined KIT_ONE pause
exit /b 0
