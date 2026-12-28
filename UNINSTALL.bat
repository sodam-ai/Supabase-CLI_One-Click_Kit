@echo off
rem A same-named file lying next to the kit must never run in place of a real tool.
set "NoDefaultCurrentDirectoryInExePath=1"
chcp 949 >nul
if /i "%~1"=="--classic" goto :KIT_CLASSIC_RUN
if defined KIT_CLASSIC goto :KIT_CLASSIC_RUN
if defined KIT_FROM_START goto :KIT_CLASSIC_RUN
if not exist "%~dp0lib\dash_launch.ps1" goto :KIT_CLASSIC_RUN
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0lib\dash_launch.ps1" -Screen uninstall
if not errorlevel 1 exit /b 0
:KIT_CLASSIC_RUN
set "KIT_CLASSIC=1"
REM 폴더 이름에 ! 가 있어도 깨지지 않게, 지연 확장을 켜기 전에 키트 폴더를 잡습니다.
setlocal DisableDelayedExpansion
set "SCRIPT_DIR=%~dp0"
set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
cd /d "%SCRIPT_DIR%"
setlocal EnableDelayedExpansion
title Supabase CLI - Safe Uninstaller (안전 제거)

REM ============================================
REM   Supabase CLI - Safe Uninstaller v2
REM   Removes only Supabase CLI safely
REM ============================================

REM === 내 작업 폴더: 따로 골랐으면 그 프로젝트의 로컬 DB를 대상으로 합니다 ===
set "KIT_PICKED="
set "KIT_WORK_FILE=%LOCALAPPDATA%\SoDamSupabaseKit\workdir.txt"
if exist "!KIT_WORK_FILE!" set /p KIT_PICKED=<"!KIT_WORK_FILE!"
if not defined KIT_PICKED goto :KIT_WORK_READY
if exist "!KIT_PICKED!\" goto :KIT_WORK_ENTER
echo.
echo   [멈춤] 고른 작업 폴더를 찾을 수 없습니다: !KIT_PICKED!
echo   그 폴더의 로컬 DB를 확인할 수 없어 아무것도 지우지 않았습니다. 폴더를 제자리에
echo   두거나 '시작하기.bat' 창에서 작업 폴더를 다시 고른 뒤 실행해 주세요.
if not defined KIT_GUI pause
exit /b 1

:KIT_WORK_ENTER
REM 작업 폴더에 같은 이름의 파일(supabase.bat 등)이 있어도 그것을 실행하지 않습니다.
set "NoDefaultCurrentDirectoryInExePath=1"
cd /d "!KIT_PICKED!"
set "SUPABASE_WORKDIR=!KIT_PICKED!"

:KIT_WORK_READY

if not defined KIT_FROM_START (
    echo.
    echo   [TIP] 보통은 '시작하기.bat' 에서 8번 '제거' 를 누르는 게 더 쉽습니다.
)

echo.
echo ============================================
echo   Supabase CLI - Safe Uninstaller
echo   안전 제거 프로그램
echo ============================================
echo.
echo   This will REMOVE (지웁니다):
echo     - Supabase CLI (Scoop package / 스쿱 패키지)
echo     - Supabase Scoop bucket (저장소)
echo     - Supabase config folder (설정 폴더 ~/.supabase)
echo     - npx cache for supabase (npx 캐시, optional)
set "KIT_DATA_GOES=1"
if defined KIT_GUI if not "%KIT_UN_DATA%"=="1" set "KIT_DATA_GOES="
if defined KIT_DATA_GOES echo     - Local DB data of the project in this folder (이 폴더 프로젝트의 로컬 DB 데이터)
if defined KIT_DATA_GOES if defined KIT_PICKED echo       Folder (작업 폴더): !KIT_PICKED!
echo.
echo   This will NOT remove (지우지 않습니다):
echo     - Scoop itself (스쿱 본체)
echo     - Git
echo     - Docker Desktop
echo     - Your project files (내 프로젝트 파일)
echo.

set "CONFIRM="
if defined KIT_GUI set "CONFIRM=Y"
if not defined KIT_GUI set /p CONFIRM=Do you want to uninstall Supabase CLI? 제거할까요? (Y=예 / N=아니오):
if /i "!CONFIRM!" NEQ "Y" (
    echo.
    echo   Uninstall cancelled. 제거를 취소했습니다.
    if not defined KIT_GUI pause
    exit /b 0
)

echo.
echo ============================================
echo   Starting safe removal... (안전하게 제거를 시작합니다)
echo ============================================
echo.

REM === Step 1: Stop running containers ===
echo [Step 1/5] Stopping local containers (if running)... (로컬 컨테이너 중지 중)
set "STOP_ARGS=--no-backup"
if defined KIT_GUI if not "%KIT_UN_DATA%"=="1" set "STOP_ARGS="
where supabase >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    call supabase stop !STOP_ARGS! 2>nul
    if errorlevel 1 if defined KIT_GUI if "%KIT_UN_DATA%"=="1" goto :KIT_DATA_FAILED
    echo   Containers stopped. 컨테이너 중지됨. [OK]
) else (
    echo   Supabase CLI not found. Skipping. 없어서 건너뜀. [SKIP]
    if defined KIT_GUI if "%KIT_UN_DATA%"=="1" echo   [KIT:DATA_SKIPPED] CLI가 없어 로컬 DB 데이터는 지우지 못했습니다.
)
echo.

REM === window only: log out before the CLI is removed ===
if not defined KIT_GUI goto :KIT_AFTER_LOGOUT
if not "%KIT_UN_CONFIG%"=="1" goto :KIT_AFTER_LOGOUT
where supabase >nul 2>&1
if errorlevel 1 goto :KIT_AFTER_LOGOUT
call supabase logout --yes 2>nul
if errorlevel 1 echo   [KIT:LOGOUT_FAILED] 로그아웃하지 못했습니다. 로그인 정보가 남아 있을 수 있습니다.
:KIT_AFTER_LOGOUT
cd /d "!SCRIPT_DIR!"
REM === Step 2: Uninstall via Scoop ===
echo [Step 2/5] Removing Supabase CLI via Scoop... (스쿱으로 Supabase 제거 중)
where scoop >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    call scoop uninstall supabase 2>nul
    echo   Supabase CLI removed. Supabase 제거됨. [OK]
    echo.
    echo   Removing Supabase Scoop bucket... ^(저장소 제거 중^)
    call scoop bucket rm supabase 2>nul
    echo   Bucket removed. 저장소 제거됨. [OK]
) else (
    echo   Scoop not found. Skipping. 스쿱이 없어 건너뜀. [SKIP]
)
echo.

REM === Step 3: Remove config folder (goto-based to avoid set /p in parens) ===
echo [Step 3/5] Removing Supabase config folder... (설정 폴더 제거 중)
set "SUPA_CONFIG=%USERPROFILE%\.supabase"
if not exist "!SUPA_CONFIG!" goto :NO_CONFIG_FOLDER
echo   Found (발견): !SUPA_CONFIG!
set "DELCONF="
if defined KIT_GUI if "%KIT_UN_CONFIG%"=="1" set "DELCONF=Y"
if not defined KIT_GUI set /p DELCONF=Delete this folder and tokens? 이 폴더와 토큰을 지울까요? (Y=예 / N=아니오):
if /i "!DELCONF!" NEQ "Y" goto :SKIP_CONFIG_DEL
rmdir /s /q "!SUPA_CONFIG!"
if exist "!SUPA_CONFIG!" goto :CONFIG_DEL_FAILED
echo   Config folder deleted. 설정 폴더 삭제됨. [OK]
goto :CONFIG_DONE

:CONFIG_DEL_FAILED
echo   [WARNING] CONFIG NOT DELETED. 설정 폴더를 다 지우지 못했습니다. 로그인 정보가 남아 있을 수 있습니다.
echo   다른 창을 모두 닫고 이 폴더를 직접 지워 주세요: !SUPA_CONFIG!
if defined KIT_GUI echo   [KIT:CONFIG_LEFT]
goto :CONFIG_DONE

:SKIP_CONFIG_DEL
echo   Config folder kept. 설정 폴더 유지함. [SKIP]
goto :CONFIG_DONE

:NO_CONFIG_FOLDER
echo   No config folder found. 설정 폴더 없음. [SKIP]

:CONFIG_DONE
echo.

REM === Step 4: Check npm global install ===
echo [Step 4/5] Checking npm-based installs... (npm 설치 확인 중)
where npm >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('npm list -g supabase 2^>nul ^| findstr supabase') do (
        echo   Found npm global install. Removing... ^(npm 전역 설치 발견, 제거 중^)
        call npm uninstall -g supabase 2>nul
        echo   npm supabase removed. npm 제거됨. [OK]
    )
) else (
    echo   npm not found. Skipping. npm 없어 건너뜀. [SKIP]
)
echo.

REM === Step 5: Clean npx cache ===
echo [Step 5/5] Cleaning npx cache for supabase... (npx 캐시 정리 중)
set "NPX_CACHE=%LOCALAPPDATA%\npm-cache\_npx"
if not exist "!NPX_CACHE!" goto :NO_NPX_CACHE
echo   Found npx cache (발견): !NPX_CACHE!
set "DELNPX="
if defined KIT_GUI if "%KIT_UN_NPX%"=="1" set "DELNPX=Y"
if not defined KIT_GUI set /p DELNPX=Clean npx supabase cache? npx 캐시를 정리할까요? (Y=예 / N=아니오):
if /i "!DELNPX!" NEQ "Y" goto :SKIP_NPX_CACHE
REM === Search and delete supabase-related npx cache dirs ===
for /d %%d in ("!NPX_CACHE!\*") do (
    if exist "%%d\node_modules\supabase" (
        rmdir /s /q "%%d" 2>nul
    )
)
echo   npx cache cleaned. npx 캐시 정리됨. [OK]
goto :NPX_DONE

:SKIP_NPX_CACHE
echo   npx cache kept. npx 캐시 유지함. [SKIP]
goto :NPX_DONE

:NO_NPX_CACHE
echo   No npx cache found. npx 캐시 없음. [SKIP]

:NPX_DONE
echo.

REM === VERIFY ===
echo ============================================
echo   Checking removal... (제거 확인)
echo ============================================
where supabase >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo.
    echo   [WARNING] 'supabase' still found in PATH.
    echo   [경고] 'supabase' 가 아직 PATH 에 남아 있습니다.
    echo   Restart your terminal or check manually. ^(창을 새로 열거나 직접 확인하세요^)
) else (
    echo.
    echo   Supabase CLI removed successfully. 제거 완료. [OK]
)
echo.

echo ============================================
echo   UNINSTALL COMPLETE.  제거 완료.
echo ============================================
echo.
echo   Removed (지운 것):
echo     - Supabase CLI binary (실행 파일)
echo     - Supabase Scoop bucket (저장소)
echo     - Config folder (설정 폴더, if you chose Yes)
echo     - npx cache (if you chose Yes)
echo.
echo   NOT removed (안 지운 것):
echo     - Scoop, Git, Docker, your project files (내 프로젝트 파일)
echo.
echo   Docker images are kept. 도커 이미지는 남겨 둡니다.
echo     지우려면 Docker Desktop ^> Images 에서 이름에 supabase 가 들어간 것만 지우세요.
echo     (한꺼번에 지우는 명령은 다른 작업의 것까지 지우니 쓰지 마세요.)
echo.
if not defined KIT_GUI goto :KIT_END
where supabase >nul 2>&1
if not errorlevel 1 exit /b 2
:KIT_END
if not defined KIT_GUI pause
exit /b 0

:KIT_DATA_FAILED
echo.
echo   [KIT:DATA_FAILED] 로컬 DB 데이터를 지우지 못해 제거를 멈췄습니다. CLI와 설정은 그대로입니다.
echo   Docker Desktop 을 켠 뒤 다시 하거나, '로컬 DB 데이터 삭제' 를 빼고 제거하세요.
exit /b 3
