@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
title Supabase CLI - Safe Uninstaller

REM ============================================
REM   Supabase CLI - Safe Uninstaller v2
REM   Removes only Supabase CLI safely
REM ============================================

set "SCRIPT_DIR=%~dp0"
set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
cd /d "%SCRIPT_DIR%"

echo.
echo ============================================
echo   Supabase CLI - Safe Uninstaller
echo ============================================
echo.
echo   This will REMOVE:
echo     - Supabase CLI (Scoop package)
echo     - Supabase Scoop bucket
echo     - Supabase config folder (~/.supabase)
echo     - npx cache for supabase (optional)
echo.
echo   This will NOT remove:
echo     - Scoop itself
echo     - Git
echo     - Docker Desktop
echo     - Your project files
echo.

set "CONFIRM="
set /p CONFIRM=Do you want to uninstall Supabase CLI? (Y/N): 
if /i "!CONFIRM!" NEQ "Y" (
    echo.
    echo   Uninstall cancelled.
    pause
    exit /b 0
)

echo.
echo ============================================
echo   Starting safe removal...
echo ============================================
echo.

REM === Step 1: Stop running containers ===
echo [Step 1/5] Stopping local containers (if running)...
where supabase >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    call supabase stop --no-backup 2>nul
    echo   Containers stopped. [OK]
) else (
    echo   Supabase CLI not found. Skipping. [SKIP]
)
echo.

REM === Step 2: Uninstall via Scoop ===
echo [Step 2/5] Removing Supabase CLI via Scoop...
where scoop >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    call scoop uninstall supabase 2>nul
    echo   Supabase CLI removed. [OK]
    echo.
    echo   Removing Supabase Scoop bucket...
    call scoop bucket rm supabase 2>nul
    echo   Bucket removed. [OK]
) else (
    echo   Scoop not found. Skipping. [SKIP]
)
echo.

REM === Step 3: Remove config folder (goto-based to avoid set /p in parens) ===
echo [Step 3/5] Removing Supabase config folder...
set "SUPA_CONFIG=%USERPROFILE%\.supabase"
if not exist "!SUPA_CONFIG!" goto :NO_CONFIG_FOLDER
echo   Found: !SUPA_CONFIG!
set "DELCONF="
set /p DELCONF=Delete this folder and tokens? (Y/N): 
if /i "!DELCONF!" NEQ "Y" goto :SKIP_CONFIG_DEL
rmdir /s /q "!SUPA_CONFIG!"
echo   Config folder deleted. [OK]
goto :CONFIG_DONE

:SKIP_CONFIG_DEL
echo   Config folder kept. [SKIP]
goto :CONFIG_DONE

:NO_CONFIG_FOLDER
echo   No config folder found. [SKIP]

:CONFIG_DONE
echo.

REM === Step 4: Check npm global install ===
echo [Step 4/5] Checking npm-based installs...
where npm >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('npm list -g supabase 2^>nul ^| findstr supabase') do (
        echo   Found npm global install. Removing...
        call npm uninstall -g supabase 2>nul
        echo   npm supabase removed. [OK]
    )
) else (
    echo   npm not found. Skipping. [SKIP]
)
echo.

REM === Step 5: Clean npx cache ===
echo [Step 5/5] Cleaning npx cache for supabase...
set "NPX_CACHE=%LOCALAPPDATA%\npm-cache\_npx"
if not exist "!NPX_CACHE!" goto :NO_NPX_CACHE
echo   Found npx cache: !NPX_CACHE!
set "DELNPX="
set /p DELNPX=Clean npx supabase cache? (Y/N): 
if /i "!DELNPX!" NEQ "Y" goto :SKIP_NPX_CACHE
REM === Search and delete supabase-related npx cache dirs ===
for /d %%d in ("!NPX_CACHE!\*") do (
    if exist "%%d\node_modules\supabase" (
        rmdir /s /q "%%d" 2>nul
    )
)
echo   npx cache cleaned. [OK]
goto :NPX_DONE

:SKIP_NPX_CACHE
echo   npx cache kept. [SKIP]
goto :NPX_DONE

:NO_NPX_CACHE
echo   No npx cache found. [SKIP]

:NPX_DONE
echo.

REM === VERIFY ===
echo ============================================
echo   Checking removal...
echo ============================================
where supabase >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo.
    echo   [WARNING] 'supabase' still found in PATH.
    echo   Restart your terminal or check manually.
) else (
    echo.
    echo   Supabase CLI removed successfully. [OK]
)
echo.

echo ============================================
echo   UNINSTALL COMPLETE!
echo ============================================
echo.
echo   Removed:
echo     - Supabase CLI binary
echo     - Supabase Scoop bucket
echo     - Config folder (if you chose Yes)
echo     - npx cache (if you chose Yes)
echo.
echo   NOT removed:
echo     - Scoop, Git, Docker, your project files
echo.
echo   To also remove Docker images:
echo     docker system prune -a
echo.
pause
exit /b 0