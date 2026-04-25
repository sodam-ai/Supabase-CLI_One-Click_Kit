@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
title Supabase CLI - One-Click Installer

REM ============================================
REM   Supabase CLI - One-Click Installer v2
REM   Works on any Windows 10/11 computer
REM ============================================

set "SCRIPT_DIR=%~dp0"
set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
cd /d "%SCRIPT_DIR%"

echo.
echo ============================================
echo   Supabase CLI - One-Click Installer
echo ============================================
echo   Folder: %SCRIPT_DIR%
echo ============================================
echo.
echo   This will install:
echo     - Scoop (package manager, if missing)
echo     - Git (if missing)
echo     - Supabase CLI (via Scoop)
echo.

REM === STEP 1: Scoop ===
echo [Step 1/5] Checking if Scoop is installed...
where scoop >nul 2>&1
if %ERRORLEVEL% NEQ 0 goto :INSTALL_SCOOP
echo   Scoop found. [OK]
goto :SCOOP_READY

:INSTALL_SCOOP
echo   Scoop is NOT installed.
echo.
echo   Scoop is a safe package manager for Windows.
echo   No admin rights needed. Website: https://scoop.sh
echo.
set "CONFIRM="
set /p CONFIRM=Install Scoop now? (Y/N): 
if /i "!CONFIRM!" NEQ "Y" (
    echo.
    echo   Cancelled. Scoop is needed to install Supabase CLI.
    echo   Install manually: https://scoop.sh
    pause
    exit /b 1
)
echo.
echo   Installing Scoop... Please wait...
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
    echo   Close this window, open a new one, run INSTALL.bat again.
    pause
    exit /b 1
)
echo   Scoop installed. [OK]

:SCOOP_READY
echo.

REM === STEP 2: Git ===
echo [Step 2/5] Checking if Git is installed...
where git >nul 2>&1
if %ERRORLEVEL% EQU 0 goto :GIT_READY
echo   Git not found. Installing via Scoop...
call scoop install git
if !ERRORLEVEL! NEQ 0 (
    echo   [ERROR] Git install failed.
    pause
    exit /b 1
)
:GIT_READY
echo   Git ready. [OK]
echo.

REM === STEP 3: Update Scoop ===
echo [Step 3/5] Updating Scoop to latest...
call scoop update
echo   Scoop updated. [OK]
echo.

REM === STEP 4: Add Supabase bucket ===
echo [Step 4/5] Adding Supabase bucket to Scoop...
call scoop bucket add supabase https://github.com/supabase/scoop-bucket.git 2>nul
echo   Supabase bucket added. [OK]
echo.

REM === STEP 5: Install Supabase CLI ===
echo [Step 5/5] Installing Supabase CLI...
call scoop install supabase
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo   [ERROR] Supabase CLI install failed.
    echo   Try: scoop update && scoop install supabase
    pause
    exit /b 1
)
echo.

REM === VERIFY ===
echo ============================================
echo   Checking installed version...
echo ============================================
echo.
call supabase --version
echo.

echo ============================================
echo   INSTALL COMPLETE!
echo ============================================
echo.
echo   Installed:
echo     - Scoop (package manager)
echo     - Git
echo     - Supabase CLI
echo.
echo   Next steps:
echo     1. Run RUN.bat to use Supabase CLI
echo     2. Pick 'Login' to connect your account
echo     3. Pick 'Init Project' to start a new project
echo.
echo   For local dev (supabase start), you also need Docker:
echo   https://www.docker.com/products/docker-desktop/
echo.
echo   Alternative: use npx (needs Node.js 20+):
echo   npx supabase --help
echo.
pause
exit /b 0