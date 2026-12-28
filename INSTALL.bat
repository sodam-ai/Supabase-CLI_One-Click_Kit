@echo off
rem A same-named file lying next to the kit must never run in place of a real tool.
set "NoDefaultCurrentDirectoryInExePath=1"
chcp 949 >nul
if /i "%~1"=="--classic" goto :KIT_CLASSIC_RUN
if defined KIT_CLASSIC goto :KIT_CLASSIC_RUN
if defined KIT_FROM_START goto :KIT_CLASSIC_RUN
if not exist "%~dp0lib\dash_launch.ps1" goto :KIT_CLASSIC_RUN
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0lib\dash_launch.ps1" -Screen install
if not errorlevel 1 exit /b 0
:KIT_CLASSIC_RUN
set "KIT_CLASSIC=1"
REM 폴더 이름에 ! 가 있어도 깨지지 않게, 지연 확장을 켜기 전에 키트 폴더를 잡습니다.
setlocal DisableDelayedExpansion
set "SCRIPT_DIR=%~dp0"
set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
cd /d "%SCRIPT_DIR%"
setlocal EnableDelayedExpansion
title Supabase CLI - One-Click Installer (원클릭 설치)

REM ============================================
REM   Supabase CLI - One-Click Installer v2
REM   Works on any Windows 10/11 computer
REM ============================================

echo.
echo ============================================
echo   Supabase CLI - One-Click Installer
echo   원클릭 설치 프로그램
echo ============================================
echo   Folder (폴더): !SCRIPT_DIR!
echo ============================================
echo.
echo   This will install (설치할 항목):
echo     - Scoop (package manager / 프로그램 설치 도우미, if missing)
echo     - Git (없으면 설치)
echo     - Supabase CLI (via Scoop / 스쿱으로 설치)
echo.

REM === Admin check (관리자 권한 감지: Scoop은 관리자에서 설치 거부) ===
net session >nul 2>&1
if %ERRORLEVEL% NEQ 0 goto :NOT_ADMIN
echo.
echo   [주의] 지금 '관리자 권한'으로 실행 중입니다.
echo   Scoop 설치 도우미는 관리자 권한에서 설치를 거부할 수 있습니다.
echo   권장: 이 창을 닫고, 오른쪽 클릭 없이 그냥 더블클릭으로 실행하세요.
echo.
set "ADMINGO="
if defined KIT_GUI if "%KIT_GUI_ADMIN_OK%"=="1" set "ADMINGO=Y"
if not defined KIT_GUI set /p ADMINGO=그래도 계속할까요? Continue anyway? (Y / N):
if /i not "!ADMINGO!"=="Y" exit /b 1
:NOT_ADMIN
echo.

REM === STEP 1: Scoop ===
echo [Step 1/5] Checking if Scoop is installed... (스쿱 설치 확인 중)
where scoop >nul 2>&1
if %ERRORLEVEL% NEQ 0 goto :INSTALL_SCOOP
echo   Scoop found. 스쿱이 이미 있습니다. [OK]
goto :SCOOP_READY

:INSTALL_SCOOP
echo   Scoop is NOT installed. 스쿱이 아직 없습니다.
echo.
echo   Scoop is a safe package manager for Windows.
echo   스쿱은 관리자 권한 없이 쓰는 안전한 설치 도우미입니다.
echo   Website (웹사이트): https://scoop.sh
echo.
set "CONFIRM="
if defined KIT_GUI set "CONFIRM=Y"
if not defined KIT_GUI set /p CONFIRM=Install Scoop now? 지금 스쿱을 설치할까요? (Y=예 / N=아니오):
if /i "!CONFIRM!" NEQ "Y" (
    echo.
    echo   Cancelled. 취소했습니다. Scoop is needed to install Supabase CLI.
    echo   Install manually ^(직접 설치^): https://scoop.sh
    if not defined KIT_GUI pause
    exit /b 1
)
echo.
echo   Installing Scoop... Please wait... (스쿱 설치 중... 잠시만 기다리세요)
set "PS_TEMP=%TEMP%\install_scoop_temp.ps1"
(echo [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
echo Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
echo Invoke-RestMethod -Uri https://get.scoop.sh ^| Invoke-Expression
) > "%PS_TEMP%"
powershell -ExecutionPolicy Bypass -File "%PS_TEMP%"
if exist "%PS_TEMP%" del "%PS_TEMP%"

REM === Refresh PATH ===
set "SCOOP_HOME=%USERPROFILE%\scoop"
if exist "%SCOOP_HOME%\shims\scoop.cmd" set "PATH=%SCOOP_HOME%\shims;%PATH%"

where scoop >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo   [ERROR] Scoop install may need a terminal restart.
    echo   [오류] 설치 후 창을 새로 열어야 할 수 있습니다.
    echo   Close this window, open a new one, run INSTALL.bat again.
    echo   이 창을 닫고 새 창에서 INSTALL.bat 을 다시 실행하세요.
    if not defined KIT_GUI pause
    exit /b 1
)
echo   Scoop installed. 스쿱 설치 완료. [OK]

:SCOOP_READY
echo.

REM === STEP 2: Git ===
echo [Step 2/5] Checking if Git is installed... (Git 설치 확인 중)
where git >nul 2>&1
if %ERRORLEVEL% EQU 0 goto :GIT_READY
echo   Git not found. Installing via Scoop... (Git 이 없어 스쿱으로 설치합니다)
call scoop install git
if !ERRORLEVEL! NEQ 0 (
    echo   [ERROR] Git install failed. ^(Git 설치 실패^)
    if not defined KIT_GUI pause
    exit /b 1
)
:GIT_READY
echo   Git ready. Git 준비됨. [OK]
echo.

REM === STEP 3: Update Scoop ===
echo [Step 3/5] Updating Scoop to latest... (스쿱 최신 업데이트 중)
call scoop update
echo   Scoop updated. 스쿱 업데이트 완료. [OK]
echo.

REM === STEP 4: Add Supabase bucket ===
echo [Step 4/5] Adding Supabase bucket to Scoop... (Supabase 저장소 추가 중)
call scoop bucket add supabase https://github.com/supabase/scoop-bucket.git 2>nul
echo   Supabase bucket added. 저장소 추가됨. [OK]
echo.

REM === STEP 5: Install Supabase CLI ===
echo [Step 5/5] Installing Supabase CLI... (Supabase CLI 설치 중)
call scoop install supabase
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo   [ERROR] Supabase CLI install failed. ^(설치 실패^)
    echo   Try ^(다시 시도^): scoop update ^&^& scoop install supabase
    if not defined KIT_GUI pause
    exit /b 1
)
echo.

REM === VERIFY ===
echo ============================================
echo   Checking installed version... (설치된 버전 확인)
echo ============================================
echo.
if exist "%USERPROFILE%\scoop\shims" set "PATH=%USERPROFILE%\scoop\shims;%PATH%"
where supabase >nul 2>&1
if %ERRORLEVEL% NEQ 0 goto :VERIFY_FAIL
call supabase --version
echo.
echo ============================================
echo   INSTALL COMPLETE.  설치 성공.
echo ============================================
echo.
if defined KIT_GUI exit /b 0
echo   다음 순서로 쓰세요:
echo     1. 이 창은 닫아도 됩니다.
echo     2. '시작하기.bat' 를 더블클릭하세요.
echo        화면이 다음에 누를 번호를 알려줍니다.
echo.
echo   로컬 개발(supabase start)에는 Docker 가 필요합니다:
echo   https://www.docker.com/products/docker-desktop/
echo.
if not defined KIT_GUI pause
exit /b 0

:VERIFY_FAIL
echo.
echo   [문제] 설치는 끝났지만 'supabase' 명령을 아직 찾지 못했습니다.
echo.
echo   아래를 위에서부터 차례대로 해보세요:
echo     1. 이 창을 닫고 '시작하기.bat' 를 다시 더블클릭하세요. 대부분 이걸로 해결됩니다.
echo     2. '관리자 권한'으로 실행하지 마세요. Scoop 은 관리자에서 설치를 거부합니다.
echo     3. 인터넷 연결을 확인하세요. Scoop 과 GitHub 에 접속해야 합니다.
echo     4. 급하면 Node.js 가 있을 때: npx supabase --help 로도 쓸 수 있습니다.
echo.
if not defined KIT_GUI pause
exit /b 1
